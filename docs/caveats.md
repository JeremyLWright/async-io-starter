# Technical caveats and likely misconceptions

Phase 1 deliverable 5. Numbered so chapters and labs can cite them (`caveat #17`). Each item ends with its evidence label; details and line numbers are in `docs/research.md`. Items changed from the prior report are marked **(revised)**.

## 5.1 About "there is no thread"

1. **"No thread" ≠ "no threads".** A reactor thread, pool workers, timer, gate, finalizer and GC threads exist. The claim is *per pending operation*. On this image a .NET 10 console app starts with **8** threads (9 only when stdio is redirected, which adds `.NET Sockets`, caveat #31); after socket work there are ~13; the Ch00 service with 10,000 connections has 17 [RUN].
2. **The thesis is Windows-shaped.** Cleary's chain (IRP→ISR→DPC→APC→IOCP) is completion-based. On Linux epoll the app still issues `recvfrom` (receive) / `sendto` (send) for `Memory<byte>` operations after the wakeup, on a pool worker; `recvmsg`/`sendmsg` appear only for buffer-list overloads [RUN]. "No thread *blocked* per op" still holds; the mechanism differs [SRC].
3. **File I/O on Unix breaks the claim.** `RandomAccess` async reads run `pread` on a pool worker (`RandomAccess.Unix.cs:94-95`, `:36`). Regular files cannot be registered with epoll (`EPERM`, verified) [SRC][RUN].
4. **"Drivers never block" is not universal.** Linux drivers block the caller in process context for blocking reads [SRC: LDD3 ch. 6].
5. **IRP/ISR/DPC/APC → Linux is approximate.** Label the W01 table "analogy"; APC ≈ `task_work` (`kernel/task_work.c:54-110`) is the loosest [INF].
6. **(new) Loopback has no interrupt.** The receive path runs inside the sender's `send` syscall at `local_bh_enable()`, on the sender's CPU, in the common configuration. `ep_poll_callback` therefore runs in the *sender's* context [SRC chain; placement INF].

## 5.2 About epoll and the kernel

7. **Readiness ≠ completion.** After `EPOLLIN` the read can still return `EAGAIN` (another consumer, spurious wake, checksum failure). Tolerate it [SRC: `epoll(7)`].
8. **ET without drain stalls** — no second edge is owed while data remains (`ep_send_events` `:1887-1899` re-adds only for LT) [SRC].
9. **epoll registers `(file, fd)`, not the number.** `close()` of a dup'd fd does not deregister; `EPOLL_CTL_DEL` before close; key reactor tables by generation, not number [SRC: `epoll(7)` Q6].
10. **`EPOLLHUP`/`EPOLLERR` are always reported** (fdinfo shows `80000019` for `IN|ET`). The runtime rewrites **HUP** to `IN|OUT` natively and converts **ERR** to `Read|Write` in managed code — two different places [SRC][RUN] **(revised)**.
11. **`EPOLLET` is bit 31** → `uint` masks; `int` sign-extension is silent [RUN].
12. **`epoll_event` is 12 bytes packed on x86-64, 16 bytes with `data@8` on arm64** (`eventpoll.h:77-86`). Under emulation you test the wrong ABI; the shim test catches a wrong `StructLayout` [SRC][RUN].
13. **arm64 has no `epoll_wait`, `pipe`, `eventfd`, `epoll_create` syscalls.** musl (and glibc) map them: strace shows `epoll_pwait(…, NULL, 8)`, `pipe2`, `eventfd2`. `-e trace=epoll_wait` matches nothing; use `-e trace=/epoll` [SRC][RUN].
14. **Page size and pipe capacity are not constants.** Measured 4096 / 65536 here; `pipe-user-pages-soft` can lower capacity; some arm64 distros use 16/64 KiB pages. Measure both [RUN].
15. **The kernel you cite is not the kernel you run.** Source is `v6.12` (an LTS line); the Podman machine runs `7.2.7-200.fc44.aarch64`; production's kernel belongs to the platform and is not assumed. Print `uname -r` in every verification note **(revised)**. Example: a thread blocked in pipe read shows `wchan` **`anon_pipe_read`** on the VM's 7.2.7 [RUN], while the v6.12 source names the function `pipe_read` (`fs/pipe.c:251`) [SRC]; state both [SRC docs].
16. **(revised) The loopback wake chain is now traced at source level** (27 hops, `docs/research.md` L3). Still unverified at runtime (no `ftrace`), so say "runs in the sender's context in the common case" [SRC][INF].
17. **(new) `epoll_pwait` is what musl issues even when you call `epoll_wait`**, with `sigsetsize = 8`. Students who grep for `epoll_wait` in traces find nothing [SRC `src/linux/epoll.c:26-38`][RUN].

## 5.3 About the .NET runtime (verified against `v10.0.14`)

18. **arm64 engine count is `Max(1, Round(ProcessorCount/8))`** (`SocketAsyncEngine.Unix.cs:53-58`): 8 vCPUs → **1** engine, not "one per 8 cores rounded up"; with `INLINE_COMPLETIONS=1` it is `ProcessorCount` (8 engines here, `:47-51`). `main`/11.0 code differs; don't quote it **(revised)** [SRC][RUN].
19. **Continuations after `Socket.ReceiveAsync` run inline on the TP worker that did the syscall** — observed `.NET TP Worker`, `IsThreadPoolThread=True`. With `INLINE_COMPLETIONS=1` the continuation of an operation that actually waited runs on `.NET Sockets` (observed on recv#2) **and there are `ProcessorCount` engines** (8 observed). `AwaitableSocketAsyncEventArgs` does not set `RunContinuationsAsynchronously` **(revised, now [RUN])**.
20. **(new) The engine wakes one worker at a time.** `EnsureWorkerScheduled`/`_hasOutstandingThreadRequest`; the worker drains the `ConcurrentQueue` for ≤ 15 ms and re-schedules ("mitigate Thundering Herd", `SocketAsyncEngine.Unix.cs:241-294`). Old write-ups describing per-event `UnsafeQueueUserWorkItem` are out of date [SRC].
21. **The runtime registers every socket `IN|OUT|ET` once, never ONESHOT, never RDHUP.** Managed passes `Read|Write`; native ORs `EPOLLET` [SRC] **(revised)**.
22. **`HandleEvents` runs one operation inline; if both receive and send are pending it schedules the receive and runs the send inline** (`SocketAsyncContext.Unix.cs:2250-2272`) [SRC].
23. **Timers do not use timerfd**; one `.NET Timer` thread in `WaitOne` [SRC][RUN thread list].
24. **`Environment.ProcessorCount` honours the cgroup quota; `nproc` does not.** `cpus: 1.5` → `ProcessorCount=2`, `nproc=8` [RUN]. Changes `MinThreads`, engine count, GC mode.
25. **Server GC falls back to workstation on one logical CPU**; the sub-2-CPU case is [UNV].
26. **io_uring is not relevant to .NET async I/O.** dotnet/runtime does not use it as of .NET 10; it gets one sentence in the Ch09 comparison table and nothing else — no demo, no homework, no seccomp discussion **(revised)** [SRC].
27. **Thread-pool injection numbers.** Quote only: `MinThreads = ProcessorCount` (override only via runtimeconfig `System.Threading.ThreadPool.MinThreads` or env `DOTNET_ThreadPool_ForceMinWorkerThreads`, hex; `DOTNET_ThreadPool_MinThreads` is not read by v10.0.14, `PortableThreadPool.cs:34`); gate every 500 ms; +1 thread per pass under the starvation condition (`GateThread.cs:133-188`); cooperative blocking for `Task` waits adds up to `ProcessorCount` threads without delay, then 25 ms steps to 250 ms (`PortableThreadPool.Blocking.cs:259-341`). Everything else is folklore **(revised: file location)** [SRC].
28. **Gosse's 2020 starvation repro may not starve on .NET 6+** — re-test before showing [UNV].
29. **(new) Managed thread stacks on Alpine are 1.5 MiB, not musl's 128 KiB.** The runtime overrides the default (`pal.cpp:269-276`); measured 1,574,880 B. Don't teach "Alpine = tiny stacks" for .NET [SRC][RUN].
30. **(new) `[LibraryImport("libc")]` resolves on musl and on glibc for different reasons.** The runtime probes `libc.so`, `liblibc.so`, then `libc` (`nativelibrary.cpp:592-603`), and special-cases exactly `"libc"` at the `dlopen` step: glibc's `LIBC_SO` (`libc.so.6`) where `<gnu/lib-names.h>` defines it, otherwise `libc.so` on Linux (`pal/src/loader/module.cpp:488-516, :565`). On musl the first probe already succeeds, because musl's loader answers `lib{c,m,pthread,…}.` names with itself (`ldso/dynlink.c:1071-1095`) [SRC][RUN]. On glibc the special case is what finds it [SRC; INF: not run here]. `dlopen("libc")` with no suffix fails on musl. Never hard-code `libc.so.6` or `libc.musl-aarch64.so.1`; `"libc"` is the portable spelling [INF].
31. **(new) `.NET Sockets` appears in a console app that never opens a socket** if it was started by `Process.Start` with redirected stdio (the redirect pipes use `PipeSocket` → `SocketAsyncContext`) [RUN].

## 5.4 About the compiler and builders

32. **Debug → class, Release → struct** via the `EnableEditAndContinue` optimisation setting, not "optimisation" in general. Show Release output and say why [SRC AsyncRewriter; RUN].
33. **Single-await-site methods emit `if (num != 0)`, not a `switch`.** Three sites → IL `switch`. **One site inside a loop is still one state.** Use "await *site*" **(revised, now [RUN])**.
34. **`finally` blocks are guarded with `if (num < 0)`** so they don't run when `MoveNext` returns for a suspension [RUN].
35. **The box is the Task.** `AsyncStateMachineBox<TStateMachine> : Task<TResult>` (`AsyncTaskMethodBuilderT.cs:279-280`) — one allocation [SRC].
36. **`Start` does not capture `ExecutionContext`; `GetStateMachineBox` does** (`AsyncMethodBuilderCore.cs:21-55` vs `AsyncTaskMethodBuilderT.cs:158`) [SRC].
37. **`AsyncValueTaskMethodBuilder<T>` reuses the ATMB box on the async path** (`:91-94, 102-105`); its saving is the synchronous path only [SRC].
38. **`PoolingAsyncValueTaskMethodBuilder` is per-method opt-in** (`[AsyncMethodBuilder]`, captured); boxes are returned in `GetResult`'s `finally` (`:418-428`) [SRC][RUN].
39. **`ValueTask` must be awaited once**; `.Result` on an incomplete `ValueTask` and double-await are undefined; with `ManualResetValueTaskSourceCore` a stale token **throws `InvalidOperationException`** (`ValidateToken`); "someone else's result" happens only if the implementer skips the token check (`ValueTask.cs:29-53`) [SRC][RUN].
40. **`ConfigureAwait(false)` does not guarantee leaving the context** when the awaitable is already complete [SRC Toub FAQ].
41. **`await` inside `fixed`/unsafe is CS4004** on SDK 10.0.403; **there is no CS9398** **(revised, now [RUN])**. Good: the compiler enforces "no pin across await".
42. **Runtime-async is off and experimental in .NET 10**; teach its existence only [SRC; details UNV].
43. **`TaskCompletionSource` defaults to inline continuations** — always `RunContinuationsAsynchronously` from a reactor [SRC].
44. **(new) `ilspycmd` re-sugars state machines by default.** Use `-lv CSharp4` (or `-il`) to see the real `MoveNext`; otherwise students see `async` methods and think nothing happened [RUN].
45. **(new) `MoveNext` is `private` with an explicit interface `.override`** in the capture; the C# view shows two `MoveNext`s. Explain once [RUN].

## 5.5 About arm64 ordering

46. **arm64 is weakly ordered.** A "flag then field" handoff that passes on x86 can fail here; use `Interlocked`/`Volatile` (acquire/release; JIT emits `ldar`/`ldapr`/`stlr`). A green stress test is not proof [SRC ARM ARM; INF].

## 5.6 About buffers

47. **`ArrayPool<byte>.Shared` pools up to 1 GiB** (27 buckets); 1 MiB is `Create()`'s default. Buffers may be larger than requested and not zeroed [SRC].
48. **Double-return is a security bug**, not a perf bug [SRC API docs].
49. **Pooling reduces allocation, not copies.** Pipelines reduce copies by parsing the pipe's own segments [INF].
50. **Kestrel's 4096 block is a heuristic**, not a page-size API [SRC].
51. **`PipeScheduler.Inline` can deadlock**; `PipeReader.AdvanceTo` invalidates the sequence [SRC docs].
52. **Pin only for one syscall in the teaching reactor** (`fixed`), as the runtime does (`SocketPal.Unix.cs:126, 221`); completion APIs (IOCP, io_uring) need the buffer stable until completion (POH or native) [SRC].

## 5.7 About the environment and tools

53. **The Podman machine is a VM.** Kernel, page size, seccomp, Yama and tracing facilities are the VM's (Fedora CoreOS 44, `7.2.7-200.fc44.aarch64`, libkrun here), not macOS's and not production's [RUN].
54. **Podman applies its default seccomp profile without being asked** (`/usr/share/containers/seccomp.json`; `Seccomp: 2`), so no profile is shipped with the course and Lab00 asserts the mode. If you ever see `Seccomp: 0`, you are not running through `compose.yaml`. (The first Phase 1 pass found Docker Desktop 4.37.2 running containers *unconfined*; that is why the project moved.) **(revised, now [RUN])**.
55. **Nothing in the course needs `SYS_PTRACE`.** `strace -f` of a child, `strace -p <pid>`, `dotnet dump collect` and `dotnet stack` all work in the plain `dev` service: tool and target are the same uid (root), Yama `ptrace_scope=0` on the Podman machine, and the default profile allows `ptrace`. On a host with `ptrace_scope=1` you would add `--cap-add SYS_PTRACE` for `-p` attach only **(revised, now [RUN])**.
56. **`dotnet-counters` 10.x emits `dotnet.*` names** (`dotnet.thread_pool.thread.count`, `dotnet.gc.heap.total_allocated`, …). The old `threadpool-thread-count` filter silently yields an empty CSV **(new)** [RUN].
57. **`dotnet-trace`'s `cpu-sampling` profile name is removed**; the default profile includes sampled thread time. `collect-linux` is out of scope [SRC docs].
58. **Diagnostic IPC** needs the same container, uid and `TMPDIR` (`/tmp/dotnet-diagnostic-<pid>-<key>-socket`) [RUN].
59. **Tools are local tools.** `dotnet tool restore` from `.config/dotnet-tools.json`; invoke `dotnet counters`, `dotnet ilspycmd`. Bare `ilspycmd` is "command not found" [RUN].
60. **Offline = `nuget.offline.config` (`<clear/>` + `/nuget/packages`) + committed `packages.lock.json` + `--locked-mode`.** Adding a project means re-running `dotnet restore --use-lock-file` *online* and committing the new lock file [RUN].
61. **SDK image sets `DOTNET_USE_POLLING_FILE_WATCHER=true`**; bind-mount inotify doesn't work reliably through virtiofs. Keep demo I/O sources off the bind mount (the brief forbids regular files anyway) [SRC image Dockerfile].
62. **BenchmarkDotNet in a VM** — it runs on musl/arm64 (0.15.8, ShortRun job; `MemoryDiagnoser` agreed with the hand-rolled allocation counter) [RUN `captures/Lab06.bdn.txt`]. Label every table with kernel/SDK/arch; treat deltas, not absolutes, as the result [SRC BDN FAQ].
63. **`comm` truncates to 15 chars**: `.NET SynchManag`, `.NET Tiered Com` observed; `.NET Long Running Task` would be `.NET Long Runn` [RUN][INF].
64. **`nproc` inside a `--cpus` container is wrong for .NET purposes** (prints 8 under `cpus: 1.5`); use `Environment.ProcessorCount` or read `cpu.max` [RUN].
65. **Build outputs live in `.artifacts/`** (`UseArtifactsOutput`) on a named volume, not on the bind mount; `ls bin/` finds nothing. The IL captures are taken from `.artifacts/bin/<Project>/<config>/` [RUN].
66. **The `.NET Sockets` thread count is not a load indicator**; it is fixed at startup by the formula/env vars [SRC][RUN].
67. **(new) Graviton numbers are not laptop numbers.** Everything here is from an 8-vCPU Podman machine (kernel 7.2.7); `Round(ProcessorCount/8)` gives 2 engines on a 16-vCPU m7g.4xlarge and 1 on anything ≤ 11 vCPUs. Re-run `make verify` on the target before quoting counts to the team [INF].

## 5.8 Added after Phase 2

68. **Interop discipline.** P/Invoke `ssize_t`/`size_t` are `nint`/`nuint` (never `int`/`long`); declare `SetLastError = true` and read errno with `Marshal.GetLastPInvokeError()`; **copy errno into a local before any other call** — even `Console.WriteLine` can clobber it; on aarch64 declare `fcntl` with a fixed arity (`Libc.Lab01.cs`) because varargs P/Invoke is not portable (`clr-abi.md:82-84`) [SRC][RUN].
69. **`SetStateMachine` is legacy, yet a boxed builder must still implement it.** The runtime's own `AsyncMethodBuilderCore.SetStateMachine` is legacy (`src/libraries/System.Private.CoreLib/src/System/Runtime/CompilerServices/AsyncMethodBuilderCore.cs:57-73`: it only asserts); it was needed when the box held a copy of itself, and a plain (non-pooled) boxed builder such as `MiniTaskMethodBuilder<T>` still has to declare the method because the compiler-generated state machine calls it [SRC].
70. **`EPOLLEXCLUSIVE` is not a general "fewer wakeups" switch.** It only matters when *several epoll fds* watch the *same target fd*: it wakes one waiter instead of all (thundering herd). One epoll fd per target fd (our reactor; each .NET socket engine owns distinct sockets) never needs it, and the runtime does not use it [SRC `epoll_ctl(2)`; INF for the runtime].
71. **Lost wakeup = check-then-sleep without ordering.** Testing a condition, then registering to be woken (or sleeping), with nothing atomic between the two, loses a signal that lands in the gap. The kernel pattern is `prepare_to_wait`/`set_current_state` **before** the condition check (`include/linux/wait.h:299-321`; `ep_poll`, `fs/eventpoll.c:2049-2054`); in user space it is "register, then re-check" or a CAS on a shared state word (`_sequenceNumber`, `_continuation`). A green stress test is not proof; Lab02/Lab05 inject the gap deterministically [SRC][RUN].
72. **`ConfigureAwaitOptions.ForceYielding` does not hop threads for an incomplete task.** The continuation of an incomplete task still runs wherever the completer runs it; the option only forces the asynchronous path for an **already-completed** task (so the `await` never completes synchronously). Do not use it to "get off the reactor thread" — use `RunContinuationsAsynchronously` on the completion source (caveat #43) [RUN][SRC].
73. **Quote runtime knobs by the name the runtime reads.** `DOTNET_ThreadPool_MinThreads` is ignored by v10.0.14; use `DOTNET_ThreadPool_ForceMinWorkerThreads` (hex) or runtimeconfig `System.Threading.ThreadPool.MinThreads` (`PortableThreadPool.cs:34`). Likewise `DOTNET_Thread_DefaultStackSize` is hex [SRC][RUN].

## 5.9 libc and the system call boundary (Deep Dive: libc)

74. **`EPERM` is not `ENOSYS`.** libc falls back to an older system call only when the kernel answers `ENOSYS` (musl `src/unistd/faccessat.c:30`; glibc `sysdeps/unix/sysv/linux/clone-internal.c:83, :101`). A sandbox that answers `EPERM` for a call it does not know breaks a newer libc on a kernel that would have been fine [SRC @src:musl-1.2.6, @src:glibc-2.41, @alpine2021v314, @gh:moby-42680][RUN `Libc.research.seccomp-errno.txt`].
75. **A native asset can restore, build and still not load.** `linux-musl-arm64` falls back to `linux-arm64` in the RID graph the SDK uses (`PortableRuntimeIdentifierGraph.json`, SDK 10.0.403), so a package with only glibc-built files *can* fail at the first P/Invoke instead of at build time. A library that needs nothing from glibc loads [RUN `Libc.research.native-assets.txt`].
76. **"One libc per process" is enforced by musl and is a practical rule on glibc.** musl answers a request for a second libc with itself (`ldso/dynlink.c:1071-1095, :1185-1194`). glibc will load musl; the two then have separate `errno`s and separate allocators [SRC @src:musl-1.2.6][RUN `Libc.research.two-libcs.txt`].
77. **`libc.so.6` is not glibc version 6.** The number continues the Linux libc line after `libc.so.5` [SRC @man:libc.7].
78. **ICU and time zone differences between Alpine and Debian images are image contents, not libc behaviour**, for .NET code: .NET loads ICU itself (`pal_icushim.c:206-213`) and reads `/usr/share/zoneinfo/` itself (`TimeZoneInfo.Unix.cs:22`) [SRC @src:dotnet-runtime-10.0.14, @src:dotnet-docker].
79. **.NET Core 2.0 did not support Alpine.** 2.1 was the first (x64); Arm64 followed in 3.0 [SRC @gh:corefx-18948, @lander2018netcore21, @doc:dotnet-supported-os-3.0].
80. **Watching libc is not watching the program.** `LD_PRELOAD` misses static executables, programs that issue the system call themselves and, in practice, set-user-ID programs [RUN `Libc.research.observe-boundary.txt`][SRC @man:ld.so.8].
81. **Watching the kernel is not watching everything.** vDSO calls make no system call [RUN `Libc.research.vdso-static.txt`], and fanotify does not report access through `mmap` [SRC @man:fanotify.7].
82. **POSIX promises source, not binaries.** The stable binary line on Linux is the system call, and the kernel promises it, not POSIX [SRC @spec:posix1-2024; @src:linux-6.12 `Documentation/ABI/stable/syscalls`].
83. **`ERROR_IO_PENDING` is not Windows' `EAGAIN`.** The first says the operation has started; the second says nothing was started [SRC @doc:ms-readfile, @man:read.2].
84. **A path in `/proc/<pid>/maps` belongs to that process's root.** From the host, read it through `/proc/<pid>/root` [RUN `Libc.research.observe-boundary.txt`][SRC @man:proc_pid_root.5].
85. **Do not say "Microsoft says system call numbers are unstable".** The numbers changed between releases [SRC @jurczyk-syscalls], and Microsoft warns about internal *functions* [SRC @doc:ms-internal-apis]; no statement about the numbers was found [UNV].
