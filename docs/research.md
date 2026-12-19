# Research report — Async I/O from First Principles (architecture edition)

Phase 1 deliverable 1. Evidence labels used throughout the course: **[SRC]** read from pinned source or official docs at the SHA/tag below; **[RUN]** executed in the pinned container on this machine (see `docs/verification/Lab00.md`); **[INF]** synthesis from [SRC]/[RUN]; **[UNV]** not verified.

This report supersedes `copilot-research-project-async-i-o-from-first-principles-architectu.md`. Its structure and lab map were kept; every citation was re-checked against the pins below, and the corrections are listed in §1.4.

## 1.0 Pinned versions (single source of truth; update together)

| Component | Pin | How established |
|---|---|---|
| Container image | `mcr.microsoft.com/dotnet/sdk:10.0-alpine@sha256:0e48c2842016564ae999d6c8e76962662f7acfb36b33da1e8d44c16fdebdc6fc` (**arm64 manifest** digest; index digest `sha256:5562fd62…`) | `podman manifest inspect` (originally `docker buildx imagetools inspect`) [RUN] |
| In the image | Alpine **3.24.4**, musl **1.2.6-r3**, SDK **10.0.403**, runtime **10.0.14**, RID **`linux-musl-arm64`**, page size 4096 | `verify.sh` [RUN]; aports `3.24-stable main/musl/APKBUILD:5-6` [SRC] |
| dotnet/runtime | tag **`v10.0.14`** = `6aa72daa24f66c01c3d7b6a32519e9d21396deec` (newest 10.0 tag; matches the shipped runtime) | GitHub API [SRC] |
| Roslyn | SDK 10.0.403 = dotnet/sdk `d037e5f8…`; compiler toolset 5.9.0-1.26466.105; roslyn `02b35215…` | dotnet/sdk VMR props [SRC] |
| Linux kernel source | tag **`v6.12`** = `adc218676eef25575469234709c2d87185ca223a` | GitHub API [SRC]. Why 6.12: a current LTS line; the production kernel is owned by the platform and not assumed. The Podman machine runs a newer Fedora kernel (7.2.7), but the epoll/net/wait-queue code cited has not changed materially; see §1.4. |
| musl source | tag `v1.2.6` (`git.musl-libc.org`) | diffed vs 1.2.5 for every cited file [SRC] |
| Podman (this host) | Podman **6.1.4**, `podman machine` **libkrun** VM, Fedora CoreOS 44, kernel **7.2.7-200.fc44.aarch64**, 8 vCPU / 7.45 GiB, crun 1.30; `podman compose` → docker-compose v5.7.0 | `podman info`, `podman machine list` [RUN] |
| Seccomp profile | Podman default `/usr/share/containers/seccomp.json` (containers/common), enforced automatically; `Seccomp: 2` | `podman info`, `podman machine ssh grep`, Lab00 [RUN] |
| Tools | dotnet-counters/trace/dump/stack/gcdump **10.0.750501**; ilspycmd **11.2.0.10050**; BenchmarkDotNet **0.15.8**; xunit 2.9.3; xunit.runner.visualstudio 4.0.1; Microsoft.NET.Test.Sdk 18.11.0 | nuget flat container [SRC]; all run on musl/arm64 [RUN] |

## 1.1 Executive summary

1. **The architecture is real and layered, and every layer can be shown with a tool.** Kernel wait queues (`wait_queue_entry {flags, private, func}`), epoll's interest/ready lists, the runtime's `SocketAsyncEngine` (one epoll loop per engine) and `SocketAsyncContext` (per-socket, per-direction queues), `AwaitableSocketAsyncEventArgs` (pooled `IValueTaskSource`), and the compiler's state machine are all visible via `strace`, `/proc/<pid>/fdinfo`, `ps -T`, `dotnet-stack`, `dumpasync` and `ilspycmd` **on this image** [RUN].
2. **"There is no thread" is true for Linux sockets in .NET 10 with scope.** Per pending socket operation there is no thread; there *are* shared threads: `.NET Sockets` (1 on this 8-vCPU VM: `Round(8/8)`), `.NET TP Worker`s that perform the actual `recvfrom`/`sendto` (not `recvmsg`/`sendmsg`, [RUN]) and run the continuation inline, `.NET Timer`, `.NET TP Gate`. Exceptions that *do* occupy a thread: file I/O (`RandomAccess` → `ThreadPoolValueTaskSource` → blocking `pread` on a worker), `Process` waits, sync-over-async [SRC][RUN].
3. **The central gap to teach is readiness → completion.** epoll says "a `read` would not block"; a `Task` says "the read happened". The reactor bridges them with try-first, enqueue-on-`EAGAIN`, re-check-after-register (`_sequenceNumber`), edge-triggered draining, and exactly-once completion under cancellation. The runtime does exactly this [SRC].
4. **The compiler side is mechanical and verifiable.** Release: `struct` state machine; Debug: `sealed class`. One await *site* → `if (num != 0)`; three sites → an IL `switch`. First incomplete await: `AwaitUnsafeOnCompleted` → `GetStateMachineBox` → one `AsyncStateMachineBox<TStateMachine> : Task<TResult>` allocation (the box **is** the task); `ExecutionContext` captured at that point [SRC][RUN].
5. **The environment has three gotchas that the brief did not anticipate.** The RID is `linux-musl-arm64`; nothing in the course needs `SYS_PTRACE` (root + Yama `ptrace_scope=0` + Podman's default seccomp let `strace -p` and `dotnet dump collect` attach to any pid in the container); and dotnet-counters 10.x names counters `dotnet.thread_pool.*`, not `threadpool-*` [RUN]. (Historical: the first Phase 1 pass ran on Docker Desktop 4.37.2, whose daemon ran containers seccomp-*unconfined*; the project moved to Podman, where the default profile is enforced.)

## 1.2 Findings by architectural layer

### L1 — Device, interrupt, DMA, sleeping (Ch01a, Ch01b)

- A blocked thread is a scheduler state, not a spinning thread. `ep_poll` sets `TASK_INTERRUPTIBLE` (`fs/eventpoll.c:2046`), adds itself to `ep->wq` *exclusively* only if nothing is ready (`:2055-2057`), then `schedule_hrtimeout_range` (`:2062`) [SRC v6.12].
- The wait-queue entry is literally `{flags, private, func, entry}` (`include/linux/wait.h:28-33`) — a stored continuation. `__wake_up_common` calls `curr->func(...)` for each entry (`kernel/sched/wait.c:73-97`, call at `:89`) [SRC].
- "Add to the queue, then re-check, then sleep" is the lost-wakeup discipline: the generic form is `___wait_event`, which calls `prepare_to_wait_event` (sets the task state and enqueues) **before** testing `condition` in its loop (`include/linux/wait.h:299-321`); `ep_poll` does the same with `__set_current_state(TASK_INTERRUPTIBLE)` then "Do the final check under the lock" (`fs/eventpoll.c:2049-2054`) [SRC].
- Loopback is the teaching case where "the interrupt" is the sender: see L3.

### L2 — Syscall boundary, fds, blocking vs non-blocking (Ch02)

- `read` on an empty `O_NONBLOCK` pipe returns `-1/EAGAIN`; a full pipe gives `EAGAIN` on write after **65536 B = 16 pages** here (measured, not assumed) [RUN]. `/proc/sys/fs/pipe-max-size` = 1 MiB [RUN].
- `[LibraryImport("libc", SetLastError = true)]` resolves on musl. The runtime generates the probe order `libc.so`, `liblibc.so`, `libc`, `liblibc` (`src/coreclr/vm/nativelibrary.cpp:592-603`); musl's loader returns itself for any `lib{c,pthread,rt,m,dl,util,xnet}.` prefix (`ldso/dynlink.c:1070-1104`), so `libc.so` succeeds without `musl-dev` [SRC][RUN]. `dlopen("libc")` with no suffix fails on musl — never write that [RUN].
- Avoid variadic P/Invoke (`fcntl`): arm64 varargs ABI differs from fixed args and `[DllImport]` has no varargs support on non-Windows (`docs/design/coreclr/botr/clr-abi.md:82-84`, issue #82081) [SRC]. Create fds non-blocking: `pipe2(O_NONBLOCK|O_CLOEXEC)`, `EFD_NONBLOCK`, `TFD_NONBLOCK`, `SOCK_NONBLOCK`. The runtime itself flips sockets with `fcntl` from C (`pal_io.c:656-676`) [SRC].
- arm64 has no `pipe`, `eventfd`, `epoll_wait`, `epoll_create` syscalls (`include/uapi/asm-generic/unistd.h`: only `pipe2`=59, `eventfd2`=19, `epoll_create1`=20, `epoll_ctl`=21, `epoll_pwait`=22, `epoll_pwait2`=441) [SRC]. musl's `epoll_wait` calls `epoll_pwait(fd, ev, cnt, to, NULL, 8)` (`src/linux/epoll.c:26-38`, `_NSIG=65`) [SRC][RUN]. **Shared setup slide:** `strace -e trace=/epoll,pipe2,eventfd2,timerfd_create`.

### L3 — Kernel objects and wait queues (Ch03, Ch05)

| Object | Its state | Its wait queue | Readiness | Source [SRC v6.12] |
|---|---|---|---|---|
| pipe | ring of pages | `pipe->rd_wait`/`wr_wait` | bytes > 0 / room | `fs/pipe.c` |
| eventfd | `__u64 count` | `ctx->wqh` | count > 0 | `fs/eventfd.c:30-44` |
| timerfd | `u64 ticks` | `ctx->wqh` | ticks > 0; `timerfd_triggered` increments and `wake_up_locked_poll(…, EPOLLIN)` | `fs/timerfd.c:38-39, 63-72` |
| TCP socket | receive queue | `sk->sk_wq` | `tcp_epollin_ready` | `net/ipv4/tcp_input.c:5217-5221` |
| regular file | — | none (`!file_can_poll`) | **`EPERM` from `epoll_ctl`** | `fs/eventpoll.c:2272-2275` [RUN confirms] |

Each wait queue above is a `wait_queue_head` of `{flags, private, func}` entries (`include/linux/wait.h:28-33`); a sleeper enqueues itself and sets its task state via `prepare_to_wait_event` *before* re-testing its condition (`wait.h:299-321`), and a waker walks the entries calling `func` (`kernel/sched/wait.c:73-97`) [SRC]. Pipe read: the VM's kernel 7.2.7 reports `wchan` `anon_pipe_read` [RUN]; the v6.12 function is `pipe_read` (`fs/pipe.c:251`) [SRC].

**Loopback wakeup chain (Ch05/Ch09 "who is running?")** — verified hop by hop at v6.12 [SRC]: `tcp_sendmsg` → … → `__dev_queue_xmit` (disables BH, `net/core/dev.c:4354-4357`) → `loopback_xmit` → **`__netif_rx`** (`drivers/net/loopback.c:89`; not `netif_rx`) → `enqueue_to_backlog(skb, smp_processor_id(), …)` (`dev.c:5199`) → raises `NET_RX_SOFTIRQ` → at `local_bh_enable()` on exit from `__dev_queue_xmit` (`dev.c:4458-4460`; `kernel/softirq.c:377-383`) the softirq runs **on the sender's CPU, in the sender's task context** → `process_backlog` → `ip_rcv` → `tcp_v4_rcv` → `tcp_rcv_established` → `tcp_data_ready` (`tcp_input.c:6231` fast path or `:5310` via `tcp_data_queue`) → `sock_def_readable` (`net/core/sock.c:3447-3449`, `wake_up_interruptible_sync_poll`) → `ep_poll_callback` (`eventpoll.c:1308-1407`, adds to `rdllist`, `wake_up(&ep->wq)` at `:1375`) → `try_to_wake_up` of the thread in `epoll_pwait`. Conclusion that it runs in the sender's context is [INF] from source (exceptions: RPS/RFS, threaded NAPI, PREEMPT_RT, already in softirq). `WF_SYNC` is a placement hint only (`kernel/sched/fair.c:7374`).

### L4 — epoll (Ch05)

- `ep_insert` registers the callback (`init_poll_funcptr`, `eventpoll.c:1693`) **then** polls (`ep_item_poll`, `:1702`), and if already ready drops it on the ready list (`:1720-1730`): "register, then check" built into the kernel [SRC].
- `ep_send_events` (`:1817-1907`): `EPOLLONESHOT` masks the event (`:1885-1886`); **LT re-adds to `rdllist` (`:1887-1899`); ET does not** [SRC].
- `ep_poll_callback` is invoked in the *waker's* context (softirq/producer), never in the waiter's [SRC]. The waiter side sets `TASK_INTERRUPTIBLE` **before** the final readiness check under `ep->lock` (`fs/eventpoll.c:2049-2054`), which is what makes the wakeup unlosable [SRC].
- `/proc/<pid>/fdinfo/<epfd>` (`ep_show_fdinfo`, `:1043-1063`, needs `CONFIG_PROC_FS`) prints `tfd: … events: … data: …`; the kernel ORs in `EPOLLERR|EPOLLHUP` (`80000019` seen for `IN|ET`) [SRC][RUN].
- ABI: `struct epoll_event` is `EPOLL_PACKED` **only on `__x86_64__`** (`include/uapi/linux/eventpoll.h:77-86`); on arm64 it is 16 bytes with `data` at 8 [SRC][RUN]. `EPOLLET = 1u << 31` → use `uint` [RUN].
- `fs.epoll.max_user_watches` is **not** a constant: it scales with memory (1,651,689 measured on the 7.45 GiB 8-vCPU VM; an earlier pass on a different VM read 3,524,964). Read it, don't quote it [RUN].

### L5 — Reactor (Ch06)

Correctness contract (brief) mapped to the runtime's own choices [SRC v10.0.14]:

| Contract item | Runtime evidence |
|---|---|
| Try first, register on `EAGAIN` | `SocketAsyncContext.Unix.cs:1029-1130` (retry `:1076-1082`, `Pending` `:1085-1087`); design comment `:14-31` |
| Re-check after register (lost wakeup) | `_sequenceNumber` `:780`; `QueueState` `:762-774`; the comment block `:14-31` explains the "event between syscall and enqueue" race |
| One registration, always `EPOLLET`, `IN\|OUT` from managed | managed mask `Read\|Write` `SocketAsyncEngine.Unix.cs:146-147`; native ORs `EPOLLET` `pal_networking.c:3163` |
| `EPOLLHUP` → treat as readable+writable | **only HUP** rewritten to `IN\|OUT` `pal_networking.c:3174-3182`; `EPOLLERR` → `SA_ERROR` `:3113`, then managed converts Error→Read\|Write `SocketAsyncContext.Unix.cs:2200-2206, 2228-2234` |
| `EINTR` | `epoll_wait(…, -1)` retried `pal_networking.c:3197`; `SysReceive`/`SysSend` loops |
| Buffer pinned only for one syscall | `fixed` inside `SocketPal.Unix.cs:126` (receive), `:221` (send) |
| Exactly-once under cancellation | `AsyncOperation.State` CAS `SocketAsyncContext.Unix.cs:113-120`; `TryComplete` `:152-202`; `TryCancel` `:204-240` |
| No user code on the reactor thread | engine enqueues to `ConcurrentQueue` `SocketAsyncEngine.Unix.cs:92, 350` and schedules **one** worker (`EnsureWorkerScheduled` `:241-249`, "mitigate Thundering Herd" comment in `Execute` `:251-294`); worker processes for ≤ 15 ms then re-schedules `:276-293` |

Teaching reactor adds a *generation token* per fd slot to defeat close + fd-number reuse (the runtime avoids it by keying on the `SocketAsyncContext` object, not the fd).

### L6/L7 — Operation object and completion contract (Ch07a/07b)

- `ManualResetValueTaskSourceCore<T>`: `Reset` bumps `_version` (`:51-54`), `ValidateToken` (`:201-207`), `OnCompleted` CAS on `_continuation` (`:120-197`, CAS `:165`, late-dispatch `:182-196`), `SignalCompletion` installs the sentinel and runs inline or queues per `RunContinuationsAsynchronously` (`:210-248`, `:229-236`) [SRC].
- `AwaitableSocketAsyncEventArgs` (`Socket.Tasks.cs:973-`): `_mrvtsc` `:980`; **no** `RunContinuationsAsynchronously` (continuation runs inline on the TP worker that completed the op); `unsafeSuppressExecutionContextFlow` `:986`; cache CAS `:1006-1010`; `Reset` from `GetResult` via `ReleaseForAsyncCompletion` `:995-1000, 1254` [SRC]. Observed: `ReceiveAsync` continuations ran on `.NET TP Worker` by default and on `.NET Sockets` with `INLINE_COMPLETIONS=1` [RUN].
- `ValueTask` await-once rules are in the type's own comments (`ValueTask.cs:29-53`, `:434-459`) [SRC].
- Inline continuations from `Task` are guarded by the stack: `Task.RunContinuations` computes `canInlineContinuations` from `RunContinuationsAsynchronously == 0 && RuntimeHelpers.TryEnsureSufficientExecutionStack()` (`Task.cs:3463-3465` at v10.0.14); when the stack is low the continuation is queued instead of run inline. Line numbers read from the raw file at tag v10.0.14 [SRC]; that this guard is what produced the hop in Ch07a's 512 KB stack-dive row is [INF].
- `ConfigureAwaitOptions.ForceYielding` does **not** move an *incomplete* task's continuation to another thread — that continuation runs wherever the completer runs it. It only forces the asynchronous path for an **already-completed** task (so `await t.ConfigureAwait(ConfigureAwaitOptions.ForceYielding)` never completes synchronously). See caveat #72 [RUN].

### L8 — Language lowering (Ch04, Ch07b, Ch08)

- Real output on SDK 10.0.403 [RUN] (`docs/verification/captures/IlShape.*`): Release `struct`, Debug `sealed class`; single site → `if (num != 0)`; three sites → `switch`; loop with one site → one state; `finally` guarded by `if (num < 0)`; awaiter in `<>u__1`, cleared on resume; `AwaitUnsafeOnCompleted(ref awaiter, ref this)` for `ICriticalNotifyCompletion`.
- Heap path [SRC v10.0.14]: `AsyncTaskMethodBuilder<T>.Start` → `AsyncMethodBuilderCore.Start` (`:21-55`, saves/restores EC, **no capture**); `AwaitUnsafeOnCompleted` `:80-94` → `GetStateMachineBox` `:153-` (captures `ExecutionContext` `:158`, allocates `AsyncStateMachineBox<TStateMachine> : Task<TResult>` `:279-280`, lazy `MoveNextAction` `:329`). One allocation; the box is the `Task`. `SetResult` on the synchronous path uses `Task.FromResult`/`TaskCache` (`TaskCache.cs:10-43`; `Task.cs:5379-5420`).
- `AsyncValueTaskMethodBuilder<T>`: sentinel `:20`; sync `SetResult` stores the value with no allocation `:45-56`; the async path **reuses the ATMB box** `:91-94, 102-105` [SRC]. `PoolingAsyncValueTaskMethodBuilder<T>`: per-core cache + TLS `:289-292`, `RentFromCache` `:299-320`, `ReturnToCache` `:324-347`, return happens in `GetResult`'s `finally` `:418-428` [SRC]; per-method opt-in via `[AsyncMethodBuilder]` [RUN].
- `await` in `unsafe`/`fixed` → **CS4004** `ERR_AwaitInUnsafeContext` (`ErrorCode.cs:1106`); CS9398 does not exist [SRC][RUN].
- Runtime-async (`System.Runtime.CompilerServices.RuntimeFeature` experimental, off by default in .NET 10): the awaiter *contract* is unchanged; what changes is that the runtime, not Roslyn, materialises suspension. **[UNV]** beyond that statement — do not teach details; cite `docs/design/features/runtime-async.md` only as "experimental".

### L9 — .NET 10 runtime on Linux (Ch09)

- Engine count: `coresPerEngine = Arm64||Arm ? 8 : 30; Max(1, Round(ProcessorCount / coresPerEngine))` (`SocketAsyncEngine.Unix.cs:53-58`); overrides `DOTNET_SYSTEM_NET_SOCKETS_THREAD_COUNT` `:42-45`, `DOTNET_SYSTEM_NET_SOCKETS_INLINE_COMPLETIONS` `:26` (then count = ProcessorCount `:47-51`) [SRC]. Observed on the 8-vCPU machine: 1 / 8 / 3 / 1 engines for default / inline / `THREAD_COUNT=3` / `cpus: 1.5` (ProcessorCount 2) [RUN]. (First pass on an 11-vCPU VM: 1 / 11 / 3 / 1; the divisor is 8 on arm64 and 30 elsewhere.) `sizeof(epoll_event)` = 16 on arm64 (12 only on x86-64) [RUN].
- Thread name `.NET Sockets` `:201`; `EventBufferCount` 1024 Release / 32 Debug `:15-20`; epoll loop `:212-239`; `HandleSyncEventsSpeculatively` `:346-352`; `PreferInlineCompletions` → `HandleEventsInline` `:340-343` [SRC].
- `ProcessorCount` under cgroup v2: `ComputeCpuLimit` reads `cpu.max` (`cgroup.cpp:439-451`), `min(affinity, quota)` in `utilcode/util.cpp:1078-1082`, `DOTNET_PROCESSOR_COUNT` `:1004-1010` [SRC]. `--cpus 1.5` → `cpu.max 150000 100000` → `ProcessorCount = 2` while `nproc` still prints 8 [RUN].
- Files are **not** readiness-based: `RandomAccess.Unix.cs:94-95` → `ThreadPoolValueTaskSource` (queue `:168`, blocking `PRead` `:36`) [SRC]. Timers: `.NET Timer` thread (`TimerQueue.Portable.cs:40`, `WaitOne` `:93`) [SRC].
- Thread names [SRC]: `.NET TP Worker` (`ThreadPoolWorkQueue.cs:1510`), `.NET TP Gate` (`GateThread.cs:267`), `.NET TP Wait` (`WaitThread.cs:190`), `.NET Long Running Task` (`ThreadPoolTaskScheduler.cs:51`), `.NET Finalizer` (`finalizerthread.cpp:581`). Kernel truncates to 15 chars (`.NET SynchManag`, `.NET Tiered Com`) [RUN].
- musl stack: runtime sets the default managed thread stack to 1.5 MiB on musl (`pal.cpp:269-276`, `pal/src/CMakeLists.txt:103-109`); measured 1,574,880 B [SRC][RUN]. `DOTNET_Thread_DefaultStackSize` is hex.
- Platform comparison (for the one table in Ch09): Linux epoll = readiness; macOS kqueue = readiness with `EV_CLEAR` ≈ ET; Windows IOCP = completion with buffers pinned via `MemoryHandle` for the operation's life; io_uring = Linux completion model, **not used by dotnet/runtime as of .NET 10** — one sentence in the table, nothing more [SRC].

### L10 — Thread pool and diagnostics (Ch11, Ch12)

- `MinThreads = ProcessorCount` (`PortableThreadPool.cs:123`) unless forced: the only knobs are runtimeconfig `System.Threading.ThreadPool.MinThreads` and env `DOTNET_ThreadPool_ForceMinWorkerThreads` (hex value) (`PortableThreadPool.cs:34`, `HasForcedMinThreads` `:158`). `DOTNET_ThreadPool_MinThreads` is **not read** by v10.0.14 [SRC][RUN]; `CpuUtilizationLow/High = 80/95` (`:30-31`); gate thread period 500 ms (`GateThread.cs:15`), `DequeueDelayThresholdMs = 1000` (`:16`), starvation condition `:133-137`, adds **one** thread per pass `:138-188`, `SufficientDelaySinceLastDequeue` `:209-223` [SRC].
- Cooperative blocking (`Task.Wait` paths only): `PortableThreadPool.Blocking.cs:259-341`; `ThreadsToAddWithoutDelay = ProcessorCount` `:288-292`, `DelayStepMs 25` `:305-309`, `MaxDelayMs 250` `:313-317`, enabled by default `:261-262`; `Task.NotifyThreadBlocked` `Task.cs:3087/3105` [SRC]. **Do not** state folklore rates; quote these.
- Counters on this image: `dotnet.thread_pool.thread.count`, `dotnet.thread_pool.queue.length`, `dotnet.thread_pool.work_item.count`, `dotnet.timer.count`, `dotnet.monitor.lock_contentions`, `dotnet.process.cpu.count`, `dotnet.gc.*` [RUN].
- Tool limits (state honestly): `dumpasync` shows state machines reachable on the heap (worked on musl/arm64 [RUN]); `fdinfo` shows epoll registrations, not tasks; `dotnet-trace collect` samples thread stacks — a suspended `await` appears in **no** stack; `dotnet-stack report` likewise. Use `dotnet-trace collect`, not `collect-linux`. For definitive correlation, add operation IDs + timestamps at scheduling boundaries.
- `dotnet dump collect` and `strace -p <pid>` both work **without** `SYS_PTRACE` in the `dev` service: tool and target share the container and uid (root), Yama `ptrace_scope=0`, and Podman's default seccomp allows `ptrace`. No lab needs an extra capability [RUN: `captures/DiagTools.default.txt`, `Lab00.md` P5].

### Performance layer (Ch10)

Four costs → techniques → where the cost moves [INF from SRC]: allocation (`ValueTask` + pooled source; the box; pooled op objects; token discipline); syscall (try-first avoids `epoll_ctl` and a wake; one ET registration; larger reads; `strace -c`); thread hop (inline vs dispatched; `INLINE_COMPLETIONS`; Kestrel `UnsafePreferInlineScheduling`; stall risk); copy/ownership (`ArrayPool`, `Memory<byte>`, Pipelines, POH; pooling ≠ copy reduction; completion APIs need stable buffers). Measurement separation: BDN `MemoryDiagnoser` (uninstrumented), `strace -c` (traced, slow), op-id/thread-id instrumentation (counts hops). BDN 0.15.8 runs on net10 musl/arm64 [RUN: `docs/verification/captures/Lab06.bdn.txt` (available in R11), ShortRun job; `MemoryDiagnoser` `Allocated` agreed with the hand-rolled allocation counter].

### Environment layer

See `docs/environment.md` and `docs/verification/Lab00.md`. Headline [RUN]: native arm64; musl; RID `linux-musl-arm64`; `Seccomp: 2` under Podman's default profile (asserted by Lab00); strace/ps -T/gcc/sysstat/lsof/dotnet tools all run; offline build+test proven with `network_mode: none` and `--locked-mode`.

## 1.3 Annotated reading list

Primary first; each entry says what it is for. Every work below has a citation key in `docs/references.yaml` (rendered: `docs/bibliography.md` / `.pdf`); cite with `[SRC @key]`.

**Linux (v6.12 source, `https://github.com/torvalds/linux/blob/v6.12/…`)**
- `fs/eventpoll.c` — `ep_insert :1618-1739`, `ep_poll_callback :1308-1407`, `ep_send_events :1817-1907`, `ep_poll :1966-2088`, `EPERM :2272-2275`, `ep_show_fdinfo :1043-1063`. The whole of Ch05.
- `include/uapi/linux/eventpoll.h:71-86` — `EPOLL_PACKED` on x86-64 only.
- `include/linux/wait.h:28-33, 299-321`, `kernel/sched/wait.c:73-97, 167-175` — wait-queue entry, `___wait_event` (prepare, then check) and `__wake_up_common`.
- `net/core/sock.c:3439-3452, 3559` — `sock_def_readable`; `net/ipv4/tcp_input.c:5217-5221` — `tcp_data_ready`; `drivers/net/loopback.c:66-93`; `net/core/dev.c:4340-4460, 5172-5257` — the loopback chain.
- `fs/eventfd.c:30-44`, `fs/timerfd.c:38-72`, `fs/pipe.c` — the three kernel objects.
- `include/uapi/asm-generic/unistd.h` — arm64 syscall table (no `epoll_wait`/`pipe`/`eventfd`).
- `kernel/softirq.c:359-391` — why the loopback receive runs in the sender's `local_bh_enable`.
- man pages: `epoll(7)`, `epoll_ctl(2)`, `eventfd(2)`, `timerfd_create(2)`, `pipe(7)` (`F_GETPIPE_SZ`), `socket(7)`, `proc_pid_fdinfo(5)`, `seccomp(2)`.

**musl 1.2.6 (`https://git.musl-libc.org/cgit/musl/tree/<path>?h=v1.2.6`)**
- `src/linux/epoll.c:26-38` (`epoll_wait` → `epoll_pwait`), `src/unistd/pipe.c:4-11`, `src/unistd/pipe2.c:6-23`, `src/linux/eventfd.c:6-13`, `src/linux/timerfd.c:7-10`.
- `src/internal/pthread_impl.h:197-201` (128 KiB default stack), `src/thread/pthread_create.c:263-290`.
- `ldso/dynlink.c:1070-1104` — why `dlopen("libc.so")` returns musl itself.

**dotnet/runtime `v10.0.14` (`https://github.com/dotnet/runtime/blob/v10.0.14/…`)**
- `src/libraries/System.Net.Sockets/src/System/Net/Sockets/SocketAsyncEngine.Unix.cs` — the reactor thread (Ch09).
- `…/SocketAsyncContext.Unix.cs` — per-socket queues, `_sequenceNumber`, `AsyncOperation` states (Ch06/07b). Read the header comment `:14-31` aloud in Ch06.
- `…/SocketPal.Unix.cs:126, 221` — `fixed` per syscall.
- `…/Socket.Tasks.cs:973-1260` — `AwaitableSocketAsyncEventArgs`.
- `src/native/libs/System.Native/pal_networking.c:3100-3210` — epoll wrappers, HUP rewrite, EINTR loop.
- `src/native/libs/System.Native/pal_io.c:656-676` — `FcntlSetIsNonBlocking`.
- `src/libraries/System.Private.CoreLib/src/System/Threading/Tasks/Sources/ManualResetValueTaskSourceCore.cs` — Ch07b in 383 lines.
- `…/System/Runtime/CompilerServices/AsyncTaskMethodBuilderT.cs`, `AsyncValueTaskMethodBuilderT.cs`, `PoolingAsyncValueTaskMethodBuilderT.cs`, `AsyncMethodBuilderCore.cs`, `TaskCache.cs` — Ch04/Ch08.
- `…/System/Threading/ValueTask.cs:29-53, 434-459` — await-once rules.
- `…/System/Threading/PortableThreadPool.cs:30-31, 123`, `PortableThreadPool.GateThread.cs:15-16, 133-223`, `PortableThreadPool.Blocking.cs:248-341`, `ThreadPoolWorkQueue.cs:1510` — Ch11, with real numbers.
- `…/System/IO/RandomAccess.Unix.cs:36, 94-95, 168` — files are not readiness-based.
- `src/coreclr/pal/src/init/pal.cpp:269-276`, `src/coreclr/pal/src/CMakeLists.txt:103-109` — 1.5 MiB stacks on musl.
- `src/coreclr/utilcode/util.cpp:1004-1010, 1078-1082`, `src/coreclr/gc/unix/cgroup.cpp:439-451` — `ProcessorCount` under quota.
- `src/coreclr/vm/nativelibrary.cpp:547-607, 694-748` — P/Invoke probing.
- `docs/design/coreclr/botr/clr-abi.md:82-84` — varargs unsupported off Windows.
- `docs/design/features/runtime-async.md` — experimental; cite only as such [UNV details].

**Roslyn / C# spec**
- Roslyn `02b35215…`: `src/Compilers/CSharp/Portable/Errors/ErrorCode.cs:1106` (CS4004); `src/Compilers/CSharp/Portable/Lowering/AsyncRewriter/AsyncRewriter.cs` and `AsyncMethodToStateMachineRewriter.cs` (the lowering; read for the `switch` vs `if` dispatch and the `finally` guard) [SRC file identity; line numbers UNV].
- C# standard §15.15 (async functions), §12.9.8 (await expressions), and the "Task-like types" / `AsyncMethodBuilderAttribute` feature spec (`dotnet/csharplang` `proposals/csharp-7.0/task-types.md`) — builder shape for Ch08.
- SharpLab (`sharplab.io`) for live lowering during the talk; **ilspycmd 11.2.0.10050 with `-lv CSharp4`** for checked-in captures (without it ILSpy re-sugars the state machine).

**Articles (named authors)**
- Stephen Cleary, *There Is No Thread* (2013) — Ch00's thesis; map his Windows IRP/DPC/APC to Linux softirq/wait queue/epoll in W01.
- Stephen Toub, *How Async/Await Really Works in C#* (.NET Blog, 2023) — the canonical compiler + builder walk-through; Ch04/Ch08.
- Stephen Toub, *Understanding the Whys, Whats, and Whens of ValueTask* (2018) — Ch07b rules.
- Stephen Toub, *ConfigureAwait FAQ* (2019) — Ch04 contexts.
- Stephen Toub, *Performance Improvements in .NET 9/10* — pooling builders and socket paths; use only the sections you can tie to a cited line.
- David Fowler, *AspNetCore Diagnostic Scenarios* (`davidfowl/AspNetCoreDiagnosticScenarios`) — sync-over-async anti-patterns for Ch11.
- Microsoft Docs: *Diagnosing thread pool starvation*; `dotnet-counters`, `dotnet-stack`, `dotnet-dump` (`dumpasync`), `dotnet-trace` pages; *Memory<T> and Span<T> usage guidelines* (rule 4 for buffer ownership); *System.IO.Pipelines*.
- Podman docs: `podman-run(1)` (`--security-opt seccomp`), `containers/common` `pkg/seccomp/seccomp.json` (default profile); `podman-machine(1)` (libkrun).

## 1.4 Corrections to the brief and the prior report (all [RUN] or [SRC] unless noted)

| # | Claim in brief / prior report | Finding |
|---|---|---|
| 1 | RID `linux-arm64` | `linux-musl-arm64` on the Alpine image; Lab00 asserts it. (`linux-arm64` is the glibc RID — mentioned, not shipped.) |
| 2 | Docker Desktop current = 4.98 with kernel 7.0.x | Superseded: the course runs on **Podman 6.1.4** (`podman machine`, libkrun, Fedora CoreOS 44, kernel **7.2.7**). Course cites kernel **v6.12** — AL2023's LTS line; all cited lines re-verified at that tag; the VM's newer kernel is recorded in every verification note. |
| 3 | "Docker's default seccomp blocks io_uring" | Moot: io_uring is irrelevant to .NET async I/O (the runtime does not use it) and gets one sentence in Ch09. The seccomp finding that mattered: Docker Desktop 4.37.2 ran *unconfined*; Podman enforces its default profile (`Seccomp: 2` observed), so no custom profile is shipped. |
| 4 | musl 1.2.5 | Alpine 3.24 ships **1.2.6-r3**; only `dynlink.c`/`sysconf.c` differ from 1.2.5, none of the cited wrapper lines. |
| 5 | Single-await `MoveNext` is a `switch` | It is `if (num != 0)`. Three sites → `switch`. Loop with one site → one state. |
| 6 | CS9398 for `await` in `fixed` | **CS4004**. |
| 7 | `loopback_xmit` calls `netif_rx` | Calls **`__netif_rx`** (BH already disabled). |
| 8 | `tcp_rcv_established` → `tcp_data_queue` → `tcp_data_ready` | Fast path calls `tcp_data_ready` directly (`:6231`); slow path via `tcp_data_queue` (`:6264` → `:5310`). |
| 9 | `task_work_add` at `kernel/task_work.c:19-52` | That is the kerneldoc; function is `:54-110`. |
| 10 | Engine schedules work per event / thread-count formula at v10.0.0 | v10.0.14 has the `_hasOutstandingThreadRequest` + `EnsureWorkerScheduled` scheme ("one worker at a time to mitigate Thundering Herd"), 15 ms batch loop. Formula unchanged. |
| 11 | Native code hard-codes `EPOLLIN\|EPOLLOUT` | Native ORs `EPOLLET` onto the **managed** mask; managed passes `Read\|Write`. Only `HUP` is rewritten natively; `ERR` is converted on the managed side. |
| 12 | Blocking-adjustment constants in `PortableThreadPool.cs` | They are in `PortableThreadPool.Blocking.cs:259-341`. |
| 13 | `min(affinity, quota)` in `cgroup.cpp` | In `utilcode/util.cpp:1078-1082`. |
| 14 | `AsyncTaskCache.cs` | No such file; cache is `TaskCache.cs` + `Task.cs:5379-5420`. |
| 15 | `dotnet-counters` `threadpool-thread-count` | 10.x emits `dotnet.thread_pool.thread.count` etc.; the old filter yields an empty CSV. |
| 16 | Lab07 needs `SYS_PTRACE` for `dotnet-dump collect` | Not needed at all under Podman: `dotnet dump collect` uses createdump via IPC, and `strace -p` attaches because root + Yama `ptrace_scope=0` + default seccomp permit it [RUN]. The `lab07` service was removed; every lab runs in `dev`. |
| 17 | Managed thread stack on Alpine = 128 KiB (musl default) | Runtime overrides to **1.5 MiB**; measured 1,574,880 B. |
| 18 | `ilspycmd` prints the state machine | Only with `-lv CSharp4`; default output re-sugars to `async`. |

## 1.5 Still unverified [UNV] (carry into chapter verification notes)

- Production (Graviton3, latest `aspnet:10.0-alpine`): node kernel, orchestrator seccomp policy and `ptrace_scope` are the platform's and are not assumed. All course numbers are from the Podman machine VM (8 vCPU, kernel 7.2.7); re-run `make verify` on a production-like node before quoting them to the team.
- Runtime-async details; Roslyn lowering line numbers; `ilspycmd` TFM for the exact 11.2.0.10050 tag.
- Behaviour on hosts with Yama `ptrace_scope=1` (e.g. Ubuntu-based Podman machines or rootless Podman on Linux): `strace -p` would then need `--cap-add SYS_PTRACE`; not observed here.
- Loopback "runs on the sender's CPU" is source-derived; not traced with `perf`/`ftrace`.
