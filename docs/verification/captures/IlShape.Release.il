// IL code: IlShape
.class public auto ansi abstract sealed beforefieldinit IlShape.Shapes
	extends [System.Runtime]System.Object
{
	// Nested Types
	.class nested private auto ansi sealed beforefieldinit '<ReadLoopAsync>d__1'
		extends [System.Runtime]System.ValueType
		implements [System.Runtime]System.Runtime.CompilerServices.IAsyncStateMachine
	{
		.custom instance void [System.Runtime]System.Runtime.CompilerServices.CompilerGeneratedAttribute::.ctor() = (
			01 00 00 00
		)
		// Fields
		.field public int32 '<>1__state'
		.field public valuetype [System.Runtime]System.Runtime.CompilerServices.AsyncTaskMethodBuilder`1<int32> '<>t__builder'
		.field public class IlShape.ToyDevice d
		.field private int32 '<sum>5__2'
		.field private int32 '<i>5__3'
		.field private int32 '<>7__wrap3'
		.field private valuetype IlShape.ToyAwaiter '<>u__1'

		// Methods
		.method private final hidebysig newslot virtual 
			instance void MoveNext () cil managed 
		{
			.override method instance void [System.Runtime]System.Runtime.CompilerServices.IAsyncStateMachine::MoveNext()
			// Method begins at RVA 0x227c
			// Header size: 12
			// Code size: 268 (0x10c)
			.maxstack 3
			.locals init (
				[0] int32,
				[1] int32,
				[2] int32,
				[3] valuetype IlShape.ToyAwaiter,
				[4] valuetype IlShape.ToyAwaitable,
				[5] class [System.Runtime]System.Exception
			)

			IL_0000: ldarg.0
			IL_0001: ldfld int32 IlShape.Shapes/'<ReadLoopAsync>d__1'::'<>1__state'
			IL_0006: stloc.0
			.try
			{
				IL_0007: ldloc.0
				IL_0008: brfalse.s IL_0011

				IL_000a: ldarg.0
				IL_000b: ldc.i4.0
				IL_000c: stfld int32 IlShape.Shapes/'<ReadLoopAsync>d__1'::'<sum>5__2'

				IL_0011: nop
				.try
				{
					IL_0012: ldloc.0
					IL_0013: brfalse.s IL_006e

					IL_0015: ldarg.0
					IL_0016: ldc.i4.0
					IL_0017: stfld int32 IlShape.Shapes/'<ReadLoopAsync>d__1'::'<i>5__3'
					IL_001c: br IL_00b0

					IL_0021: ldarg.0
					IL_0022: ldarg.0
					IL_0023: ldfld int32 IlShape.Shapes/'<ReadLoopAsync>d__1'::'<sum>5__2'
					IL_0028: stfld int32 IlShape.Shapes/'<ReadLoopAsync>d__1'::'<>7__wrap3'
					IL_002d: ldarg.0
					IL_002e: ldfld class IlShape.ToyDevice IlShape.Shapes/'<ReadLoopAsync>d__1'::d
					IL_0033: callvirt instance valuetype IlShape.ToyAwaitable IlShape.ToyDevice::ReadAsync()
					IL_0038: stloc.s 4
					IL_003a: ldloca.s 4
					IL_003c: call instance valuetype IlShape.ToyAwaiter IlShape.ToyAwaitable::GetAwaiter()
					IL_0041: stloc.3
					IL_0042: ldloca.s 3
					IL_0044: call instance bool IlShape.ToyAwaiter::get_IsCompleted()
					IL_0049: brtrue.s IL_008a

					IL_004b: ldarg.0
					IL_004c: ldc.i4.0
					IL_004d: dup
					IL_004e: stloc.0
					IL_004f: stfld int32 IlShape.Shapes/'<ReadLoopAsync>d__1'::'<>1__state'
					IL_0054: ldarg.0
					IL_0055: ldloc.3
					IL_0056: stfld valuetype IlShape.ToyAwaiter IlShape.Shapes/'<ReadLoopAsync>d__1'::'<>u__1'
					IL_005b: ldarg.0
					IL_005c: ldflda valuetype [System.Runtime]System.Runtime.CompilerServices.AsyncTaskMethodBuilder`1<int32> IlShape.Shapes/'<ReadLoopAsync>d__1'::'<>t__builder'
					IL_0061: ldloca.s 3
					IL_0063: ldarg.0
					IL_0064: call instance void valuetype [System.Runtime]System.Runtime.CompilerServices.AsyncTaskMethodBuilder`1<int32>::AwaitUnsafeOnCompleted<valuetype IlShape.ToyAwaiter, valuetype IlShape.Shapes/'<ReadLoopAsync>d__1'>(!!0&, !!1&)
					IL_0069: leave IL_010b

					IL_006e: ldarg.0
					IL_006f: ldfld valuetype IlShape.ToyAwaiter IlShape.Shapes/'<ReadLoopAsync>d__1'::'<>u__1'
					IL_0074: stloc.3
					IL_0075: ldarg.0
					IL_0076: ldflda valuetype IlShape.ToyAwaiter IlShape.Shapes/'<ReadLoopAsync>d__1'::'<>u__1'
					IL_007b: initobj IlShape.ToyAwaiter
					IL_0081: ldarg.0
					IL_0082: ldc.i4.m1
					IL_0083: dup
					IL_0084: stloc.0
					IL_0085: stfld int32 IlShape.Shapes/'<ReadLoopAsync>d__1'::'<>1__state'

					IL_008a: ldloca.s 3
					IL_008c: call instance int32 IlShape.ToyAwaiter::GetResult()
					IL_0091: stloc.2
					IL_0092: ldarg.0
					IL_0093: ldarg.0
					IL_0094: ldfld int32 IlShape.Shapes/'<ReadLoopAsync>d__1'::'<>7__wrap3'
					IL_0099: ldloc.2
					IL_009a: add
					IL_009b: stfld int32 IlShape.Shapes/'<ReadLoopAsync>d__1'::'<sum>5__2'
					IL_00a0: ldarg.0
					IL_00a1: ldfld int32 IlShape.Shapes/'<ReadLoopAsync>d__1'::'<i>5__3'
					IL_00a6: stloc.2
					IL_00a7: ldarg.0
					IL_00a8: ldloc.2
					IL_00a9: ldc.i4.1
					IL_00aa: add
					IL_00ab: stfld int32 IlShape.Shapes/'<ReadLoopAsync>d__1'::'<i>5__3'

					IL_00b0: ldarg.0
					IL_00b1: ldfld int32 IlShape.Shapes/'<ReadLoopAsync>d__1'::'<i>5__3'
					IL_00b6: ldc.i4.3
					IL_00b7: blt IL_0021

					IL_00bc: leave.s IL_00d5
				} // end .try
				finally
				{
					IL_00be: ldloc.0
					IL_00bf: ldc.i4.0
					IL_00c0: bge.s IL_00d4

					IL_00c2: ldarg.0
					IL_00c3: ldarg.0
					IL_00c4: ldfld int32 IlShape.Shapes/'<ReadLoopAsync>d__1'::'<sum>5__2'
					IL_00c9: ldc.i4 1000
					IL_00ce: add
					IL_00cf: stfld int32 IlShape.Shapes/'<ReadLoopAsync>d__1'::'<sum>5__2'

					IL_00d4: endfinally
				} // end handler

				IL_00d5: ldarg.0
				IL_00d6: ldfld int32 IlShape.Shapes/'<ReadLoopAsync>d__1'::'<sum>5__2'
				IL_00db: stloc.1
				IL_00dc: leave.s IL_00f7
			} // end .try
			catch [System.Runtime]System.Exception
			{
				IL_00de: stloc.s 5
				IL_00e0: ldarg.0
				IL_00e1: ldc.i4.s -2
				IL_00e3: stfld int32 IlShape.Shapes/'<ReadLoopAsync>d__1'::'<>1__state'
				IL_00e8: ldarg.0
				IL_00e9: ldflda valuetype [System.Runtime]System.Runtime.CompilerServices.AsyncTaskMethodBuilder`1<int32> IlShape.Shapes/'<ReadLoopAsync>d__1'::'<>t__builder'
				IL_00ee: ldloc.s 5
				IL_00f0: call instance void valuetype [System.Runtime]System.Runtime.CompilerServices.AsyncTaskMethodBuilder`1<int32>::SetException(class [System.Runtime]System.Exception)
				IL_00f5: leave.s IL_010b
			} // end handler

			IL_00f7: ldarg.0
			IL_00f8: ldc.i4.s -2
			IL_00fa: stfld int32 IlShape.Shapes/'<ReadLoopAsync>d__1'::'<>1__state'
			IL_00ff: ldarg.0
			IL_0100: ldflda valuetype [System.Runtime]System.Runtime.CompilerServices.AsyncTaskMethodBuilder`1<int32> IlShape.Shapes/'<ReadLoopAsync>d__1'::'<>t__builder'
			IL_0105: ldloc.1
			IL_0106: call instance void valuetype [System.Runtime]System.Runtime.CompilerServices.AsyncTaskMethodBuilder`1<int32>::SetResult(!0)

			IL_010b: ret
		} // end of method '<ReadLoopAsync>d__1'::MoveNext

		.method private final hidebysig newslot virtual 
			instance void SetStateMachine (
				class [System.Runtime]System.Runtime.CompilerServices.IAsyncStateMachine stateMachine
			) cil managed 
		{
			.custom instance void [System.Runtime]System.Diagnostics.DebuggerHiddenAttribute::.ctor() = (
				01 00 00 00
			)
			.override method instance void [System.Runtime]System.Runtime.CompilerServices.IAsyncStateMachine::SetStateMachine(class [System.Runtime]System.Runtime.CompilerServices.IAsyncStateMachine)
			.param [1]
				.custom instance void [System.Runtime]System.Runtime.CompilerServices.NullableAttribute::.ctor(uint8) = (
					01 00 01 00 00
				)
			// Method begins at RVA 0x23b0
			// Header size: 1
			// Code size: 13 (0xd)
			.maxstack 8

			IL_0000: ldarg.0
			IL_0001: ldflda valuetype [System.Runtime]System.Runtime.CompilerServices.AsyncTaskMethodBuilder`1<int32> IlShape.Shapes/'<ReadLoopAsync>d__1'::'<>t__builder'
			IL_0006: ldarg.1
			IL_0007: call instance void valuetype [System.Runtime]System.Runtime.CompilerServices.AsyncTaskMethodBuilder`1<int32>::SetStateMachine(class [System.Runtime]System.Runtime.CompilerServices.IAsyncStateMachine)
			IL_000c: ret
		} // end of method '<ReadLoopAsync>d__1'::SetStateMachine

	} // end of class <ReadLoopAsync>d__1

	.class nested private auto ansi sealed beforefieldinit '<ReadOneAsync>d__0'
		extends [System.Runtime]System.ValueType
		implements [System.Runtime]System.Runtime.CompilerServices.IAsyncStateMachine
	{
		.custom instance void [System.Runtime]System.Runtime.CompilerServices.CompilerGeneratedAttribute::.ctor() = (
			01 00 00 00
		)
		// Fields
		.field public int32 '<>1__state'
		.field public valuetype [System.Runtime]System.Runtime.CompilerServices.AsyncTaskMethodBuilder`1<int32> '<>t__builder'
		.field public class IlShape.ToyDevice d
		.field private valuetype IlShape.ToyAwaiter '<>u__1'

		// Methods
		.method private final hidebysig newslot virtual 
			instance void MoveNext () cil managed 
		{
			.override method instance void [System.Runtime]System.Runtime.CompilerServices.IAsyncStateMachine::MoveNext()
			// Method begins at RVA 0x23c0
			// Header size: 12
			// Code size: 155 (0x9b)
			.maxstack 3
			.locals init (
				[0] int32,
				[1] int32,
				[2] valuetype IlShape.ToyAwaiter,
				[3] valuetype IlShape.ToyAwaitable,
				[4] class [System.Runtime]System.Exception
			)

			IL_0000: ldarg.0
			IL_0001: ldfld int32 IlShape.Shapes/'<ReadOneAsync>d__0'::'<>1__state'
			IL_0006: stloc.0
			.try
			{
				IL_0007: ldloc.0
				IL_0008: brfalse.s IL_0047

				IL_000a: ldarg.0
				IL_000b: ldfld class IlShape.ToyDevice IlShape.Shapes/'<ReadOneAsync>d__0'::d
				IL_0010: callvirt instance valuetype IlShape.ToyAwaitable IlShape.ToyDevice::ReadAsync()
				IL_0015: stloc.3
				IL_0016: ldloca.s 3
				IL_0018: call instance valuetype IlShape.ToyAwaiter IlShape.ToyAwaitable::GetAwaiter()
				IL_001d: stloc.2
				IL_001e: ldloca.s 2
				IL_0020: call instance bool IlShape.ToyAwaiter::get_IsCompleted()
				IL_0025: brtrue.s IL_0063

				IL_0027: ldarg.0
				IL_0028: ldc.i4.0
				IL_0029: dup
				IL_002a: stloc.0
				IL_002b: stfld int32 IlShape.Shapes/'<ReadOneAsync>d__0'::'<>1__state'
				IL_0030: ldarg.0
				IL_0031: ldloc.2
				IL_0032: stfld valuetype IlShape.ToyAwaiter IlShape.Shapes/'<ReadOneAsync>d__0'::'<>u__1'
				IL_0037: ldarg.0
				IL_0038: ldflda valuetype [System.Runtime]System.Runtime.CompilerServices.AsyncTaskMethodBuilder`1<int32> IlShape.Shapes/'<ReadOneAsync>d__0'::'<>t__builder'
				IL_003d: ldloca.s 2
				IL_003f: ldarg.0
				IL_0040: call instance void valuetype [System.Runtime]System.Runtime.CompilerServices.AsyncTaskMethodBuilder`1<int32>::AwaitUnsafeOnCompleted<valuetype IlShape.ToyAwaiter, valuetype IlShape.Shapes/'<ReadOneAsync>d__0'>(!!0&, !!1&)
				IL_0045: leave.s IL_009a

				IL_0047: ldarg.0
				IL_0048: ldfld valuetype IlShape.ToyAwaiter IlShape.Shapes/'<ReadOneAsync>d__0'::'<>u__1'
				IL_004d: stloc.2
				IL_004e: ldarg.0
				IL_004f: ldflda valuetype IlShape.ToyAwaiter IlShape.Shapes/'<ReadOneAsync>d__0'::'<>u__1'
				IL_0054: initobj IlShape.ToyAwaiter
				IL_005a: ldarg.0
				IL_005b: ldc.i4.m1
				IL_005c: dup
				IL_005d: stloc.0
				IL_005e: stfld int32 IlShape.Shapes/'<ReadOneAsync>d__0'::'<>1__state'

				IL_0063: ldloca.s 2
				IL_0065: call instance int32 IlShape.ToyAwaiter::GetResult()
				IL_006a: stloc.1
				IL_006b: leave.s IL_0086
			} // end .try
			catch [System.Runtime]System.Exception
			{
				IL_006d: stloc.s 4
				IL_006f: ldarg.0
				IL_0070: ldc.i4.s -2
				IL_0072: stfld int32 IlShape.Shapes/'<ReadOneAsync>d__0'::'<>1__state'
				IL_0077: ldarg.0
				IL_0078: ldflda valuetype [System.Runtime]System.Runtime.CompilerServices.AsyncTaskMethodBuilder`1<int32> IlShape.Shapes/'<ReadOneAsync>d__0'::'<>t__builder'
				IL_007d: ldloc.s 4
				IL_007f: call instance void valuetype [System.Runtime]System.Runtime.CompilerServices.AsyncTaskMethodBuilder`1<int32>::SetException(class [System.Runtime]System.Exception)
				IL_0084: leave.s IL_009a
			} // end handler

			IL_0086: ldarg.0
			IL_0087: ldc.i4.s -2
			IL_0089: stfld int32 IlShape.Shapes/'<ReadOneAsync>d__0'::'<>1__state'
			IL_008e: ldarg.0
			IL_008f: ldflda valuetype [System.Runtime]System.Runtime.CompilerServices.AsyncTaskMethodBuilder`1<int32> IlShape.Shapes/'<ReadOneAsync>d__0'::'<>t__builder'
			IL_0094: ldloc.1
			IL_0095: call instance void valuetype [System.Runtime]System.Runtime.CompilerServices.AsyncTaskMethodBuilder`1<int32>::SetResult(!0)

			IL_009a: ret
		} // end of method '<ReadOneAsync>d__0'::MoveNext

		.method private final hidebysig newslot virtual 
			instance void SetStateMachine (
				class [System.Runtime]System.Runtime.CompilerServices.IAsyncStateMachine stateMachine
			) cil managed 
		{
			.custom instance void [System.Runtime]System.Diagnostics.DebuggerHiddenAttribute::.ctor() = (
				01 00 00 00
			)
			.override method instance void [System.Runtime]System.Runtime.CompilerServices.IAsyncStateMachine::SetStateMachine(class [System.Runtime]System.Runtime.CompilerServices.IAsyncStateMachine)
			.param [1]
				.custom instance void [System.Runtime]System.Runtime.CompilerServices.NullableAttribute::.ctor(uint8) = (
					01 00 01 00 00
				)
			// Method begins at RVA 0x2478
			// Header size: 1
			// Code size: 13 (0xd)
			.maxstack 8

			IL_0000: ldarg.0
			IL_0001: ldflda valuetype [System.Runtime]System.Runtime.CompilerServices.AsyncTaskMethodBuilder`1<int32> IlShape.Shapes/'<ReadOneAsync>d__0'::'<>t__builder'
			IL_0006: ldarg.1
			IL_0007: call instance void valuetype [System.Runtime]System.Runtime.CompilerServices.AsyncTaskMethodBuilder`1<int32>::SetStateMachine(class [System.Runtime]System.Runtime.CompilerServices.IAsyncStateMachine)
			IL_000c: ret
		} // end of method '<ReadOneAsync>d__0'::SetStateMachine

	} // end of class <ReadOneAsync>d__0

	.class nested private auto ansi sealed beforefieldinit '<ReadOnePooledAsync>d__4'
		extends [System.Runtime]System.ValueType
		implements [System.Runtime]System.Runtime.CompilerServices.IAsyncStateMachine
	{
		.custom instance void [System.Runtime]System.Runtime.CompilerServices.CompilerGeneratedAttribute::.ctor() = (
			01 00 00 00
		)
		// Fields
		.field public int32 '<>1__state'
		.field public valuetype [System.Runtime]System.Runtime.CompilerServices.PoolingAsyncValueTaskMethodBuilder`1<int32> '<>t__builder'
		.field public class IlShape.ToyDevice d
		.field private valuetype IlShape.ToyAwaiter '<>u__1'

		// Methods
		.method private final hidebysig newslot virtual 
			instance void MoveNext () cil managed 
		{
			.override method instance void [System.Runtime]System.Runtime.CompilerServices.IAsyncStateMachine::MoveNext()
			// Method begins at RVA 0x2488
			// Header size: 12
			// Code size: 155 (0x9b)
			.maxstack 3
			.locals init (
				[0] int32,
				[1] int32,
				[2] valuetype IlShape.ToyAwaiter,
				[3] valuetype IlShape.ToyAwaitable,
				[4] class [System.Runtime]System.Exception
			)

			IL_0000: ldarg.0
			IL_0001: ldfld int32 IlShape.Shapes/'<ReadOnePooledAsync>d__4'::'<>1__state'
			IL_0006: stloc.0
			.try
			{
				IL_0007: ldloc.0
				IL_0008: brfalse.s IL_0047

				IL_000a: ldarg.0
				IL_000b: ldfld class IlShape.ToyDevice IlShape.Shapes/'<ReadOnePooledAsync>d__4'::d
				IL_0010: callvirt instance valuetype IlShape.ToyAwaitable IlShape.ToyDevice::ReadAsync()
				IL_0015: stloc.3
				IL_0016: ldloca.s 3
				IL_0018: call instance valuetype IlShape.ToyAwaiter IlShape.ToyAwaitable::GetAwaiter()
				IL_001d: stloc.2
				IL_001e: ldloca.s 2
				IL_0020: call instance bool IlShape.ToyAwaiter::get_IsCompleted()
				IL_0025: brtrue.s IL_0063

				IL_0027: ldarg.0
				IL_0028: ldc.i4.0
				IL_0029: dup
				IL_002a: stloc.0
				IL_002b: stfld int32 IlShape.Shapes/'<ReadOnePooledAsync>d__4'::'<>1__state'
				IL_0030: ldarg.0
				IL_0031: ldloc.2
				IL_0032: stfld valuetype IlShape.ToyAwaiter IlShape.Shapes/'<ReadOnePooledAsync>d__4'::'<>u__1'
				IL_0037: ldarg.0
				IL_0038: ldflda valuetype [System.Runtime]System.Runtime.CompilerServices.PoolingAsyncValueTaskMethodBuilder`1<int32> IlShape.Shapes/'<ReadOnePooledAsync>d__4'::'<>t__builder'
				IL_003d: ldloca.s 2
				IL_003f: ldarg.0
				IL_0040: call instance void valuetype [System.Runtime]System.Runtime.CompilerServices.PoolingAsyncValueTaskMethodBuilder`1<int32>::AwaitUnsafeOnCompleted<valuetype IlShape.ToyAwaiter, valuetype IlShape.Shapes/'<ReadOnePooledAsync>d__4'>(!!0&, !!1&)
				IL_0045: leave.s IL_009a

				IL_0047: ldarg.0
				IL_0048: ldfld valuetype IlShape.ToyAwaiter IlShape.Shapes/'<ReadOnePooledAsync>d__4'::'<>u__1'
				IL_004d: stloc.2
				IL_004e: ldarg.0
				IL_004f: ldflda valuetype IlShape.ToyAwaiter IlShape.Shapes/'<ReadOnePooledAsync>d__4'::'<>u__1'
				IL_0054: initobj IlShape.ToyAwaiter
				IL_005a: ldarg.0
				IL_005b: ldc.i4.m1
				IL_005c: dup
				IL_005d: stloc.0
				IL_005e: stfld int32 IlShape.Shapes/'<ReadOnePooledAsync>d__4'::'<>1__state'

				IL_0063: ldloca.s 2
				IL_0065: call instance int32 IlShape.ToyAwaiter::GetResult()
				IL_006a: stloc.1
				IL_006b: leave.s IL_0086
			} // end .try
			catch [System.Runtime]System.Exception
			{
				IL_006d: stloc.s 4
				IL_006f: ldarg.0
				IL_0070: ldc.i4.s -2
				IL_0072: stfld int32 IlShape.Shapes/'<ReadOnePooledAsync>d__4'::'<>1__state'
				IL_0077: ldarg.0
				IL_0078: ldflda valuetype [System.Runtime]System.Runtime.CompilerServices.PoolingAsyncValueTaskMethodBuilder`1<int32> IlShape.Shapes/'<ReadOnePooledAsync>d__4'::'<>t__builder'
				IL_007d: ldloc.s 4
				IL_007f: call instance void valuetype [System.Runtime]System.Runtime.CompilerServices.PoolingAsyncValueTaskMethodBuilder`1<int32>::SetException(class [System.Runtime]System.Exception)
				IL_0084: leave.s IL_009a
			} // end handler

			IL_0086: ldarg.0
			IL_0087: ldc.i4.s -2
			IL_0089: stfld int32 IlShape.Shapes/'<ReadOnePooledAsync>d__4'::'<>1__state'
			IL_008e: ldarg.0
			IL_008f: ldflda valuetype [System.Runtime]System.Runtime.CompilerServices.PoolingAsyncValueTaskMethodBuilder`1<int32> IlShape.Shapes/'<ReadOnePooledAsync>d__4'::'<>t__builder'
			IL_0094: ldloc.1
			IL_0095: call instance void valuetype [System.Runtime]System.Runtime.CompilerServices.PoolingAsyncValueTaskMethodBuilder`1<int32>::SetResult(!0)

			IL_009a: ret
		} // end of method '<ReadOnePooledAsync>d__4'::MoveNext

		.method private final hidebysig newslot virtual 
			instance void SetStateMachine (
				class [System.Runtime]System.Runtime.CompilerServices.IAsyncStateMachine stateMachine
			) cil managed 
		{
			.custom instance void [System.Runtime]System.Diagnostics.DebuggerHiddenAttribute::.ctor() = (
				01 00 00 00
			)
			.override method instance void [System.Runtime]System.Runtime.CompilerServices.IAsyncStateMachine::SetStateMachine(class [System.Runtime]System.Runtime.CompilerServices.IAsyncStateMachine)
			.param [1]
				.custom instance void [System.Runtime]System.Runtime.CompilerServices.NullableAttribute::.ctor(uint8) = (
					01 00 01 00 00
				)
			// Method begins at RVA 0x2540
			// Header size: 1
			// Code size: 13 (0xd)
			.maxstack 8

			IL_0000: ldarg.0
			IL_0001: ldflda valuetype [System.Runtime]System.Runtime.CompilerServices.PoolingAsyncValueTaskMethodBuilder`1<int32> IlShape.Shapes/'<ReadOnePooledAsync>d__4'::'<>t__builder'
			IL_0006: ldarg.1
			IL_0007: call instance void valuetype [System.Runtime]System.Runtime.CompilerServices.PoolingAsyncValueTaskMethodBuilder`1<int32>::SetStateMachine(class [System.Runtime]System.Runtime.CompilerServices.IAsyncStateMachine)
			IL_000c: ret
		} // end of method '<ReadOnePooledAsync>d__4'::SetStateMachine

	} // end of class <ReadOnePooledAsync>d__4

	.class nested private auto ansi sealed beforefieldinit '<ReadOneValueAsync>d__3'
		extends [System.Runtime]System.ValueType
		implements [System.Runtime]System.Runtime.CompilerServices.IAsyncStateMachine
	{
		.custom instance void [System.Runtime]System.Runtime.CompilerServices.CompilerGeneratedAttribute::.ctor() = (
			01 00 00 00
		)
		// Fields
		.field public int32 '<>1__state'
		.field public valuetype [System.Runtime]System.Runtime.CompilerServices.AsyncValueTaskMethodBuilder`1<int32> '<>t__builder'
		.field public class IlShape.ToyDevice d
		.field private valuetype IlShape.ToyAwaiter '<>u__1'

		// Methods
		.method private final hidebysig newslot virtual 
			instance void MoveNext () cil managed 
		{
			.override method instance void [System.Runtime]System.Runtime.CompilerServices.IAsyncStateMachine::MoveNext()
			// Method begins at RVA 0x2550
			// Header size: 12
			// Code size: 155 (0x9b)
			.maxstack 3
			.locals init (
				[0] int32,
				[1] int32,
				[2] valuetype IlShape.ToyAwaiter,
				[3] valuetype IlShape.ToyAwaitable,
				[4] class [System.Runtime]System.Exception
			)

			IL_0000: ldarg.0
			IL_0001: ldfld int32 IlShape.Shapes/'<ReadOneValueAsync>d__3'::'<>1__state'
			IL_0006: stloc.0
			.try
			{
				IL_0007: ldloc.0
				IL_0008: brfalse.s IL_0047

				IL_000a: ldarg.0
				IL_000b: ldfld class IlShape.ToyDevice IlShape.Shapes/'<ReadOneValueAsync>d__3'::d
				IL_0010: callvirt instance valuetype IlShape.ToyAwaitable IlShape.ToyDevice::ReadAsync()
				IL_0015: stloc.3
				IL_0016: ldloca.s 3
				IL_0018: call instance valuetype IlShape.ToyAwaiter IlShape.ToyAwaitable::GetAwaiter()
				IL_001d: stloc.2
				IL_001e: ldloca.s 2
				IL_0020: call instance bool IlShape.ToyAwaiter::get_IsCompleted()
				IL_0025: brtrue.s IL_0063

				IL_0027: ldarg.0
				IL_0028: ldc.i4.0
				IL_0029: dup
				IL_002a: stloc.0
				IL_002b: stfld int32 IlShape.Shapes/'<ReadOneValueAsync>d__3'::'<>1__state'
				IL_0030: ldarg.0
				IL_0031: ldloc.2
				IL_0032: stfld valuetype IlShape.ToyAwaiter IlShape.Shapes/'<ReadOneValueAsync>d__3'::'<>u__1'
				IL_0037: ldarg.0
				IL_0038: ldflda valuetype [System.Runtime]System.Runtime.CompilerServices.AsyncValueTaskMethodBuilder`1<int32> IlShape.Shapes/'<ReadOneValueAsync>d__3'::'<>t__builder'
				IL_003d: ldloca.s 2
				IL_003f: ldarg.0
				IL_0040: call instance void valuetype [System.Runtime]System.Runtime.CompilerServices.AsyncValueTaskMethodBuilder`1<int32>::AwaitUnsafeOnCompleted<valuetype IlShape.ToyAwaiter, valuetype IlShape.Shapes/'<ReadOneValueAsync>d__3'>(!!0&, !!1&)
				IL_0045: leave.s IL_009a

				IL_0047: ldarg.0
				IL_0048: ldfld valuetype IlShape.ToyAwaiter IlShape.Shapes/'<ReadOneValueAsync>d__3'::'<>u__1'
				IL_004d: stloc.2
				IL_004e: ldarg.0
				IL_004f: ldflda valuetype IlShape.ToyAwaiter IlShape.Shapes/'<ReadOneValueAsync>d__3'::'<>u__1'
				IL_0054: initobj IlShape.ToyAwaiter
				IL_005a: ldarg.0
				IL_005b: ldc.i4.m1
				IL_005c: dup
				IL_005d: stloc.0
				IL_005e: stfld int32 IlShape.Shapes/'<ReadOneValueAsync>d__3'::'<>1__state'

				IL_0063: ldloca.s 2
				IL_0065: call instance int32 IlShape.ToyAwaiter::GetResult()
				IL_006a: stloc.1
				IL_006b: leave.s IL_0086
			} // end .try
			catch [System.Runtime]System.Exception
			{
				IL_006d: stloc.s 4
				IL_006f: ldarg.0
				IL_0070: ldc.i4.s -2
				IL_0072: stfld int32 IlShape.Shapes/'<ReadOneValueAsync>d__3'::'<>1__state'
				IL_0077: ldarg.0
				IL_0078: ldflda valuetype [System.Runtime]System.Runtime.CompilerServices.AsyncValueTaskMethodBuilder`1<int32> IlShape.Shapes/'<ReadOneValueAsync>d__3'::'<>t__builder'
				IL_007d: ldloc.s 4
				IL_007f: call instance void valuetype [System.Runtime]System.Runtime.CompilerServices.AsyncValueTaskMethodBuilder`1<int32>::SetException(class [System.Runtime]System.Exception)
				IL_0084: leave.s IL_009a
			} // end handler

			IL_0086: ldarg.0
			IL_0087: ldc.i4.s -2
			IL_0089: stfld int32 IlShape.Shapes/'<ReadOneValueAsync>d__3'::'<>1__state'
			IL_008e: ldarg.0
			IL_008f: ldflda valuetype [System.Runtime]System.Runtime.CompilerServices.AsyncValueTaskMethodBuilder`1<int32> IlShape.Shapes/'<ReadOneValueAsync>d__3'::'<>t__builder'
			IL_0094: ldloc.1
			IL_0095: call instance void valuetype [System.Runtime]System.Runtime.CompilerServices.AsyncValueTaskMethodBuilder`1<int32>::SetResult(!0)

			IL_009a: ret
		} // end of method '<ReadOneValueAsync>d__3'::MoveNext

		.method private final hidebysig newslot virtual 
			instance void SetStateMachine (
				class [System.Runtime]System.Runtime.CompilerServices.IAsyncStateMachine stateMachine
			) cil managed 
		{
			.custom instance void [System.Runtime]System.Diagnostics.DebuggerHiddenAttribute::.ctor() = (
				01 00 00 00
			)
			.override method instance void [System.Runtime]System.Runtime.CompilerServices.IAsyncStateMachine::SetStateMachine(class [System.Runtime]System.Runtime.CompilerServices.IAsyncStateMachine)
			.param [1]
				.custom instance void [System.Runtime]System.Runtime.CompilerServices.NullableAttribute::.ctor(uint8) = (
					01 00 01 00 00
				)
			// Method begins at RVA 0x2608
			// Header size: 1
			// Code size: 13 (0xd)
			.maxstack 8

			IL_0000: ldarg.0
			IL_0001: ldflda valuetype [System.Runtime]System.Runtime.CompilerServices.AsyncValueTaskMethodBuilder`1<int32> IlShape.Shapes/'<ReadOneValueAsync>d__3'::'<>t__builder'
			IL_0006: ldarg.1
			IL_0007: call instance void valuetype [System.Runtime]System.Runtime.CompilerServices.AsyncValueTaskMethodBuilder`1<int32>::SetStateMachine(class [System.Runtime]System.Runtime.CompilerServices.IAsyncStateMachine)
			IL_000c: ret
		} // end of method '<ReadOneValueAsync>d__3'::SetStateMachine

	} // end of class <ReadOneValueAsync>d__3

	.class nested private auto ansi sealed beforefieldinit '<ReadThreeAsync>d__2'
		extends [System.Runtime]System.ValueType
		implements [System.Runtime]System.Runtime.CompilerServices.IAsyncStateMachine
	{
		.custom instance void [System.Runtime]System.Runtime.CompilerServices.CompilerGeneratedAttribute::.ctor() = (
			01 00 00 00
		)
		// Fields
		.field public int32 '<>1__state'
		.field public valuetype [System.Runtime]System.Runtime.CompilerServices.AsyncTaskMethodBuilder`1<int32> '<>t__builder'
		.field public class IlShape.ToyDevice d
		.field private int32 '<a>5__2'
		.field private int32 '<b>5__3'
		.field private valuetype IlShape.ToyAwaiter '<>u__1'

		// Methods
		.method private final hidebysig newslot virtual 
			instance void MoveNext () cil managed 
		{
			.override method instance void [System.Runtime]System.Runtime.CompilerServices.IAsyncStateMachine::MoveNext()
			// Method begins at RVA 0x2618
			// Header size: 12
			// Code size: 412 (0x19c)
			.maxstack 3
			.locals init (
				[0] int32,
				[1] int32,
				[2] int32,
				[3] int32,
				[4] valuetype IlShape.ToyAwaiter,
				[5] valuetype IlShape.ToyAwaitable,
				[6] class [System.Runtime]System.Exception
			)

			IL_0000: ldarg.0
			IL_0001: ldfld int32 IlShape.Shapes/'<ReadThreeAsync>d__2'::'<>1__state'
			IL_0006: stloc.0
			.try
			{
				IL_0007: ldloc.0
				IL_0008: switch (IL_005c, IL_00cb, IL_0137)

				IL_0019: ldarg.0
				IL_001a: ldfld class IlShape.ToyDevice IlShape.Shapes/'<ReadThreeAsync>d__2'::d
				IL_001f: callvirt instance valuetype IlShape.ToyAwaitable IlShape.ToyDevice::ReadAsync()
				IL_0024: stloc.s 5
				IL_0026: ldloca.s 5
				IL_0028: call instance valuetype IlShape.ToyAwaiter IlShape.ToyAwaitable::GetAwaiter()
				IL_002d: stloc.s 4
				IL_002f: ldloca.s 4
				IL_0031: call instance bool IlShape.ToyAwaiter::get_IsCompleted()
				IL_0036: brtrue.s IL_0079

				IL_0038: ldarg.0
				IL_0039: ldc.i4.0
				IL_003a: dup
				IL_003b: stloc.0
				IL_003c: stfld int32 IlShape.Shapes/'<ReadThreeAsync>d__2'::'<>1__state'
				IL_0041: ldarg.0
				IL_0042: ldloc.s 4
				IL_0044: stfld valuetype IlShape.ToyAwaiter IlShape.Shapes/'<ReadThreeAsync>d__2'::'<>u__1'
				IL_0049: ldarg.0
				IL_004a: ldflda valuetype [System.Runtime]System.Runtime.CompilerServices.AsyncTaskMethodBuilder`1<int32> IlShape.Shapes/'<ReadThreeAsync>d__2'::'<>t__builder'
				IL_004f: ldloca.s 4
				IL_0051: ldarg.0
				IL_0052: call instance void valuetype [System.Runtime]System.Runtime.CompilerServices.AsyncTaskMethodBuilder`1<int32>::AwaitUnsafeOnCompleted<valuetype IlShape.ToyAwaiter, valuetype IlShape.Shapes/'<ReadThreeAsync>d__2'>(!!0&, !!1&)
				IL_0057: leave IL_019b

				IL_005c: ldarg.0
				IL_005d: ldfld valuetype IlShape.ToyAwaiter IlShape.Shapes/'<ReadThreeAsync>d__2'::'<>u__1'
				IL_0062: stloc.s 4
				IL_0064: ldarg.0
				IL_0065: ldflda valuetype IlShape.ToyAwaiter IlShape.Shapes/'<ReadThreeAsync>d__2'::'<>u__1'
				IL_006a: initobj IlShape.ToyAwaiter
				IL_0070: ldarg.0
				IL_0071: ldc.i4.m1
				IL_0072: dup
				IL_0073: stloc.0
				IL_0074: stfld int32 IlShape.Shapes/'<ReadThreeAsync>d__2'::'<>1__state'

				IL_0079: ldloca.s 4
				IL_007b: call instance int32 IlShape.ToyAwaiter::GetResult()
				IL_0080: stloc.3
				IL_0081: ldarg.0
				IL_0082: ldloc.3
				IL_0083: stfld int32 IlShape.Shapes/'<ReadThreeAsync>d__2'::'<a>5__2'
				IL_0088: ldarg.0
				IL_0089: ldfld class IlShape.ToyDevice IlShape.Shapes/'<ReadThreeAsync>d__2'::d
				IL_008e: callvirt instance valuetype IlShape.ToyAwaitable IlShape.ToyDevice::ReadAsync()
				IL_0093: stloc.s 5
				IL_0095: ldloca.s 5
				IL_0097: call instance valuetype IlShape.ToyAwaiter IlShape.ToyAwaitable::GetAwaiter()
				IL_009c: stloc.s 4
				IL_009e: ldloca.s 4
				IL_00a0: call instance bool IlShape.ToyAwaiter::get_IsCompleted()
				IL_00a5: brtrue.s IL_00e8

				IL_00a7: ldarg.0
				IL_00a8: ldc.i4.1
				IL_00a9: dup
				IL_00aa: stloc.0
				IL_00ab: stfld int32 IlShape.Shapes/'<ReadThreeAsync>d__2'::'<>1__state'
				IL_00b0: ldarg.0
				IL_00b1: ldloc.s 4
				IL_00b3: stfld valuetype IlShape.ToyAwaiter IlShape.Shapes/'<ReadThreeAsync>d__2'::'<>u__1'
				IL_00b8: ldarg.0
				IL_00b9: ldflda valuetype [System.Runtime]System.Runtime.CompilerServices.AsyncTaskMethodBuilder`1<int32> IlShape.Shapes/'<ReadThreeAsync>d__2'::'<>t__builder'
				IL_00be: ldloca.s 4
				IL_00c0: ldarg.0
				IL_00c1: call instance void valuetype [System.Runtime]System.Runtime.CompilerServices.AsyncTaskMethodBuilder`1<int32>::AwaitUnsafeOnCompleted<valuetype IlShape.ToyAwaiter, valuetype IlShape.Shapes/'<ReadThreeAsync>d__2'>(!!0&, !!1&)
				IL_00c6: leave IL_019b

				IL_00cb: ldarg.0
				IL_00cc: ldfld valuetype IlShape.ToyAwaiter IlShape.Shapes/'<ReadThreeAsync>d__2'::'<>u__1'
				IL_00d1: stloc.s 4
				IL_00d3: ldarg.0
				IL_00d4: ldflda valuetype IlShape.ToyAwaiter IlShape.Shapes/'<ReadThreeAsync>d__2'::'<>u__1'
				IL_00d9: initobj IlShape.ToyAwaiter
				IL_00df: ldarg.0
				IL_00e0: ldc.i4.m1
				IL_00e1: dup
				IL_00e2: stloc.0
				IL_00e3: stfld int32 IlShape.Shapes/'<ReadThreeAsync>d__2'::'<>1__state'

				IL_00e8: ldloca.s 4
				IL_00ea: call instance int32 IlShape.ToyAwaiter::GetResult()
				IL_00ef: stloc.3
				IL_00f0: ldarg.0
				IL_00f1: ldloc.3
				IL_00f2: stfld int32 IlShape.Shapes/'<ReadThreeAsync>d__2'::'<b>5__3'
				IL_00f7: ldarg.0
				IL_00f8: ldfld class IlShape.ToyDevice IlShape.Shapes/'<ReadThreeAsync>d__2'::d
				IL_00fd: callvirt instance valuetype IlShape.ToyAwaitable IlShape.ToyDevice::ReadAsync()
				IL_0102: stloc.s 5
				IL_0104: ldloca.s 5
				IL_0106: call instance valuetype IlShape.ToyAwaiter IlShape.ToyAwaitable::GetAwaiter()
				IL_010b: stloc.s 4
				IL_010d: ldloca.s 4
				IL_010f: call instance bool IlShape.ToyAwaiter::get_IsCompleted()
				IL_0114: brtrue.s IL_0154

				IL_0116: ldarg.0
				IL_0117: ldc.i4.2
				IL_0118: dup
				IL_0119: stloc.0
				IL_011a: stfld int32 IlShape.Shapes/'<ReadThreeAsync>d__2'::'<>1__state'
				IL_011f: ldarg.0
				IL_0120: ldloc.s 4
				IL_0122: stfld valuetype IlShape.ToyAwaiter IlShape.Shapes/'<ReadThreeAsync>d__2'::'<>u__1'
				IL_0127: ldarg.0
				IL_0128: ldflda valuetype [System.Runtime]System.Runtime.CompilerServices.AsyncTaskMethodBuilder`1<int32> IlShape.Shapes/'<ReadThreeAsync>d__2'::'<>t__builder'
				IL_012d: ldloca.s 4
				IL_012f: ldarg.0
				IL_0130: call instance void valuetype [System.Runtime]System.Runtime.CompilerServices.AsyncTaskMethodBuilder`1<int32>::AwaitUnsafeOnCompleted<valuetype IlShape.ToyAwaiter, valuetype IlShape.Shapes/'<ReadThreeAsync>d__2'>(!!0&, !!1&)
				IL_0135: leave.s IL_019b

				IL_0137: ldarg.0
				IL_0138: ldfld valuetype IlShape.ToyAwaiter IlShape.Shapes/'<ReadThreeAsync>d__2'::'<>u__1'
				IL_013d: stloc.s 4
				IL_013f: ldarg.0
				IL_0140: ldflda valuetype IlShape.ToyAwaiter IlShape.Shapes/'<ReadThreeAsync>d__2'::'<>u__1'
				IL_0145: initobj IlShape.ToyAwaiter
				IL_014b: ldarg.0
				IL_014c: ldc.i4.m1
				IL_014d: dup
				IL_014e: stloc.0
				IL_014f: stfld int32 IlShape.Shapes/'<ReadThreeAsync>d__2'::'<>1__state'

				IL_0154: ldloca.s 4
				IL_0156: call instance int32 IlShape.ToyAwaiter::GetResult()
				IL_015b: stloc.2
				IL_015c: ldarg.0
				IL_015d: ldfld int32 IlShape.Shapes/'<ReadThreeAsync>d__2'::'<a>5__2'
				IL_0162: ldarg.0
				IL_0163: ldfld int32 IlShape.Shapes/'<ReadThreeAsync>d__2'::'<b>5__3'
				IL_0168: add
				IL_0169: ldloc.2
				IL_016a: add
				IL_016b: stloc.1
				IL_016c: leave.s IL_0187
			} // end .try
			catch [System.Runtime]System.Exception
			{
				IL_016e: stloc.s 6
				IL_0170: ldarg.0
				IL_0171: ldc.i4.s -2
				IL_0173: stfld int32 IlShape.Shapes/'<ReadThreeAsync>d__2'::'<>1__state'
				IL_0178: ldarg.0
				IL_0179: ldflda valuetype [System.Runtime]System.Runtime.CompilerServices.AsyncTaskMethodBuilder`1<int32> IlShape.Shapes/'<ReadThreeAsync>d__2'::'<>t__builder'
				IL_017e: ldloc.s 6
				IL_0180: call instance void valuetype [System.Runtime]System.Runtime.CompilerServices.AsyncTaskMethodBuilder`1<int32>::SetException(class [System.Runtime]System.Exception)
				IL_0185: leave.s IL_019b
			} // end handler

			IL_0187: ldarg.0
			IL_0188: ldc.i4.s -2
			IL_018a: stfld int32 IlShape.Shapes/'<ReadThreeAsync>d__2'::'<>1__state'
			IL_018f: ldarg.0
			IL_0190: ldflda valuetype [System.Runtime]System.Runtime.CompilerServices.AsyncTaskMethodBuilder`1<int32> IlShape.Shapes/'<ReadThreeAsync>d__2'::'<>t__builder'
			IL_0195: ldloc.1
			IL_0196: call instance void valuetype [System.Runtime]System.Runtime.CompilerServices.AsyncTaskMethodBuilder`1<int32>::SetResult(!0)

			IL_019b: ret
		} // end of method '<ReadThreeAsync>d__2'::MoveNext

		.method private final hidebysig newslot virtual 
			instance void SetStateMachine (
				class [System.Runtime]System.Runtime.CompilerServices.IAsyncStateMachine stateMachine
			) cil managed 
		{
			.custom instance void [System.Runtime]System.Diagnostics.DebuggerHiddenAttribute::.ctor() = (
				01 00 00 00
			)
			.override method instance void [System.Runtime]System.Runtime.CompilerServices.IAsyncStateMachine::SetStateMachine(class [System.Runtime]System.Runtime.CompilerServices.IAsyncStateMachine)
			.param [1]
				.custom instance void [System.Runtime]System.Runtime.CompilerServices.NullableAttribute::.ctor(uint8) = (
					01 00 01 00 00
				)
			// Method begins at RVA 0x27dc
			// Header size: 1
			// Code size: 13 (0xd)
			.maxstack 8

			IL_0000: ldarg.0
			IL_0001: ldflda valuetype [System.Runtime]System.Runtime.CompilerServices.AsyncTaskMethodBuilder`1<int32> IlShape.Shapes/'<ReadThreeAsync>d__2'::'<>t__builder'
			IL_0006: ldarg.1
			IL_0007: call instance void valuetype [System.Runtime]System.Runtime.CompilerServices.AsyncTaskMethodBuilder`1<int32>::SetStateMachine(class [System.Runtime]System.Runtime.CompilerServices.IAsyncStateMachine)
			IL_000c: ret
		} // end of method '<ReadThreeAsync>d__2'::SetStateMachine

	} // end of class <ReadThreeAsync>d__2


	// Methods
	.method public hidebysig static 
		class [System.Runtime]System.Threading.Tasks.Task`1<int32> ReadOneAsync (
			class IlShape.ToyDevice d
		) cil managed 
	{
		.custom instance void [System.Runtime]System.Runtime.CompilerServices.NullableContextAttribute::.ctor(uint8) = (
			01 00 01 00 00
		)
		.custom instance void [System.Runtime]System.Runtime.CompilerServices.AsyncStateMachineAttribute::.ctor(class [System.Runtime]System.Type) = (
			01 00 21 49 6c 53 68 61 70 65 2e 53 68 61 70 65
			73 2b 3c 52 65 61 64 4f 6e 65 41 73 79 6e 63 3e
			64 5f 5f 30 00 00
		)
		// Method begins at RVA 0x20cc
		// Header size: 12
		// Code size: 55 (0x37)
		.maxstack 2
		.locals init (
			[0] valuetype IlShape.Shapes/'<ReadOneAsync>d__0'
		)

		IL_0000: ldloca.s 0
		IL_0002: call valuetype [System.Runtime]System.Runtime.CompilerServices.AsyncTaskMethodBuilder`1<!0> valuetype [System.Runtime]System.Runtime.CompilerServices.AsyncTaskMethodBuilder`1<int32>::Create()
		IL_0007: stfld valuetype [System.Runtime]System.Runtime.CompilerServices.AsyncTaskMethodBuilder`1<int32> IlShape.Shapes/'<ReadOneAsync>d__0'::'<>t__builder'
		IL_000c: ldloca.s 0
		IL_000e: ldarg.0
		IL_000f: stfld class IlShape.ToyDevice IlShape.Shapes/'<ReadOneAsync>d__0'::d
		IL_0014: ldloca.s 0
		IL_0016: ldc.i4.m1
		IL_0017: stfld int32 IlShape.Shapes/'<ReadOneAsync>d__0'::'<>1__state'
		IL_001c: ldloca.s 0
		IL_001e: ldflda valuetype [System.Runtime]System.Runtime.CompilerServices.AsyncTaskMethodBuilder`1<int32> IlShape.Shapes/'<ReadOneAsync>d__0'::'<>t__builder'
		IL_0023: ldloca.s 0
		IL_0025: call instance void valuetype [System.Runtime]System.Runtime.CompilerServices.AsyncTaskMethodBuilder`1<int32>::Start<valuetype IlShape.Shapes/'<ReadOneAsync>d__0'>(!!0&)
		IL_002a: ldloca.s 0
		IL_002c: ldflda valuetype [System.Runtime]System.Runtime.CompilerServices.AsyncTaskMethodBuilder`1<int32> IlShape.Shapes/'<ReadOneAsync>d__0'::'<>t__builder'
		IL_0031: call instance class [System.Runtime]System.Threading.Tasks.Task`1<!0> valuetype [System.Runtime]System.Runtime.CompilerServices.AsyncTaskMethodBuilder`1<int32>::get_Task()
		IL_0036: ret
	} // end of method Shapes::ReadOneAsync

	.method public hidebysig static 
		class [System.Runtime]System.Threading.Tasks.Task`1<int32> ReadLoopAsync (
			class IlShape.ToyDevice d
		) cil managed 
	{
		.custom instance void [System.Runtime]System.Runtime.CompilerServices.NullableContextAttribute::.ctor(uint8) = (
			01 00 01 00 00
		)
		.custom instance void [System.Runtime]System.Runtime.CompilerServices.AsyncStateMachineAttribute::.ctor(class [System.Runtime]System.Type) = (
			01 00 22 49 6c 53 68 61 70 65 2e 53 68 61 70 65
			73 2b 3c 52 65 61 64 4c 6f 6f 70 41 73 79 6e 63
			3e 64 5f 5f 31 00 00
		)
		// Method begins at RVA 0x2110
		// Header size: 12
		// Code size: 55 (0x37)
		.maxstack 2
		.locals init (
			[0] valuetype IlShape.Shapes/'<ReadLoopAsync>d__1'
		)

		IL_0000: ldloca.s 0
		IL_0002: call valuetype [System.Runtime]System.Runtime.CompilerServices.AsyncTaskMethodBuilder`1<!0> valuetype [System.Runtime]System.Runtime.CompilerServices.AsyncTaskMethodBuilder`1<int32>::Create()
		IL_0007: stfld valuetype [System.Runtime]System.Runtime.CompilerServices.AsyncTaskMethodBuilder`1<int32> IlShape.Shapes/'<ReadLoopAsync>d__1'::'<>t__builder'
		IL_000c: ldloca.s 0
		IL_000e: ldarg.0
		IL_000f: stfld class IlShape.ToyDevice IlShape.Shapes/'<ReadLoopAsync>d__1'::d
		IL_0014: ldloca.s 0
		IL_0016: ldc.i4.m1
		IL_0017: stfld int32 IlShape.Shapes/'<ReadLoopAsync>d__1'::'<>1__state'
		IL_001c: ldloca.s 0
		IL_001e: ldflda valuetype [System.Runtime]System.Runtime.CompilerServices.AsyncTaskMethodBuilder`1<int32> IlShape.Shapes/'<ReadLoopAsync>d__1'::'<>t__builder'
		IL_0023: ldloca.s 0
		IL_0025: call instance void valuetype [System.Runtime]System.Runtime.CompilerServices.AsyncTaskMethodBuilder`1<int32>::Start<valuetype IlShape.Shapes/'<ReadLoopAsync>d__1'>(!!0&)
		IL_002a: ldloca.s 0
		IL_002c: ldflda valuetype [System.Runtime]System.Runtime.CompilerServices.AsyncTaskMethodBuilder`1<int32> IlShape.Shapes/'<ReadLoopAsync>d__1'::'<>t__builder'
		IL_0031: call instance class [System.Runtime]System.Threading.Tasks.Task`1<!0> valuetype [System.Runtime]System.Runtime.CompilerServices.AsyncTaskMethodBuilder`1<int32>::get_Task()
		IL_0036: ret
	} // end of method Shapes::ReadLoopAsync

	.method public hidebysig static 
		class [System.Runtime]System.Threading.Tasks.Task`1<int32> ReadThreeAsync (
			class IlShape.ToyDevice d
		) cil managed 
	{
		.custom instance void [System.Runtime]System.Runtime.CompilerServices.NullableContextAttribute::.ctor(uint8) = (
			01 00 01 00 00
		)
		.custom instance void [System.Runtime]System.Runtime.CompilerServices.AsyncStateMachineAttribute::.ctor(class [System.Runtime]System.Type) = (
			01 00 23 49 6c 53 68 61 70 65 2e 53 68 61 70 65
			73 2b 3c 52 65 61 64 54 68 72 65 65 41 73 79 6e
			63 3e 64 5f 5f 32 00 00
		)
		// Method begins at RVA 0x2154
		// Header size: 12
		// Code size: 55 (0x37)
		.maxstack 2
		.locals init (
			[0] valuetype IlShape.Shapes/'<ReadThreeAsync>d__2'
		)

		IL_0000: ldloca.s 0
		IL_0002: call valuetype [System.Runtime]System.Runtime.CompilerServices.AsyncTaskMethodBuilder`1<!0> valuetype [System.Runtime]System.Runtime.CompilerServices.AsyncTaskMethodBuilder`1<int32>::Create()
		IL_0007: stfld valuetype [System.Runtime]System.Runtime.CompilerServices.AsyncTaskMethodBuilder`1<int32> IlShape.Shapes/'<ReadThreeAsync>d__2'::'<>t__builder'
		IL_000c: ldloca.s 0
		IL_000e: ldarg.0
		IL_000f: stfld class IlShape.ToyDevice IlShape.Shapes/'<ReadThreeAsync>d__2'::d
		IL_0014: ldloca.s 0
		IL_0016: ldc.i4.m1
		IL_0017: stfld int32 IlShape.Shapes/'<ReadThreeAsync>d__2'::'<>1__state'
		IL_001c: ldloca.s 0
		IL_001e: ldflda valuetype [System.Runtime]System.Runtime.CompilerServices.AsyncTaskMethodBuilder`1<int32> IlShape.Shapes/'<ReadThreeAsync>d__2'::'<>t__builder'
		IL_0023: ldloca.s 0
		IL_0025: call instance void valuetype [System.Runtime]System.Runtime.CompilerServices.AsyncTaskMethodBuilder`1<int32>::Start<valuetype IlShape.Shapes/'<ReadThreeAsync>d__2'>(!!0&)
		IL_002a: ldloca.s 0
		IL_002c: ldflda valuetype [System.Runtime]System.Runtime.CompilerServices.AsyncTaskMethodBuilder`1<int32> IlShape.Shapes/'<ReadThreeAsync>d__2'::'<>t__builder'
		IL_0031: call instance class [System.Runtime]System.Threading.Tasks.Task`1<!0> valuetype [System.Runtime]System.Runtime.CompilerServices.AsyncTaskMethodBuilder`1<int32>::get_Task()
		IL_0036: ret
	} // end of method Shapes::ReadThreeAsync

	.method public hidebysig static 
		valuetype [System.Runtime]System.Threading.Tasks.ValueTask`1<int32> ReadOneValueAsync (
			class IlShape.ToyDevice d
		) cil managed 
	{
		.custom instance void [System.Runtime]System.Runtime.CompilerServices.AsyncStateMachineAttribute::.ctor(class [System.Runtime]System.Type) = (
			01 00 26 49 6c 53 68 61 70 65 2e 53 68 61 70 65
			73 2b 3c 52 65 61 64 4f 6e 65 56 61 6c 75 65 41
			73 79 6e 63 3e 64 5f 5f 33 00 00
		)
		.param [1]
			.custom instance void [System.Runtime]System.Runtime.CompilerServices.NullableAttribute::.ctor(uint8) = (
				01 00 01 00 00
			)
		// Method begins at RVA 0x2198
		// Header size: 12
		// Code size: 55 (0x37)
		.maxstack 2
		.locals init (
			[0] valuetype IlShape.Shapes/'<ReadOneValueAsync>d__3'
		)

		IL_0000: ldloca.s 0
		IL_0002: call valuetype [System.Runtime]System.Runtime.CompilerServices.AsyncValueTaskMethodBuilder`1<!0> valuetype [System.Runtime]System.Runtime.CompilerServices.AsyncValueTaskMethodBuilder`1<int32>::Create()
		IL_0007: stfld valuetype [System.Runtime]System.Runtime.CompilerServices.AsyncValueTaskMethodBuilder`1<int32> IlShape.Shapes/'<ReadOneValueAsync>d__3'::'<>t__builder'
		IL_000c: ldloca.s 0
		IL_000e: ldarg.0
		IL_000f: stfld class IlShape.ToyDevice IlShape.Shapes/'<ReadOneValueAsync>d__3'::d
		IL_0014: ldloca.s 0
		IL_0016: ldc.i4.m1
		IL_0017: stfld int32 IlShape.Shapes/'<ReadOneValueAsync>d__3'::'<>1__state'
		IL_001c: ldloca.s 0
		IL_001e: ldflda valuetype [System.Runtime]System.Runtime.CompilerServices.AsyncValueTaskMethodBuilder`1<int32> IlShape.Shapes/'<ReadOneValueAsync>d__3'::'<>t__builder'
		IL_0023: ldloca.s 0
		IL_0025: call instance void valuetype [System.Runtime]System.Runtime.CompilerServices.AsyncValueTaskMethodBuilder`1<int32>::Start<valuetype IlShape.Shapes/'<ReadOneValueAsync>d__3'>(!!0&)
		IL_002a: ldloca.s 0
		IL_002c: ldflda valuetype [System.Runtime]System.Runtime.CompilerServices.AsyncValueTaskMethodBuilder`1<int32> IlShape.Shapes/'<ReadOneValueAsync>d__3'::'<>t__builder'
		IL_0031: call instance valuetype [System.Runtime]System.Threading.Tasks.ValueTask`1<!0> valuetype [System.Runtime]System.Runtime.CompilerServices.AsyncValueTaskMethodBuilder`1<int32>::get_Task()
		IL_0036: ret
	} // end of method Shapes::ReadOneValueAsync

	.method public hidebysig static 
		valuetype [System.Runtime]System.Threading.Tasks.ValueTask`1<int32> ReadOnePooledAsync (
			class IlShape.ToyDevice d
		) cil managed 
	{
		.custom instance void [System.Runtime]System.Runtime.CompilerServices.AsyncStateMachineAttribute::.ctor(class [System.Runtime]System.Type) = (
			01 00 27 49 6c 53 68 61 70 65 2e 53 68 61 70 65
			73 2b 3c 52 65 61 64 4f 6e 65 50 6f 6f 6c 65 64
			41 73 79 6e 63 3e 64 5f 5f 34 00 00
		)
		.custom instance void [System.Runtime]System.Runtime.CompilerServices.AsyncMethodBuilderAttribute::.ctor(class [System.Runtime]System.Type) = (
			01 00 80 98 53 79 73 74 65 6d 2e 52 75 6e 74 69
			6d 65 2e 43 6f 6d 70 69 6c 65 72 53 65 72 76 69
			63 65 73 2e 50 6f 6f 6c 69 6e 67 41 73 79 6e 63
			56 61 6c 75 65 54 61 73 6b 4d 65 74 68 6f 64 42
			75 69 6c 64 65 72 60 31 2c 20 53 79 73 74 65 6d
			2e 52 75 6e 74 69 6d 65 2c 20 56 65 72 73 69 6f
			6e 3d 31 30 2e 30 2e 30 2e 30 2c 20 43 75 6c 74
			75 72 65 3d 6e 65 75 74 72 61 6c 2c 20 50 75 62
			6c 69 63 4b 65 79 54 6f 6b 65 6e 3d 62 30 33 66
			35 66 37 66 31 31 64 35 30 61 33 61 00 00
		)
		.param [1]
			.custom instance void [System.Runtime]System.Runtime.CompilerServices.NullableAttribute::.ctor(uint8) = (
				01 00 01 00 00
			)
		// Method begins at RVA 0x21dc
		// Header size: 12
		// Code size: 55 (0x37)
		.maxstack 2
		.locals init (
			[0] valuetype IlShape.Shapes/'<ReadOnePooledAsync>d__4'
		)

		IL_0000: ldloca.s 0
		IL_0002: call valuetype [System.Runtime]System.Runtime.CompilerServices.PoolingAsyncValueTaskMethodBuilder`1<!0> valuetype [System.Runtime]System.Runtime.CompilerServices.PoolingAsyncValueTaskMethodBuilder`1<int32>::Create()
		IL_0007: stfld valuetype [System.Runtime]System.Runtime.CompilerServices.PoolingAsyncValueTaskMethodBuilder`1<int32> IlShape.Shapes/'<ReadOnePooledAsync>d__4'::'<>t__builder'
		IL_000c: ldloca.s 0
		IL_000e: ldarg.0
		IL_000f: stfld class IlShape.ToyDevice IlShape.Shapes/'<ReadOnePooledAsync>d__4'::d
		IL_0014: ldloca.s 0
		IL_0016: ldc.i4.m1
		IL_0017: stfld int32 IlShape.Shapes/'<ReadOnePooledAsync>d__4'::'<>1__state'
		IL_001c: ldloca.s 0
		IL_001e: ldflda valuetype [System.Runtime]System.Runtime.CompilerServices.PoolingAsyncValueTaskMethodBuilder`1<int32> IlShape.Shapes/'<ReadOnePooledAsync>d__4'::'<>t__builder'
		IL_0023: ldloca.s 0
		IL_0025: call instance void valuetype [System.Runtime]System.Runtime.CompilerServices.PoolingAsyncValueTaskMethodBuilder`1<int32>::Start<valuetype IlShape.Shapes/'<ReadOnePooledAsync>d__4'>(!!0&)
		IL_002a: ldloca.s 0
		IL_002c: ldflda valuetype [System.Runtime]System.Runtime.CompilerServices.PoolingAsyncValueTaskMethodBuilder`1<int32> IlShape.Shapes/'<ReadOnePooledAsync>d__4'::'<>t__builder'
		IL_0031: call instance valuetype [System.Runtime]System.Threading.Tasks.ValueTask`1<!0> valuetype [System.Runtime]System.Runtime.CompilerServices.PoolingAsyncValueTaskMethodBuilder`1<int32>::get_Task()
		IL_0036: ret
	} // end of method Shapes::ReadOnePooledAsync

} // end of class IlShape.Shapes
