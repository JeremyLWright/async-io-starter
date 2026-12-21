# Ch01b — Loopback, the lost wakeup and the Windows analogy (6 min) — D1

Script for a senior .NET team on arm64 Linux. Part 2 of 2; Ch01a defined "blocked" and "wakeup". Word budget ≈ 1,560 (130 words/min × 12 min ceiling); written ≈ 770 spoken words ≈ 5.9 min (narration only, labels stripped; the stricter `make cues CH=ch01b` count also counts every citation token and reports ≈ 6.7 min). Evidence labels: [SRC] Linux `v6.12` (`adc218676eef25575469234709c2d87185ca223a`) path:line; [RUN] a capture under `docs/verification/captures/Ch01.*.txt` on the Podman VM (kernel `7.2.7-200.fc44.aarch64`, Alpine 3.24.4, SDK 10.0.403, 8 vCPU); [INF] inference; [UNV] not verified (see `docs/verification/Ch01.md`). Diagrams: **D1** in `docs/architecture.md`; aside: **D-loopback**. Worksheet: **W01**. Demo: `demos/Ch01-Sleeping/BlockedThread` (`--spin`). Capture: `Ch01.spin.txt` (the blocked column on screen comes from `Ch01.blocked.txt`, Ch01a).

**Numbers vary run to run; narrate what is on screen.** The `EAGAIN` count, `%CPU`, context-switch counts and tids differ between runs; the figures below are one run's [RUN], not targets. What must hold every run: the spinning reader is `R` with `wchan` `0`, its `sum_exec_runtime` grows by about the elapsed two seconds, and `nonvoluntary_ctxt_switches` grows [INF: one run captured; the demo asserts none of this].

---

## 0:00 — Orientation: where we are in the stack (0:20)

Slide: D0, layers 1 and 2 in full colour (`DEV`, `KO`), the rest dimmed (orientation opener; `visuals/src/shared/orientation.json`, `ch01b`). Nothing on this slide is redrawn: it is the D0 of `docs/architecture.md`.

**Narration.** Where we are: still the bottom of D0, layers 1 and 2, the device and the kernel object with its wait queue. This chapter takes them to loopback, where no device raises an interrupt, and to the failure mode. The question: with no NIC, who runs the wakeup, and what keeps it from being lost?

## 0:22 — Where are we in D1 (0:40)

Slide: D1 on screen with the stages already built lit; three questions along the bottom.

**Narration.** Ch01a gave "blocked" and "wakeup" precise meanings: a task off the run queue with a `{flags, private, func}` entry on a wait queue, and a waker that calls `func` in its own context. Three questions remain. The first two are the opener's: where does the wakeup run when there is no NIC, and what keeps it from being lost? The third: what does the alternative to sleeping cost? Then we map the whole picture onto Cleary's Windows chain.

## 1:02 — Loopback: the interrupt that is not there (1:35)

Slide: D-loopback — `send` syscall descends through `__dev_queue_xmit` and back up through the softirq to the wake, all inside one task.

**Narration.** Most of our tests, and all of Lab06, use loopback TCP. There is no NIC and therefore no interrupt. Where does the wakeup run? D-loopback, traced at `v6.12` [SRC], conclusion [INF] (caveats #6, #16):

`tcp_sendmsg` runs the send. On the way down, `__dev_queue_xmit` disables bottom halves [SRC `net/core/dev.c:4354-4357`]. Then `loopback_xmit` hands the packet to `__netif_rx`, and not `netif_rx` [SRC `drivers/net/loopback.c:89`]. That queues the packet on the sender's own CPU and raises `NET_RX_SOFTIRQ` [SRC `dev.c:5199`: `enqueue_to_backlog(skb, smp_processor_id(), …)`]. When `__dev_queue_xmit` re-enables bottom halves, the softirq runs. The softirq runs on the sender's CPU, in the sender's task context [SRC `dev.c:4458-4460`: `local_bh_enable()`; `kernel/softirq.c:377-383`]. It processes the backlog, and the packet climbs through IP and TCP. `tcp_rcv_established` queues the data, and the socket's data-ready callback does the wake [SRC: `process_backlog` → `ip_rcv` → `tcp_v4_rcv` → `tcp_rcv_established` → `tcp_data_ready` → `sock_def_readable`].

So in the common configuration, the receiver's wakeup — including, in Ch05, the epoll callback — executes inside the sender's `send` syscall, before `send` returns [SRC chain][INF placement; `ep_poll_callback`]. Exceptions: Receive Packet Steering and Receive Flow Steering, threaded NAPI (the kernel's network polling layer), the real-time kernel configuration, or already being in softirq. We have not traced this at runtime — no `ftrace` in the container [UNV]. Say "in the sender's context in the common case", nothing stronger.

To restate the contrast: with a NIC, the wakeup runs in interrupt and softirq context on the interrupted CPU; on loopback, it runs in the sender's own syscall. Both are the same wake chain, and in both the waiting thread does nothing.

## 2:37 — Failure mode: the lost wakeup (1:35)

Slide: two timelines, check-then-sleep (the wake lands in the gap) beside register-then-check.

**Narration.** Re-read the order in `___wait_event`: **register the entry and set the state, then check the condition, then sleep.** Suppose a naive driver did check then sleep [`if (!pipe_readable) schedule()`]. Between the check and `schedule()`, the writer runs on another CPU, fills the ring, and walks the wait queue. It finds nothing there. Then the reader sleeps. Nobody will ever call its callback. The byte sits in the pipe; the thread sits in `S` forever. That is a **lost wakeup**.

The kernel's discipline is the course's recurring invariant: register, then check. The order is enforced, not assumed. Setting the state, `set_current_state`, is `smp_store_mb`: a store plus a full barrier, so the state write is serialised before the condition read. And the wake executes a full barrier before it reads the state [SRC `include/linux/sched.h:189-213`, `:232-236`; `try_to_wake_up`]. On arm64 that barrier is load-bearing (caveat #46). Without it the weakly ordered core may test the condition before the state store is visible, and the same gap reopens. The C# version in Ch03 needs `Volatile` or `Interlocked` at the same two points.

`ep_poll` follows the same order. It sets the state, does the final check under the lock, adds itself to the wait queue only if nothing is ready, and then sleeps with a timeout [SRC `fs/eventpoll.c:2046`: `__set_current_state(TASK_INTERRUPTIBLE)`; `:2048` "Do the final check under the lock"; `:2055-2057`: add to `ep->wq`; `:2062`: `schedule_hrtimeout_range`]. In Ch03 we reproduce the bug deterministically in C#, then fix it (Lab02).

## 4:12 — The price of not sleeping (0:40)

Slide: panel beside the terminal — the blocking reader and the spinning reader, side by side.

`>>> DEMO 1` — `--spin`: the same pipe with `O_NONBLOCK` (`captures/Ch01.spin.txt`):

```sh
podman compose run --rm dev bash
dotnet build demos/Ch01-Sleeping/BlockedThread/BlockedThread.csproj -c Release
dotnet .artifacts/bin/BlockedThread/release/BlockedThread.dll --spin &  PID=$!
# the spin lasts about two seconds from the first sample; one second in, ps still sees it spinning
until ps -T -o comm,stat -p $PID | grep -q 'spin-reader'; do sleep 0.1; done; sleep 1
ps -T -o tid,comm,stat,wchan:20,pcpu -p $PID
wait $PID
```

**Narration.** State `R`, `wchan` `0`, about 97 percent of one core, `nonvoluntary_ctxt_switches` `8` at t0 and `33` two seconds later, and about 13.6 million `EAGAIN` reads before the byte arrived [RUN]. Sleeping cost nothing. Polling cost a core. Thus a blocked thread stores a callback and is absent from the run queue, while a polling thread stays on the run queue and keeps asking; both wait for the same byte, and only one of them pays for the wait.

## 4:52 — The Windows analogy, and what we built (1:30)

Slide: the W01 analogy table — IRP, ISR, DPC, APC, IOCP against their loosest Linux counterparts — then the "what we built" card.

**Narration.** Cleary's chain — IRP (I/O Request Packet), ISR (Interrupt Service Routine), DPC (Deferred Procedure Call), APC (Asynchronous Procedure Call), IOCP (I/O completion port) — is the completion-based version of today's story [SRC @cleary2013] (caveat #2). Worksheet W01 asks you to map it. Treat the table as an **analogy** (caveat #5): ISR ≈ hardirq and DPC ≈ softirq hold up; APC ≈ `task_work` (`kernel/task_work.c:54-110`) is the loosest; the IRP has no single Linux counterpart, because Linux keeps the pending operation in the wait-queue entry plus the caller's stack; and IOCP's counterpart is a readiness list, not a completion port (D0 layer 3).

**What we built**, across Ch01a and Ch01b: a precise meaning for "blocked" — `TASK_INTERRUPTIBLE`, off the run queue, a `{flags, private, func}` entry in a wait queue — and for "wakeup" — the waker calling `func`, in its own context, with register-then-check guarding the gap. With a NIC the waker is the interrupt and softirq; on loopback it is the sender's own syscall; and the alternative to all of it, polling, costs a core.

Ch02 crosses the syscall boundary and counts what that polling costs in syscalls.

---

## Lab mapping

- **W01** (`docs/homework/W01.md`): run both modes, fill the `/proc` table (blocked vs spinning), complete the IRP/ISR/DPC/APC → Linux analogy table, answer the loopback question.
- **Lab02 preview**: the `{callback, state}` entry and the lost-wakeup barrier test (Ch03).
- **Ch02**: the syscall boundary; the spin mode's `strace -c` is Lab01's starting point.

## Evidence index for this script

| Claim | Label | Where |
|---|---|---|
| Spin: `R`, `wchan 0`, 97.4 %, switches 8 → 33, `sum_exec_runtime` 297,580,330 → 2,247,146,154 ns, 13,563,805 `EAGAIN` in 2308 ms | [RUN] | `Ch01.spin.txt:18-23, 35, 39-44, 48` |
| Blocked column on the comparison card (`S`, `anon_pipe_read`, switches 4 → 4, `0.0` %) | [RUN] | `Ch01.blocked.txt:18-23, 35, 39-44` |
| With `O_NONBLOCK`, `read` on an empty pipe fails with `EAGAIN` | [SRC] | `@man:pipe.7` |
| Loopback: `__netif_rx` → `enqueue_to_backlog` → softirq at `local_bh_enable` on the sender's CPU | [SRC][INF] | `loopback.c:89`; `dev.c:4354-4357, 4458-4460, 5199`; `kernel/softirq.c:377-383`; placement [INF], not traced at runtime [UNV] |
| Register-then-check ordering and the barriers | [SRC] | `include/linux/sched.h:189-213, 232-236`; `fs/eventpoll.c:2046-2062` |
| Cleary's chain is completion-based (IRP/ISR/DPC/APC/IOCP) | [SRC] | `@cleary2013` |
| APC ≈ `task_work` is the loosest analogy | [INF] | caveat #5; `kernel/task_work.c:54-110` |
