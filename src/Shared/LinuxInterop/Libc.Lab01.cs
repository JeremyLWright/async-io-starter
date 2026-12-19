using System.Runtime.InteropServices;

namespace LinuxInterop;

/// <summary>
/// Additions for Ch02 / Lab01: <c>fcntl</c> for <c>F_GETFL</c> and <c>F_GETPIPE_SZ</c>/<c>F_SETPIPE_SZ</c>.
/// <para>
/// <c>fcntl</c> is variadic in C (<c>int fcntl(int fd, int cmd, ...)</c>). The runtime does not
/// support variadic P/Invoke off Windows (<c>docs/design/coreclr/botr/clr-abi.md:82-84</c> at v10.0.14),
/// so <see cref="Libc"/> creates descriptors non-blocking at creation instead of flipping them.
/// This file declares a fixed three-argument signature anyway, and it is correct on exactly one
/// platform family: Linux/aarch64 following the standard AAPCS64, where variadic arguments are
/// passed in the same registers as named arguments (x0..x7). musl's wrapper reads the third
/// argument as <c>unsigned long</c> (<c>src/fcntl/fcntl.c:9-12</c> at v1.2.6), so the managed
/// argument is <c>nint</c> (64-bit) rather than <c>int</c> to define all 64 bits of x2.
/// It is wrong on Apple arm64 (variadic arguments go on the stack) and unverified elsewhere.
/// Lab01's tests exercise it (<c>measured capacity == F_GETPIPE_SZ</c>); see docs/verification/Ch02.md.
/// </para>
/// </summary>
public static unsafe partial class Libc
{
    // include/uapi/asm-generic/fcntl.h:102-103 (Linux v6.12)
    public const int F_GETFL = 3;
    public const int F_SETFL = 4;

    // include/uapi/asm-generic/fcntl.h:192 and include/uapi/linux/fcntl.h:34-35 (Linux v6.12)
    public const int F_LINUX_SPECIFIC_BASE = 1024;
    public const int F_SETPIPE_SZ = F_LINUX_SPECIFIC_BASE + 7;
    public const int F_GETPIPE_SZ = F_LINUX_SPECIFIC_BASE + 8;

    public const int EBUSY = 16;
    public const int ENOSYS = 38;

    /// <summary>
    /// <c>fcntl(fd, cmd, arg)</c> with a fixed third argument. Valid on Linux/aarch64 only; see the class remarks.
    /// For <c>F_GETFL</c>/<c>F_GETPIPE_SZ</c> pass <c>arg = 0</c>.
    /// </summary>
    [LibraryImport(Lib, SetLastError = true)]
    public static partial int fcntl(int fd, int cmd, nint arg);
}
