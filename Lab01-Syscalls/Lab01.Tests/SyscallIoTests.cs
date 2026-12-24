using Lab01;
using LinuxInterop;
using Xunit;

namespace Lab01.Tests;

/// <summary>
/// Lab01 acceptance. Every test fails on the starter (NotImplementedException) and passes on the
/// reference solution. I/O sources are pipes only (caveat #3). Nothing is hard-coded: page size and
/// pipe capacity are read from the kernel and compared with what the student measures (caveat #14).
/// </summary>
public unsafe class SyscallIoTests
{
    [Fact]
    public void PageSize_matches_the_runtime_and_is_a_power_of_two()
    {
        int page = SyscallIo.PageSize();
        Assert.Equal(Environment.SystemPageSize, page);
        Assert.True(page >= 4096 && (page & (page - 1)) == 0, $"page={page}");
    }

    [Fact]
    public void ReadExactly_assembles_partial_reads_from_a_blocking_pipe()
    {
        using var pipe = Pipe.Create(nonBlocking: false);
        var expected = new byte[3000];
        Random.Shared.NextBytes(expected);

        // Three separate writes, spaced out, so the reader observes short reads.
        var writer = new Thread(() =>
        {
            for (int i = 0; i < 3; i++)
            {
                Thread.Sleep(20);
                fixed (byte* p = &expected[i * 1000]) Libc.write(pipe.WriteEnd, p, 1000);
            }
        });
        writer.Start();

        var actual = new byte[3000];
        int calls = SyscallIo.ReadExactly(pipe.ReadEnd, actual);
        writer.Join();

        Assert.Equal(expected, actual);
        Assert.InRange(calls, 1, 3000);
    }

    [Fact]
    public void ReadExactly_throws_EndOfStream_when_the_writer_closes_early()
    {
        int* fds = stackalloc int[2];
        Assert.Equal(0, Libc.pipe2(fds, Libc.O_CLOEXEC));
        var payload = new byte[10];
        Random.Shared.NextBytes(payload);
        fixed (byte* p = payload) Assert.Equal(10, (long)Libc.write(fds[1], p, 10));
        Libc.close(fds[1]); // EOF: pipe->writers == 0 → read returns 0 once the ring is empty

        var buffer = new byte[20];
        try
        {
            Assert.Throws<EndOfStreamException>(() => SyscallIo.ReadExactly(fds[0], buffer));
            Assert.Equal(payload, buffer[..10]); // the 10 bytes that did arrive were delivered before EOF
        }
        finally { Libc.close(fds[0]); }
    }

    [Fact]
    public void ReadExactly_on_a_nonblocking_pipe_calls_waitForReadable_once_per_EAGAIN()
    {
        using var pipe = Pipe.Create(nonBlocking: true);
        var expected = new byte[350];
        Random.Shared.NextBytes(expected);

        // Single-threaded and deterministic: each EAGAIN makes the callback supply the next 100 bytes.
        int offset = 0, waits = 0;
        void SupplyNextChunk()
        {
            waits++;
            int n = Math.Min(100, expected.Length - offset);
            fixed (byte* p = &expected[offset]) Assert.Equal(n, (int)Libc.write(pipe.WriteEnd, p, (nuint)n));
            offset += n;
        }

        var actual = new byte[350];
        int calls = SyscallIo.ReadExactly(pipe.ReadEnd, actual, SupplyNextChunk);

        Assert.Equal(expected, actual);
        Assert.Equal(4, waits);          // 0 → EAGAIN; 100, 200, 300 read → EAGAIN; 350 done
        Assert.True(calls >= 8, $"calls={calls}: at least 4 EAGAIN results and 4 data results");
    }

    [Fact]
    public void ReadExactly_without_a_wait_callback_throws_on_EAGAIN()
    {
        using var pipe = Pipe.Create(nonBlocking: true);
        var ex = Assert.Throws<IOException>(() => SyscallIo.ReadExactly(pipe.ReadEnd, new byte[1]));
        Assert.Contains("EAGAIN", ex.Message);
    }

    [Fact]
    public void MeasurePipeCapacity_equals_F_GETPIPE_SZ_and_is_whole_pages()
    {
        using var pipe = Pipe.Create(nonBlocking: true);
        long measured = SyscallIo.MeasurePipeCapacity(pipe.WriteEnd);
        long reported = Fd.ReportedPipeCapacity(pipe.WriteEnd);
        int page = Environment.SystemPageSize;

        Assert.Equal(reported, measured);
        Assert.Equal(0, measured % page);
        Assert.True(measured >= page, $"measured={measured}");

        // The pipe is full now: one more write must say "would block", not "partial".
        byte b = 0;
        Assert.Equal(-1, (long)Libc.write(pipe.WriteEnd, &b, 1));
        Assert.Equal(Libc.EAGAIN, Libc.Errno);
    }

    [Fact]
    public void MeasurePipeCapacity_rejects_a_blocking_descriptor()
    {
        using var pipe = Pipe.Create(nonBlocking: false);
        Assert.Throws<ArgumentException>(() => SyscallIo.MeasurePipeCapacity(pipe.WriteEnd));
    }

    [Fact]
    public void WriteAll_pushes_more_than_the_capacity_through_a_nonblocking_pipe()
    {
        using var pipe = Pipe.Create(nonBlocking: true);
        long capacity = Fd.ReportedPipeCapacity(pipe.WriteEnd);
        var payload = new byte[1 << 20];
        Random.Shared.NextBytes(payload);

        var received = new MemoryStream();
        var scratch = new byte[Environment.SystemPageSize];
        int waits = 0;
        int writes = SyscallIo.WriteAll(pipe.WriteEnd, payload, waitForWritable: () =>
        {
            waits++;
            Drain(pipe.ReadEnd, scratch, received);
        });
        Drain(pipe.ReadEnd, scratch, received);

        Assert.Equal(payload, received.ToArray());
        long minWrites = (payload.Length + capacity - 1) / capacity;
        Assert.True(writes >= minWrites, $"writes={writes} < ceil(1 MiB / {capacity})={minWrites}: partial writes were not accounted for");
        Assert.True(waits >= minWrites - 1, $"waits={waits}: the pipe filled at least {minWrites - 1} times");
    }

    [Fact]
    public void WriteAll_without_a_wait_callback_throws_when_the_pipe_is_full()
    {
        using var pipe = Pipe.Create(nonBlocking: true);
        long capacity = Fd.ReportedPipeCapacity(pipe.WriteEnd);
        var payload = new byte[capacity + 1];

        var ex = Assert.Throws<IOException>(() => SyscallIo.WriteAll(pipe.WriteEnd, payload));
        Assert.Contains("EAGAIN", ex.Message);
    }

    [Fact]
    public void WriteAll_returns_one_call_when_everything_fits()
    {
        using var pipe = Pipe.Create(nonBlocking: true);
        var payload = new byte[Environment.SystemPageSize];
        Assert.Equal(1, SyscallIo.WriteAll(pipe.WriteEnd, payload));

        var back = new byte[payload.Length];
        SyscallIo.ReadExactly(pipe.ReadEnd, back, () => throw new Xunit.Sdk.XunitException("data was already there"));
        Assert.Equal(payload, back);
    }

    private static void Drain(int rd, byte[] scratch, MemoryStream into)
    {
        fixed (byte* s = scratch)
        {
            while (true)
            {
                nint n = Libc.read(rd, s, (nuint)scratch.Length);
                if (n > 0) { into.Write(scratch, 0, (int)n); continue; }
                int e = Libc.Errno;
                if (n == -1 && e == Libc.EAGAIN) return;
                if (n == -1 && e == Libc.EINTR) continue;
                throw new IOException($"drain: read()={n} errno={Libc.ErrnoName(e)}");
            }
        }
    }
}
