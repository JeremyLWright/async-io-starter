# Lab00 verification record

Everything below is **[RUN]**: captured from a real run of `podman compose run --rm lab00` and the Phase 1 probes, on the pinned image, on this machine. Raw captures are in `docs/verification/captures/`. Anything derived rather than printed is marked [INF].

## Environment under test

| Item | Value | Source |
|---|---|---|
| Date | 2026-11-10T00:07Z (re-run under Podman; first pass 2026-11-07 on Docker Desktop 4.37.2 — see §Corrections) | `Lab00.run.txt:4` |
| Host | macOS, Apple silicon; Podman **6.1.4**, `podman machine` **libkrun**, Fedora CoreOS 44, 8 vCPU / 7.45 GiB, crun 1.30; `podman compose` → docker-compose v5.7.0 | `podman info`, `podman machine list` |
| VM kernel | `7.2.7-200.fc44.aarch64` | `Lab00.run.txt:6` |
| Image | `mcr.microsoft.com/dotnet/sdk:10.0-alpine@sha256:0e48c2842016564ae999d6c8e76962662f7acfb36b33da1e8d44c16fdebdc6fc` (arm64 manifest) | `Dockerfile` |
| Distro / libc | Alpine **3.24.4**, musl (`/lib/ld-musl-aarch64.so.1`), musl package 1.2.6-r3 | `Lab00.run.txt:7-8`; kernel-musl research B |
| SDK / runtime | SDK **10.0.403**, runtime **10.0.14** | `Lab00.run.txt:9-11` |
| RID | **`linux-musl-arm64`** (the brief said `linux-arm64`; that is the glibc RID) | `Lab00.run.txt:12` |
| CPUs | 8 visible, `cpu.max = max 100000` | `Lab00.run.txt:14` |
| seccomp | `Seccomp: 2`, one filter — **Podman's default profile** (`/usr/share/containers/seccomp.json`), applied automatically; now asserted by `verify.sh` | `Lab00.run.txt:15,23` |
| Yama | `ptrace_scope=0` (classic: same-uid attach allowed) | `Lab00.run.txt:16` |
| Limits | nofile 65536 (compose ulimit), `ulimit -s` 8192 KiB, pipe-max-size 1048576, epoll max_user_watches 1651689 | `Lab00.run.txt:17-19` |
| CapEff | `00000000800405fb` (Podman default set; no `SYS_PTRACE`) | `Lab00.run.txt:20` |

### Why Podman (history)

The first Phase 1 pass ran on Docker Desktop 4.37.2 (Engine 27.4.0, kernel 6.10.14-linuxkit, 11 vCPUs). `docker info` there reported `profile=unconfined`: plain containers ran with `Seccomp: 0` and `io_uring_setup` succeeded, so the course had to vendor Moby's profile to get the documented behaviour. The project then moved to Podman. Podman applies its default profile without configuration (`Seccomp: 2` observed), its profile omits `io_uring_*` (→ `ERRNO`; `podman machine ssh grep -c io_uring /usr/share/containers/seccomp.json` → 0), and the vendored profile and the `lab07`/`glibc-compare` services were removed. Every number in this note is from the Podman re-run; where it differed from the Docker run it is called out. Only VM-dependent lines differed (kernel, CPU count, Yama, `max_user_watches`, `CapEff`); every PASS/INFO line about .NET, musl and the ABI was byte-identical apart from pids.

## Checks and results

### Identity and ABI (shim vs managed)

| Check | Result |
|---|---|
| `uname -m` | `aarch64` PASS |
| C shim `sizeof(struct epoll_event)` / `offsetof(data)` | **16 / 8** (no `EPOLL_PACKED` on arm64) PASS |
| Managed `Unsafe.SizeOf<EpollEvent>()` / `offsetof(Data)` | 16 / 8, shim agrees PASS |
| `EPOLLET` | `0x80000000` (bit 31, so `1u << 31`, not an `int`) PASS |
| Other flags | `EPOLLIN=0x1 EPOLLOUT=0x4 EPOLLERR=0x8 EPOLLHUP=0x10 EPOLLRDHUP=0x2000 EPOLLONESHOT=0x40000000` |
| `sizeof(size_t/ssize_t/long)` | 8 / 8 / 8 |
| Page size | `sysconf(_SC_PAGESIZE)=4096 == Environment.SystemPageSize` PASS |
| musl default pthread stack / guard | 131072 / 8192 (shim, `pthread_getattr_default_np`) |
| **.NET managed thread stack** (`pthread_getattr_np` from a `new Thread`) | **1,574,880 B ≈ 1.5 MiB**. The runtime raises musl's 128 KiB default to 1.5 MiB (`src/coreclr/pal/src/init/pal.cpp:269-276`, musl-only via `pal/src/CMakeLists.txt:103-109`). |

### Tooling on musl/arm64

`strace 6.19`, `ps -T` (procps-ng; BusyBox `ps` has no `-T`), `gcc 15.2`, `mpstat` (sysstat), `dotnet-counters/trace/dump/stack/gcdump 10.0.750501`, `ilspycmd 11.2.0.10050` — all PASS (`Lab00.run.txt:35-46`). Tools are **local** tools (`.config/dotnet-tools.json`): invoke as `dotnet counters`, `dotnet ilspycmd`, never bare `ilspycmd`.

### Kernel objects from managed code (`Lab00.Verify`)

| Check | Result |
|---|---|
| `[LibraryImport("libc")]` resolves on musl | PASS — `getpid()` == `Environment.ProcessId`. strace shows the runtime probing `<appdir>/libc.so` (ENOENT) and `<fxdir>/libc.so` (ENOENT) before the bare `dlopen("libc.so")` succeeds, because musl's loader treats any `lib{c,m,pthread,dl,rt,util,xnet}.` name as itself (`ldso/dynlink.c:1070-1104`). |
| `pipe2(O_NONBLOCK\|O_CLOEXEC)`; `read()` on empty pipe | `-1 / EAGAIN` PASS |
| write until full | `EAGAIN` after **65536 B = 16 pages** (default pipe capacity) |
| `eventfd(0, EFD_CLOEXEC\|EFD_NONBLOCK)` | fd returned; strace shows `eventfd2(0, EFD_CLOEXEC\|EFD_NONBLOCK)` PASS |
| `timerfd_create(CLOCK_MONOTONIC, …)` | PASS |
| `epoll_create1(EPOLL_CLOEXEC)` | PASS |
| `epoll_ctl(ADD, eventfd, IN\|ET)` | errno 0 PASS |
| `epoll_ctl(ADD, regular file)` | `-1 / EPERM` PASS (`fs/eventpoll.c:2272-2275`, `file_can_poll`) |
| `epoll_wait` before / after `write(eventfd, 1)` | `n=0` then `n=1 events=0x1 data=62` PASS |
| `/proc/self/fdinfo/<epfd>` | `tfd: 62 events: 80000019 data: 3e` — `80000019` = `EPOLLET\|EPOLLERR\|EPOLLHUP\|EPOLLIN` (the kernel ORs in ERR and HUP) |
| strace of the managed child | musl issues **`epoll_pwait(fd, …, timeout, NULL, 8)`** for `epoll_wait`, `pipe2`, `eventfd2`, `timerfd_create`, `epoll_create1`. There is no `epoll_wait`/`pipe`/`eventfd` syscall on arm64 (`asm-generic/unistd.h`). The runtime's own startup pipes are `pipe2([..], O_CLOEXEC)`. |

### Process shape at startup (console app, before any socket work)

9 threads: `dotnet, .NET SynchManag, .NET EventPipe, .NET DebugPipe, .NET Debugger, .NET Finalizer, .NET Tiered Com, .NET SigHandler, .NET Sockets`. Names are truncated to 15 chars by the kernel (`comm`). `.NET Sockets` is present in a plain console app only because `verify.sh` runs it under `Process.Start` with redirected stdio, which uses `PipeSocket` → `SocketAsyncContext`. Workstation GC. `ProcessorCount = 11`.

### Diagnostic IPC

Sockets at `/tmp/dotnet-diagnostic-<pid>-<key>-socket`. The tool and the target must share `/tmp`, uid and PID namespace.

### Tests

`dotnet test` → 4/4 pass (`EpollAbiTests`: native arm64, 16/8 layout, shim agreement, libc resolves).

## Phase 1 probes (beyond `verify.sh`)

### P1. Offline build (`podman compose run --rm offline`, `network_mode: none`)

`dotnet restore --configfile nuget.offline.config --locked-mode` + build + test + `dotnet counters --version` + `dotnet ilspycmd --version` all succeed with no network (`captures/Offline.run.txt`). Requires the `packages.lock.json` files now committed in each project and the `nuget` named volume (seeded from the image's `/nuget/packages` on first mount).

### P2. Compiler shape of async methods (SDK 10.0.403, `ilspycmd -lv CSharp4` to suppress re-sugaring)

Probe: `Lab00-Environment/Probes/IlShape`. Captures: `captures/IlShape.{Release,Debug}.{cs,il}`.

| Method | Release | Debug | State dispatch |
|---|---|---|---|
| `ReadOneAsync` (1 await site) | `[StructLayout(Auto)] struct <ReadOneAsync>d__0` | `sealed class` | `if (num != 0)` — **no switch** |
| `ReadLoopAsync` (1 await site in a `for` loop, inside `try/finally`) | struct | class | `if (num != 0)` — one *site* ⇒ one state, even though it resumes 3 times. `finally` is guarded with `if (num < 0)` so it does not run on the suspension `return`. |
| `ReadThreeAsync` (3 await sites) | struct | class | **`switch (num) { case 0: case 1: case 2: default: }`** — one IL `switch` opcode |
| `ReadOneValueAsync` | `AsyncValueTaskMethodBuilder<int>` | | |
| `[AsyncMethodBuilder(typeof(PoolingAsyncValueTaskMethodBuilder<>))]` | `PoolingAsyncValueTaskMethodBuilder<int>` builder field, same state machine shape | | |

Awaiter captured in field `<>u__1` and cleared (`<>u__1 = default`) on resume; `<>1__state` is `-1` while running, `-2` when done; suspension path is `AwaitUnsafeOnCompleted(ref awaiter, ref this)` because the toy awaiter implements `ICriticalNotifyCompletion`.

### P3. `await` inside `fixed` (SDK 10.0.403)

`error CS4004: Cannot await in an unsafe context` (`Probes/FixedAwait/Program.cs(8,9)`). Confirms the brief's suspicion: it is CS4004, there is no CS9398.

### P4. Socket engine threads and completion thread (`Probes/SocketThreads`, `captures/SocketThreads.*.txt`)

| Scenario | `ProcessorCount` | `.NET Sockets` threads | `ReceiveAsync` continuation ran on |
|---|---|---|---|
| default, 8 vCPUs | 8 | **1** (= `Round(8 / 8)`, arm64 uses 8 cores/engine; the 11-CPU Docker run also gave 1) | `.NET TP Worker` (`IsThreadPoolThread=True`) ×3 |
| `DOTNET_SYSTEM_NET_SOCKETS_INLINE_COMPLETIONS=1` | 8 | **8** (= ProcessorCount; 11 on the 11-CPU run) | `.NET Sockets` (`IsThreadPoolThread=False`) when the completion was still pending at the await; `.NET TP Worker` on the two iterations where the loopback receive had already completed by the time `await recv` ran [INF: synchronous-completion path, see Ch09 caveat] |
| `DOTNET_SYSTEM_NET_SOCKETS_THREAD_COUNT=3` | 8 | **3** | — |
| `constrained` service (`cpus: "1.5"`, `cpu.max = 150000 100000`) | **2** (`nproc` still says 8) | 1 | — |

Thread inventory after socket work (default): `.NET Timer x1, .NET TP Gate x1, .NET TP Worker x3, .NET Sockets x1` plus the startup set.

### P5. Diagnostic tools attach under Podman's default seccomp profile, **without** `SYS_PTRACE` (`captures/DiagTools.default.txt`)

| Tool | Result |
|---|---|
| `dotnet counters collect -p … --counters System.Runtime` | works; 103 CSV rows in 4 s. **Counter names are the OpenTelemetry-style `dotnet.thread_pool.thread.count`, `dotnet.thread_pool.queue.length`, `dotnet.thread_pool.work_item.count`, `dotnet.timer.count`, `dotnet.monitor.lock_contentions`** — the legacy `threadpool-thread-count` filter produced an empty file. |
| `dotnet stack report -p …` | works; 8 managed threads listed |
| `dotnet dump collect -p …` | works; 127 MB full dump (uses the in-process `createdump` via IPC, so no `CAP_SYS_PTRACE` needed when tool and target share the container) |
| `dotnet dump analyze … -c dumpasync` | works on musl/arm64: prints the `Program+<<Main>$>d__0` state machine (state 5) waiting on `Task+DelayPromise` |

`strace -f` of a child works without extra capabilities, and so does **`strace -p <pid>` attach to an already-running process** (tested: `sleep` in the background, `strace -p` attached and detached cleanly in the plain `dev` service; CapEff `800405fb`). Reason: same uid (root), Yama `ptrace_scope=0`, default profile allows `ptrace`. The `lab07` service with `cap_add: [SYS_PTRACE]` was therefore removed.

## Corrections to the brief / prior report established by this run

1. RID is `linux-musl-arm64` on the Alpine image, not `linux-arm64`.
2. Docker Desktop 4.37.2 was seccomp-unconfined by default; the course moved to Podman, whose default profile is enforced, and ships no custom profile.
3. Alpine 3.24 ships musl **1.2.6**, not 1.2.5.
4. The VM kernel is whatever the container host ships (6.10.14-linuxkit under Docker Desktop 4.37.2; 7.2.7 under this Podman machine), not the 7.0.x the prior report assumed. Kernel citations in the docs are to **Linux v6.12** (AL2023's LTS line); line numbers were verified against the `v6.12` tag.
7. No lab needs `SYS_PTRACE` under Podman (root + Yama 0 + default profile).
5. `dotnet-counters` 10.x reports `dotnet.*` counter names, not the `threadpool-*` names used in older write-ups.
6. One await inside a loop still produces a single state (an `if`), so "N awaits ⇒ switch" must be stated as "N await *sites*".
