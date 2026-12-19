using System.Runtime.InteropServices;

namespace LinuxInterop;

/// <summary>
/// Managed mirror of <c>struct epoll_event</c>.
/// On arm64 (and every non-x86-64 arch) the kernel header uses natural alignment:
/// 16 bytes, <c>data</c> at offset 8. On x86-64 the header adds
/// <c>__attribute__((packed))</c> → 12 bytes, <c>data</c> at offset 4.
/// This course targets arm64 only; the Lab00 test compares this layout against the
/// C shim in <c>shims/c/epoll_abi.c</c> at runtime.
/// Source: include/uapi/linux/eventpoll.h (EPOLL_PACKED is defined only #ifdef __x86_64__).
/// </summary>
[StructLayout(LayoutKind.Sequential)]
public struct EpollEvent
{
    /// <summary>Event mask. <c>uint</c> because <c>EPOLLET</c> is bit 31.</summary>
    public uint Events;

    /// <summary>Opaque 64-bit cookie returned to you unchanged (fd, index, or pointer — your choice).</summary>
    public ulong Data;
}

public static class Epoll
{
    public const uint EPOLLIN = 0x001;
    public const uint EPOLLPRI = 0x002;
    public const uint EPOLLOUT = 0x004;
    public const uint EPOLLERR = 0x008;
    public const uint EPOLLHUP = 0x010;
    public const uint EPOLLRDHUP = 0x2000;
    public const uint EPOLLEXCLUSIVE = 1u << 28;
    public const uint EPOLLONESHOT = 1u << 30;
    public const uint EPOLLET = 1u << 31;

    public const int EPOLL_CTL_ADD = 1;
    public const int EPOLL_CTL_DEL = 2;
    public const int EPOLL_CTL_MOD = 3;

    public const int EPOLL_CLOEXEC = 0x80000; // == O_CLOEXEC
}
