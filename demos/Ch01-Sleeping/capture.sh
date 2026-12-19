#!/usr/bin/env bash
# Ch01 capture script. Run from the repository root on the host:
#   bash demos/Ch01-Sleeping/capture.sh
# Produces docs/verification/captures/Ch01.{blocked,spin,strace}.txt (ANSI and compose banner stripped).
set -euo pipefail
cd "$(dirname "$0")/../.."
out=docs/verification/captures
mkdir -p "$out"
proj=demos/Ch01-Sleeping/BlockedThread/BlockedThread.csproj
dll=.artifacts/bin/BlockedThread/release/BlockedThread.dll

clean() { sed 's/\x1b\[[0-9;]*[A-Za-z]//g' | grep -v '>>>> Executing external compose provider' | grep -v 'Container fable-dev-run-'; }

header='echo "# date: $(date -u +%Y-%m-%dT%H:%M:%SZ)"; echo "# uname -r: $(uname -r)"; echo "# uname -m: $(uname -m)"; echo "# dotnet: $(dotnet --version)"; echo "# musl: $(ls /lib/ld-musl-*.so.1)"; echo "# seccomp: $(grep Seccomp: /proc/self/status | tr -s "\t" " ")"; echo "# image digest (Dockerfile FROM): $(grep -o "sha256:[0-9a-f]*" Dockerfile | head -1)"; echo "# dotnet/runtime tag cited: v10.0.14 (Dockerfile LABEL course.runtime_tag); Linux source cited: v6.12"; echo'

# Build once (own csproj only; never the slnx).
podman compose run --rm dev bash -lc "dotnet build $proj -c Release 2>&1 | tail -3" | clean

# 1. Blocking mode, with ps -T taken from the shell while the reader is asleep.
podman compose run --rm dev bash -lc "$header; echo '\$ dotnet $dll &  # then ps -T at t0+1.2s'; dotnet $dll & pid=\$!; sleep 1.2; echo; echo '--- ps -T -o tid,comm,stat,wchan,pcpu,time -p \$pid (shell, while reader sleeps) ---'; ps -T -o tid,comm,stat,wchan:20,pcpu,time -p \$pid; echo; wait \$pid; echo \"exit=\$?\"" 2>&1 | clean > "$out/Ch01.blocked.txt"

# 2. Spin mode, same shape.
podman compose run --rm dev bash -lc "$header; echo '\$ dotnet $dll --spin &  # then ps -T at t0+1.2s'; dotnet $dll --spin & pid=\$!; sleep 1.2; echo; echo '--- ps -T -o tid,comm,stat,wchan,pcpu,time -p \$pid (shell, while reader spins) ---'; ps -T -o tid,comm,stat,wchan:20,pcpu,time -p \$pid; echo; wait \$pid; echo \"exit=\$?\"" 2>&1 | clean > "$out/Ch01.spin.txt"

# 3. strace of the blocking run: the reader's read( is unfinished until main's write(.
podman compose run --rm dev bash -lc "$header; echo '\$ strace -f -T -e trace=read,write,pipe2 -e signal=none -o /dev/stdout -- dotnet $dll'; strace -f -T -e trace=read,write,pipe2 -e signal=none -o /dev/stdout -- dotnet $dll" 2>&1 | clean > "$out/Ch01.strace.txt"

wc -l "$out"/Ch01.*.txt
