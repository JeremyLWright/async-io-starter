using System.Runtime.InteropServices;

namespace LinuxInterop;

/// <summary>
/// Additions for Ch05 / Lab03 (epoll, timerfd, signal-interrupted waits). Same rules as <c>Libc.cs</c>:
/// <c>[LibraryImport("libc", SetLastError = true)]</c>, <c>nint</c>/<c>nuint</c> for <c>ssize_t</c>/<c>size_t</c>,
/// pointers rather than arrays so the caller pins for exactly one call.
/// </summary>
public static unsafe partial class Libc
{
    // ---- errno values not already in Libc.cs (asm-generic) ----
    public const int ENOENT = 2;
    public const int ENOMEM = 12;
    public const int EFAULT = 14;
    public const int ENOSPC = 28;
    public const int ELOOP = 40;

    // ---- signals (asm-generic numbering; identical on arm64 and x86-64) ----
    public const int SIGCONT = 18;
    public const int SIGWINCH = 28;

    public const int TFD_TIMER_ABSTIME = 1;

    /// <summary>
    /// <c>struct timespec</c> as musl defines it on a 64-bit target: <c>time_t</c> and <c>long</c> are both 8 bytes.
    /// Kernel side it is <c>struct __kernel_timespec</c> (<c>include/uapi/linux/time_types.h:7-10</c>).
    /// </summary>
    [StructLayout(LayoutKind.Sequential)]
    public struct TimeSpec
    {
        public long Sec;
        public long NSec;

        public static TimeSpec FromTimeSpan(TimeSpan t)
        {
            long ticks = t.Ticks;
            return new TimeSpec { Sec = ticks / TimeSpan.TicksPerSecond, NSec = (ticks % TimeSpan.TicksPerSecond) * 100 };
        }

        public TimeSpan ToTimeSpan() => TimeSpan.FromTicks(Sec * TimeSpan.TicksPerSecond + NSec / 100);
    }

    /// <summary>
    /// <c>struct itimerspec</c>: <c>it_interval</c> first, then <c>it_value</c>
    /// (<c>include/uapi/linux/time_types.h:12-15</c>). 32 bytes on arm64.
    /// </summary>
    [StructLayout(LayoutKind.Sequential)]
    public struct ITimerSpec
    {
        public TimeSpec Interval;
        public TimeSpec Value;
    }

    [LibraryImport(Lib, SetLastError = true)]
    public static partial int timerfd_settime(int fd, int flags, ITimerSpec* newValue, ITimerSpec* oldValue);

    [LibraryImport(Lib, SetLastError = true)]
    public static partial int timerfd_gettime(int fd, ITimerSpec* currentValue);

    /// <summary>
    /// The syscall musl actually issues for <c>epoll_wait</c> on aarch64 (<c>src/linux/epoll.c:26-38</c>);
    /// exposed so a demo can show that the two entry points are the same thing. <paramref name="sigmask"/> may be null.
    /// </summary>
    [LibraryImport(Lib, SetLastError = true)]
    public static partial int epoll_pwait(int epfd, EpollEvent* events, int maxevents, int timeout, void* sigmask);

    /// <summary>Duplicates an fd. Used to show that epoll tracks <c>(file, fd)</c>, not the fd number (caveat #9).</summary>
    [LibraryImport(Lib, SetLastError = true)]
    public static partial int dup(int oldfd);

    /// <summary>
    /// Delivers a signal to one specific thread. A thread blocked in <c>epoll_pwait</c> returns <c>EINTR</c>
    /// when a handled signal arrives on it; this is how the lab makes <c>EINTR</c> deterministic.
    /// </summary>
    [LibraryImport(Lib)]
    public static partial int pthread_kill(nint thread, int sig);

    public static string ErrnoNameEx(int e) => e switch
    {
        ENOENT => "ENOENT", ENOMEM => "ENOMEM", EFAULT => "EFAULT", ENOSPC => "ENOSPC", ELOOP => "ELOOP",
        _ => ErrnoName(e)
    };
}
