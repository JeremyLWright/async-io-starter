using System.Runtime.InteropServices;

namespace LinuxInterop;

/// <summary>
/// Additions for Ch10 / Lab06 (a TCP echo service on the reactor): the BSD-socket calls the reactor stack had no
/// need for until now. Same rules as <c>Libc.cs</c>: <c>[LibraryImport("libc", SetLastError = true)]</c>, <c>nint</c>/<c>nuint</c>
/// for <c>ssize_t</c>/<c>size_t</c>, pointers so the caller pins for exactly one call (caveat #52).
/// </summary>
public static unsafe partial class Libc
{
    public const int ECONNABORTED = 103;
    public const int ECONNRESET = 104;
    public const int EMFILE = 24;
    public const int EINPROGRESS = 115;
    public const int ENOTCONN = 107;

    public const int AF_INET = 2;
    public const int SOL_SOCKET = 1;
    public const int SO_REUSEADDR = 2;
    public const int SO_SNDBUF = 7;
    public const int SO_RCVBUF = 8;
    public const int IPPROTO_TCP = 6;
    public const int TCP_NODELAY = 1;

    /// <summary>Do not raise <c>SIGPIPE</c>; fail with <c>EPIPE</c> instead. Required: a .NET process must never receive it.</summary>
    public const int MSG_NOSIGNAL = 0x4000;

    public const int SHUT_RD = 0;
    public const int SHUT_WR = 1;
    public const int SHUT_RDWR = 2;

    public const short POLLIN = 0x001;
    public const short POLLOUT = 0x004;
    public const short POLLERR = 0x008;
    public const short POLLHUP = 0x010;

    /// <summary><c>struct sockaddr_in</c> (16 bytes): family, port and address in network byte order.</summary>
    [StructLayout(LayoutKind.Sequential)]
    public struct SockAddrIn
    {
        public ushort Family;
        public ushort PortBigEndian;
        public uint AddrBigEndian;
        public ulong Zero;

        public static SockAddrIn Loopback(int port) => new()
        {
            Family = AF_INET,
            PortBigEndian = (ushort)(((port & 0xFF) << 8) | ((port >> 8) & 0xFF)),
            AddrBigEndian = 0x0100007F,   // 127.0.0.1 as the four bytes 7F 00 00 01 on a little-endian host
        };

        public readonly int Port => ((PortBigEndian & 0xFF) << 8) | (PortBigEndian >> 8);
    }

    /// <summary><c>struct pollfd</c>.</summary>
    [StructLayout(LayoutKind.Sequential)]
    public struct PollFd
    {
        public int Fd;
        public short Events;
        public short Revents;
    }

    [LibraryImport("libc", SetLastError = true)]
    public static partial int socket(int domain, int type, int protocol);

    [LibraryImport("libc", SetLastError = true)]
    public static partial int bind(int fd, SockAddrIn* addr, uint len);

    [LibraryImport("libc", SetLastError = true)]
    public static partial int listen(int fd, int backlog);

    [LibraryImport("libc", SetLastError = true)]
    public static partial int accept4(int fd, void* addr, uint* len, int flags);

    [LibraryImport("libc", SetLastError = true)]
    public static partial int connect(int fd, SockAddrIn* addr, uint len);

    [LibraryImport("libc", SetLastError = true)]
    public static partial int getsockname(int fd, SockAddrIn* addr, uint* len);

    [LibraryImport("libc", SetLastError = true)]
    public static partial int setsockopt(int fd, int level, int optname, void* optval, uint optlen);

    [LibraryImport("libc", SetLastError = true)]
    public static partial int getsockopt(int fd, int level, int optname, void* optval, uint* optlen);

    [LibraryImport("libc", SetLastError = true)]
    public static partial nint send(int fd, byte* buf, nuint len, int flags);

    [LibraryImport("libc", SetLastError = true)]
    public static partial nint recv(int fd, byte* buf, nuint len, int flags);

    [LibraryImport("libc", SetLastError = true)]
    public static partial int shutdown(int fd, int how);

    /// <summary><c>nfds_t</c> is <c>unsigned long</c> on musl/LP64.</summary>
    [LibraryImport("libc", SetLastError = true)]
    public static partial int poll(PollFd* fds, ulong nfds, int timeoutMs);
}
