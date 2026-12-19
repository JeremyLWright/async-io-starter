// Ch00 north star. Plain System.Net.Sockets, no hand-written reactor.
//
//   N loopback TCP connections, one pending Socket.ReceiveAsync per connection, N silent
//   clients in the same process. Then: how many threads exist, what they are called, and
//   where the ".NET Sockets" thread is asleep. Re-run in Ch09 and Ch12; the capstone must
//   reproduce the same screen with the student's own reactor.
//
// usage: NorthStar [N] [--hold]
//   N        connections (default 10000; lowered automatically if RLIMIT_NOFILE is too small)
//   --hold   after printing, stay alive with all N receives pending so you can run
//            `ps -T`, `cat /proc/<pid>/fdinfo/<epfd>`, `strace -p` against it.
//            Enter on stdin or `kill -USR1 <pid>` fires the burst; SIGINT/SIGTERM exits.
using System.Diagnostics;
using System.Net;
using System.Net.Sockets;
using System.Runtime.InteropServices;

int requested = 10_000;
bool hold = false;
foreach (var a in args)
{
    if (a == "--hold") hold = true;
    else if (int.TryParse(a, out var n) && n > 0) requested = n;
    else { Console.Error.WriteLine("usage: NorthStar [N] [--hold]"); return 2; }
}

// Each connection costs two fds in this process (server side + client side). Leave headroom
// for the runtime's own fds (epoll, pipes, eventfds, the listener, stdio).
const int FdHeadroom = 128;
ulong nofile = Rlimit.Nofile();
int conns = requested;
if ((ulong)(2 * requested + FdHeadroom) > nofile)
{
    conns = (int)((nofile - FdHeadroom) / 2);
    Console.WriteLine($"RLIMIT_NOFILE soft={nofile}: {requested} conns need {2 * requested + FdHeadroom} fds; using {conns} instead");
}

Console.WriteLine($"pid={Environment.ProcessId} ProcessorCount={Environment.ProcessorCount} RLIMIT_NOFILE={nofile} conns={conns}");
Console.WriteLine("threads before sockets: " + Proc.ThreadInventory());

using var listener = new Socket(AddressFamily.InterNetwork, SocketType.Stream, ProtocolType.Tcp);
listener.Bind(new IPEndPoint(IPAddress.Loopback, 0));
listener.Listen(4096);
var endpoint = (IPEndPoint)listener.LocalEndPoint!;

int completed = 0;
var servers = new Socket[conns];
var clients = new Socket[conns];
var pending = new Task<int>[conns];
var buffers = new byte[conns][];

var sw = Stopwatch.StartNew();

// Accept side: one pending ReceiveAsync per accepted socket. The receive is posted on a
// socket that has no data, so it goes EAGAIN → enqueue → epoll registration, never the
// synchronous path.
var acceptLoop = Task.Run(async () =>
{
    for (int i = 0; i < conns; i++)
    {
        var s = await listener.AcceptAsync();
        servers[i] = s;
        buffers[i] = new byte[16];
        pending[i] = ReceiveOnce(s, buffers[i]);
    }
});

// Client side: connect in bounded batches so the listen backlog is never exceeded.
const int Batch = 256;
for (int start = 0; start < conns; start += Batch)
{
    int end = Math.Min(start + Batch, conns);
    var batch = new Task[end - start];
    for (int i = start; i < end; i++)
    {
        var c = new Socket(AddressFamily.InterNetwork, SocketType.Stream, ProtocolType.Tcp);
        clients[i] = c;
        batch[i - start] = c.ConnectAsync(endpoint);
    }
    await Task.WhenAll(batch);
}
await acceptLoop;

// Let the pool settle so the inventory shows the steady state, not the connect storm.
await Task.Delay(1500);

Console.WriteLine($"setup: {conns} connections, {conns} pending receives, {sw.ElapsedMilliseconds} ms");
Console.WriteLine($"completed so far: {Volatile.Read(ref completed)} (expect 0)");
PrintSteadyState();

if (hold)
{
    Console.WriteLine($"holding pid={Environment.ProcessId}: Enter or `kill -USR1 {Environment.ProcessId}` fires the burst; SIGINT/SIGTERM exits");
    var trigger = new TaskCompletionSource(TaskCreationOptions.RunContinuationsAsynchronously);
    using var usr1 = PosixSignalRegistration.Create((PosixSignal)10 /* SIGUSR1 */, ctx => { ctx.Cancel = true; trigger.TrySetResult(); });
    using var term = PosixSignalRegistration.Create(PosixSignal.SIGTERM, ctx => { ctx.Cancel = true; trigger.TrySetCanceled(); });
    using var intr = PosixSignalRegistration.Create(PosixSignal.SIGINT, ctx => { ctx.Cancel = true; trigger.TrySetCanceled(); });
    _ = Task.Run(() => { if (Console.ReadLine() is not null) trigger.TrySetResult(); });
    try { await trigger.Task; }
    catch (OperationCanceledException) { Console.WriteLine("exiting without burst"); return 0; }
}

// Burst: every client writes one byte; every pending receive completes.
sw.Restart();
var sends = new Task[conns];
for (int i = 0; i < conns; i++)
    sends[i] = clients[i].SendAsync(new byte[] { 1 }, SocketFlags.None);
await Task.WhenAll(sends);
await Task.WhenAll(pending);
sw.Stop();
long bytes = pending.Sum(t => (long)t.Result);
Console.WriteLine($"burst: {conns} sends, {Volatile.Read(ref completed)} receives completed, {bytes} bytes, {sw.ElapsedMilliseconds} ms");
Console.WriteLine("threads after burst: " + Proc.ThreadInventory());
Console.WriteLine($"sockets-engines={Proc.CountComm(".NET Sockets")}");
return 0;

async Task<int> ReceiveOnce(Socket s, byte[] buf)
{
    int n = await s.ReceiveAsync(buf, SocketFlags.None);
    Interlocked.Increment(ref completed);
    return n;
}

void PrintSteadyState()
{
    Console.WriteLine("threads: " + Proc.ThreadInventory());
    Console.WriteLine($"sockets-engines={Proc.CountComm(".NET Sockets")}");
    foreach (var (tid, state, wchan) in Proc.ThreadsNamed(".NET Sockets"))
        Console.WriteLine($".NET Sockets tid={tid} state={state} wchan={wchan}");
    Console.WriteLine($"open fds: {Proc.OpenFdCount()}");
    foreach (var epfd in Proc.EpollFds())
    {
        var (tfds, firstMask) = Proc.EpollRegistrations(epfd);
        Console.WriteLine($"epoll fd={epfd} registrations(tfd lines)={tfds} first events mask={firstMask}");
    }
}

static class Proc
{
    static IEnumerable<string> Tasks() => Directory.EnumerateDirectories("/proc/self/task");
    static string Read(string path) { try { return File.ReadAllText(path).Trim(); } catch { return "?"; } }

    public static string ThreadInventory() =>
        string.Join(", ", Tasks().Select(d => Read(Path.Combine(d, "comm")))
            .GroupBy(x => x).OrderBy(g => g.Key).Select(g => $"{g.Key} x{g.Count()}"))
        + $" (total {Tasks().Count()})";

    public static int CountComm(string comm) => Tasks().Count(d => Read(Path.Combine(d, "comm")) == comm);

    public static IEnumerable<(string tid, string state, string wchan)> ThreadsNamed(string comm)
    {
        foreach (var d in Tasks())
        {
            if (Read(Path.Combine(d, "comm")) != comm) continue;
            // /proc/<pid>/task/<tid>/stat: field 3 is the state letter, after the ")" that ends comm.
            var stat = Read(Path.Combine(d, "stat"));
            var state = stat[(stat.LastIndexOf(')') + 2)..].Split(' ')[0];
            yield return (Path.GetFileName(d), state, Read(Path.Combine(d, "wchan")));
        }
    }

    public static int OpenFdCount() => Directory.EnumerateFileSystemEntries("/proc/self/fd").Count();

    public static IEnumerable<int> EpollFds()
    {
        foreach (var f in Directory.EnumerateFileSystemEntries("/proc/self/fd"))
        {
            string? target;
            try { target = new FileInfo(f).LinkTarget; } catch { continue; }
            if (target == "anon_inode:[eventpoll]") yield return int.Parse(Path.GetFileName(f));
        }
    }

    public static (int tfds, string firstMask) EpollRegistrations(int epfd)
    {
        int count = 0; string mask = "-";
        foreach (var line in File.ReadLines($"/proc/self/fdinfo/{epfd}"))
        {
            if (!line.StartsWith("tfd:")) continue;
            count++;
            if (mask == "-")
            {
                var parts = line.Split(' ', StringSplitOptions.RemoveEmptyEntries);
                int ix = Array.IndexOf(parts, "events:");
                if (ix >= 0 && ix + 1 < parts.Length) mask = parts[ix + 1];
            }
        }
        return (count, mask);
    }
}

static partial class Rlimit
{
    [StructLayout(LayoutKind.Sequential)]
    struct RLimit { public ulong Cur; public ulong Max; }

    const int RLIMIT_NOFILE = 7;

    [LibraryImport("libc", SetLastError = true)]
    private static partial int getrlimit(int resource, ref RLimit rlim);

    public static ulong Nofile()
    {
        var r = new RLimit();
        return getrlimit(RLIMIT_NOFILE, ref r) == 0 ? r.Cur : 0;
    }
}
