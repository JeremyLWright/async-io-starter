using System.Diagnostics;
using System.Runtime.InteropServices;
using LinuxInterop;
using Xunit;

namespace LinuxInterop.Tests;

/// <summary>
/// Environment-validation tests (Lab00). Invariant protected: the managed <see cref="EpollEvent"/>
/// layout matches the kernel ABI of the architecture we are actually running on. If this fails,
/// every epoll result the course reads would be garbage. The x86-64 (packed, 12-byte) layout is
/// deliberately rejected: the course runs natively on arm64 only.
/// </summary>
public class EpollAbiTests
{
    [Fact]
    public void Process_is_native_arm64()
    {
        Assert.Equal(Architecture.Arm64, RuntimeInformation.ProcessArchitecture);
        Assert.Equal("aarch64", File.ReadAllText("/proc/sys/kernel/arch").Trim());
    }

    [Fact]
    public unsafe void EpollEvent_is_16_bytes_with_data_at_8()
    {
        Assert.Equal(16, sizeof(EpollEvent));
        Assert.Equal(8, (int)Marshal.OffsetOf<EpollEvent>(nameof(EpollEvent.Data)));
    }

    [Fact]
    public unsafe void EpollEvent_matches_C_shim()
    {
        string shim = RunShim();
        Assert.Contains($"sizeof={sizeof(EpollEvent)} ", shim);
        Assert.Contains($"offsetof_data={(int)Marshal.OffsetOf<EpollEvent>(nameof(EpollEvent.Data))}", shim);
        Assert.Contains($"EPOLLET=0x{Epoll.EPOLLET:x}", shim);
        Assert.Contains($"EPOLLONESHOT=0x{Epoll.EPOLLONESHOT:x}", shim);
    }

    [Fact]
    public void Libc_import_resolves_on_this_libc()
    {
        Assert.Equal(Environment.ProcessId, Libc.getpid());
        Assert.Equal(Environment.SystemPageSize, (int)Libc.sysconf(Libc._SC_PAGESIZE));
    }

    private static string RunShim()
    {
        var path = File.Exists("/usr/local/bin/epoll_abi") ? "/usr/local/bin/epoll_abi"
                 : throw new FileNotFoundException("Build the shim: gcc -O2 -o /usr/local/bin/epoll_abi shims/c/epoll_abi.c");
        var p = Process.Start(new ProcessStartInfo(path) { RedirectStandardOutput = true })!;
        string s = p.StandardOutput.ReadToEnd();
        p.WaitForExit();
        return s;
    }
}
