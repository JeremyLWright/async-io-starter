# Ch01a — What blocked means and who wakes it (11 min) — D1

Script for a senior .NET team on arm64 Linux. Part 1 of 2; Ch01b covers loopback, the lost wakeup and the Windows analogy. Word budget ≈ 1,560 (130 words/min × 12 min ceiling); written ≈ 1,360 spoken words ≈ 10.5 min (narration only, labels stripped; the stricter `make cues CH=ch01a` count also counts every citation token and reports ≈ 12.9 min). Evidence labels: [SRC] Linux `v6.12` (`adc218676eef25575469234709c2d87185ca223a`) path:line; [RUN] a capture under `docs/verification/captures/Ch01.*.txt` on the Podman VM (kernel `7.2.7-200.fc44.aarch64`, Alpine 3.24.4, SDK 10.0.403, 8 vCPU); [INF] inference; [UNV] not verified (see `docs/verification/Ch01.md`). Diagram: **D1** in `docs/architecture.md`. Worksheet: **W01**. Demo: `demos/Ch01-Sleeping/BlockedThread`. Captures: `Ch01.blocked.txt`, `Ch01.strace.txt`.

**Numbers vary run to run; narrate what is on screen.** Timings (`2323 ms`, `2.419677 s`), the context-switch counts, tids and fd numbers differ between runs; the figures below are one run's [RUN], not targets. What must hold every run: the blocked reader is `S` with `wchan` in the pipe read function; `sum_exec_runtime`, `voluntary_ctxt_switches` and `nonvoluntary_ctxt_switches` are identical in the t0 and t0 + 2 s samples; after the write the reader is `R` and `wchan` is `0`.

**Caution on `strace -f` and `stat`.** Under `strace -f` the tracer stops the traced thread, so `stat` field 3 can read `t` (tracing stop) after the wake while `status` says `R`. DEMO 2 therefore shows only the three syscall lines; read `stat` and `wchan` in DEMO 1, never under `strace` [RUN: observed on the terminal tape, `docs/review/Ch01-tape.md` (not published)] (disagreement #7).

---

## 0:00 — Orientation: where we are in the stack (0:22)

Slide: D0, layers 1 and 2 in full colour (`DEV`, `KO`), the rest dimmed (orientation opener; `visuals/src/shared/orientation.json`, `ch01a`). Nothing on this slide is redrawn: it is the D0 of `docs/architecture.md`.

**Narration.** Where we are: the bottom of D0, layers 1 and 2. The device, and the kernel object with its wait queue. Nothing in this course sits below them, and every layer above relies on them. The question: what does the machine do while a thread "waits", and who wakes it?

## 0:22 — Where are we in D1 (1:30)

Slide: D0, layers 1 and 2 lit (device; kernel object + wait queue), the rest greyed.

**Narration.** In Ch00 we stated the thesis: a pending operation is data, not a thread. A wait queue is a list of entries hanging off a kernel object; each entry says what to call when something happens to that object.

The answer to the opening question has two halves. The sleeping half is a scheduler state, kept by the kernel scheduler. The waking half is a callback stored in a list. Everything above this layer — epoll, the reactor, `IValueTaskSource`, the compiler's state machine — re-implements that same pair in user space. If this layer is clear, nothing later is magic. This is part one of two; Ch01b takes "blocked" and "wakeup" to loopback and to the failure mode.

Diagram D1 is on screen. Left to right: device → DMA (Direct Memory Access) → kernel buffer; device → IRQ (Interrupt Request) → hardirq → softirq; softirq → `wake_up` → wait queue → blocked thread → CPU.

## 1:52 — North star: a thread that costs nothing (2:15)

Slide: panel beside the terminal — the reader thread's state, `wchan`, `sum_exec_runtime`, with the two samples side by side.

`>>> DEMO 1` — one terminal, inside the container (`captures/Ch01.blocked.txt`):

```sh
podman compose run --rm dev bash
dotnet build demos/Ch01-Sleeping/BlockedThread/BlockedThread.csproj -c Release
dotnet .artifacts/bin/BlockedThread/release/BlockedThread.dll &  PID=$!
# poll until the reader is asleep, so ps always lands inside the two-second wait
until ps -T -o comm,stat,wchan:20 -p $PID | grep -q 'blocked-reader.*anon_pipe_read'; do sleep 0.1; done
ps -T -o tid,comm,stat,wchan:20,pcpu -p $PID
wait $PID
```

**Narration.** One pipe, created with `pipe2` and `O_CLOEXEC` — no `O_NONBLOCK`. A thread named `blocked-reader` calls `read(2)` on the empty read end [SRC @man:pipe.7]. The main thread reads `/proc/self/task/<tid>/` for that thread, waits two seconds, and reads it again.

Read the screen [RUN]:

- `stat` field 3: `S`.
- `wchan`: `anon_pipe_read` — the kernel function the thread went to sleep inside.
- `sum_exec_runtime` in nanoseconds, the first `schedstat` field: `313335` at t0 and `313335` two seconds later. Zero nanoseconds of CPU consumed while waiting.
- `voluntary_ctxt_switches` and `nonvoluntary_ctxt_switches` (`4` and `0` in this run): the same in both samples. The thread was not scheduled, so there was nothing to switch away from.
- `ps -T`: `blocked-reader Sl anon_pipe_read 0.0`.

Then main writes one byte. `read` returns `1` after about 2.3 seconds, and the post-wake sample shows `R`, `wchan 0`, and `sum_exec_runtime` moving again.

`>>> DEMO 2` — the same binary under `strace`, output to a file, then the lines we read (`captures/Ch01.strace.txt`):

```sh
strace -q -f -T -e trace=read,write,pipe2 -e signal=none -o /tmp/blocked.strace \
    dotnet .artifacts/bin/BlockedThread/release/BlockedThread.dll | tee /tmp/blocked.out
read RD WR < <(sed -n 's/.*rd=\([0-9]*\) wr=\([0-9]*\).*/\1 \2/p' /tmp/blocked.out)
grep -nE "read\($RD <unfinished|write\($WR, \"\\\\1\"|read resumed>, \"\\\\1\"" /tmp/blocked.strace
```

**Narration.** Three lines. The reader thread: `read(` on the pipe, `<unfinished ...>`. Many lines later, from the main thread: `write(` of one byte, `= 1`, taking well under a millisecond. Then the reader thread: `<... read resumed>`, the byte, `= 1`, and a duration of about 2.4 seconds. One syscall, 2.4 seconds long, and the kernel charged the thread nothing for it. We read the state from `/proc` in the first run, not here: `strace -f` stops the thread it traces, so the state field can read `t` while the thread is already running.

That is the north star: `S`, `anon_pipe_read`, `sum_exec_runtime` unchanged. The VM kernel reports `anon_pipe_read`; the `v6.12` source we cite calls it `pipe_read` (`fs/pipe.c:251`) [SRC][RUN]. Print `uname -r` before quoting either name (caveat #15).

## 4:07 — What "blocked" is (2:40)

Slide: `pipe_read` → `wait_event_interruptible_exclusive` expansion, the four-field entry, the run queue with the task removed.

**Narration.** Open `fs/pipe.c`. When `pipe_read` finds the ring empty, it waits on one line [SRC `fs/pipe.c:390`: `wait_event_interruptible_exclusive(pipe->rd_wait, pipe_readable(pipe))`]. That macro is the whole mechanism. Expanded, it does four things [SRC `include/linux/wait.h:620-627` → `:616-618` → `:299-321`]:

1. Build a wait-queue entry **on the thread's own kernel stack**. It has four fields. The two that matter are the task it points at, and the callback to run on wakeup [SRC `include/linux/wait.h:28-33`: `struct wait_queue_entry` with `flags`, `private`, `func`, `entry`; `init_wait_entry` sets `private = current` and `func = autoremove_wake_function`, `kernel/sched/wait.c:261-267`].
2. Loop. `prepare_to_wait_event` takes the wait queue lock, links the entry onto the pipe's read wait queue, and marks the task interruptible. All of that happens under the lock [SRC `kernel/sched/wait.c:270-300`: `set_current_state(TASK_INTERRUPTIBLE)`].
3. **Then** test condition. Is there data? That is a lock-free read of head and tail. If data arrived, break [SRC `fs/pipe.c:211-216`: `pipe_readable`, `READ_ONCE`].
4. Otherwise `schedule()`.

Inside the scheduler, the task's state is not running and no signal is pending. So the scheduler takes the task off its run queue [SRC `kernel/sched/core.c:6617-6641`: `block_task`; `core.c:2088-2092`: `dequeue_task(rq, p, DEQUEUE_SLEEP | flags)`]. The task is now **off the run queue**. Not "waiting at low priority"; absent. The scheduler's pick loop will never consider it until something puts it back. Right after, the scheduler counts a voluntary switch [SRC `core.c:6641`: `switch_count = &prev->nvcsw`]. That is the counter you saw as `voluntary_ctxt_switches`. The switch out when the reader blocked is already in the count; nothing was added during the two seconds [RUN][INF].

So "blocked" is three facts. The task state is interruptible, reported as `S`. A wait-queue entry pointing at the task is linked onto the object's wait queue. And the task is removed from every run queue. `wchan` is the kernel function it was in when it left. There is nothing to run, so nothing runs. The invariant of this chapter:

> **A sleeping task costs no CPU; the wakeup is a callback on a wait queue, run in the waker's context.**

Look at the entry again: a flags word, a task, a callback. That is a stored continuation. The kernel does not keep a "thread" waiting on the pipe. It keeps a small record saying "when something happens here, call this callback with this task" [SRC `include/linux/wait.h:28-33`: `{flags, private = task, func = callback}`]. We'll build that shape in C# in Ch03, and in Ch07 the operation object has the same three fields under different names. What's important for now is the shape: a task, a callback, a list.

## 6:47 — Who wakes it (2:00)

Slide: the call chain from `pipe_write` down to `try_to_wake_up`, each hop labelled with who is running (the writer).

**Narration.** Now the writer. `pipe_write` copies the byte into the ring. If the pipe was empty, or epoll has ever polled it, it wakes the pipe's read wait queue [SRC `fs/pipe.c:601-602`: `wake_up_interruptible_sync_poll(&pipe->rd_wait, EPOLLIN | EPOLLRDNORM)`]. Follow it; each hop is on the slide.

- The wake-up macro goes through `__wake_up_sync_key` to `__wake_up_common_lock`, tagged `WF_SYNC` (`include/linux/wait.h:243-244`, `kernel/sched/wait.c:167-175`) [SRC].
- `__wake_up_common` walks the wait queue and calls each entry's callback, `curr->func` (`kernel/sched/wait.c:89`). It stops after the first exclusive entry that reports success [SRC `:92-93`]. Our reader is exclusive, so one writer wakes one reader, not all of them.
- That callback is `autoremove_wake_function`. It calls `default_wake_function`, then unlinks the entry (`kernel/sched/wait.c:382-390`) [SRC].
- `default_wake_function` is one line: it calls `try_to_wake_up` on the entry's task (`kernel/sched/core.c:7023-7028`) [SRC].

`try_to_wake_up` (`core.c:4127`) ends in two helpers named with its initials, `ttwu`. `ttwu_do_wakeup` sets the task's state to `TASK_RUNNING` with `WRITE_ONCE` (`core.c:3651-3653`). `ttwu_do_activate` calls `activate_task`, which puts the task back on a run queue (`core.c:3658-3680`) [SRC].

Ask "who is running?" at each step. The writer's thread, in its own `write` syscall, on its own CPU, executes every one of those functions. The reader does nothing — it is not on a run queue. The wakeup is work done **by the waker, in the waker's context**. `WF_SYNC` is a hint that the waker is about to sleep, so the wakee may take this CPU; it is placement advice, not a thread handoff (`kernel/sched/fair.c:7374`) [SRC].

When the reader runs, `___wait_event` loops back to step 3, `pipe_readable` is true, `finish_wait` unlinks what is left (`kernel/sched/wait.c:356`), and `read` returns `1` [SRC]: the `<... read resumed> = 1` line from DEMO 2.

Thus the sleeper stores a callback and leaves the run queue; the waker calls the callback and puts the sleeper back. Neither side polls.

## 8:47 — Real devices: DMA, IRQ, softirq, and what we built (2:15)

Slide: D1 bottom row — NIC, DMA ring, hardirq, softirq, `sock_def_readable`; the CPU running each stage labelled. Then the "what we built" card.

**Narration.** A pipe's "device" was another thread. For a network interface card (NIC), replace the writer with hardware, and the picture is D1's bottom row. Interrupts and DMA are not processes; they are the two ways hardware gets the kernel's attention.

- **DMA.** The NIC writes received frames into ring buffers in RAM that the driver mapped for it. No CPU instruction moves those bytes [INF — standard driver architecture; no driver source cited in this course]. Driver-level DMA setup is beyond the scope of this course, but let me know in the comments if you'd like a deep dive.
- **Hardirq (top half).** The NIC raises an interrupt; the driver's handler runs with interrupts masked on that CPU [INF — general driver practice, not shown by the cited lines]. It does the minimum: acknowledge, and call `__napi_schedule`. That links the device onto this CPU's poll list and raises the network receive softirq [SRC `net/core/dev.c:6159-6166`, `:4511-4543`: `napi_struct`, `NET_RX_SOFTIRQ`].
- **Softirq (bottom half).** On the way out of the interrupt, the receive softirq polls the driver for a batch of frames [SRC `dev.c:6931`: `net_rx_action`]. It pushes them up through `ip_rcv`, then TCP, until the socket's data-ready callback wakes the reader [SRC `net/core/sock.c:3447-3449`: `tcp_v4_rcv` → `tcp_data_ready` → `sock_def_readable` → `wake_up_interruptible_sync_poll`]. The same wake chain you traced for the pipe, now in softirq context, on whichever CPU took the interrupt.

Who is running? The kernel, in interrupt then softirq context, on the interrupted CPU. The thread in `recv`: blocked. This does not mean "drivers never block": for a blocking `read`, the driver's own code sleeps in the caller's process context, as `pipe_read` did [SRC @corbet2005ldd3 ch. 6 "Blocking I/O"] (caveat #4).

**What we built:** a precise meaning for "blocked" — `TASK_INTERRUPTIBLE`, off the run queue, a `{flags, private, func}` entry in a wait queue — and for "wakeup" — the waker calling `func` in its own context, thread or interrupt. Ch01b answers two questions this leaves open: where the wakeup runs when there is no NIC, and what stops it from being lost.

---

## Lab mapping

- **W01** (`docs/homework/W01.md`): run the blocked mode and fill the `/proc` table; Ch01b covers the spinning column.
- **Lab02 preview**: the `{callback, state}` entry (Ch03).

## Evidence index for this script

| Claim | Label | Where |
|---|---|---|
| Blocked reader: `S`, `wchan anon_pipe_read`, `sum_exec_runtime 313335` at t0 and t0 + 2 s, switches `4`/`0` unchanged | [RUN] | `Ch01.blocked.txt:18-23, 39-44` |
| After the write: `R`, `wchan 0`, `sum_exec_runtime 1198043`; `read` returned `1` after 2323 ms | [RUN] | `Ch01.blocked.txt:46-56` |
| `ps -T`: `blocked-reader Sl anon_pipe_read 0.0` | [RUN] | `Ch01.blocked.txt:35` |
| One `read` 2.419677 s long; the write 0.000173 s; no syscalls from the reader in between | [RUN] | `Ch01.strace.txt:88, 139-140` |
| Under `strace -f`, `stat` field 3 can read `t` while `status` says `R` | [RUN] | `docs/review/Ch01-tape.md` (not published) (terminal tape observation, not a checked-in capture) |
| `read` on an empty pipe blocks; with `O_NONBLOCK` it fails with `EAGAIN` | [SRC] | `@man:pipe.7` |
| `pipe_read` waits via `wait_event_interruptible_exclusive`; `pipe_readable` is a `READ_ONCE` check | [SRC] | `fs/pipe.c:390`, `:211-216`; `v6.12` names it `pipe_read` (`:251`), the VM kernel reports `anon_pipe_read` [RUN] |
| Register entry + set state, then test condition, then `schedule()` | [SRC] | `wait.h:299-321, 616-627`; `kernel/sched/wait.c:261-300` |
| Sleeping task is dequeued; the path increments `nvcsw` | [SRC] | `kernel/sched/core.c:6617-6641, 2088-2092` |
| Wake chain to `try_to_wake_up` → `TASK_RUNNING` + `activate_task`, run in the waker's context | [SRC][INF] | `pipe.c:601-602`; `wait.h:243-244`; `wait.c:89-93, 167-175, 382-390`; `core.c:7023-7028, 4127, 3651-3653, 3658-3680` |
| `WF_SYNC` is a placement hint | [SRC] | `kernel/sched/fair.c:7374` |
| NIC path: `__napi_schedule` raises `NET_RX_SOFTIRQ`; `net_rx_action`; `sock_def_readable` wakes | [SRC] | `net/core/dev.c:6159-6166, 4511-4543, 6931`; `net/core/sock.c:3447-3449` |
| DMA writes received frames into driver-mapped rings without CPU copies; hardirq handler runs with interrupts masked | [INF] | standard driver architecture; no driver source cited ([UNV] for a cite) |
| Blocking driver reads sleep in process context | [SRC] | `@corbet2005ldd3` ch. 6 "Blocking I/O" |
