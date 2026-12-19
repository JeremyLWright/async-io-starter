using System.Runtime.InteropServices;

namespace LinuxInterop;

/// <summary>
/// Thin, blittable P/Invoke surface over libc. Rules (see docs/environment.md):
/// <list type="bullet">
/// <item><c>[LibraryImport("libc", SetLastError = true)]</c> everywhere; errno via <see cref="Marshal.GetLastPInvokeError"/>.</item>
/// <item><c>size_t</c> → <c>nuint</c>, <c>ssize_t</c> → <c>nint</c>.</item>
/// <item>No variadic <c>fcntl</c>: descriptors are created non-blocking (<c>pipe2</c>, <c>EFD_NONBLOCK</c>, <c>TFD_NONBLOCK</c>, <c>SOCK_NONBLOCK</c>).</item>
/// <item>Pointers, not arrays, so the caller controls pinning (<c>fixed</c> for exactly one call).</item>
/// </list>
/// On Alpine, "libc" resolves to musl (<c>/lib/ld-musl-aarch64.so.1</c>); Lab00 verifies this.
/// </summary>
public static unsafe partial class Libc
{
    private const string Lib = "libc";

    // ---- errno values (asm-generic, identical on arm64 and x86-64) ----
    public const int EPERM = 1;
    public const int EINTR = 4;
    public const int EBADF = 9;
    public const int EAGAIN = 11;        // == EWOULDBLOCK on Linux
    public const int EWOULDBLOCK = EAGAIN;
    public const int EEXIST = 17;
    public const int EINVAL = 22;
    public const int EPIPE = 32;

    // ---- open/pipe flags (asm-generic) ----
    public const int O_NONBLOCK = 0x800;
    public const int O_CLOEXEC = 0x80000;
    public const int O_RDONLY = 0;

    public const int EFD_NONBLOCK = O_NONBLOCK;
    public const int EFD_CLOEXEC = O_CLOEXEC;
    public const int EFD_SEMAPHORE = 1;

    public const int TFD_NONBLOCK = O_NONBLOCK;
    public const int TFD_CLOEXEC = O_CLOEXEC;
    public const int CLOCK_MONOTONIC = 1;

    public const int AF_UNIX = 1;
    public const int SOCK_STREAM = 1;
    public const int SOCK_NONBLOCK = O_NONBLOCK;
    public const int SOCK_CLOEXEC = O_CLOEXEC;

    public const int _SC_PAGESIZE = 30;
    public const int _SC_NPROCESSORS_ONLN = 84;

    [LibraryImport(Lib, SetLastError = true)]
    public static partial nint read(int fd, byte* buf, nuint count);

    [LibraryImport(Lib, SetLastError = true)]
    public static partial nint write(int fd, byte* buf, nuint count);

    [LibraryImport(Lib, SetLastError = true)]
    public static partial int close(int fd);

    [LibraryImport(Lib, SetLastError = true)]
    public static partial int pipe2(int* fds, int flags);

    [LibraryImport(Lib, SetLastError = true)]
    public static partial int eventfd(uint initval, int flags);

    [LibraryImport(Lib, SetLastError = true)]
    public static partial int timerfd_create(int clockid, int flags);

    [LibraryImport(Lib, SetLastError = true)]
    public static partial int socketpair(int domain, int type, int protocol, int* sv);

    [LibraryImport(Lib, SetLastError = true)]
    public static partial int epoll_create1(int flags);

    [LibraryImport(Lib, SetLastError = true)]
    public static partial int epoll_ctl(int epfd, int op, int fd, EpollEvent* ev);

    /// <summary>libc wrapper; on aarch64 there is no epoll_wait syscall, so libc issues epoll_pwait.</summary>
    [LibraryImport(Lib, SetLastError = true)]
    public static partial int epoll_wait(int epfd, EpollEvent* events, int maxevents, int timeout);

    [LibraryImport(Lib, SetLastError = true)]
    public static partial long sysconf(int name);

    [LibraryImport(Lib, SetLastError = true)]
    public static partial int getpid();

    [LibraryImport(Lib, SetLastError = true)]
    public static partial int gettid();

    [LibraryImport(Lib, SetLastError = true, StringMarshalling = StringMarshalling.Utf8)]
    public static partial int open(string path, int flags);

    // ---- pthread (same libc on Linux) — used only to measure the default thread stack ----
    [LibraryImport(Lib)]
    public static partial nint pthread_self();

    [LibraryImport(Lib)]
    public static partial int pthread_getattr_np(nint thread, byte* attr);

    [LibraryImport(Lib)]
    public static partial int pthread_attr_getstacksize(byte* attr, nuint* size);

    [LibraryImport(Lib)]
    public static partial int pthread_attr_destroy(byte* attr);

    public static int Errno => Marshal.GetLastPInvokeError();

    public static string ErrnoName(int e) => e switch
    {
        EPERM => "EPERM", EINTR => "EINTR", EBADF => "EBADF", EAGAIN => "EAGAIN",
        EEXIST => "EEXIST", EINVAL => "EINVAL", EPIPE => "EPIPE", _ => $"errno {e}"
    };
}
