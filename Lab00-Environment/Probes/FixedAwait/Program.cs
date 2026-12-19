// Expected: this does NOT compile. Captures the exact diagnostic the .NET 10 SDK emits for
// `await` inside an unsafe/fixed context (claim: CS4004 ERR_AwaitInUnsafeContext).
byte[] data = new byte[8];
unsafe
{
    fixed (byte* p = data)
    {
        await Task.Delay(1);
        Console.WriteLine((nint)p);
    }
}
