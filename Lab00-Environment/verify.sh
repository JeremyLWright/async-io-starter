#!/usr/bin/env bash
# Lab00 — "am I native?" and tooling verification. Run inside the course container:
#   podman compose run --rm lab00
# Exit status is non-zero if any hard check fails. Paste the output into docs/verification/Lab00.md.
set -uo pipefail
cd "$(dirname "$0")/.."
fail=0
section() { printf '\n## %s\n' "$*"; }
must() { # must <description> <command...>: command must succeed
  local d=$1; shift
  if "$@" >/tmp/must.out 2>&1; then printf 'PASS %s\n' "$d"; else printf 'FAIL %s\n' "$d"; cat /tmp/must.out; fail=1; fi
}

section "Identity (the kernel is the Podman machine VM's, not macOS)"
echo "date:            $(date -u +%FT%TZ)"
echo "arch:            $(uname -m)"
echo "kernel:          $(uname -r)"
echo "distro:          Alpine $(cat /etc/alpine-release 2>/dev/null || echo '(not alpine)')"
echo "libc:            $(ls /lib/ld-musl-* 2>/dev/null || (ldd --version 2>&1 | head -1))"
echo "dotnet sdk:      $(dotnet --version)"
dotnet --list-runtimes | sed 's/^/runtime:         /'
echo "rid:             $(dotnet --info | sed -n 's/^ *RID: *//p')"
echo "pagesize:        $(getconf PAGESIZE)"
echo "nproc:           $(nproc)    cpu.max: $(cat /sys/fs/cgroup/cpu.max 2>/dev/null || echo n/a)"
echo "seccomp:         $(grep Seccomp: /proc/self/status | tr -s '\t' ' ')   (0 = unconfined, 2 = filter; Podman default profile)"
echo "yama:            ptrace_scope=$(cat /proc/sys/kernel/yama/ptrace_scope 2>/dev/null || echo absent)"
echo "nofile:          $(ulimit -n)    stack(ulimit -s): $(ulimit -s) KiB"
echo "pipe-max-size:   $(cat /proc/sys/fs/pipe-max-size)"
echo "epoll watches:   $(cat /proc/sys/fs/epoll/max_user_watches)"
echo "capabilities:    $(grep CapEff /proc/self/status)"

must "uname -m is aarch64"              test "$(uname -m)" = aarch64
must "RID is linux-musl-arm64"          test "$(dotnet --info | sed -n 's/^ *RID: *//p')" = linux-musl-arm64
must "seccomp filter active (Seccomp: 2)" test "$(awk '/^Seccomp:/{print $2}' /proc/self/status)" = 2

section "ABI shim (C compiler's view of struct epoll_event)"
/usr/local/bin/epoll_abi
must "shim reports sizeof=16 offsetof_data=8" grep -q 'sizeof=16 offsetof_events=0 offsetof_data=8' <(/usr/local/bin/epoll_abi)

section "Tooling present and runnable on musl/arm64"
must "strace"          strace -V
must "ps -T (procps-ng, BusyBox ps lacks -T)" ps -T -p $$ -o tid,comm,stat
must "gcc"             gcc --version
must "mpstat (sysstat)" mpstat -V
must "dotnet-counters" dotnet counters --version
must "dotnet-trace"    dotnet trace --version
must "dotnet-dump"     dotnet dump --version
must "dotnet-stack"    dotnet stack --version
must "dotnet-gcdump"   dotnet gcdump --version
must "ilspycmd"        dotnet ilspycmd --version
dotnet counters --version 2>/dev/null | head -1 | sed 's/^/dotnet-counters: /'
dotnet ilspycmd --version 2>/dev/null | head -1 | sed 's/^/ilspycmd:        /'

section "Build (Release)"
must "dotnet build" dotnet build AsyncIO.slnx -c Release -v q --nologo
VERIFY=.artifacts/bin/Lab00.Verify/release/Lab00.Verify.dll

section "Lab00.Verify (managed checks: libc resolution, page size, ABI, EAGAIN, epoll, EPERM)"
dotnet "$VERIFY" || fail=1

section "strace of a child under the default seccomp profile (no extra capability)"
# Which syscalls does *this* libc issue for the epoll_wait/pipe/eventfd/timerfd wrappers on aarch64?
if strace -f -qq -e trace=/epoll,pipe,pipe2,eventfd,eventfd2,timerfd_create,open,openat -o /tmp/lab00.strace dotnet "$VERIFY" >/dev/null 2>&1; then
  echo "PASS strace -f of a child process works"
  echo "syscalls observed (name → count):"
  sed -E 's/^[0-9]+ +//; s/\(.*//' /tmp/lab00.strace | grep -E '^(epoll|pipe|eventfd|timerfd)' | sort | uniq -c | sort -rn | sed 's/^/  /'
  echo "sample lines:"
  grep -E 'epoll_(p)?wait|pipe2?\(|eventfd2?\(|timerfd_create' /tmp/lab00.strace | sed -E 's/^[0-9]+ +//' | sort -u | head -8 | sed 's/^/  /'
  echo "libc resolution probes seen by the runtime (open/openat of libc*):"
  grep -E 'openat?\(.*libc' /tmp/lab00.strace | sed -E 's/^[0-9]+ +//' | sort -u | head -8 | sed 's/^/  /'
else
  echo "FAIL strace -f of a child process"; fail=1
fi

section "Tests (ABI test must pass natively; would fail under x86-64 emulation)"
must "dotnet test" dotnet test AsyncIO.slnx -c Release --no-build --nologo -v q

section "Diagnostic IPC socket location (tool and target must share TMPDIR, uid, container)"
echo "TMPDIR=$TMPDIR uid=$(id -u)"
dotnet "$VERIFY" >/dev/null & VPID=$!
sleep 1
ls /tmp/dotnet-diagnostic-* 2>/dev/null | sed 's/^/  /' || echo "  (process exited before listing)"
wait $VPID 2>/dev/null

section "RESULT"
if [ "$fail" -eq 0 ]; then echo "LAB00 OK: native arm64, musl, tooling and ABI verified"; else echo "LAB00 FAILED: see FAIL lines above"; fi
exit $fail
