// Probe for Ch09/Ch10 verification on this exact image:
//   * how many ".NET Sockets" engine threads exist (engine count formula),
//   * which thread runs a Socket.ReceiveAsync continuation (default vs DOTNET_SYSTEM_NET_SOCKETS_INLINE_COMPLETIONS=1),
//   * thread names as seen via /proc (15-char comm truncation).
// Capture-only; not course code.
using System.Net;
using System.Net.Sockets;
using System.Runtime.InteropServices;

[DllImport("libc", EntryPoint = "gettid")] static extern int gettid();

static string Comm(int tid) => File.ReadAllText($"/proc/self/task/{tid}/comm").Trim();

Console.WriteLine($"ProcessorCount={Environment.ProcessorCount} inline={Environment.GetEnvironmentVariable("DOTNET_SYSTEM_NET_SOCKETS_INLINE_COMPLETIONS") ?? "(unset)"}");
Console.WriteLine($"main tid={gettid()} comm={Comm(gettid())}");

using var listener = new Socket(AddressFamily.InterNetwork, SocketType.Stream, ProtocolType.Tcp);
listener.Bind(new IPEndPoint(IPAddress.Loopback, 0));
listener.Listen(1);
using var client = new Socket(AddressFamily.InterNetwork, SocketType.Stream, ProtocolType.Tcp);
await client.ConnectAsync(listener.LocalEndPoint!);
using var server = await listener.AcceptAsync();

var buf = new byte[16];
for (int i = 0; i < 3; i++)
{
    // Receive is posted first so it must go through the epoll path (never completes synchronously).
    var recv = server.ReceiveAsync(buf, SocketFlags.None);
    await Task.Delay(50);
    await client.SendAsync(new byte[] { 1 }, SocketFlags.None);
    int n = await recv;
    int tid = gettid();
    Console.WriteLine($"recv#{i} n={n} continuation tid={tid} comm='{Comm(tid)}' isThreadPool={Thread.CurrentThread.IsThreadPoolThread}");
}

var names = Directory.GetDirectories("/proc/self/task")
    .Select(d => File.ReadAllText(Path.Combine(d, "comm")).Trim())
    .GroupBy(x => x).OrderBy(g => g.Key)
    .Select(g => $"{g.Key} x{g.Count()}");
Console.WriteLine("threads: " + string.Join(", ", names));
Console.WriteLine($"sockets-engines={Directory.GetDirectories("/proc/self/task").Count(d => File.ReadAllText(Path.Combine(d, "comm")).Trim() == ".NET Sockets")}");

// `--hold` keeps the process alive (with one pending ReceiveAsync) so diagnostic tools can attach.
if (args.Length > 0 && args[0] == "--hold")
{
    var pending = server.ReceiveAsync(buf, SocketFlags.None);
    Console.WriteLine($"holding pid={Environment.ProcessId} with a pending ReceiveAsync; Ctrl+C to exit");
    await Task.Delay(Timeout.Infinite);
}
