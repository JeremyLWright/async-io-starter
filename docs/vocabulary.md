# Shared vocabulary

Phase 1 deliverable 4. Use these words exactly; each has one meaning in the course.

**Architecture words**
- **Orientation** — Hardware is at the bottom; above/below follow the stack, as in OSI.
- **Component** — a box in D0 with one responsibility.
- **Boundary / contract** — what crosses between two components and what each side may assume (syscall ABI, awaiter pattern, `IValueTaskSource`).
- **State / owner** — where pending data lives and who may mutate or free it.
- **Execution context (course sense)** — *which thread, if any*, runs a piece of work: kernel context, interrupt/softirq, reactor thread, pool worker, or none. (Distinct from .NET's `ExecutionContext` type — always qualify that one.)
- **Invariant** — a rule a component relies on; **failure mode** — what breaks when it is violated (lost wakeup, stall, double completion, use-after-free).

**Kernel words**
- **fd** — per-process index to an open file description; the *number* is reused after `close`.
- **Blocking / non-blocking** — whether the syscall sleeps or returns `EAGAIN`.
- **`EAGAIN`** — "would have slept"; equals `EWOULDBLOCK` on Linux.
- **Wait queue** — kernel list of `{task, callback}` entries on an object; **wait-queue entry** — one continuation.
- **Blocked / asleep** — thread state `S`/`D`; not consuming CPU. **Running** — `R`. **Not needed** — no thread is associated with the operation at all.
- **Interrupt (hardirq) / softirq** — device signal and its deferred processing; neither is a process.
- **Readiness** — "an attempt would not block now". **Completion** — "the operation has finished with this result". epoll gives the first; IOCP/io_uring give the second.
- **Interest list / ready list** — epoll's registrations (rbtree) and pending notifications.
- **Level-triggered (LT) / edge-triggered (ET) / ONESHOT** — re-report while ready / report once per transition / disarm after one report.
- **Drain** — read until `EAGAIN` (mandatory under ET).
- **Reactor** — the loop that waits for readiness and performs the I/O (Schmidt). **Proactor** — the OS performs the I/O and reports completion (IOCP, io_uring).

**File words (Linux; caveat #3)**
- **Page cache** — kernel memory holding file pages; a read that hits it returns without device I/O.
- **Page fault (major / minor)** — access to a non-resident page; a *major* fault sleeps the thread (`D`) until the device read finishes. This is why `mmap` is not async: the block moves into the faulting thread, and there is nothing to await.
- **Prefetch hint** — `posix_fadvise(WILLNEED)`, `readahead`, `madvise(WILLNEED)`: start the read now, do not wait; a later read then hits the page cache. A hint, not a completion.
- **Worker-backed file I/O** — a blocking `pread` on a pool worker; one worker per in-flight read (what `RandomAccess` does).

**Windows contrast words (Cleary's chain: IRP → ISR → DPC → APC → IOCP; Ch00, Ch01, W01)** — the Linux column is an **analogy** (caveat #5), never an equivalence. Windows-side definitions are [SRC] Cleary / W01; Linux mappings are [INF] with the W01 paths.
- **IRP (I/O Request Packet)** — kernel object carrying one pending request through the driver stack. Linux: **no single counterpart** — the caller's kernel stack plus a wait-queue entry (blocking) or an `epitem` (epoll). Not the course's *operation object*, which lives in userspace.
- **ISR (Interrupt Service Routine)** — runs at device IRQL when the device interrupts. Linux: **hardirq handler** (tight fit).
- **DPC (Deferred Procedure Call)** — deferred, runs at DISPATCH_LEVEL soon after the ISR on the same CPU. Linux: **softirq** (approximate: DPCs are queues of arbitrary callbacks; softirqs are a fixed vector).
- **APC (Asynchronous Procedure Call)** — runs in the context of one specific thread, when it is alertable or returning to user mode. Linux: **`task_work`** (loosest fit; Linux rarely needs it because the waiting thread finishes the copy itself).
- **IOCP (I/O completion port)** — the queue a completed operation is reported to. Linux: epoll's ready list, which reports *readiness*, not completion (caveat #2).

**Operation and completion words**
- **Operation object** — the record of one pending I/O: buffer lease, result, continuation, token. Data, not a thread.
- **Pending queue** — per-fd, per-direction list of operation objects in the reactor.
- **Try-first** — attempt the syscall before registering interest.
- **Register, then check** — install the callback/continuation before re-testing the condition; the course's recurring invariant (kernel `ep_insert`, reactor sequence number, MRVTSC CAS).
- **Completion contract** — `Task`/`ValueTask`/`IValueTaskSource`: a handle to a future outcome; says nothing about threads.
- **Continuation** — the callback (`Action` or state machine `MoveNext`) to run when complete.
- **Inline vs dispatched continuation** — run on the completing thread vs queued to the pool.
- **Token** — the lease id that makes a reused `IValueTaskSource` safe; **stale token** — using a lease after `Reset`.
- **Exactly-once completion** — `SetResult`/`SetException`/`SetCanceled` called once per operation, enforced by CAS on operation state.

**Language words**
- **Awaiter pattern** — `GetAwaiter`, `IsCompleted`, `(Unsafe)OnCompleted`, `GetResult`.
- **State machine** — the compiler-generated type holding the method's locals and resume point (`<>1__state`).
- **Builder** — `AsyncTaskMethodBuilder` et al.; the compiler's only dependency for an async method.
- **Box** — the heap object created at the first incomplete await; for `Task`-returning methods it *is* the `Task`.
- **Fast path / synchronous completion** — `IsCompleted == true`, no suspension, no box.
- **.NET `ExecutionContext` / `SynchronizationContext` / `TaskScheduler`** — the three things captured around an await; always say which you mean.

**Runtime words**
- **".NET Sockets" thread / `SocketAsyncEngine`** — the runtime's reactor thread(s); one per `Max(1, Round(ProcessorCount/8))` cores on arm64 (1 on the course VM) [SRC][RUN].
- **`SocketAsyncContext`** — the runtime's per-socket pending queues.
- **Thread pool worker / gate thread** — ".NET TP Worker" / ".NET TP Gate".
- **Starvation** — pool queue grows while workers are blocked; **saturation** — queue grows while workers are running.
- **Sync-over-async** — blocking a worker on a `Task` (`.Result`, `.Wait()`); occupies a worker per pending op.
- **Sampled thread stack** — what `dotnet-stack`/`dotnet-trace` show; **heap walk** — what `dumpasync` does.
- **Engine / worker / inline** — `.NET Sockets` waits; `.NET TP Worker` performs the syscall and runs the continuation inline on itself; `INLINE_COMPLETIONS` makes the engine do both.
- **Counter names** — say the .NET 10 names: `dotnet.thread_pool.thread.count`, `dotnet.thread_pool.queue.length`, `dotnet.gc.heap.total_allocated` [RUN].

**Buffer words**
- **Owner / consumer / lease** (Memory<T> guidelines) — who frees, who may touch now, for how long.
- **Pin** — prevent GC relocation: `fixed` (scoped to one syscall) vs `Memory.Pin()`/POH (across a completion).
- **Partial read/write** — fewer bytes than requested; always normal.

**Environment words**
- **Native** — the container's `uname -m` is `aarch64` and the RID is `linux-musl-arm64`; never `linux/amd64` under emulation. (`linux-arm64` would mean a glibc image — not the course path.)
- **Default profile** — Podman's seccomp profile (`/usr/share/containers/seccomp.json`), applied automatically; `Seccomp: 2` in `/proc/self/status`, asserted by Lab00. **Unconfined** — `Seccomp: 0`; never expected under Podman, and a sign you ran outside compose with `--security-opt seccomp=unconfined`.
- **Site vs iteration** — an *await site* is a textual `await`; one site in a loop is still one state in the state machine.

**libc and platform words (Deep Dive: libc)**
- **libc** — the C library of a Linux system: system call wrappers, the C standard library, threads and, with it, the loader. *glibc* and *musl* are two implementations. Not "the C runtime", which is the Windows term.
- **System call** — a program's request to the kernel, made by a CPU instruction (`svc` on arm64) that switches into the kernel; the result comes back in a register. Not the libc function that makes it.
- **System call wrapper** — the libc function that places arguments in registers, enters the kernel, and turns a negative result into `errno` and −1.
- **errno** — the per-thread variable where libc leaves the error number after a failed call. The numbers are the kernel's; the variable is libc's. Read it into a local before the next call.
- **Loader** — the program named in an executable's `PT_INTERP`; it maps the shared libraries and connects their symbols. On musl it is the same file as libc.
- **ABI** — what compiled code assumes about other compiled code: symbol names, layouts, registers. **API** — what source code assumes.
- **vDSO** — code the kernel maps into every process so that some calls, such as reading the clock, need no system call.
- **RID** — .NET's name for a platform. On Linux it includes the libc.
- **POSIX** — the standard for the operating system interface, at source level. Not a synonym for Linux or libc.
- **Win32** — the documented Windows API, whichever DLL holds it. Not "kernel32", which is one file.
- **Native API** — the `Nt…`/`Zw…` functions in `ntdll`, below Win32. Partly documented.
- **UCRT** — Windows' C library. It sits above Win32, so do not call it "Windows' libc" without saying that.
- **Subsystem (Windows)** — a user-mode environment that presents one operating system's API over the NT kernel.
- **Interposition** — placing a function ahead of libc's by symbol order, as `LD_PRELOAD` does. Prefer it to "hooking" on Linux.
- **Observe / block** — the two powers of a tool that watches a program. Not "detect / prevent".

**Evidence labels**
- **[SRC]** read from pinned source/docs · **[RUN]** executed on the pinned image · **[INF]** synthesis · **[UNV]** not verified. Every number in a slide carries one of these plus its environment label (kernel, SDK/runtime patch, arch, CPUs, seccomp mode).
