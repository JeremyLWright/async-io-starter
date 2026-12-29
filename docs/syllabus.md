# Syllabus — Async I/O from First Principles (architecture edition)

15 chapters, 192 minutes of video (scripts as written; Ch01 is split into Ch01a 11 + Ch01b 6), 7 labs + 5 worksheets. Chapter sequence follows the brief's table; durations are the scripts as written in Phase 2 (Ch03 16, Ch04 14, Ch08 14 differ from the brief). Evidence labels as in `docs/research.md`. Environment numbers quoted in demos are from `docs/verification/Lab00.md` [RUN] (Podman 6.1.4 machine, kernel 7.2.7-200.fc44.aarch64, Alpine 3.24.4/musl 1.2.6, SDK 10.0.403, runtime 10.0.14, arm64, 8 vCPUs) and must be re-captured per chapter.

## 2.0 Course north star (shown cold in Ch00, re-run in Ch09 and Ch12)

`demos/Ch00-NorthStar`: an echo service accepts **10,000 loopback TCP connections**, each with a pending `ReceiveAsync`. On one terminal: `ls /proc/<pid>/task | wc -l` → **17** threads, exactly one `.NET Sockets` parked in `ep_poll` [RUN]; `ps -T -o tid,comm,stat -p <pid>` → all `S`; `grep -c tfd /proc/<pid>/fdinfo/<epfd>` → **20,001** (10,000 server sockets + 10,000 in-process client sockets + the listener) [RUN]; `top` → ~0 % CPU. Then a burst of writes completes them all. "By Ch12 you will build this from `read(2)` up and explain every number on this screen." The capstone acceptance test is the student's own reactor producing the same screen.

## 2.1 Lab map and delivery schedule

| Lab | Directory | Chapters | Acceptance (north star of its last chapter) | Delivered |
|---|---|---|---|---|
| Lab00 | `Lab00-Environment` | Ch00 (setup) | `make verify` prints `LAB00 OK`: `aarch64`, RID `linux-musl-arm64`, page size, kernel, `Seccomp: 2`, ABI test passes; `docker compose run offline` builds and tests with `network_mode: none`. **Done** [RUN]. | With Ch00; starter = solution. |
| Lab01 | `Lab01-Syscalls` | Ch02 | Blocking `read` vs `O_NONBLOCK` busy loop on a pipe; `strace -c` shows the syscall count; pipe capacity and page size **measured**; `[LibraryImport]` wrappers with `nint`/`nuint`, partial-write handling. | Starter+tests with Ch02; solution after. |
| Lab02 | `Lab02-SimDevice` | Ch03, Ch04 | `SimDevice` (eventfd-backed completion source) + `ReadinessPoller.Register(fd, callback)` userspace wait queue; hand-written awaiter; **deterministic** lost-wakeup test (barrier between check and register); `ilspycmd -lv CSharp4` capture of the state machine checked in and annotated (W04). | Starter with Ch03; M1 (poller) Ch03; M2 (awaiter + IL worksheet) Ch04; solution after Ch04. |
| Lab03 | `Lab03-Epoll` | Ch05 | epoll over pipe/eventfd/timerfd: LT vs ET vs ONESHOT behaviours reproduced by tests; ET drain-until-`EAGAIN` test fails if the loop stops early; `fdinfo` shows registrations; `EPERM` on a regular file; ABI test vs shim. | Starter+tests with Ch05; solution after. |
| Lab04 | `Lab04-Reactor` | Ch06, Ch07a | Reactor serving 10,000 pending socketpair reads on one thread; contract tests (partial I/O, EOF/HUP, `EINTR`, close+fd reuse via generation token, ET readable-flag with no pending op, **event-during-syscall** injected). Ch07a adds `Task` API with dispatched continuations and a test that user code never runs on the reactor thread. | Starter with Ch06; M1 Ch06; M2 Ch07a; solution after Ch07a. |
| Lab05 | `Lab05-ValueTask` | Ch07b, Ch08 | Pooled `IValueTaskSource<int>` op objects: stale-token, double-await, cancel-vs-complete exactly-once (hook + stress), registration-vs-completion race tests; hand-written state machine for one method diffed against compiler output; `MiniTask` + builder compiles an `async MiniTask<int>` method. | Starter with Ch07b; M1 Ch07b; M2 Ch08; solution after Ch08. |
| Lab06 | `Lab06-Perf` | Ch09, Ch10 | Echo service over **loopback TCP and `socketpair`** (decision from brief), naive vs optimised: allocations/request (BDN `MemoryDiagnoser`), syscalls/request (`strace -c`, separate traced run), dispatches/request (op-id + thread-id instrumentation), environment label on every table. W09 feeds it. | W09 with Ch09; Lab06 starter with Ch10; solution after. |
| Lab07 | `Lab07-Diagnose` | Ch11, Ch12 | Two broken builds of the capstone (stalled reactor; starved pool). Student uses `dotnet counters`, `dotnet stack`, `ps -T`, `dotnet trace collect`, `dotnet dump analyze -c dumpasync`, and the service's op timings to name the failing component with an evidence table. Both diagnoses must be correct. | Starter with Ch11; M1 Ch11; M2 Ch12; solution after Ch12. |

Worksheets: **W00** (Ch00: run the north star, record `/proc` numbers, read Cleary), **W01** (Ch01a/Ch01b: blocked-thread anatomy via `/proc/<pid>/task/<tid>/stat` + `wchan`; map IRP/ISR/DPC/APC → Linux with a Cleary reading guide), **W04** (Ch04: annotate IL), **W08** (Ch08: give `MiniTask` an `ExecutionContext`), **W09** (Ch09: `ps -T`, `fdinfo`, engine count vs `nproc`/`ProcessorCount` under `--cpus`, `INLINE_COMPLETIONS`).

Homework coverage matrix (brief's six required races):

| Required case | Lab | Deterministic injection |
|---|---|---|
| Completion vs continuation registration | Lab02 (device), Lab05 (IVTS) | barrier between `IsCompleted` check and `OnCompleted`; CAS loser runs |
| Event arrives while syscall in progress | Lab04 | hook after `EAGAIN`, before enqueue; writer fires in the gap; `_sequenceNumber` re-check |
| ET readiness, drain until `EAGAIN` | Lab03, Lab04 | short-read mode; assert stall without drain |
| Stale `ValueTask` token on reuse | Lab05 | second `await` after `GetResult` → `InvalidOperationException` |
| Cancellation and deregistration | Lab04/Lab05 | barrier between `TryComplete` and `TryCancel`; assert exactly one wins; `EPOLL_CTL_DEL` before close |
| No user continuation on the reactor thread | Lab04 M2 | assert `CurrentManagedThreadId != reactorTid`; flip inline switch to show HOL blocking |

## 2.2 Chapter cards

Format: **North star** (one demo, cold open, revisited at the end) · **Question** · **Goal** · **Key concept** · **Boundary/contract** · **Who is running?** (kernel / user; running, blocked, not needed) · **Invariant → failure mode** · **Lab**. Diagram numbers refer to `docs/architecture.md`.

**Orientation opener (every chapter).** Every chapter script starts with a 15–25 s section, before the first `>>> DEMO`, that says where the chapter sits on D0: the layer name, the layers below it that it relies on, and the one question it answers (`docs/voice.md` (not published) applies). On screen it is the D0 of `docs/architecture.md`, never redrawn: the chapter's nodes in full colour, everything else dimmed. The chapter-to-nodes map is `visuals/src/shared/orientation.json` (node ids are the D0 mermaid ids: `DEV KO EP RX Q OP VTS SCHED SM APP`) and is the only thing that differs between chapters. The beat is `visuals/src/<ch>/beat0-orientation.html`, drawn by `C.orient()`. A number appears on the opener only if the map lists it, and it comes from `visuals/data/<ch>.json`. `make test` (`visuals/scripts/d0.test.mjs`) fails if the drawn D0 differs from the mermaid or the map names an unknown id. Piloted on Ch00 and Ch01a (#102); the rest follow once the pilot is approved.

### Glossary — "How to read this course" (~3 min, orientation; before Ch00, skippable)

Script `docs/chapters/Glossary.md`; companion poster + cheat sheet (`visuals/out/glossary/`) and a ~5 s insert per term at its first use (`docs/glossary-index.md`). Students are pointed back to it from any chapter.

### Glossary 2 — "Between your code and the kernel" (~4 min, orientation; before Ch02, skippable)

Script `docs/chapters/Glossary2.md`. Names the layer between your C# and the kernel: libc, system call wrapper, loader, RID, API, ABI, POSIX, the Windows counterparts, vDSO and interposition ([`vocabulary.md`](vocabulary.md), "libc and platform words").

### Ch00 — North star + "there is no thread", stated precisely (8 min) — D0
- **North star:** the course north star (§2.0).
- **Question:** 10,000 operations pending, no thread blocked per operation — where *is* each operation?
- **Goal:** state the thesis with scope: no thread per in-flight *socket* operation; shared threads exist (`.NET Sockets`, `.NET TP Worker`, `.NET Timer`, `.NET TP Gate`); Linux files are **not** readiness-based (`RandomAccess` → blocking `pread` on a pool worker [SRC]); readiness ≠ completion.
- **Key concept:** an operation is **data** (buffer, state, continuation, token), not a thread.
- **Boundary/contract:** preview of D0; name the nine layers from the brief.
- **Who is running?** Kernel: holds 10,000 receive queues, nothing runs. User: `.NET Sockets` **asleep** in `epoll_pwait`; workers **asleep**; per operation: **not needed**.
- **Invariant → failure mode:** "pending state lives in objects, not stacks" → block a thread per op (sync-over-async) and threads become the bottleneck (Ch11).
- **Opener:** all of D0 (`DEV … APP`); question: ten thousand operations are pending, where is each one? Number: `conns` (10,000).
- **Lab:** W00; Lab00 precedes.

### Ch01a — Devices, interrupts, DMA: what "blocked" means and who wakes it (11 min; script ≈ 1,360 spoken words) — D1
- **North star:** `strace -T -e trace=read` of a blocking `read` on a pipe with no writer: the call lasts seconds while `ps -T -o tid,stat,wchan` shows `S` / `anon_pipe_read` (the VM's kernel 7.2.7 [RUN]; the v6.12 source names it `pipe_read`, `fs/pipe.c:251` [SRC]) and 0 % CPU; one byte written → return. (`strace -f` stops the traced thread, so its stat field can read `t`; the state is read from `/proc` in the first run.)
- **Question:** what does the machine do while a thread "waits", and who wakes it?
- **Goal:** device → DMA → interrupt → softirq → `wake_up` → scheduler; "blocked" = `TASK_INTERRUPTIBLE` + off the run queue; the wait-queue entry `{flags, private, func}` (`wait.h:28-33`) **is** a stored continuation; `__wake_up_common` calls `func` (`wait.c:89`).
- **Key concept:** sleeping costs no CPU because the thread is not on any run queue.
- **Boundary/contract:** device↔kernel: DMA + IRQ; kernel↔thread: add to wait queue, re-check, `schedule()`; wake via callback.
- **Who is running?** Kernel: softirq on the waker's CPU. User thread: **blocked**.
- **Opener:** layers 1–2 (`DEV`, `KO`); question as above.
- **Lab:** W01 (with Ch01b).

### Ch01b — Loopback, the lost wakeup and the Windows analogy (6 min; script ≈ 770 spoken words) — D1
- **North star:** the `--spin` run of the same program: the reader never sleeps, burns a core (millions of `EAGAIN` reads [RUN]) while the blocked reader used 0 % CPU.
- **Question:** with no NIC, who runs the wakeup, and what keeps it from being lost?
- **Goal:** loopback: the "interrupt" is the sender's own `local_bh_enable()` [SRC/INF]; the cost of not sleeping; Cleary's chain IRP → ISR → DPC → APC → IOCP as an **analogy** (caveat #5), not an equivalence.
- **Invariant → failure mode:** "add to queue, then re-check, then sleep" → lost wakeup if you check first.
- **Lab:** W01 (with Ch01a).

### Ch02 — Syscall boundary, fds, blocking and non-blocking I/O, `EAGAIN` (16 min) — D2
- **North star:** two C# programs reading a pipe: blocking (1 syscall, asleep) vs `O_NONBLOCK` spin (millions of `read` → `EAGAIN` untraced, tens of thousands under `strace -c` [RUN `Ch02.EagainLoop.strace.txt`], because tracing slows the loop [INF]; about 97 % of one core untraced [RUN `Ch02.EagainLoop.txt`]). "We need a third way."
- **Question:** what crosses the boundary, and what does the kernel promise?
- **Goal:** `[LibraryImport("libc", SetLastError = true)]` for `read`/`write`/`pipe2`; `nint`/`nuint`; partial transfers; `errno`; create fds non-blocking at creation (no variadic `fcntl` — `clr-abi.md:82-84`); **measure** pipe capacity (65536 B here) and page size (4096). Shared setup slide: arm64 syscall names (`epoll_pwait`, `pipe2`, `eventfd2`), musl resolves `libc.so` to itself.
- **Key concept:** fd = index into the process's table → kernel object; `EAGAIN` = "I would have slept".
- **Boundary/contract:** `read(fd, buf, n)` → `0..n` (0 = EOF) or `-1`+errno; buffer borrowed only for the call (`fixed`).
- **Who is running?** Kernel: copying in the caller's context. User thread: **running** (kernel mode) or **blocked** if empty and blocking.
- **Invariant → failure mode:** "a non-blocking call never sleeps; the caller handles `EAGAIN`" → spinning burns a core; ignoring short writes loses data.
- **Lab:** Lab01.

### Ch03 — Simulated device and toy poller (16 min) — D3
- **North star:** `SimDevice` is an **eventfd-backed completion source**: a timeline thread (`sim-device`) writes the eventfd when a deadline passes, and `ReadinessPoller.Register(fd, callback)` stores `{fd, callback}` entries that one toy poller thread checks with non-blocking `read`s and invokes on readiness; with 1,000 devices it burns ~1 core on millions of `read`s (`captures/Ch03.SimDevice.run.txt`) [RUN]. Not a pure-userspace ring buffer.
- **Question:** if we own both sides, what is the minimum a "wait" needs? (a place for state, and a callback.)
- **Goal:** build the poller's userspace wait queue over a real kernel fd; see the callback *is* the continuation; meet the first race (data arrives between "check empty" and "register").
- **Key concept:** readiness notification = someone invokes your stored callback. No thread is implied.
- **Boundary/contract:** `poller.Register(fd, callback)`; `device.TryRead(out value)` → value or `EAGAIN` (a non-blocking eventfd `read`).
- **Who is running?** Kernel: nothing. User: producer **running** when it signals; consumer **not needed** until then.
- **Invariant → failure mode:** "register, then check (or check under the device lock)" → lost wakeup. Deterministic test: barrier between the two steps.
- **Lab:** Lab02 M1.

### Ch04 — What `await` compiles to (14 min) — D4
- **North star:** `dotnet ilspycmd -lv CSharp4 -t Shapes` on `async Task<int> ReadOneAsync(SimDevice d) => await d.ReadAsync();` Release: `[StructLayout(Auto)] struct <ReadOneAsync>d__0 : IAsyncStateMachine { int <>1__state; AsyncTaskMethodBuilder<int> <>t__builder; ToyAwaiter <>u__1; }`, `MoveNext` with **`if (num != 0)`**, `AwaitUnsafeOnCompleted(ref awaiter, ref this)`. Then `ReadThreeAsync` (3 sites) → **`switch (num) { case 0: case 1: case 2: }`**, and `ReadLoopAsync` (1 site in a loop) → still one state [RUN captures in `docs/verification/captures/`].
- **Question:** when the awaiter says "not completed", where does the method's state go and who calls it back?
- **Goal:** awaiter pattern (`GetAwaiter`/`IsCompleted`/`(Unsafe)OnCompleted`/`GetResult`, sync fast path); state machine fields; state dispatch as emitted; `try/catch` → `SetException`; `finally` guarded by `if (num < 0)`; struct (Release) vs class (Debug); first incomplete await: `AwaitUnsafeOnCompleted` → `GetStateMachineBox` → **one** `AsyncStateMachineBox<TStateMachine> : Task<TResult>` allocation, `ExecutionContext` captured there (`AsyncTaskMethodBuilderT.cs:153-`, `:279-280`); `Start` saves/restores EC without capturing (`AsyncMethodBuilderCore.cs:21-55`); `SynchronizationContext`/`TaskScheduler` capture in `TaskAwaiter`; `ConfigureAwait(false)`; `async void`; `await` in `fixed` → **CS4004**; builder differences: `AsyncValueTaskMethodBuilder<T>` (sync path allocation-free, async path reuses the ATMB box), `PoolingAsyncValueTaskMethodBuilder<T>` (per-core cache, returned in `GetResult`) — **do not generalise to custom builders**. Footnote: runtime-async is experimental/off in .NET 10; awaiter contract unchanged [UNV details].
- **Key concept:** while suspended, the method is a heap object; **no stack frame exists**.
- **Boundary/contract:** the awaiter pattern is `{callback, state}` registration again, owned by the compiler.
- **Who is running?** Fast path: caller **running** straight through. After `OnCompleted` returns: **no thread**; the box holds the method. On completion: whoever invokes the continuation **runs** `MoveNext`.
- **Invariant → failure mode:** "`OnCompleted` invokes the continuation exactly once, eventually" → never: hang; twice: corrupted `<>1__state`.
- **Lab:** Lab02 M2 + W04.

### Ch05 — Real epoll: LT/ET/ONESHOT, drain until `EAGAIN` (18 min) — D5
- **North star:** one epoll instance over a pipe, an eventfd and a timerfd; `strace -e trace=/epoll,read` shows `epoll_create1`, `epoll_ctl`, `epoll_pwait(…, NULL, 8)` returning 1–3 events, then the `read`s; `cat /proc/<pid>/fdinfo/<epfd>` lists three `tfd:` lines with `events: 80000019`. Flip to `EPOLLET`, make the read short, watch the loop stall, fix with drain-until-`EAGAIN`.
- **Question:** how does the kernel tell one thread about many fds without a thread per fd?
- **Goal:** interest list vs ready list; `ep_insert` registers then polls (`eventpoll.c:1693, 1702, 1720-1730`); `ep_send_events`: LT re-adds, ET doesn't, ONESHOT masks (`:1885-1899`); `ep_poll_callback` runs in the waker's context (`:1308-1407`); `EPOLLHUP|EPOLLERR` always reported; `EPERM` for regular files (`:2272-2275`); ABI: 16/8 on arm64, packed 12 on x86-64 (`eventpoll.h:77-86`); `EPOLLET` bit 31 → `uint`; `data` is your 64-bit cookie.
- **Key concept:** epoll reports **readiness**, never completion; at least one notification per edge, not per byte.
- **Boundary/contract:** `epoll_ctl(ADD/MOD/DEL)`, `epoll_pwait(events, max, timeout)`; `EPOLL_CTL_DEL` before `close` if the fd is shared.
- **Who is running?** Kernel: `ep_poll_callback` in the producer/softirq context moves the epitem; the thread in `epoll_pwait`: **blocked** until the ready list is non-empty.
- **Invariant → failure mode:** ET: "drain until `EAGAIN`" → stall with data in the kernel. "DEL before close" → stale registration on a reused fd number.
- **Lab:** Lab03.

### Ch06 — Reactor: readiness in, I/O out (16 min) — D6
- **North star:** `Reactor`: one `epoll_pwait` loop; 10,000 socketpair reads pending; `ps -T` shows one reactor thread `S`; a writer burst completes them all; the contract test suite is green.
- **Question:** what does the component between "fd is ready" and "operation finished" own?
- **Goal:** per-fd, per-direction pending queues; on readiness perform the syscall; partial I/O; EOF; HUP/ERR; `EINTR`; close + fd reuse (generation token); ET readable-flag when no op is pending (never wait for an edge that may not come); pin only inside the syscall. Read the runtime's own design comment aloud (`SocketAsyncContext.Unix.cs:14-31`).
- **Key concept:** the reactor converts readiness into **attempts**; an attempt completes an op or re-arms waiting.
- **Boundary/contract:** `reactor.ReadAsync(fd, buf)` / `ReadTaskAsync(fd, buf)` (one pending read per fd) → try first; on `EAGAIN` park the operation and ensure registration; the reactor completes it on readiness; it does **not** run user code (Ch07a).
- **Who is running?** Kernel: copying during the reactor's `read`. User: reactor **running** only to dispatch + syscall, **blocked** otherwise; awaiting code **not needed**.
- **Invariant → failure mode:** "try first, register on `EAGAIN`, re-check after registering" (`_sequenceNumber`, `:780`, `:1029-1130`) → lost wakeup; "exactly-once completion" → double completion corrupts the caller.
- **Lab:** Lab04 M1.

### Ch07a — Readiness to completion: tasks and continuations (10 min) — D7
- **North star:** `await reactor.ReadAsync(fd, buf)` from 10,000 async methods; a test asserts every continuation runs off the reactor thread; one deliberately slow continuation does not delay other fds. Flip inline on → latency for all fds climbs (head-of-line blocking).
- **Question:** who turns "complete" into "resume the caller", and on which thread?
- **Goal:** `Task`/`TaskCompletionSource` as the completion contract; `RunContinuationsAsynchronously`; dispatch vs inline; `ExecutionContext` flow; why the runtime's engine hands events to **one** pool worker at a time (`EnsureWorkerScheduled`, `SocketAsyncEngine.Unix.cs:241-294`) rather than running them itself.
- **Key concept:** a `Task` = future outcome + continuation list = the operation object made awaitable.
- **Boundary/contract:** `SetResult/SetException/SetCanceled` exactly once; scheduling is a policy of the completion source, not the awaiter.
- **Who is running?** Reactor **runs** `SetResult` (or the enqueue); a pool worker **runs** the continuation; reactor returns to `epoll_pwait` (**blocked**).
- **Invariant → failure mode:** "user code never runs on the reactor thread by default" → one slow continuation stalls every fd; a blocking one deadlocks the reactor.
- **Lab:** Lab04 M2.

### Ch07b — `ValueTask` / `IValueTaskSource`: tokens, reuse, cancellation; hand-written state machine (10 min) — D7
- **North star:** the same 10,000-read service with **zero steady-state allocations** (`dotnet counters` `dotnet.gc.heap.total_allocated` flat); the stale-token test throws `InvalidOperationException`; the cancel-vs-complete test proves exactly-once under an injected race.
- **Question:** how do we reuse the operation object without handing a caller someone else's result?
- **Goal:** `IValueTaskSource<int>` over `ManualResetValueTaskSourceCore<int>`: `Reset`/version (`:51-54`), `ValidateToken` (`:201-207`), continuation CAS (`:165`), `SignalCompletion` inline vs queued (`:229-236`); `RunContinuationsAsynchronously = true` from the reactor; cancellation via CAS on op state + `EPOLL_CTL_DEL` (the cancel-vs-complete CAS is structural in Lab05, not a hook); arm64 ordering (`Volatile`/`Interlocked`; a passing test is not proof). Hand-write the state machine for one `async ValueTask<int>` method over this awaitable and diff against `ilspycmd -lv CSharp4`.
- **Key concept:** `ValueTask` is a one-shot **lease** on a reusable source; the token is the lease id.
- **Boundary/contract:** `GetStatus(token)`, `OnCompleted(cont, state, token, flags)`, `GetResult(token)`; await once; never touch after `GetResult` (`ValueTask.cs:29-53`).
- **Who is running?** As Ch07a; completing and awaiting threads may race on `_continuation` — resolved by CAS; nobody waits.
- **Invariant → failure mode:** "CAS the continuation; the loser runs it" → hang or double run; "token must match" → stale result; "cancel and complete are exclusive via state CAS" → double completion.
- **Lab:** Lab05 M1.

### Ch08 — Build a minimal async builder (`MiniTask`) (14 min) — D8
- **North star:** `[AsyncMethodBuilder(typeof(MiniTaskMethodBuilder<>))] async MiniTask<int> M()` compiles and runs over the reactor. The pooled-box / `MemoryDiagnoser` claim is **not** demonstrated in Ch08; it belongs to Ch10/Lab06.
- **Question:** what is the minimum the compiler needs from a type to `await` it and to `return` it?
- **Goal:** `MiniTask<T>`, `MiniTaskAwaiter<T>`, `MiniTaskMethodBuilder<T>` (`Create`, `Start`, `SetStateMachine`, `SetResult`, `SetException`, `AwaitOnCompleted`, `AwaitUnsafeOnCompleted`, `Task`); the box allocation in your own code; `ExecutionContext` capture as *your* job; the `ReadOnePooledAsync` capture shows the BCL doing the same per-method opt-in [RUN].
- **Key concept:** the builder is the compiler's only dependency; `Task` is the default builder's product.
- **Boundary/contract:** task-like types spec (`csharplang` `task-types.md`); custom builders don't generalise from BCL ones.
- **Who is running?** Caller **runs** `Start` → `MoveNext` synchronously to the first incomplete await; then **no thread**; the completer **runs** `MoveNext`.
- **Invariant → failure mode:** "`Start` runs `MoveNext` synchronously on the caller" → observable reordering; "box once, then always `MoveNext` the boxed copy" → lost state if the struct is copied after boxing.
- **Lab:** Lab05 M2.

### Ch09 — How .NET 10 does it on Linux (15 min) — D9
- **North star:** the Ch00 service under `strace -f -e trace=/epoll,recvfrom,sendto,read` and `ps -T`: **one** `.NET Sockets` thread in `epoll_pwait` (arm64 formula `Max(1, Round(ProcessorCount/8))`, `SocketAsyncEngine.Unix.cs:53-58`: 8 vCPUs → 1 [RUN]); `.NET TP Worker`s doing `recvfrom`/`sendto` (not `recvmsg`/`sendmsg`) for `Memory<byte>` operations after the wakeup [RUN]; `fdinfo` shows every socket registered `IN|OUT|ET`; set `DOTNET_SYSTEM_NET_SOCKETS_INLINE_COMPLETIONS=1` → `ProcessorCount` = **8 engines** (`:47-51`) and the `recvfrom`+continuation move onto `.NET Sockets` [RUN]; `podman compose run constrained` (`--cpus 1.5`) → `ProcessorCount = 2`, `nproc` still 8 [RUN].
- **Question:** where does the production runtime make the same choices we did, and where does it differ?
- **Goal:** `SocketAsyncEngine` (reactor; count rule; `EventBufferCount` 1024; `ConcurrentQueue` + one-worker-at-a-time + 15 ms batch), `SocketAsyncContext` (per-socket queues, try-first, `_sequenceNumber`, `HandleEvents` one op inline / recv scheduled when both pending `:2250-2272`), `AsyncOperation` CAS states, `AwaitableSocketAsyncEventArgs` (cached IVTS, continuation **inline on the worker**, no `RunContinuationsAsynchronously`), always-ET, HUP→IN|OUT natively / ERR→Read|Write managed, `EINTR` loop, `fixed` per syscall. Exceptions: files (pool worker blocked in `pread`), `.NET Timer`, `Process`/signals, sync-over-async. One comparison table: Linux epoll / macOS kqueue (`EV_CLEAR`) / Windows IOCP (completion; buffers pinned for the op's life) / io_uring (completion; not used by dotnet/runtime as of .NET 10 — one sentence, no more).
- **Key concept:** same architecture, different policies: batching into the pool, engine count, inline flag.
- **Boundary/contract:** `Socket.ReceiveAsync(Memory<byte>)` → `ValueTask<int>` from a pooled source; the buffer is yours again when the `ValueTask` completes (Memory<T> guidelines rule 4).
- **Who is running?** `.NET Sockets`: **blocked** in `epoll_pwait`, **running** briefly to enqueue; a TP worker **runs** the syscall then the continuation inline; per pending receive: **no thread**. File read: a worker **blocked** in `pread`.
- **Invariant → failure mode:** as Ch06/07b, plus "continuations run inline on the worker" → a blocking continuation delays that batch; with `INLINE_COMPLETIONS` it blocks the engine.
- **Lab:** W09.

### Ch10 — Making the path cheap (14 min) — D10

- **North star:** echo service before/after on one path (receive→process→send): BDN table with `Allocated`, `strace -c` syscalls per 10,000 requests, dispatches/request from the instrumented scheduler; both labelled with kernel/SDK/arch.
- **Question:** which of allocation / syscall / thread hop / copy does each technique remove, and what does it cost instead?
- **Goal (video: one before/after; lab: the rest):** allocation — `ValueTask` + pooled source, pooled op objects, box elimination, token discipline cost; syscall — try-first (no `epoll_ctl`, no wake), one ET registration, larger reads, `strace -c`; thread hop — inline vs dispatched, `INLINE_COMPLETIONS`, Kestrel `UnsafePreferInlineScheduling`, stall risk; copy/ownership — `ArrayPool`, `Memory<byte>`, Pipelines as an architecture over the same reactor, POH; pooling ≠ copy reduction; teaching reactor pins per syscall vs completion APIs needing stable buffers. Measure: BDN `-m`, `dotnet counters` `dotnet.gc.*`, `strace -c`; uninstrumented timing runs separate from traced counting runs; state each overhead.
- **Key concept:** every optimisation moves a cost; name where it went.
- **Boundary/contract:** `IMemoryOwner<T>` lease rules; `PipeReader.AdvanceTo` invalidates the sequence.
- **Who is running?** unchanged; what changes is how many hops and syscalls per request.
- **Invariant → failure mode:** "a pooled buffer has one owner at a time" → use-after-return; "a pooled source resets only after `GetResult`" → stale token.
- **Lab:** Lab06.

### Ch11 — Starvation versus CPU saturation (12 min) — D11
- **North star:** capstone under load, two faulty builds plus a saturated control. **Fault A (stalled reactor):** every 25th request does a 60 ms `poll(2)` on the reactor thread. **Fault B (starved pool):** every 2nd request blocks a pool worker on `IAsyncResult.AsyncWaitHandle.WaitOne`. Saturated control: real CPU work. `dotnet counters monitor --counters System.Runtime` side by side: B: `dotnet.thread_pool.queue.length` climbing, `dotnet.thread_pool.thread.count` rising, CPU low, p99 exploding; saturated: queue short, CPU 100 %, threads ≈ cores. `ps -T -o stat,wchan`: B workers `S`/futex; saturated workers `R`; A's reactor thread is **`S`** with wchan `poll_schedule_timeout` (a thread blocked in `poll(2)` sleeps; it is not `R`) where a healthy one shows `ep_poll` [RUN].
- **Question:** which component's queue is growing, and what evidence at its boundary proves it?
- **Goal:** blocked thread vs sleeping task vs ready task; `epoll_pwait` costs no CPU; I/O wait with no blocked worker vs sync-over-async occupying workers; `MinThreads = ProcessorCount`; gate-thread starvation rule and the cooperative-blocking rule for `Task` waits (`Blocking.cs:259-341`: `ThreadsToAddWithoutDelay = ProcessorCount`, then 25 ms steps to 250 ms) — quoted, not folklore; `ProcessorCount` under quota.
- **Key concept:** starvation = a queue growing in front of workers that are **asleep**; saturation = in front of workers that are **running**.
- **Boundary/contract:** the pool promises eventual execution, nothing else.
- **Who is running?** A: workers **blocked** on completions that need a worker → nobody. B: workers **running**.
- **Invariant → failure mode:** "pool workers must not block on work that needs pool workers" → starvation; "`ProcessorCount` matches the quota" → oversubscription.
- **Lab:** Lab07 M1.

### Ch12 — Profiles and the invisible `await` (12 min) — D12
- **North star:** a request takes 5 s but `dotnet stack report` and a `dotnet trace collect` sample show every thread idle; `dotnet dump collect` + `dotnet dump analyze -c dumpasync` shows thousands of state machines at the same `<>1__state`; the op-id log shows what they wait on; `fdinfo` shows the fds registered but not ready. Diagnosis: stalled upstream, not the pool. (`dumpasync` on musl/arm64 verified [RUN].)
- **Question:** where does a suspended `await` live, and which tool can see it?
- **Goal:** why an async wait is in no stack or on-CPU profile; tool limits: `dotnet-stack`/`dotnet-trace` = sampled thread stacks; `dumpasync` = heap walk (some, not all); `fdinfo` = registrations, not tasks; `/proc` letters = threads, not tasks; a full off-CPU profile is out of scope; definitive correlation = op IDs + timings at explicit boundaries. Decision table symptom → component → evidence (kernel queue depth, epoll wakeups, reactor loop latency, pool queue length, worker count, continuation backlog).
- **Key concept:** a suspended `await` is heap data; only a heap walk or your own instrumentation sees it.
- **Boundary/contract:** diagnostic IPC socket `/tmp/dotnet-diagnostic-<pid>-<key>-socket` (same container, uid, `TMPDIR`); `dotnet dump collect` and `strace -p` need no extra capability in the `dev` service (root, Yama `ptrace_scope=0`, Podman default seccomp) [RUN].
- **Who is running?** nobody — the state machines are reachable only from operation objects in reactor queues.
- **Invariant → failure mode:** "every pending op is reachable from some component's queue" → otherwise an undiagnosable leak; "instrument boundaries, not thread IDs" → misattributing latency to the pool.
- **Lab:** Lab07 M2.

## 2.3 Capstone acceptance

The student's `Lab04`+`Lab05` reactor, serving the Lab06 echo protocol over loopback TCP, must reproduce the Ch00 screen: 10,000 pending reads, a thread count that does not grow with N (`/proc/<pid>/task`; Ch00's .NET service shows 17), all `S`, one `tfd:` line per registered socket (Ch00 shows 20,001 because its clients are in-process), ~0 % CPU idle; completes a full burst; passes the six race tests deterministically and under stress; and the Lab07 evidence tables correctly diagnose both broken builds. Every number reported with its environment label (kernel, SDK/runtime patch, arch, CPUs, seccomp mode).
