// Ch01 demo: what a "blocked" thread is, as the kernel reports it.
//
// Default mode: a dedicated thread does a *blocking* read(2) on an empty pipe. The main thread
// samples /proc/self/task/<tid>/{stat,wchan,status,schedstat} twice, 2 s apart, then writes one
// byte to wake it and samples again.
//
// --spin: the same thread busy-polls a non-blocking read (O_NONBLOCK → EAGAIN) instead, so the
// contrast is visible: state R, wchan 0, sum_exec_runtime advancing, nonvoluntary switches.
using System.Diagnostics;
using LinuxInterop;

bool spin = args.Contains("--spin");
int pipeFlags = Libc.O_CLOEXEC | (spin ? Libc.O_NONBLOCK : 0);

int rd, wr;
unsafe
{
    int* fds = stackalloc int[2];
    if (Libc.pipe2(fds, pipeFlags) != 0)
    {
        Console.Error.WriteLine($"pipe2 failed: {Libc.ErrnoName(Libc.Errno)}");
        return 2;
    }
    rd = fds[0];
    wr = fds[1];
}

int readerTid = 0;
long eagainCount = 0;
nint readResult = -2;
int readErrno = 0;
var tidPublished = new ManualResetEventSlim();
var gotByte = new ManualResetEventSlim();
int release = 0;
var readerClock = new Stopwatch();

var reader = new Thread(() =>
{
    Volatile.Write(ref readerTid, Libc.gettid());
    tidPublished.Set();
    readerClock.Start();
    unsafe
    {
        byte b;
        while (true)
        {
            nint n = Libc.read(rd, &b, 1);
            if (n == 1) { readResult = n; break; }
            int e = Libc.Errno;
            if (n == -1 && e == Libc.EAGAIN && spin) { eagainCount++; continue; }
            if (n == -1 && e == Libc.EINTR) continue;
            readResult = n; readErrno = e; break;
        }
    }
    readerClock.Stop();
    gotByte.Set();
    // Hold the thread alive (running, not sleeping) until main has taken the post-wake sample;
    // otherwise /proc/self/task/<tid> vanishes with the thread.
    var sw = new SpinWait();
    while (Volatile.Read(ref release) == 0) sw.SpinOnce(sleep1Threshold: -1);
})
{ Name = spin ? "spin-reader" : "blocked-reader", IsBackground = true };

reader.Start();
tidPublished.Wait();
int tid = Volatile.Read(ref readerTid);

Console.WriteLine($"mode: {(spin ? "spin (O_NONBLOCK busy-poll)" : "blocking read")}");
Console.WriteLine($"pid: {Environment.ProcessId}  reader tid: {tid}  thread name: {reader.Name}");
Console.WriteLine($"pipe: rd={rd} wr={wr} flags={(spin ? "O_CLOEXEC|O_NONBLOCK" : "O_CLOEXEC")}");
Console.WriteLine($"kernel: {File.ReadAllText("/proc/sys/kernel/osrelease").Trim()}");
Console.WriteLine();

// Give the reader time to enter read(2) before the first sample.
Thread.Sleep(300);
Sample(tid, "t0  (reader in read(2), pipe empty)");
Thread.Sleep(2000);
Sample(tid, "t0+2s (still waiting)");

Console.WriteLine($"--- main: write(wr, 1 byte) ---");
unsafe
{
    byte one = 1;
    nint w = Libc.write(wr, &one, 1);
    Console.WriteLine($"write returned {w}");
}
gotByte.Wait();
Console.WriteLine($"reader: read returned {readResult}{(readErrno != 0 ? " errno " + Libc.ErrnoName(readErrno) : "")} after {readerClock.ElapsedMilliseconds} ms"
    + (spin ? $"; EAGAIN count = {eagainCount:N0}" : ""));
Console.WriteLine();
Sample(tid, "after wake (reader spinning until released)");

Volatile.Write(ref release, 1);
reader.Join();
Libc.close(rd);
Libc.close(wr);
return 0;

static void Sample(int tid, string label)
{
    string dir = $"/proc/self/task/{tid}";
    string stat = File.ReadAllText($"{dir}/stat").TrimEnd();
    // Field 2 (comm) may contain spaces; fields 3.. start after the last ')'.
    string afterComm = stat[(stat.LastIndexOf(')') + 2)..];
    string state = afterComm.Split(' ')[0];
    string wchan = File.ReadAllText($"{dir}/wchan").Trim();
    string[] status = File.ReadAllLines($"{dir}/status");
    string Line(string key) => status.FirstOrDefault(l => l.StartsWith(key, StringComparison.Ordinal)) ?? $"{key} <missing>";
    string schedstat = File.ReadAllText($"{dir}/schedstat").Trim();
    string[] ss = schedstat.Split(' ');
    string execMs = ss.Length >= 1 && long.TryParse(ss[0], out long ns) ? $"{ns / 1_000_000.0:F3} ms on-CPU" : "?";

    Console.WriteLine($"=== {label} ===");
    Console.WriteLine($"{dir}/stat field 3 (state):      {state}");
    Console.WriteLine($"{dir}/wchan:                     {(wchan.Length == 0 ? "<empty>" : wchan)}");
    Console.WriteLine($"{dir}/status  {Line("State:")}");
    Console.WriteLine($"{dir}/status  {Line("voluntary_ctxt_switches:")}");
    Console.WriteLine($"{dir}/status  {Line("nonvoluntary_ctxt_switches:")}");
    Console.WriteLine($"{dir}/schedstat:                 {schedstat}   (sum_exec_runtime run_delay pcount; {execMs})");
    Console.WriteLine();
}
