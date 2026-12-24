// Ch02 north star. Two programs in one: `blocking` parks the reader in the kernel for one syscall;
// `nonblocking` asks the kernel the same question in a loop and gets EAGAIN every time until the
// writer wakes up. Run both under `strace -c -f -e trace=read` to let the kernel count.
//
//   dotnet EagainLoop.dll blocking|nonblocking [delayMs=2000]
using System.Diagnostics;
using LinuxInterop;

bool nonBlocking = args.Length > 0 && args[0] == "nonblocking";
if (args.Length == 0 || (args[0] != "blocking" && args[0] != "nonblocking"))
{
    Console.WriteLine("usage: EagainLoop blocking|nonblocking [delayMs]");
    return 2;
}
int delayMs = args.Length > 1 ? int.Parse(args[1]) : 2000;

unsafe
{
    int* fds = stackalloc int[2];
    // The flag is decided at creation: no variadic fcntl(F_SETFL) from managed code (clr-abi.md:82-84).
    if (Libc.pipe2(fds, Libc.O_CLOEXEC | (nonBlocking ? Libc.O_NONBLOCK : 0)) != 0)
    { Console.WriteLine($"pipe2: {Libc.ErrnoName(Libc.Errno)}"); return 1; }
    int rd = fds[0], wr = fds[1];
    int readerTid = Libc.gettid();

    string fdinfo = string.Join(" ", File.ReadAllLines($"/proc/self/fdinfo/{rd}").Select(l => l.Replace('\t', ' ').Trim()));
    Console.WriteLine($"{(nonBlocking ? "O_NONBLOCK" : "blocking  ")} pid={Environment.ProcessId} tid={readerTid} fd {rd} -> {new FileInfo($"/proc/self/fd/{rd}").LinkTarget}  [{fdinfo}]");

    string seen = "";
    var writer = new Thread(() =>
    {
        Thread.Sleep(delayMs);
        string stat = File.ReadAllText($"/proc/self/task/{readerTid}/stat");
        string state = stat[(stat.LastIndexOf(')') + 2)..].Split(' ')[0];   // field 3: R running, S sleeping
        string wchan = File.ReadAllText($"/proc/self/task/{readerTid}/wchan").Trim();
        seen = $"while waiting: reader state={state} wchan={(wchan.Length == 0 ? "0" : wchan)}";
        byte one = 1;
        Libc.write(wr, &one, 1);
    }) { IsBackground = true };

    var cpu0 = Process.GetCurrentProcess().TotalProcessorTime;
    var sw = Stopwatch.StartNew();
    writer.Start();

    long calls = 0, eagain = 0;
    byte b;
    while (true)
    {
        calls++;
        nint r = Libc.read(rd, &b, 1);          // blocking: 1 call, asleep on pipe->rd_wait. non-blocking: -1/EAGAIN, again.
        if (r == 1) break;
        int e = Libc.Errno;
        if (r == -1 && (e == Libc.EAGAIN || e == Libc.EINTR)) { if (e == Libc.EAGAIN) eagain++; continue; }
        Console.WriteLine($"read()={r} errno={Libc.ErrnoName(e)}"); return 1;
    }
    sw.Stop();
    var cpu = Process.GetCurrentProcess().TotalProcessorTime - cpu0;
    writer.Join();

    Console.WriteLine(seen);
    Console.WriteLine($"read() calls={calls:N0}  EAGAIN={eagain:N0}  wall={sw.ElapsedMilliseconds} ms  cpu={cpu.TotalMilliseconds:F0} ms  ≈ {cpu.TotalMilliseconds / sw.ElapsedMilliseconds * 100:F0} % of one core");
    Libc.close(rd); Libc.close(wr);
}
return 0;
