// Lab01 experiments. The two that matter for Ch02 are `blocking` and `nonblocking`; run each under
//   strace -c -f -e trace=read -- dotnet <Lab01.dll> <mode>
// from the README so the syscall count comes from the kernel's instrument, not from this program.
// `measure` exercises your SyscallIo implementation; `fds` prints the fd table.
using System.Diagnostics;
using Lab01;
using LinuxInterop;

string mode = args.Length > 0 ? args[0] : "help";
int delayMs = args.Length > 1 && int.TryParse(args[1], out var d) ? d : 2000;

switch (mode)
{
    case "blocking": return Experiment(nonBlocking: false, delayMs);
    case "nonblocking": return Experiment(nonBlocking: true, delayMs);
    case "measure": return Measure();
    case "fds": return Fds();
    default:
        Console.WriteLine("usage: Lab01 blocking|nonblocking [delayMs] | measure | fds");
        return 2;
}

// One reader thread (this one), one writer thread that sleeps `delayMs` then writes one byte.
// Blocking: read() parks us on pipe->rd_wait (fs/pipe.c:390) — one syscall, zero CPU.
// Non-blocking: read() returns -1/EAGAIN (fs/pipe.c:356-358) and we call again — N syscalls, one core.
static unsafe int Experiment(bool nonBlocking, int delayMs)
{
    using var pipe = Pipe.Create(nonBlocking);
    int readerTid = Libc.gettid();
    Console.WriteLine($"mode={(nonBlocking ? "O_NONBLOCK" : "blocking")} pid={Environment.ProcessId} reader-tid={readerTid} {Fd.Describe(pipe.ReadEnd)}");

    var observed = "";
    var writer = new Thread(() =>
    {
        Thread.Sleep(delayMs);
        // Look at the reader from the outside before waking it: scheduler state and wait channel.
        string stat = File.ReadAllText($"/proc/self/task/{readerTid}/stat");
        string state = stat[(stat.LastIndexOf(')') + 2)..].Split(' ')[0];
        string wchan = File.Exists($"/proc/self/task/{readerTid}/wchan") ? File.ReadAllText($"/proc/self/task/{readerTid}/wchan").Trim() : "n/a";
        observed = $"reader state={state} wchan={(wchan.Length == 0 ? "0" : wchan)}";
        byte one = 1;
        Libc.write(pipe.WriteEnd, &one, 1);
    }) { IsBackground = true, Name = "writer" };

    var cpuBefore = Process.GetCurrentProcess().TotalProcessorTime;
    var sw = Stopwatch.StartNew();
    writer.Start();

    long calls = 0, eagain = 0;
    byte b;
    while (true)
    {
        calls++;
        nint r = Libc.read(pipe.ReadEnd, &b, 1);
        if (r == 1) break;
        int e = Libc.Errno;
        if (r == -1 && e == Libc.EAGAIN) { eagain++; continue; }
        if (r == -1 && e == Libc.EINTR) continue;
        Console.WriteLine($"unexpected read()={r} errno={Libc.ErrnoName(e)}");
        return 1;
    }
    sw.Stop();
    var cpu = Process.GetCurrentProcess().TotalProcessorTime - cpuBefore;
    writer.Join();

    Console.WriteLine(observed);
    Console.WriteLine($"read calls={calls:N0} EAGAIN={eagain:N0} wall={sw.Elapsed.TotalMilliseconds:F0} ms cpu={cpu.TotalMilliseconds:F0} ms ({cpu.TotalMilliseconds / sw.Elapsed.TotalMilliseconds * 100:F0} % of one core)");
    return 0;
}

static unsafe int Measure()
{
    try
    {
        int page = SyscallIo.PageSize();
        Console.WriteLine($"page size: {page} (Environment.SystemPageSize={Environment.SystemPageSize})");

        using var p = Pipe.Create(nonBlocking: true);
        long measured = SyscallIo.MeasurePipeCapacity(p.WriteEnd);
        long reported = Fd.ReportedPipeCapacity(p.WriteEnd);
        Console.WriteLine($"pipe capacity: measured={measured} B = {measured / page} pages; F_GETPIPE_SZ={reported}; /proc/sys/fs/pipe-max-size={File.ReadAllText("/proc/sys/fs/pipe-max-size").Trim()}");

        // Drain, then push 1 MiB through with WriteAll; the wait callback drains the read end.
        var sink = new byte[measured];
        SyscallIo.ReadExactly(p.ReadEnd, sink);
        var payload = new byte[1 << 20];
        Random.Shared.NextBytes(payload);
        var received = new MemoryStream();
        var scratch = new byte[page];
        int waits = 0;
        int writes = SyscallIo.WriteAll(p.WriteEnd, payload, waitForWritable: () =>
        {
            waits++;
            Drain(p.ReadEnd, scratch, received);
        });
        Drain(p.ReadEnd, scratch, received);
        bool same = received.ToArray().AsSpan().SequenceEqual(payload);
        Console.WriteLine($"WriteAll(1 MiB): write calls={writes} waits={waits} received={received.Length} identical={same}");
        return same && measured == reported ? 0 : 1;
    }
    catch (NotImplementedException e)
    {
        Console.WriteLine($"TODO not implemented: {e.Message}");
        return 3;
    }

    static void Drain(int rd, byte[] scratch, MemoryStream into)
    {
        fixed (byte* s = scratch)
        {
            while (true)
            {
                nint n = Libc.read(rd, s, (nuint)scratch.Length);
                if (n > 0) { into.Write(scratch, 0, (int)n); continue; }
                if (n == -1 && Libc.Errno == Libc.EAGAIN) return;
                if (n == -1 && Libc.Errno == Libc.EINTR) continue;
                throw new IOException($"drain read()={n} errno={Libc.ErrnoName(Libc.Errno)}");
            }
        }
    }
}

// The fd table is per process; /proc/self/fd/<n> is a symlink to the kernel object, fdinfo shows flags in octal.
static int Fds()
{
    using var blocking = Pipe.Create(nonBlocking: false);
    using var nonBlocking = Pipe.Create(nonBlocking: true);
    Console.WriteLine($"pid={Environment.ProcessId}  O_NONBLOCK=0{Convert.ToString(Libc.O_NONBLOCK, 8)} O_CLOEXEC=0{Convert.ToString(Libc.O_CLOEXEC, 8)} (octal, as fdinfo prints them)");
    foreach (int fd in new[] { 0, 1, 2, blocking.ReadEnd, blocking.WriteEnd, nonBlocking.ReadEnd, nonBlocking.WriteEnd })
        Console.WriteLine("  " + Fd.Describe(fd));
    Console.WriteLine($"open fds now: {Directory.GetFiles("/proc/self/fd").Length}");
    return 0;
}
