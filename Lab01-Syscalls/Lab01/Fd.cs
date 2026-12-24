using LinuxInterop;

namespace Lab01;

/// <summary>
/// Given code (not a TODO): a pipe created with <c>pipe2</c>, and small helpers that read the
/// kernel's view of a descriptor. Everything here is one syscall or one /proc read; the lab's
/// work is in <see cref="SyscallIo"/>.
/// </summary>
public readonly unsafe struct Pipe : IDisposable
{
    public int ReadEnd { get; }
    public int WriteEnd { get; }

    private Pipe(int rd, int wr) { ReadEnd = rd; WriteEnd = wr; }

    /// <summary>
    /// <c>pipe2(fds, O_CLOEXEC | (nonBlocking ? O_NONBLOCK : 0))</c>. The flag is set at creation,
    /// so no <c>fcntl(F_SETFL)</c> is needed; both ends get their own open file description and
    /// both carry the flag (fs/pipe.c:939, :950 at v6.12).
    /// </summary>
    public static Pipe Create(bool nonBlocking)
    {
        int* fds = stackalloc int[2];
        int flags = Libc.O_CLOEXEC | (nonBlocking ? Libc.O_NONBLOCK : 0);
        if (Libc.pipe2(fds, flags) != 0)
            throw new IOException($"pipe2 failed: {Libc.ErrnoName(Libc.Errno)}");
        return new Pipe(fds[0], fds[1]);
    }

    public void Dispose()
    {
        Libc.close(ReadEnd);
        Libc.close(WriteEnd);
    }
}

public static class Fd
{
    /// <summary><c>fcntl(fd, F_GETFL)</c>: the open file description's status flags.</summary>
    public static int StatusFlags(int fd)
    {
        int flags = Libc.fcntl(fd, Libc.F_GETFL, 0);
        if (flags < 0) throw new IOException($"fcntl(F_GETFL) failed: {Libc.ErrnoName(Libc.Errno)}");
        return flags;
    }

    public static bool IsNonBlocking(int fd) => (StatusFlags(fd) & Libc.O_NONBLOCK) != 0;

    /// <summary>What the kernel says the pipe can hold: <c>pipe->max_usage * PAGE_SIZE</c> (fs/pipe.c:1412-1413).</summary>
    public static long ReportedPipeCapacity(int pipeFd)
    {
        int size = Libc.fcntl(pipeFd, Libc.F_GETPIPE_SZ, 0);
        if (size < 0) throw new IOException($"fcntl(F_GETPIPE_SZ) failed: {Libc.ErrnoName(Libc.Errno)}");
        return size;
    }

    /// <summary>Ask the kernel to resize the pipe ring; rounded up to a power-of-two page count (fs/pipe.c:1335-1345).</summary>
    public static long SetPipeCapacity(int pipeFd, int bytes)
    {
        int size = Libc.fcntl(pipeFd, Libc.F_SETPIPE_SZ, bytes);
        if (size < 0) throw new IOException($"fcntl(F_SETPIPE_SZ, {bytes}) failed: {Libc.ErrnoName(Libc.Errno)}");
        return size;
    }

    /// <summary>The fd table entry as /proc shows it: the symlink target plus the fdinfo lines.</summary>
    public static string Describe(int fd)
    {
        string target;
        try { target = new FileInfo($"/proc/self/fd/{fd}").LinkTarget ?? "?"; }
        catch (IOException) { target = "?"; }
        string info = string.Join(" ", File.ReadAllLines($"/proc/self/fdinfo/{fd}").Select(l => l.Replace('\t', ' ').Trim()));
        return $"fd {fd} -> {target}  [{info}]";
    }
}
