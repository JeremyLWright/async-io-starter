# Environment guide — Apple Silicon + Podman → native arm64 Alpine/musl

Phase 1 deliverable 6. Everything marked [RUN] was executed on 2026-11-09 on Podman 6.1.4 (`podman machine`, libkrun, Fedora CoreOS 44, kernel 7.2.7-200.fc44.aarch64, 8 vCPU / 7.45 GiB, crun 1.30; full record: `docs/verification/Lab00.md`). The container files live at the repository root: `Dockerfile`, `compose.yaml`, `Makefile`, `shims/c/epoll_abi.c`, `nuget.config`, `nuget.offline.config`, `.config/dotnet-tools.json`, `Directory.Build.props`, `Directory.Packages.props`, `AsyncIO.slnx`.

## 6.0 First-time setup (students, Apple silicon only)

Prerequisites: an Apple silicon Mac (M1 or later, macOS 14+), [Homebrew](https://brew.sh), ~10 GiB free disk, network for the first run. Intel Macs and emulation are not supported. You do **not** need `ffmpeg`, `node`, `vhs` or the .NET SDK on the host; `dotnet` runs only inside the container.

```sh
brew install podman docker-compose           # podman compose delegates to docker-compose
podman machine init --cpus 8 --memory 8192   # libkrun is the default on Apple silicon in Podman 6; use fewer CPUs if the Mac has < 8 cores
podman machine start
git clone <repo-url> && cd <repo>
podman compose run --rm lab00                # first run builds the image (several minutes, downloads ~1 GiB); later runs take ~40 s
```

Expected: the build finishes, the script prints `PASS …` lines and the last line is `LAB00 OK: native arm64, musl, tooling and ABI verified` with exit code 0. Then `podman compose run --rm offline` should end by printing the `dotnet counters` and `dotnet ilspycmd` versions after every test project reports `Passed!`. If either fails, see §6.7. After a reboot run `podman machine start` again.

## 6.1 What you are actually running on

```
macOS (Apple silicon)                      ← your editor, git, `podman` CLI
 └─ podman machine (libkrun VM, arm64)     ← THE KERNEL: 7.2.7-200.fc44.aarch64, Fedora CoreOS 44, 8 vCPUs, Yama ptrace_scope=0
     └─ container asyncio-course:local     ← Alpine 3.24.4, musl 1.2.6, SDK 10.0.403, runtime 10.0.14, RID linux-musl-arm64, Seccomp: 2
         └─ dotnet                         ← .NET Sockets ×1, .NET TP Worker ×n, .NET Timer, .NET TP Gate, …
```

Consequences: `uname -r` is the VM's kernel; page size, pipe capacity, seccomp mode, ptrace policy, `/proc` contents and CPU count are all the VM's. Nothing here is macOS (kqueue) — that is the one place macOS appears in the course (Ch09 comparison table).

Production target (per brief): AWS Graviton3 (Neoverse-V1) running the latest `mcr.microsoft.com/dotnet/aspnet:10.0-alpine`. Same arch, same libc, same runtime line; the node kernel is owned by the platform and is not assumed anywhere in the course. Re-run `make verify` on a production-like node before quoting VM-specific numbers (CPU count, kernel, Yama) [UNV].

## 6.2 "Am I native?" (Lab00 step 1)

```sh
podman machine list                      # one machine, "Currently running", VM TYPE libkrun (or applehv)
podman info --format 'arch={{.Host.Arch}} kernel={{.Host.Kernel}} cpus={{.Host.CPUs}} seccomp={{.Host.Security.SECCOMPProfilePath}}'
podman compose run --rm lab00            # full check; exit 0 and last line "LAB00 OK …"
```

Inside the container the script asserts, in order [RUN]:

| Check | Expected | Why it matters |
|---|---|---|
| `uname -m` | `aarch64` | `x86_64` means Rosetta/QEMU emulation: wrong `epoll_event` ABI, wrong syscall table, 10× slower, misleading thread timings |
| `dotnet --info` RID | `linux-musl-arm64` | the brief said `linux-arm64`; that is the glibc RID and would mean the wrong base image |
| `/lib/ld-musl-aarch64.so.1` exists | yes | confirms musl |
| `epoll_abi` shim | `sizeof=16 offsetof_data=8 EPOLLET=0x80000000` | matches `EpollEvent` in `src/Shared/LinuxInterop` |
| `grep Seccomp /proc/self/status` | `Seccomp: 2` | Podman's default profile is active; `0` means someone passed `--security-opt seccomp=unconfined` |
| `Environment.ProcessorCount` vs `nproc` vs `cpu.max` | equal unless `constrained` | quota awareness |
| tools | `strace`, `ps -T`, `gcc`, `mpstat`, `dotnet counters/trace/dump/stack/gcdump`, `dotnet ilspycmd` | all run on musl/arm64 |
| `dotnet test` | 4/4 (ABI tests) | would fail under emulation |

If `uname -m` prints `x86_64`: the cause is an amd64 image or `platform: linux/amd64` somewhere (Podman will happily emulate via qemu-user if asked). `compose.yaml` pins `platform: linux/arm64`; never override it. Also check `podman machine inspect --format '{{.Rootful}} {{.ImagePath}}'` is an aarch64 image.

## 6.3 Files

### `Dockerfile` (OCI; `podman build`) [RUN: builds and passes Lab00]
- `FROM mcr.microsoft.com/dotnet/sdk:10.0-alpine@sha256:0e48c284…` — the **arm64 manifest** digest, not the multi-arch index. Resolution command is in the file header.
- `apk add bash make jq strace procps-ng util-linux sysstat lsof gcc musl-dev linux-headers libgcc libstdc++ libunwind`. BusyBox `ps` has no `-T`; `procps-ng` supplies it. `linux-headers` gives `<sys/epoll.h>` for the shim.
- `dotnet tool restore` from `.config/dotnet-tools.json` (diagnostics 10.0.750501 ×5, ilspycmd 11.2.0.10050) — **local tools**: invoke as `dotnet counters`, `dotnet ilspycmd`.
- A `manifests` build stage copies only `*.csproj`, `packages*.lock.json`, `Directory.*.props/targets` and `AsyncIO.slnx` (layout preserved); `dotnet restore AsyncIO.slnx --locked-mode` on that tree prefetches every package into `/nuget/packages`. Sources come from the bind mount; adding a project means a new lock file and an image rebuild (the restore layer re-runs only when a manifest changes).
- `Directory.Build.targets` marks projects with `<IsStarterTests>true</IsStarterTests>` as non-test when built via the slnx, so the deliberately failing lab starters stay out of `make verify` / `make offline-check`; they still run with `dotnet test <csproj>`.
- Project-name uniqueness: `UseArtifactsOutput` keys `.artifacts/obj/<ProjectFileName>/`, so a starter and its solution must have different csproj *file names* (`Lab03.csproj` vs `Lab03.Solution.csproj`); solution-test projects that share a directory set `NuGetLockFilePath=packages.tests.lock.json` so their lock files do not collide.
- Builds the shim to `/usr/local/bin/epoll_abi` and runs it once at build time.
- `LABEL course.runtime_tag=v10.0.14 course.runtime_sha=6aa72daa…` so `podman inspect` tells you which source tag the docs cite.
- Single stage. There is deliberately no glibc image: where musl differs, the chapter says so in a sentence.

### `compose.yaml` [RUN]
Run with `podman compose` (delegates to `docker-compose` v5.7.0 over the Podman socket). Shared base: bind mount `.:/work`; named volumes `nuget:/nuget/packages` and `artifacts:/work/.artifacts` (keeps packages and build output off virtiofs); `platform: linux/arm64`; `init: true`; root user; `ulimits nofile 65536`; `TMPDIR=/tmp`. No `security_opt`, no `cap_add` anywhere.

| Service | Adds | Use |
|---|---|---|
| `dev` | — | every lab and chapter demo, including Lab07 attach work |
| `lab00` | `make verify` | acceptance check; exit code is the result |
| `offline` | `network_mode: none`, `make offline-check` | proves build+test with no network [RUN: passes] |
| `constrained` | `cpus: "1.5"`, `mem_limit: 1g` | Ch09/Ch11: `ProcessorCount=2` while `nproc=8` [RUN] |

### Seccomp (no file shipped)
Podman applies `/usr/share/containers/seccomp.json` (from `containers/common`) to every container unless told otherwise; Lab00 asserts `Seccomp: 2` [RUN]. The profile allows everything the course uses: `epoll_*`, `pipe2`, `eventfd2`, `timerfd_*`, `socketpair`, `ptrace` [RUN]. Capabilities in the container: `CapEff 00000000800405fb` (Podman's default set) [RUN].

### `shims/c/epoll_abi.c`
Prints `machine`, `sizeof/offsetof` of `struct epoll_event`, the `EPOLL*` constants, `sizeof(size_t/ssize_t/long)`, page size and musl's default pthread stack/guard. `src/Shared/LinuxInterop.Tests/EpollAbiTests.cs` parses its output and compares with `Unsafe.SizeOf<EpollEvent>()` / `Marshal.OffsetOf`.

### Build conventions (`Directory.Build.props`)
`net10.0`, `AllowUnsafeBlocks`, `InvariantGlobalization`, `UseArtifactsOutput` → `.artifacts/bin/<Project>/<config>/`, `RestorePackagesWithLockFile`, central package versions in `Directory.Packages.props`. `nuget.config` = nuget.org; `nuget.offline.config` = `<clear/>` + `/nuget/packages`.

## 6.4 Privilege matrix per lab (all in `dev`, default profile, no added capabilities) [RUN unless noted]

| Lab | Service | Needs | Evidence |
|---|---|---|---|
| Lab00 | `lab00` | default | full script passes (`captures/Lab00.run.txt`) |
| Lab01 | `dev` | `strace -f` of a child, `pipe2` | `verify.sh` straces the managed child; `pipe2`, `read` seen |
| Lab02 | `dev` | pure C# | — |
| Lab03 | `dev` | `epoll_create1/ctl/pwait`, `eventfd2`, `timerfd_create`, `/proc/self/fdinfo` | all exercised by `Lab00.Verify` |
| Lab04/05 | `dev` | `socketpair`, loopback TCP, `ps -T`, `/proc/<pid>/task` | `SocketThreads` probe over loopback; `ps -T` works |
| Lab06 | `dev` | BDN spawns child `dotnet` processes; `strace -c -f` of a child | BDN 0.15.8 runs on musl/arm64 [RUN: `docs/verification/captures/Lab06.bdn.txt` (available in R11)] |
| Lab07 M1 | `dev` | `dotnet counters`, `dotnet stack`, `dotnet dump collect/analyze` against a running pid | all four worked (`captures/DiagTools.default.txt`) |
| Lab07 M2 | `dev` | `strace -p <pid>` against a pid you did not spawn | attaches without any capability: root, Yama `ptrace_scope=0`, default seccomp allows `ptrace` |
| Ch09/Ch11 demos | `constrained` | cgroup quota | `cpu.max 150000 100000` observed |

Nothing in the course needs `--privileged`, `--cap-add`, `pid: host`, or `seccomp=unconfined`. On a Podman machine whose kernel has Yama `ptrace_scope=1`, `strace -p` alone would need `--cap-add SYS_PTRACE` [INF].

## 6.5 Diagnostic tooling inside the container

- Target and tool must share container, uid and `TMPDIR`. IPC socket: `/tmp/dotnet-diagnostic-<pid>-<key>-socket` [RUN].
- `dotnet counters monitor -p <pid> --counters System.Runtime` — names are `dotnet.thread_pool.thread.count`, `dotnet.thread_pool.queue.length`, `dotnet.thread_pool.work_item.count`, `dotnet.gc.heap.total_allocated`, `dotnet.process.cpu.count`, … [RUN].
- `dotnet stack report -p <pid>` — managed stacks of all threads [RUN].
- `dotnet dump collect -p <pid> -o /tmp/x.dmp` then `dotnet dump analyze /tmp/x.dmp -c dumpasync -c exit` — works on musl/arm64 [RUN]. Dumps are ~130 MB; write them to `/tmp`, not the bind mount.
- `dotnet trace collect -p <pid>` — default profile; do not use `collect-linux` [SRC docs].
- `dotnet ilspycmd -lv CSharp4 -t <Type> <dll>` for state machines; `-il` for IL [RUN].
- `strace -f -e trace=/epoll,pipe2,eventfd2,timerfd_create,read,write,recvfrom,sendto -- dotnet <dll>` (`Memory<byte>` socket operations show `recvfrom`/`sendto`; add `recvmsg,sendmsg` only for buffer-list overloads); `strace -c -f` for counts [RUN].
- `ps -T -o tid,comm,stat,wchan -p <pid>`; `cat /proc/<pid>/task/<tid>/comm`; `cat /proc/<pid>/fdinfo/<epfd>` [RUN].

## 6.6 Offline after setup

`podman compose run --rm offline` runs `dotnet restore --configfile nuget.offline.config --locked-mode`, build, test and both tool `--version`s with `network_mode: none` [RUN: passes]. Requirements: `packages.lock.json` committed per project; the `nuget` volume seeded (first `podman compose run` of any service copies the image's `/nuget/packages` into the empty volume). **When you add a project or a package:** run `podman compose run --rm dev dotnet restore AsyncIO.slnx --use-lock-file` (online), commit the new lock file, rebuild the image so the package is baked in.

## 6.7 Troubleshooting

| Symptom | Cause | Fix |
|---|---|---|
| `error listing credentials … "docker-credential-desktop": executable file not found` | `~/.docker/config.json` left over from Docker Desktop has `"credsStore": "desktop"`; docker-compose (used by `podman compose`) reads it | delete the `credsStore` line, or run with `DOCKER_CONFIG=$(mktemp -d)` |
| `>>>> Executing external compose provider …` banner | informational; `podman compose` wraps `docker-compose` | `podman-compose(1)` shows how to silence it; harmless |
| `Cannot connect to Podman` / `podman machine list` shows "Currently running" absent | machine not started (reboot, sleep) | `podman machine start` |
| `podman compose` says no compose provider found | `docker-compose` not installed | `brew install docker-compose` |
| `Seccomp: 0` in Lab00 | container started with `--security-opt seccomp=unconfined` | use `podman compose run`; never pass that option |
| RID check fails with `linux-arm64` | glibc-based image | wrong base image; the course uses `sdk:10.0-alpine` only |
| `podman machine` has fewer CPUs/memory than expected | machine defaults are small | `podman machine stop && podman machine set --cpus 8 --memory 8192 && podman machine start` |
| `ilspycmd: command not found` | local tool | `dotnet ilspycmd …` |
| `dotnet counters collect` writes a header-only CSV | legacy counter name in `--counters` | use `System.Runtime` or `System.Runtime[dotnet.thread_pool.thread.count]` |
| `error NU1004` / `--locked-mode` failure offline | lock file missing or stale | online `dotnet restore --use-lock-file`, commit, rebuild |
| `ls bin/` empty | `UseArtifactsOutput` | look in `.artifacts/bin/<Project>/<config>/` (named volume, not on the host) |
| `dotnet dump collect` → "Unable to connect to Process" | wrong PID (e.g. `pgrep -f` matched your own shell) or different `TMPDIR` | use `$!` of the child; check `/tmp/dotnet-diagnostic-*` |
| `strace -e trace=epoll_wait` shows nothing | arm64 has no `epoll_wait` | `-e trace=/epoll` |
| `nproc` ≠ `Environment.ProcessorCount` | `nproc` ignores `cpu.max` | expected in `constrained`; the runtime is right |
| Thread names cut off (`.NET SynchManag`) | kernel `comm` limit 15 | expected |
| Build slow / `dotnet watch` not firing | virtiofs bind mount; polling watcher | keep sources on the bind mount but outputs on the volume (already configured) |
| `apk add` fails offline | image already has everything the labs need | add packages to the Dockerfile and rebuild online |

## 6.8 Known deviations from the brief (decisions taken in Phase 1)

1. RID assertion is `linux-musl-arm64` (the brief said `linux-arm64`, which is the glibc RID).
2. The project moved from Docker Desktop to Podman after the first pass found Desktop 4.37.2 running containers seccomp-unconfined; the brief (`prompt-v2.md`) was updated to say Podman.
3. No custom seccomp profile, no `SYS_PTRACE` service: Podman's defaults were shown sufficient for every tool the course uses.
4. No glibc comparison image; musl-vs-glibc differences are one-sentence callouts.
5. Kernel citations are to Linux `v6.12` (an LTS line), not the VM's 7.2.7 and not any assumed production kernel; see `docs/research.md` §1.0.
6. Course probes (`Lab00-Environment/Probes/*`) are capture tools, not lab code; `FixedAwait` is intentionally excluded from the solution because it must fail to compile.
