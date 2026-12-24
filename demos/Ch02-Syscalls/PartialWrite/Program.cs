// Ch02 demo 2: what one write(2) call actually does to a non-blocking pipe.
//   1. write 1 MiB into an empty pipe → the kernel accepts the capacity (65536 here) and returns that count
//   2. write again → -1 / EAGAIN (nothing fitted this time)
//   3. F_GETPIPE_SZ agrees with what we measured; capacity / page size = slots in the ring
//   4. F_SETPIPE_SZ to pipe-max-size, drain, write 1 MiB again → all of it fits
// Every number is read from the kernel; none is a constant (caveat #14).
using LinuxInterop;

unsafe
{
    int* fds = stackalloc int[2];
    if (Libc.pipe2(fds, Libc.O_CLOEXEC | Libc.O_NONBLOCK) != 0) { Console.WriteLine($"pipe2: {Libc.ErrnoName(Libc.Errno)}"); return 1; }
    int rd = fds[0], wr = fds[1];

    long page = Libc.sysconf(Libc._SC_PAGESIZE);
    var payload = new byte[1 << 20];
    var sink = new byte[1 << 20];
    Console.WriteLine($"page size {page}  pipe-max-size {File.ReadAllText("/proc/sys/fs/pipe-max-size").Trim()}  F_GETPIPE_SZ {Libc.fcntl(wr, Libc.F_GETPIPE_SZ, 0)}");

    nint Write() { fixed (byte* p = payload) return Libc.write(wr, p, (nuint)payload.Length); }
    long Drain()
    {
        long total = 0;
        fixed (byte* s = sink)
            while (true)
            {
                nint n = Libc.read(rd, s, (nuint)sink.Length);
                if (n > 0) { total += n; continue; }
                if (n == -1 && Libc.Errno == Libc.EAGAIN) return total;
                if (n == -1 && Libc.Errno == Libc.EINTR) continue;
                throw new IOException($"read()={n} {Libc.ErrnoName(Libc.Errno)}");
            }
    }
    void Show(string label, nint r)
    {
        int e = r < 0 ? Libc.Errno : 0;
        Console.WriteLine(r >= 0 ? $"{label}: write(1 MiB) = {r} B = {r / page} pages" : $"{label}: write(1 MiB) = -1 errno={Libc.ErrnoName(e)}");
    }

    Show("1 empty pipe        ", Write());
    Show("2 full pipe         ", Write());
    Console.WriteLine($"3 drained {Drain()} B; F_GETPIPE_SZ = {Libc.fcntl(wr, Libc.F_GETPIPE_SZ, 0)}");

    int max = int.Parse(File.ReadAllText("/proc/sys/fs/pipe-max-size").Trim());
    int set = Libc.fcntl(wr, Libc.F_SETPIPE_SZ, max);
    Console.WriteLine(set >= 0 ? $"4 F_SETPIPE_SZ({max}) -> {set} B = {set / page} pages" : $"4 F_SETPIPE_SZ({max}) failed: {Libc.ErrnoName(Libc.Errno)}");
    Show("5 resized, empty    ", Write());
    Console.WriteLine($"6 drained {Drain()} B");

    Libc.close(rd); Libc.close(wr);
}
return 0;
