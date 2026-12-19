// Lab00 "am I native?" + libc/musl verification. Prints one `key: value` per line and
// exits non-zero on a hard failure. Everything it prints is captured into
// docs/verification/Lab00.md.
using System.Diagnostics;
using System.Runtime.InteropServices;
using LinuxInterop;

int failures = 0;
void Check(string key, bool ok, string value)
{
    Console.WriteLine($"{(ok ? "PASS" : "FAIL")} {key}: {value}");
    if (!ok) failures++;
}
void Info(string key, string value) => Console.WriteLine($"INFO {key}: {value}");

// --- 1. Am I native? ---
Check("arch", RuntimeInformation.ProcessArchitecture == Architecture.Arm64, RuntimeInformation.ProcessArchitecture.ToString());
var rid = RuntimeInformation.RuntimeIdentifier;
Check("rid", rid is "linux-musl-arm64" or "linux-arm64", $"{rid} (Alpine/musl prints linux-musl-arm64; glibc prints linux-arm64)");
Info("os", RuntimeInformation.OSDescription);
Info("framework", RuntimeInformation.FrameworkDescription);
Info("kernel", File.ReadAllText("/proc/sys/kernel/osrelease").Trim());

// --- 2. libc resolution: does [LibraryImport("libc")] bind on this libc? ---
try
{
    int pid = Libc.getpid();
    Check("libc-resolve", pid == Environment.ProcessId, $"[LibraryImport(\"libc\")] getpid()={pid} == Environment.ProcessId={Environment.ProcessId}");
}
catch (DllNotFoundException e)
{
    Check("libc-resolve", false, $"DllNotFoundException: {e.Message}");
    Console.WriteLine($"RESULT failures={failures}");
    return 1;
}
Info("libc", File.Exists("/lib/ld-musl-aarch64.so.1") ? "musl (/lib/ld-musl-aarch64.so.1)" : File.Exists("/lib/ld-linux-aarch64.so.1") ? "glibc" : "unknown");

// --- 3. Page size: runtime vs libc ---
long sc = Libc.sysconf(Libc._SC_PAGESIZE);
Check("pagesize", sc == Environment.SystemPageSize, $"sysconf(_SC_PAGESIZE)={sc} Environment.SystemPageSize={Environment.SystemPageSize}");

// --- 4. epoll_event ABI: managed vs C shim ---
unsafe
{
    int size = sizeof(EpollEvent);
    int off = (int)Marshal.OffsetOf<EpollEvent>(nameof(EpollEvent.Data));
    string shim = RunShim();
    Info("shim", shim.Replace('\n', ' ').Trim());
    bool shimOk = shim.Contains($"sizeof={size} ") && shim.Contains($"offsetof_data={off}");
    Check("epoll_event-abi", size == 16 && off == 8 && shimOk, $"managed sizeof={size} offsetof(data)={off}; shim agrees={shimOk}");
    Check("EPOLLET-bit31", Epoll.EPOLLET == 0x80000000u && shim.Contains("EPOLLET=0x80000000"), $"0x{Epoll.EPOLLET:x}");
}

// --- 5. Non-blocking pipe → EAGAIN; measure pipe capacity (never hard-code) ---
unsafe
{
    int* fds = stackalloc int[2];
    Check("pipe2", Libc.pipe2(fds, Libc.O_NONBLOCK | Libc.O_CLOEXEC) == 0, $"rd={fds[0]} wr={fds[1]}");
    byte b;
    nint r = Libc.read(fds[0], &b, 1);
    int e = Libc.Errno;
    Check("read-empty-nonblocking", r == -1 && e == Libc.EAGAIN, $"read()={r} errno={Libc.ErrnoName(e)}");

    var chunk = new byte[4096];
    long total = 0;
    fixed (byte* p = chunk)
    {
        while (true)
        {
            nint w = Libc.write(fds[1], p, (nuint)chunk.Length);
            if (w < 0) { Check("pipe-full", Libc.Errno == Libc.EAGAIN, Libc.ErrnoName(Libc.Errno)); break; }
            total += w;
        }
    }
    Info("pipe-capacity-measured", $"{total} bytes = {total / Environment.SystemPageSize} pages");
    Info("pipe-max-size-sysctl", File.ReadAllText("/proc/sys/fs/pipe-max-size").Trim());
    Libc.close(fds[0]); Libc.close(fds[1]);
}

// --- 6. eventfd, timerfd, epoll round trip (strace shows which syscalls libc issues) ---
unsafe
{
    int efd = Libc.eventfd(0, Libc.EFD_NONBLOCK | Libc.EFD_CLOEXEC);
    Check("eventfd", efd >= 0, $"fd={efd}");
    int tfd = Libc.timerfd_create(Libc.CLOCK_MONOTONIC, Libc.TFD_NONBLOCK | Libc.TFD_CLOEXEC);
    Check("timerfd_create", tfd >= 0, $"fd={tfd}");
    int ep = Libc.epoll_create1(Epoll.EPOLL_CLOEXEC);
    Check("epoll_create1", ep >= 0, $"epfd={ep}");

    var ev = new EpollEvent { Events = Epoll.EPOLLIN | Epoll.EPOLLET, Data = (ulong)efd };
    Check("epoll_ctl-add-eventfd", Libc.epoll_ctl(ep, Epoll.EPOLL_CTL_ADD, efd, &ev) == 0, Libc.ErrnoName(Libc.Errno));

    // Regular files cannot be registered: expect EPERM.
    int regular = Libc.open("/etc/hostname", Libc.O_RDONLY | Libc.O_CLOEXEC);
    var ev2 = new EpollEvent { Events = Epoll.EPOLLIN, Data = (ulong)regular };
    int rc = Libc.epoll_ctl(ep, Epoll.EPOLL_CTL_ADD, regular, &ev2);
    int perm = Libc.Errno;
    Check("epoll_ctl-regular-file-EPERM", rc == -1 && perm == Libc.EPERM, $"rc={rc} errno={Libc.ErrnoName(perm)}");
    Libc.close(regular);

    // Nothing ready yet → 0 events with timeout 0.
    var events = stackalloc EpollEvent[4];
    int n = Libc.epoll_wait(ep, events, 4, 0);
    Check("epoll_wait-empty", n == 0, $"n={n}");

    ulong one = 1;
    Libc.write(efd, (byte*)&one, 8);
    n = Libc.epoll_wait(ep, events, 4, 0);
    Check("epoll_wait-ready", n == 1 && events[0].Data == (ulong)efd && (events[0].Events & Epoll.EPOLLIN) != 0,
          $"n={n} events=0x{events[0].Events:x} data={events[0].Data}");

    Info("fdinfo-epfd", string.Join(" | ", File.ReadAllLines($"/proc/self/fdinfo/{ep}").Select(l => l.Trim())));
    Libc.close(ep); Libc.close(efd); Libc.close(tfd);
}

// --- 7. Default managed thread stack size, as the libc reports for a runtime-created thread ---
unsafe
{
    nuint stack = 0; int rc = -1;
    var t = new Thread(() =>
    {
        byte* attr = stackalloc byte[256]; // pthread_attr_t is 56 B on musl aarch64, 64 B on glibc aarch64
        rc = Libc.pthread_getattr_np(Libc.pthread_self(), attr);
        if (rc == 0) { nuint s; Libc.pthread_attr_getstacksize(attr, &s); stack = s; Libc.pthread_attr_destroy(attr); }
    });
    t.Start(); t.Join();
    Info("managed-thread-stack", rc == 0 ? $"{stack} bytes ({stack / 1024} KiB) via pthread_getattr_np" : $"pthread_getattr_np failed rc={rc}");
}

// --- 8. Scheduler/cgroup/limits context ---
Info("ProcessorCount", Environment.ProcessorCount.ToString());
Info("nproc-sysconf", Libc.sysconf(Libc._SC_NPROCESSORS_ONLN).ToString());
Info("cpu.max", File.Exists("/sys/fs/cgroup/cpu.max") ? File.ReadAllText("/sys/fs/cgroup/cpu.max").Trim() : "n/a");
Info("seccomp", File.ReadAllLines("/proc/self/status").First(l => l.StartsWith("Seccomp:")).Trim() + "  (0=none/unconfined, 2=filter/builtin profile)");
Info("epoll-max_user_watches", File.ReadAllText("/proc/sys/fs/epoll/max_user_watches").Trim());
Info("threads-now", Directory.GetDirectories("/proc/self/task").Length.ToString());
Info("thread-names", string.Join(", ", Directory.GetDirectories("/proc/self/task").Select(d => File.ReadAllText(Path.Combine(d, "comm")).Trim()).Distinct()));
Info("gc-server", System.Runtime.GCSettings.IsServerGC.ToString());

Console.WriteLine($"RESULT failures={failures}");
return failures == 0 ? 0 : 1;

static string RunShim()
{
    var path = File.Exists("/usr/local/bin/epoll_abi") ? "/usr/local/bin/epoll_abi" : "./epoll_abi";
    try
    {
        var p = Process.Start(new ProcessStartInfo(path) { RedirectStandardOutput = true })!;
        string s = p.StandardOutput.ReadToEnd(); p.WaitForExit();
        return s;
    }
    catch (Exception e) { return $"(shim not found: {e.Message})"; }
}
