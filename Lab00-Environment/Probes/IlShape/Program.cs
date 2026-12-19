// Probe for Ch04 verification: what does the .NET 10 SDK compiler emit for a single-await and a
// multi-await method? Build Release and Debug, then run `dotnet ilspycmd` on the assembly.
// Used only to capture real compiler output; not course code.
using System.Runtime.CompilerServices;

namespace IlShape;

/// <summary>Minimal awaitable standing in for Ch03's SimDevice.ReadAsync(). Never completes synchronously.</summary>
public sealed class ToyDevice
{
    public ToyAwaitable ReadAsync() => new(this);
    internal Action? Pending;
    internal int Value;
    public void Signal(int v) { Value = v; var p = Pending; Pending = null; p?.Invoke(); }
}

public readonly struct ToyAwaitable(ToyDevice d)
{
    public ToyAwaiter GetAwaiter() => new(d);
}

public readonly struct ToyAwaiter(ToyDevice d) : ICriticalNotifyCompletion
{
    public bool IsCompleted => false;
    public int GetResult() => d.Value;
    public void OnCompleted(Action continuation) => d.Pending = continuation;
    public void UnsafeOnCompleted(Action continuation) => d.Pending = continuation;
}

public static class Shapes
{
    // One await → expect an `if (num != 0)` style branch, not a switch (claim to verify).
    public static async Task<int> ReadOneAsync(ToyDevice d) => await d.ReadAsync();

    // One await *site* inside a loop + try/finally. One site ⇒ one state, even though it runs 3 times.
    public static async Task<int> ReadLoopAsync(ToyDevice d)
    {
        int sum = 0;
        try
        {
            for (int i = 0; i < 3; i++)
                sum += await d.ReadAsync();
        }
        finally
        {
            sum += 1000;
        }
        return sum;
    }

    // Three distinct await sites → expect a real `switch` on <>1__state (states 0,1,2).
    public static async Task<int> ReadThreeAsync(ToyDevice d)
    {
        int a = await d.ReadAsync();
        int b = await d.ReadAsync();
        int c = await d.ReadAsync();
        return a + b + c;
    }

    // ValueTask-returning variant: AsyncValueTaskMethodBuilder<int>.
    public static async ValueTask<int> ReadOneValueAsync(ToyDevice d) => await d.ReadAsync();

    // Pooled builder opt-in: PoolingAsyncValueTaskMethodBuilder<int>.
    [AsyncMethodBuilder(typeof(PoolingAsyncValueTaskMethodBuilder<>))]
    public static async ValueTask<int> ReadOnePooledAsync(ToyDevice d) => await d.ReadAsync();
}

public static class Program
{
    public static async Task<int> Main()
    {
        var d = new ToyDevice();
        var t = Shapes.ReadOneAsync(d);
        d.Signal(7);
        var t3 = Shapes.ReadThreeAsync(d);
        d.Signal(1); d.Signal(2); d.Signal(3);
        var tl = Shapes.ReadLoopAsync(d);
        d.Signal(1); d.Signal(2); d.Signal(3);
        Console.WriteLine($"one={await t} three={await t3} loop={await tl}");
        return 0;
    }
}
