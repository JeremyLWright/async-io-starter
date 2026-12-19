#!/usr/bin/env bash
# Ch00 north-star capture. Run INSIDE the container:
#   podman compose run --rm -T dev bash -lc 'demos/Ch00-NorthStar/capture.sh [N]'
# Writes docs/verification/captures/Ch00.northstar.txt and Ch00.strace.txt.
# Everything printed is what the presenter runs by hand in the chapter (>>> DEMO 1-3).
set -u
N="${1:-10000}"
CAP=docs/verification/captures
SCRATCH=demos/Ch00-NorthStar/.scratch
mkdir -p "$CAP" "$SCRATCH"
OUT="$CAP/Ch00.northstar.txt"
ST="$CAP/Ch00.strace.txt"
: > "$OUT"
log() { printf '%s\n' "$*" | tee -a "$OUT"; }
run() { log "\$ $*"; "$@" 2>&1 | tee -a "$OUT"; }

log "# Ch00 north star capture — $(date -u +%Y-%m-%dT%H:%MZ)"
run uname -r
run uname -m
run sh -c 'grep -E "^(Seccomp|CapEff):" /proc/self/status'
run sh -c 'dotnet --version; dotnet --list-runtimes | grep NETCore.App'
run sh -c 'ulimit -n'
run nproc
run cat /proc/sys/fs/epoll/max_user_watches

log ""
log "## build"
run dotnet build demos/Ch00-NorthStar/NorthStar/NorthStar.csproj -c Release --nologo -v q

log ""
log "## >>> DEMO 1: start with --hold (stdin closed, so only SIGUSR1 fires the burst)"
log "\$ dotnet .artifacts/bin/NorthStar/release/NorthStar.dll $N --hold </dev/null &"
dotnet .artifacts/bin/NorthStar/release/NorthStar.dll "$N" --hold </dev/null >"$SCRATCH/app.out" 2>&1 &
PID=$!
for _ in $(seq 1 120); do grep -q '^holding' "$SCRATCH/app.out" 2>/dev/null && break; sleep 0.5; done
cat "$SCRATCH/app.out" | tee -a "$OUT"
log "PID=$PID"

log ""
log "## >>> DEMO 2: the screen — threads, fds, epoll registrations, CPU"
run ps -T -o tid,comm,stat,wchan -p "$PID"
run sh -c "ls /proc/$PID/task | wc -l"
run sh -c "grep -E '^(Threads|FDSize|VmRSS|VmHWM):' /proc/$PID/status"
run sh -c "ls /proc/$PID/fd | wc -l"
EPFD=""
for f in /proc/$PID/fd/*; do
  if [ "$(readlink "$f")" = "anon_inode:[eventpoll]" ]; then EPFD=$(basename "$f"); fi
done
log "epoll fd(s): $EPFD"
run sh -c "head -6 /proc/$PID/fdinfo/$EPFD"
run sh -c "grep -c '^tfd:' /proc/$PID/fdinfo/$EPFD"
run sh -c "grep '^tfd:' /proc/$PID/fdinfo/$EPFD | awk '{print \$4}' | sort | uniq -c"
log "# CPU: utime+stime (clock ticks, 100/s) sampled 3 s apart while idle"
T0=$(awk '{print $14+$15}' /proc/$PID/stat); sleep 3; T1=$(awk '{print $14+$15}' /proc/$PID/stat)
log "ticks before=$T0 after=$T1 delta=$((T1-T0)) over 3 s"
run ps -o pid,nlwp,%cpu,rss,stat -p "$PID"

log ""
log "## >>> DEMO 3: strace the sleeping engine, then fire the burst"
log "\$ strace -f -p $PID -e trace=/epoll,recvmsg,recvfrom,sendmsg,sendto -o $ST &"
strace -f -p "$PID" -e trace=/epoll,recvmsg,recvfrom,sendmsg,sendto -o "$SCRATCH/strace.raw" 2>"$SCRATCH/strace.err" &
SPID=$!
sleep 3
log "\$ kill -USR1 $PID   # burst"
kill -USR1 "$PID"
wait "$PID"; RC=$?
log "app exit code=$RC"
sleep 1
kill "$SPID" 2>/dev/null; wait "$SPID" 2>/dev/null
log "--- app output after burst:"
sed -n '/^holding/,$p' "$SCRATCH/app.out" | tee -a "$OUT"
log "--- strace summary ($ST):"
{
  echo "# strace -f -p <pid> -e trace=/epoll,recvmsg,recvfrom,sendmsg,sendto — attached while idle, then SIGUSR1 burst"
  echo "# first 16 lines:"; head -16 "$SCRATCH/strace.raw"
  echo "# counts by syscall:"; grep -oE '\b(epoll_pwait2?|epoll_ctl|recvmsg|recvfrom|sendmsg|sendto)\(' "$SCRATCH/strace.raw" | sort | uniq -c
  echo "# epoll_pwait returns by event count (field after resumed/= ):"; grep -E 'epoll_pwait.*= [0-9]+$' "$SCRATCH/strace.raw" | sed -E 's/.*= ([0-9]+)$/\1/' | sort -n | uniq -c | sort -k2 -n | tail -15
  echo "# distinct tids seen in epoll_pwait:"; grep -E '^[0-9]+ +epoll_pwait|^[0-9]+ +<\.\.\. epoll_pwait' "$SCRATCH/strace.raw" | awk '{print $1}' | sort -u | tr '\n' ' '; echo
  echo "# distinct tids seen in recvfrom/recvmsg (the TP workers doing the I/O):"; grep -E 'recv(from|msg)\(' "$SCRATCH/strace.raw" | awk '{print $1}' | sort -u | tr '\n' ' '; echo
  echo "# distinct tids seen in sendto/sendmsg:"; grep -E 'send(to|msg)\(' "$SCRATCH/strace.raw" | awk '{print $1}' | sort -u | tr '\n' ' '; echo
  echo "# recvfrom results (EAGAIN = try-first on an empty socket; 1 = the byte):"; grep -E 'recv(from|msg)' "$SCRATCH/strace.raw" | grep -oE '= (-1 E[A-Z]+|[0-9]+)( .*)?$' | sed -E 's/^= (-1 E[A-Z]+|[0-9]+).*/\1/' | sort | uniq -c
} | tee "$ST" | tee -a "$OUT"
rm -rf "$SCRATCH"
log "# done"
