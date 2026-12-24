# Lab01 — Syscalls: `read`/`write`, `O_NONBLOCK`, `EAGAIN`, partial I/O

Companion to **Ch02** (`docs/chapters/Ch02.md`, diagram D2). Everything runs inside the course container; nothing here needs a production kernel.

## Goal

Own the syscall boundary from the caller's side. By the end you will have:

1. implemented four methods over the course's `Libc` P/Invoke surface that honour the kernel's `read`/`write` contract — partial reads, partial writes, `EOF`, `EINTR`, `EAGAIN`;
2. measured, not assumed, the two numbers every pipe argument depends on: page size and pipe capacity;
3. counted the syscalls of a blocking read against an `O_NONBLOCK` busy loop with `strace -c -f`, and seen why neither is the design we want.

## Prerequisites

- `podman compose` working per `docs/environment.md`; image built (`podman compose build`).
- Lab00 passing (`podman compose run --rm lab00`) — it proves the ABI numbers this lab relies on.
- All commands below are run from the repository root through the **`dev`** service. `strace -f` is permitted in `dev` (caveat #55).

Project layout:

| Path | What |
|---|---|
| `Lab01/Lab01.csproj` | Starter. `SyscallIo.cs` holds the four TODOs; `Fd.cs` (given) creates pipes and reads `/proc` and `fcntl`; `Program.cs` (given) runs the experiments. |
| `Lab01.Tests/Lab01.Tests.csproj` | xunit tests. They **fail** on the starter (`NotImplementedException`) and are the acceptance criterion. |
| `../solutions/Lab01/Lab01.Solution/Lab01.Solution.csproj` (available in R3) | Reference solution (`Lab01.Solution`) plus `Lab01.Solution.Tests`, which compiles the same test files against it. Open after you are done. |
| `../src/Shared/LinuxInterop/Libc.Lab01.cs` | `fcntl(int, int, nint)` + `F_GETPIPE_SZ`/`F_SETPIPE_SZ`, used by `Fd.cs`. Read its doc comment before copying the pattern anywhere. |

## Steps

### 1. Build the starter and its tests by path

```sh
podman compose run --rm dev dotnet restore Lab01-Syscalls/Lab01.Tests/Lab01.Tests.csproj --use-lock-file
podman compose run --rm dev dotnet build   Lab01-Syscalls/Lab01.Tests/Lab01.Tests.csproj -c Release --no-restore
```

Expected: `Build succeeded.` with no warnings. Output lands in `.artifacts/bin/Lab01/release/` and `.artifacts/bin/Lab01.Tests/release/` (caveat #65). Do not build `AsyncIO.slnx` for this lab.

### 2. Look at the fd table

```sh
podman compose run --rm dev dotnet .artifacts/bin/Lab01/release/Lab01.dll fds
```

Expected (pid and inode numbers differ; `...` elides the `mnt_id` and `ino` fields):

```
pid=2  O_NONBLOCK=04000 O_CLOEXEC=02000000 (octal, as fdinfo prints them)
  fd 0 -> pipe:[53080]  [pos: 0 flags: 00 ...]
  fd 1 -> pipe:[53081]  [pos: 0 flags: 01 ...]
  fd 2 -> pipe:[53082]  [pos: 0 flags: 01 ...]
  fd 26 -> pipe:[54920]  [pos: 0 flags: 02000000 ...]
  fd 27 -> pipe:[54920]  [pos: 0 flags: 02000001 ...]
  fd 28 -> pipe:[54921]  [pos: 0 flags: 02004000 ...]
  fd 29 -> pipe:[54921]  [pos: 0 flags: 02004001 ...]
open fds now: 40
```

fds 0–2 are the process's own stdin, stdout and stderr. The other four lines are the experiment: two pipes, four descriptors; the second pair carries `O_NONBLOCK` (`04000`) on both ends because it was created with `pipe2(O_NONBLOCK)`. The low bit distinguishes `O_RDONLY` from `O_WRONLY`. This works on the starter; it uses only the given code.

### 3. Blocking vs non-blocking, counted by the kernel

The experiment: a writer thread sleeps `delayMs` (default 2000) and writes one byte; the main thread reads. Run it twice without `strace`, then twice under `strace -c -f -e trace=read`:

```sh
podman compose run --rm dev dotnet .artifacts/bin/Lab01/release/Lab01.dll blocking
podman compose run --rm dev dotnet .artifacts/bin/Lab01/release/Lab01.dll nonblocking
podman compose run --rm dev strace -c -f -e trace=read -- dotnet .artifacts/bin/Lab01/release/Lab01.dll blocking
podman compose run --rm dev strace -c -f -e trace=read -- dotnet .artifacts/bin/Lab01/release/Lab01.dll nonblocking
```

Expected shape (your counts will differ; the ratios will not):

```
mode=blocking ... reader state=S wchan=anon_pipe_read
read calls=1 EAGAIN=0 wall=2004 ms cpu=4 ms (0 % of one core)

mode=O_NONBLOCK ... reader state=R wchan=0
read calls=11,953,903 EAGAIN=11,953,902 wall=2002 ms cpu=1952 ms (98 % of one core)
```

and under `strace -c`:

```
% time     seconds  usecs/call     calls    errors syscall
100.00    0.062727           3     19503     19439 read
```

Write down three things: (a) the blocking reader's `wchan` — that is the kernel function it is asleep in; (b) the non-blocking reader's CPU share; (c) the ratio between the untraced and traced non-blocking counts. The third is the price of the instrument (ptrace stops the thread twice per syscall); the traced number is still "every `read` that happened", counted by the kernel, and the `errors` column is the `EAGAIN` count. (The ~60 extra `read` calls are the runtime's own startup reads across all threads — `-f` follows them.)

### 4. Implement the TODOs in `Lab01/SyscallIo.cs`

Each method's doc comment states the contract; the tests enforce it. In order of difficulty:

- `PageSize()` — `Libc.sysconf(Libc._SC_PAGESIZE)`, `IOException` on `-1`.
- `ReadExactly(fd, buffer, waitForReadable)` — loop until the span is full. `0` → `EndOfStreamException`. `-1`: `EINTR` → retry; `EAGAIN` → call `waitForReadable()` and retry, or throw `IOException` mentioning `EAGAIN` if no callback was supplied; anything else → `IOException` with the errno. Return the number of `read` calls made (including the ones that returned `-1`).
- `WriteAll(fd, data, waitForWritable)` — same shape. Remember that `write` of N bytes into a pipe with room for M < N returns M, not `EAGAIN`.
- `MeasurePipeCapacity(writeFd)` — `ArgumentException` if the fd is not `O_NONBLOCK` (`Fd.IsNonBlocking`); otherwise write page-sized chunks until `-1`/`EAGAIN` and return the sum.

Rules that the tests and reviewers will hold you to: pin with `fixed` for one call only (caveat #52); read `Libc.Errno` on the line after the call that failed and nowhere else; use `nint`/`nuint` for `ssize_t`/`size_t`; never type `4096` or `65536` (caveat #14).

Rebuild (step 1's build command) and run:

```sh
podman compose run --rm dev dotnet .artifacts/bin/Lab01/release/Lab01.dll measure
```

Expected on this image:

```
page size: 4096 (Environment.SystemPageSize=4096)
pipe capacity: measured=65536 B = 16 pages; F_GETPIPE_SZ=65536; /proc/sys/fs/pipe-max-size=1048576
WriteAll(1 MiB): write calls=31 waits=15 received=1048576 identical=True
```

On the starter the same command prints `TODO not implemented: Lab01: PageSize` and exits **3**. If your `measured` differs from `F_GETPIPE_SZ`, your loop is stopping early or counting the failed write.

## Acceptance

```sh
podman compose run --rm dev dotnet test Lab01-Syscalls/Lab01.Tests/Lab01.Tests.csproj -c Release
```

Exit code **0** with `Passed! - Failed: 0, Passed: 10`. On the untouched starter the same command exits **1** with `Failed: 10, Passed: 0`, every failure a `NotImplementedException` (`docs/verification/captures/Lab01.tests.starter.txt`).

The reference solution is published one release after this lab (R3). Once you have it, check it with `podman compose run --rm dev dotnet test solutions/Lab01/Lab01.Solution.Tests/Lab01.Solution.Tests.csproj -c Release` (`Lab01.tests.solution.txt`).

The tests use only pipes as I/O sources (caveat #3 — regular files never return `EAGAIN`), measure page size and capacity at run time, and assert syscall *counts* (e.g. `WriteAll` of 1 MiB needs at least ⌈1 MiB / capacity⌉ writes and one fewer wait; a one-page write is exactly one call), so they pass on any page size and any `pipe-max-size`.

## What you just proved

- A blocking `read` on an empty pipe is **one** syscall and zero CPU; the thread is parked in the kernel on the pipe's wait queue, and `/proc` names the function it sleeps in.
- An `O_NONBLOCK` `read` on an empty pipe never sleeps: it returns `-1`/`EAGAIN`, and a loop around it burns a whole core at millions of syscalls per second while learning nothing. The syscall count is the cost; `EAGAIN` carries no information about *when* to retry (Ch03–Ch05 supply that).
- `read` and `write` return **counts**, and a count smaller than you asked for is the normal case on a pipe: `write(1 MiB)` into a fresh pipe returns the capacity, the next one returns `EAGAIN`. Correct I/O code is a loop because of this.
- Pipe capacity is `max_usage × PAGE_SIZE` — 16 pages by default — and both factors are environment parameters (`F_SETPIPE_SZ`, `/proc/sys/fs/pipe-max-size`, 4 K / 16 K / 64 K pages on arm64). You measured both instead of hard-coding them.
- The managed side needs exactly three disciplines: `nint`/`nuint`, `SetLastError = true` + `Marshal.GetLastPInvokeError()` read immediately, and `fixed` scoped to the one call.

## Caveats touched

- **#3** — regular files are not non-blockable; the tests use pipes only.
- **#7** — readiness ≠ completion: a `read` after a readiness signal can still return `EAGAIN`, which is why `ReadExactly`/`WriteAll` treat `EAGAIN` as "call the wait callback and retry", not as an error.
- **#13 / #17** — on arm64 there is no `pipe` or `epoll_wait` syscall; `strace` shows `pipe2` and `epoll_pwait`. Filter with `-e trace=/pipe` or `/epoll`, not by the libc name.
- **#14** — page size and pipe capacity are measured; `PIPE_DEF_BUFFERS = 16` is a page count, not a byte count.
- **#15** — the blocking reader's `wchan` reads `anon_pipe_read` on this kernel (7.2.7) while the pinned v6.12 source names the function `pipe_read`; the kernel renamed it after the pin.
- **#30** — `[LibraryImport("libc")]` with no suffix resolves to musl here and to glibc elsewhere.
- **#52** — pin for one syscall, never across an `await`.
- **#55** — `strace -f` works in the `dev` service; it does not in a default-hardened production container.
- **#65** — build output is under `.artifacts/bin/<Project>/release/`.
- `Libc.Lab01.cs` declares `fcntl(int, int, nint)` against a variadic C function. It is correct on **Linux/AArch64 only** (AAPCS64 passes variadic arguments in the same registers as named ones; musl reads the argument as `unsigned long`). It is a measuring instrument for this lab, not a pattern: production code decides blocking-ness at creation (`pipe2`, `EFD_NONBLOCK`, `SOCK_NONBLOCK`).
