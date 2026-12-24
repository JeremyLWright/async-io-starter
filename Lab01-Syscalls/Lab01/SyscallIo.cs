using LinuxInterop;

namespace Lab01;

/// <summary>
/// Lab01: the syscall boundary from the caller's side. Four methods, each a TODO.
/// <para>
/// Contract you are implementing against (Ch02, diagram D2):
/// <c>read(fd, buf, n)</c> returns <c>1..n</c> bytes (fewer than asked is normal), <c>0</c> at EOF,
/// or <c>-1</c> with <c>errno</c>. <c>write(fd, buf, n)</c> returns <c>1..n</c> bytes accepted or <c>-1</c>.
/// <c>errno == EAGAIN</c> means "I would have slept" and only happens on an <c>O_NONBLOCK</c> descriptor;
/// <c>errno == EINTR</c> means a signal interrupted the call before it transferred anything: retry.
/// The buffer is borrowed for exactly one call: pin with <c>fixed</c> around the P/Invoke and nothing else
/// (caveat #52).
/// </para>
/// </summary>
public static unsafe class SyscallIo
{
    /// <summary>
    /// The kernel's page size for this process, via <c>sysconf(_SC_PAGESIZE)</c>.
    /// Do not hard-code 4096 (caveat #14): some arm64 kernels use 16 KiB or 64 KiB pages.
    /// </summary>
    public static int PageSize()
    {
        // TODO: call Libc.sysconf(Libc._SC_PAGESIZE); throw IOException if it returns -1.
        throw new NotImplementedException("Lab01: PageSize");
    }

    /// <summary>
    /// Fill <paramref name="buffer"/> completely from <paramref name="fd"/>.
    /// <list type="bullet">
    /// <item>A short read is normal: loop until the span is full.</item>
    /// <item><c>0</c> before the span is full → <see cref="EndOfStreamException"/>.</item>
    /// <item><c>EINTR</c> → retry the same read.</item>
    /// <item><c>EAGAIN</c> (non-blocking fd, nothing to read): call <paramref name="waitForReadable"/>
    ///   and retry; if it is <c>null</c>, throw <see cref="IOException"/> — the caller promised a blocking fd.</item>
    /// <item>Any other errno → <see cref="IOException"/> naming it (<c>Libc.ErrnoName</c>).</item>
    /// </list>
    /// </summary>
    /// <returns>The number of <c>read(2)</c> calls issued, including those that returned <c>EAGAIN</c> or <c>EINTR</c>.</returns>
    public static int ReadExactly(int fd, Span<byte> buffer, Action? waitForReadable = null)
    {
        // TODO: loop { fixed (byte* p = remaining) r = Libc.read(fd, p, (nuint)remaining.Length); }
        //       Read Libc.Errno immediately after a -1 result, before any other call that might clobber it.
        throw new NotImplementedException("Lab01: ReadExactly");
    }

    /// <summary>
    /// Write all of <paramref name="data"/> to <paramref name="fd"/>.
    /// <list type="bullet">
    /// <item>A short write is normal on a pipe that is nearly full: advance by the count returned and continue.</item>
    /// <item><c>EINTR</c> → retry.</item>
    /// <item><c>EAGAIN</c> (non-blocking fd, no room at all): call <paramref name="waitForWritable"/> and retry;
    ///   if it is <c>null</c>, throw <see cref="IOException"/>.</item>
    /// <item><c>EPIPE</c> (reader gone) and any other errno → <see cref="IOException"/>.</item>
    /// </list>
    /// </summary>
    /// <returns>The number of <c>write(2)</c> calls issued, including those that returned <c>EAGAIN</c> or <c>EINTR</c>.</returns>
    public static int WriteAll(int fd, ReadOnlySpan<byte> data, Action? waitForWritable = null)
    {
        // TODO: same shape as ReadExactly. Note that `write` of N bytes into a pipe with room for M < N
        //       bytes returns M (fs/pipe.c:557-561: EAGAIN only `if (!ret)`), not EAGAIN.
        throw new NotImplementedException("Lab01: WriteAll");
    }

    /// <summary>
    /// Measure how many bytes an empty pipe accepts before <c>write</c> returns <c>EAGAIN</c>.
    /// <paramref name="writeFd"/> must be the write end of an <em>empty</em> pipe opened <c>O_NONBLOCK</c>;
    /// throw <see cref="ArgumentException"/> if <c>Fd.IsNonBlocking(writeFd)</c> is false (a blocking fd
    /// would park this thread on <c>pipe->wr_wait</c> forever). On return the pipe is full; the caller drains or closes it.
    /// </summary>
    /// <returns>Bytes accepted. Expected to equal <c>Fd.ReportedPipeCapacity(writeFd)</c> and to be a multiple of <see cref="PageSize"/>.</returns>
    public static long MeasurePipeCapacity(int writeFd)
    {
        // TODO: write page-sized chunks (any content) until Libc.write returns -1 with errno EAGAIN; sum the counts.
        //       A partial count just before EAGAIN is possible and must be included.
        throw new NotImplementedException("Lab01: MeasurePipeCapacity");
    }
}
