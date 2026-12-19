// IL code: IlShape
.class public auto ansi abstract sealed beforefieldinit IlShape.Shapes
	extends [System.Runtime]System.Object
{
	// Nested Types
	.class nested private auto ansi sealed beforefieldinit '<ReadLoopAsync>d__1'
		extends [System.Runtime]System.Object
		implements [System.Runtime]System.Runtime.CompilerServices.IAsyncStateMachine
	{
		.custom instance void [System.Runtime]System.Runtime.CompilerServices.CompilerGeneratedAttribute::.ctor() = (
			01 00 00 00
		)
		// Fields
		.field public int32 '<>1__state'
		.field public valuetype [System.Runtime]System.Runtime.CompilerServices.AsyncTaskMethodBuilder`1<int32> '<>t__builder'
		.field public class IlShape.ToyDevice d
		.field private int32 '<sum>5__1'
		.field private int32 '<i>5__2'
		.field private int32 '<>s__3'
		.field private int32 '<>s__4'
		.field private valuetype IlShape.ToyAwaiter '<>u__1'

		// Methods
		.method public hidebysig specialname rtspecialname 
			instance void .ctor () cil managed 
		{
			// Method begins at RVA 0x228f
			// Header size: 1
			// Code size: 8 (0x8)
			.maxstack 8

			IL_0000: ldarg.0
			IL_0001: call instance void [System.Runtime]System.Object::.ctor()
			IL_0006: nop
			IL_0007: ret
		} // end of method '<ReadLoopAsync>d__1'::.ctor

		.method private final hidebysig newslot virtual 
			instance void MoveNext () cil managed 
		{
			.override method instance void [System.Runtime]System.Runtime.CompilerServices.IAsyncStateMachine::MoveNext()
			// Method begins at RVA 0x2298
			// Header size: 12
			// Code size: 305 (0x131)
			.maxstack 3
			.locals init (
				[0] int32,
				[1] int32,
				[2] valuetype IlShape.ToyAwaiter,
				[3] valuetype IlShape.ToyAwaitable,
				[4] class IlShape.Shapes/'<ReadLoopAsync>d__1',
				[5] int32,
				[6] bool,
				[7] class [System.Runtime]System.Exception
			)

			IL_0000: ldarg.0
			IL_0001: ldfld int32 IlShape.Shapes/'<ReadLoopAsync>d__1'::'<>1__state'
			IL_0006: stloc.0
			.try
			{
				IL_0007: ldloc.0
				IL_0008: brfalse.s IL_000c

				IL_000a: br.s IL_000e

				IL_000c: br.s IL_0016

				IL_000e: nop
				IL_000f: ldarg.0
				IL_0010: ldc.i4.0
				IL_0011: stfld int32 IlShape.Shapes/'<ReadLoopAsync>d__1'::'<sum>5__1'

				IL_0016: nop
				.try
				{
					IL_0017: ldloc.0
					IL_0018: brfalse.s IL_001c

					IL_001a: br.s IL_001e

					IL_001c: br.s IL_007c

					IL_001e: nop
					IL_001f: ldarg.0
					IL_0020: ldc.i4.0
					IL_0021: stfld int32 IlShape.Shapes/'<ReadLoopAsync>d__1'::'<i>5__2'
					IL_0026: br IL_00ca

					IL_002b: ldarg.0
					IL_002c: ldarg.0
					IL_002d: ldfld int32 IlShape.Shapes/'<ReadLoopAsync>d__1'::'<sum>5__1'
					IL_0032: stfld int32 IlShape.Shapes/'<ReadLoopAsync>d__1'::'<>s__3'
					IL_0037: ldarg.0
					IL_0038: ldfld class IlShape.ToyDevice IlShape.Shapes/'<ReadLoopAsync>d__1'::d
					IL_003d: callvirt instance valuetype IlShape.ToyAwaitable IlShape.ToyDevice::ReadAsync()
					IL_0042: stloc.3
					IL_0043: ldloca.s 3
					IL_0045: call instance valuetype IlShape.ToyAwaiter IlShape.ToyAwaitable::GetAwaiter()
					IL_004a: stloc.2
					IL_004b: ldloca.s 2
					IL_004d: call instance bool IlShape.ToyAwaiter::get_IsCompleted()
					IL_0052: brtrue.s IL_0098

					IL_0054: ldarg.0
					IL_0055: ldc.i4.0
					IL_0056: dup
					IL_0057: stloc.0
					IL_0058: stfld int32 IlShape.Shapes/'<ReadLoopAsync>d__1'::'<>1__state'
					IL_005d: ldarg.0
					IL_005e: ldloc.2
					IL_005f: stfld valuetype IlShape.ToyAwaiter IlShape.Shapes/'<ReadLoopAsync>d__1'::'<>u__1'
					IL_0064: ldarg.0
					IL_0065: stloc.s 4
					IL_0067: ldarg.0
					IL_0068: ldflda valuetype [System.Runtime]System.Runtime.CompilerServices.AsyncTaskMethodBuilder`1<int32> IlShape.Shapes/'<ReadLoopAsync>d__1'::'<>t__builder'
					IL_006d: ldloca.s 2
					IL_006f: ldloca.s 4
					IL_0071: call instance void valuetype [System.Runtime]System.Runtime.CompilerServices.AsyncTaskMethodBuilder`1<int32>::AwaitUnsafeOnCompleted<valuetype IlShape.ToyAwaiter, class IlShape.Shapes/'<ReadLoopAsync>d__1'>(!!0&, !!1&)
					IL_0076: nop
					IL_0077: leave IL_0130

					IL_007c: ldarg.0
					IL_007d: ldfld valuetype IlShape.ToyAwaiter IlShape.Shapes/'<ReadLoopAsync>d__1'::'<>u__1'
					IL_0082: stloc.2
					IL_0083: ldarg.0
					IL_0084: ldflda valuetype IlShape.ToyAwaiter IlShape.Shapes/'<ReadLoopAsync>d__1'::'<>u__1'
					IL_0089: initobj IlShape.ToyAwaiter
					IL_008f: ldarg.0
					IL_0090: ldc.i4.m1
					IL_0091: dup
					IL_0092: stloc.0
					IL_0093: stfld int32 IlShape.Shapes/'<ReadLoopAsync>d__1'::'<>1__state'

					IL_0098: ldarg.0
					IL_0099: ldloca.s 2
					IL_009b: call instance int32 IlShape.ToyAwaiter::GetResult()
					IL_00a0: stfld int32 IlShape.Shapes/'<ReadLoopAsync>d__1'::'<>s__4'
					IL_00a5: ldarg.0
					IL_00a6: ldarg.0
					IL_00a7: ldfld int32 IlShape.Shapes/'<ReadLoopAsync>d__1'::'<>s__3'
					IL_00ac: ldarg.0
					IL_00ad: ldfld int32 IlShape.Shapes/'<ReadLoopAsync>d__1'::'<>s__4'
					IL_00b2: add
					IL_00b3: stfld int32 IlShape.Shapes/'<ReadLoopAsync>d__1'::'<sum>5__1'
					IL_00b8: ldarg.0
					IL_00b9: ldfld int32 IlShape.Shapes/'<ReadLoopAsync>d__1'::'<i>5__2'
					IL_00be: stloc.s 5
					IL_00c0: ldarg.0
					IL_00c1: ldloc.s 5
					IL_00c3: ldc.i4.1
					IL_00c4: add
					IL_00c5: stfld int32 IlShape.Shapes/'<ReadLoopAsync>d__1'::'<i>5__2'

					IL_00ca: ldarg.0
					IL_00cb: ldfld int32 IlShape.Shapes/'<ReadLoopAsync>d__1'::'<i>5__2'
					IL_00d0: ldc.i4.3
					IL_00d1: clt
					IL_00d3: stloc.s 6
					IL_00d5: ldloc.s 6
					IL_00d7: brtrue IL_002b

					IL_00dc: nop
					IL_00dd: leave.s IL_00f8
				} // end .try
				finally
				{
					IL_00df: ldloc.0
					IL_00e0: ldc.i4.0
					IL_00e1: bge.s IL_00f7

					IL_00e3: nop
					IL_00e4: ldarg.0
					IL_00e5: ldarg.0
					IL_00e6: ldfld int32 IlShape.Shapes/'<ReadLoopAsync>d__1'::'<sum>5__1'
					IL_00eb: ldc.i4 1000
					IL_00f0: add
					IL_00f1: stfld int32 IlShape.Shapes/'<ReadLoopAsync>d__1'::'<sum>5__1'
					IL_00f6: nop

					IL_00f7: endfinally
				} // end handler

				IL_00f8: ldarg.0
				IL_00f9: ldfld int32 IlShape.Shapes/'<ReadLoopAsync>d__1'::'<sum>5__1'
				IL_00fe: stloc.1
				IL_00ff: leave.s IL_011b
			} // end .try
			catch [System.Runtime]System.Exception
			{
				IL_0101: stloc.s 7
				IL_0103: ldarg.0
				IL_0104: ldc.i4.s -2
				IL_0106: stfld int32 IlShape.Shapes/'<ReadLoopAsync>d__1'::'<>1__state'
				IL_010b: ldarg.0
				IL_010c: ldflda valuetype [System.Runtime]System.Runtime.CompilerServices.AsyncTaskMethodBuilder`1<int32> IlShape.Shapes/'<ReadLoopAsync>d__1'::'<>t__builder'
				IL_0111: ldloc.s 7
				IL_0113: call instance void valuetype [System.Runtime]System.Runtime.CompilerServices.AsyncTaskMethodBuilder`1<int32>::SetException(class [System.Runtime]System.Exception)
				IL_0118: nop
				IL_0119: leave.s IL_0130
			} // end handler

			IL_011b: ldarg.0
			IL_011c: ldc.i4.s -2
			IL_011e: stfld int32 IlShape.Shapes/'<ReadLoopAsync>d__1'::'<>1__state'
			IL_0123: ldarg.0
			IL_0124: ldflda valuetype [System.Runtime]System.Runtime.CompilerServices.AsyncTaskMethodBuilder`1<int32> IlShape.Shapes/'<ReadLoopAsync>d__1'::'<>t__builder'
			IL_0129: ldloc.1
			IL_012a: call instance void valuetype [System.Runtime]System.Runtime.CompilerServices.AsyncTaskMethodBuilder`1<int32>::SetResult(!0)
			IL_012f: nop

			IL_0130: ret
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
			// Method begins at RVA 0x23f4
			// Header size: 1
			// Code size: 1 (0x1)
			.maxstack 8

			IL_0000: ret
		} // end of method '<ReadLoopAsync>d__1'::SetStateMachine

	} // end of class <ReadLoopAsync>d__1

	.class nested private auto ansi sealed beforefieldinit '<ReadOneAsync>d__0'
		extends [System.Runtime]System.Object
		implements [System.Runtime]System.Runtime.CompilerServices.IAsyncStateMachine
	{
		.custom instance void [System.Runtime]System.Runtime.CompilerServices.CompilerGeneratedAttribute::.ctor() = (
			01 00 00 00
		)
		// Fields
		.field public int32 '<>1__state'
		.field public valuetype [System.Runtime]System.Runtime.CompilerServices.AsyncTaskMethodBuilder`1<int32> '<>t__builder'
		.field public class IlShape.ToyDevice d
		.field private int32 '<>s__1'
		.field private valuetype IlShape.ToyAwaiter '<>u__1'

		// Methods
		.method public hidebysig specialname rtspecialname 
			instance void .ctor () cil managed 
		{
			// Method begins at RVA 0x23f6
			// Header size: 1
			// Code size: 8 (0x8)
			.maxstack 8

			IL_0000: ldarg.0
			IL_0001: call instance void [System.Runtime]System.Object::.ctor()
			IL_0006: nop
			IL_0007: ret
		} // end of method '<ReadOneAsync>d__0'::.ctor

		.method private final hidebysig newslot virtual 
			instance void MoveNext () cil managed 
		{
			.override method instance void [System.Runtime]System.Runtime.CompilerServices.IAsyncStateMachine::MoveNext()
			// Method begins at RVA 0x2400
			// Header size: 12
			// Code size: 178 (0xb2)
			.maxstack 3
			.locals init (
				[0] int32,
				[1] int32,
				[2] valuetype IlShape.ToyAwaiter,
				[3] valuetype IlShape.ToyAwaitable,
				[4] class IlShape.Shapes/'<ReadOneAsync>d__0',
				[5] class [System.Runtime]System.Exception
			)

			IL_0000: ldarg.0
			IL_0001: ldfld int32 IlShape.Shapes/'<ReadOneAsync>d__0'::'<>1__state'
			IL_0006: stloc.0
			.try
			{
				IL_0007: ldloc.0
				IL_0008: brfalse.s IL_000c

				IL_000a: br.s IL_000e

				IL_000c: br.s IL_0050

				IL_000e: ldarg.0
				IL_000f: ldfld class IlShape.ToyDevice IlShape.Shapes/'<ReadOneAsync>d__0'::d
				IL_0014: callvirt instance valuetype IlShape.ToyAwaitable IlShape.ToyDevice::ReadAsync()
				IL_0019: stloc.3
				IL_001a: ldloca.s 3
				IL_001c: call instance valuetype IlShape.ToyAwaiter IlShape.ToyAwaitable::GetAwaiter()
				IL_0021: stloc.2
				IL_0022: ldloca.s 2
				IL_0024: call instance bool IlShape.ToyAwaiter::get_IsCompleted()
				IL_0029: brtrue.s IL_006c

				IL_002b: ldarg.0
				IL_002c: ldc.i4.0
				IL_002d: dup
				IL_002e: stloc.0
				IL_002f: stfld int32 IlShape.Shapes/'<ReadOneAsync>d__0'::'<>1__state'
				IL_0034: ldarg.0
				IL_0035: ldloc.2
				IL_0036: stfld valuetype IlShape.ToyAwaiter IlShape.Shapes/'<ReadOneAsync>d__0'::'<>u__1'
				IL_003b: ldarg.0
				IL_003c: stloc.s 4
				IL_003e: ldarg.0
				IL_003f: ldflda valuetype [System.Runtime]System.Runtime.CompilerServices.AsyncTaskMethodBuilder`1<int32> IlShape.Shapes/'<ReadOneAsync>d__0'::'<>t__builder'
				IL_0044: ldloca.s 2
				IL_0046: ldloca.s 4
				IL_0048: call instance void valuetype [System.Runtime]System.Runtime.CompilerServices.AsyncTaskMethodBuilder`1<int32>::AwaitUnsafeOnCompleted<valuetype IlShape.ToyAwaiter, class IlShape.Shapes/'<ReadOneAsync>d__0'>(!!0&, !!1&)
				IL_004d: nop
				IL_004e: leave.s IL_00b1

				IL_0050: ldarg.0
				IL_0051: ldfld valuetype IlShape.ToyAwaiter IlShape.Shapes/'<ReadOneAsync>d__0'::'<>u__1'
				IL_0056: stloc.2
				IL_0057: ldarg.0
				IL_0058: ldflda valuetype IlShape.ToyAwaiter IlShape.Shapes/'<ReadOneAsync>d__0'::'<>u__1'
				IL_005d: initobj IlShape.ToyAwaiter
				IL_0063: ldarg.0
				IL_0064: ldc.i4.m1
				IL_0065: dup
				IL_0066: stloc.0
				IL_0067: stfld int32 IlShape.Shapes/'<ReadOneAsync>d__0'::'<>1__state'

				IL_006c: ldarg.0
				IL_006d: ldloca.s 2
				IL_006f: call instance int32 IlShape.ToyAwaiter::GetResult()
				IL_0074: stfld int32 IlShape.Shapes/'<ReadOneAsync>d__0'::'<>s__1'
				IL_0079: ldarg.0
				IL_007a: ldfld int32 IlShape.Shapes/'<ReadOneAsync>d__0'::'<>s__1'
				IL_007f: stloc.1
				IL_0080: leave.s IL_009c
			} // end .try
			catch [System.Runtime]System.Exception
			{
				IL_0082: stloc.s 5
				IL_0084: ldarg.0
				IL_0085: ldc.i4.s -2
				IL_0087: stfld int32 IlShape.Shapes/'<ReadOneAsync>d__0'::'<>1__state'
				IL_008c: ldarg.0
				IL_008d: ldflda valuetype [System.Runtime]System.Runtime.CompilerServices.AsyncTaskMethodBuilder`1<int32> IlShape.Shapes/'<ReadOneAsync>d__0'::'<>t__builder'
				IL_0092: ldloc.s 5
				IL_0094: call instance void valuetype [System.Runtime]System.Runtime.CompilerServices.AsyncTaskMethodBuilder`1<int32>::SetException(class [System.Runtime]System.Exception)
				IL_0099: nop
				IL_009a: leave.s IL_00b1
			} // end handler

			IL_009c: ldarg.0
			IL_009d: ldc.i4.s -2
			IL_009f: stfld int32 IlShape.Shapes/'<ReadOneAsync>d__0'::'<>1__state'
			IL_00a4: ldarg.0
			IL_00a5: ldflda valuetype [System.Runtime]System.Runtime.CompilerServices.AsyncTaskMethodBuilder`1<int32> IlShape.Shapes/'<ReadOneAsync>d__0'::'<>t__builder'
			IL_00aa: ldloc.1
			IL_00ab: call instance void valuetype [System.Runtime]System.Runtime.CompilerServices.AsyncTaskMethodBuilder`1<int32>::SetResult(!0)
			IL_00b0: nop

			IL_00b1: ret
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
			// Method begins at RVA 0x24d0
			// Header size: 1
			// Code size: 1 (0x1)
			.maxstack 8

			IL_0000: ret
		} // end of method '<ReadOneAsync>d__0'::SetStateMachine

	} // end of class <ReadOneAsync>d__0

	.class nested private auto ansi sealed beforefieldinit '<ReadOnePooledAsync>d__4'
		extends [System.Runtime]System.Object
		implements [System.Runtime]System.Runtime.CompilerServices.IAsyncStateMachine
	{
		.custom instance void [System.Runtime]System.Runtime.CompilerServices.CompilerGeneratedAttribute::.ctor() = (
			01 00 00 00
		)
		// Fields
		.field public int32 '<>1__state'
		.field public valuetype [System.Runtime]System.Runtime.CompilerServices.PoolingAsyncValueTaskMethodBuilder`1<int32> '<>t__builder'
		.field public class IlShape.ToyDevice d
		.field private int32 '<>s__1'
		.field private valuetype IlShape.ToyAwaiter '<>u__1'

		// Methods
		.method public hidebysig specialname rtspecialname 
			instance void .ctor () cil managed 
		{
			// Method begins at RVA 0x24d2
			// Header size: 1
			// Code size: 8 (0x8)
			.maxstack 8

			IL_0000: ldarg.0
			IL_0001: call instance void [System.Runtime]System.Object::.ctor()
			IL_0006: nop
			IL_0007: ret
		} // end of method '<ReadOnePooledAsync>d__4'::.ctor

		.method private final hidebysig newslot virtual 
			instance void MoveNext () cil managed 
		{
			.override method instance void [System.Runtime]System.Runtime.CompilerServices.IAsyncStateMachine::MoveNext()
			// Method begins at RVA 0x24dc
			// Header size: 12
			// Code size: 178 (0xb2)
			.maxstack 3
			.locals init (
				[0] int32,
				[1] int32,
				[2] valuetype IlShape.ToyAwaiter,
				[3] valuetype IlShape.ToyAwaitable,
				[4] class IlShape.Shapes/'<ReadOnePooledAsync>d__4',
				[5] class [System.Runtime]System.Exception
			)

			IL_0000: ldarg.0
			IL_0001: ldfld int32 IlShape.Shapes/'<ReadOnePooledAsync>d__4'::'<>1__state'
			IL_0006: stloc.0
			.try
			{
				IL_0007: ldloc.0
				IL_0008: brfalse.s IL_000c

				IL_000a: br.s IL_000e

				IL_000c: br.s IL_0050

				IL_000e: ldarg.0
				IL_000f: ldfld class IlShape.ToyDevice IlShape.Shapes/'<ReadOnePooledAsync>d__4'::d
				IL_0014: callvirt instance valuetype IlShape.ToyAwaitable IlShape.ToyDevice::ReadAsync()
				IL_0019: stloc.3
				IL_001a: ldloca.s 3
				IL_001c: call instance valuetype IlShape.ToyAwaiter IlShape.ToyAwaitable::GetAwaiter()
				IL_0021: stloc.2
				IL_0022: ldloca.s 2
				IL_0024: call instance bool IlShape.ToyAwaiter::get_IsCompleted()
				IL_0029: brtrue.s IL_006c

				IL_002b: ldarg.0
				IL_002c: ldc.i4.0
				IL_002d: dup
				IL_002e: stloc.0
				IL_002f: stfld int32 IlShape.Shapes/'<ReadOnePooledAsync>d__4'::'<>1__state'
				IL_0034: ldarg.0
				IL_0035: ldloc.2
				IL_0036: stfld valuetype IlShape.ToyAwaiter IlShape.Shapes/'<ReadOnePooledAsync>d__4'::'<>u__1'
				IL_003b: ldarg.0
				IL_003c: stloc.s 4
				IL_003e: ldarg.0
				IL_003f: ldflda valuetype [System.Runtime]System.Runtime.CompilerServices.PoolingAsyncValueTaskMethodBuilder`1<int32> IlShape.Shapes/'<ReadOnePooledAsync>d__4'::'<>t__builder'
				IL_0044: ldloca.s 2
				IL_0046: ldloca.s 4
				IL_0048: call instance void valuetype [System.Runtime]System.Runtime.CompilerServices.PoolingAsyncValueTaskMethodBuilder`1<int32>::AwaitUnsafeOnCompleted<valuetype IlShape.ToyAwaiter, class IlShape.Shapes/'<ReadOnePooledAsync>d__4'>(!!0&, !!1&)
				IL_004d: nop
				IL_004e: leave.s IL_00b1

				IL_0050: ldarg.0
				IL_0051: ldfld valuetype IlShape.ToyAwaiter IlShape.Shapes/'<ReadOnePooledAsync>d__4'::'<>u__1'
				IL_0056: stloc.2
				IL_0057: ldarg.0
				IL_0058: ldflda valuetype IlShape.ToyAwaiter IlShape.Shapes/'<ReadOnePooledAsync>d__4'::'<>u__1'
				IL_005d: initobj IlShape.ToyAwaiter
				IL_0063: ldarg.0
				IL_0064: ldc.i4.m1
				IL_0065: dup
				IL_0066: stloc.0
				IL_0067: stfld int32 IlShape.Shapes/'<ReadOnePooledAsync>d__4'::'<>1__state'

				IL_006c: ldarg.0
				IL_006d: ldloca.s 2
				IL_006f: call instance int32 IlShape.ToyAwaiter::GetResult()
				IL_0074: stfld int32 IlShape.Shapes/'<ReadOnePooledAsync>d__4'::'<>s__1'
				IL_0079: ldarg.0
				IL_007a: ldfld int32 IlShape.Shapes/'<ReadOnePooledAsync>d__4'::'<>s__1'
				IL_007f: stloc.1
				IL_0080: leave.s IL_009c
			} // end .try
			catch [System.Runtime]System.Exception
			{
				IL_0082: stloc.s 5
				IL_0084: ldarg.0
				IL_0085: ldc.i4.s -2
				IL_0087: stfld int32 IlShape.Shapes/'<ReadOnePooledAsync>d__4'::'<>1__state'
				IL_008c: ldarg.0
				IL_008d: ldflda valuetype [System.Runtime]System.Runtime.CompilerServices.PoolingAsyncValueTaskMethodBuilder`1<int32> IlShape.Shapes/'<ReadOnePooledAsync>d__4'::'<>t__builder'
				IL_0092: ldloc.s 5
				IL_0094: call instance void valuetype [System.Runtime]System.Runtime.CompilerServices.PoolingAsyncValueTaskMethodBuilder`1<int32>::SetException(class [System.Runtime]System.Exception)
				IL_0099: nop
				IL_009a: leave.s IL_00b1
			} // end handler

			IL_009c: ldarg.0
			IL_009d: ldc.i4.s -2
			IL_009f: stfld int32 IlShape.Shapes/'<ReadOnePooledAsync>d__4'::'<>1__state'
			IL_00a4: ldarg.0
			IL_00a5: ldflda valuetype [System.Runtime]System.Runtime.CompilerServices.PoolingAsyncValueTaskMethodBuilder`1<int32> IlShape.Shapes/'<ReadOnePooledAsync>d__4'::'<>t__builder'
			IL_00aa: ldloc.1
			IL_00ab: call instance void valuetype [System.Runtime]System.Runtime.CompilerServices.PoolingAsyncValueTaskMethodBuilder`1<int32>::SetResult(!0)
			IL_00b0: nop

			IL_00b1: ret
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
			// Method begins at RVA 0x25ac
			// Header size: 1
			// Code size: 1 (0x1)
			.maxstack 8

			IL_0000: ret
		} // end of method '<ReadOnePooledAsync>d__4'::SetStateMachine

	} // end of class <ReadOnePooledAsync>d__4

	.class nested private auto ansi sealed beforefieldinit '<ReadOneValueAsync>d__3'
		extends [System.Runtime]System.Object
		implements [System.Runtime]System.Runtime.CompilerServices.IAsyncStateMachine
	{
		.custom instance void [System.Runtime]System.Runtime.CompilerServices.CompilerGeneratedAttribute::.ctor() = (
			01 00 00 00
		)
		// Fields
		.field public int32 '<>1__state'
		.field public valuetype [System.Runtime]System.Runtime.CompilerServices.AsyncValueTaskMethodBuilder`1<int32> '<>t__builder'
		.field public class IlShape.ToyDevice d
		.field private int32 '<>s__1'
		.field private valuetype IlShape.ToyAwaiter '<>u__1'

		// Methods
		.method public hidebysig specialname rtspecialname 
			instance void .ctor () cil managed 
		{
			// Method begins at RVA 0x25ae
			// Header size: 1
			// Code size: 8 (0x8)
			.maxstack 8

			IL_0000: ldarg.0
			IL_0001: call instance void [System.Runtime]System.Object::.ctor()
			IL_0006: nop
			IL_0007: ret
		} // end of method '<ReadOneValueAsync>d__3'::.ctor

		.method private final hidebysig newslot virtual 
			instance void MoveNext () cil managed 
		{
			.override method instance void [System.Runtime]System.Runtime.CompilerServices.IAsyncStateMachine::MoveNext()
			// Method begins at RVA 0x25b8
			// Header size: 12
			// Code size: 178 (0xb2)
			.maxstack 3
			.locals init (
				[0] int32,
				[1] int32,
				[2] valuetype IlShape.ToyAwaiter,
				[3] valuetype IlShape.ToyAwaitable,
				[4] class IlShape.Shapes/'<ReadOneValueAsync>d__3',
				[5] class [System.Runtime]System.Exception
			)

			IL_0000: ldarg.0
			IL_0001: ldfld int32 IlShape.Shapes/'<ReadOneValueAsync>d__3'::'<>1__state'
			IL_0006: stloc.0
			.try
			{
				IL_0007: ldloc.0
				IL_0008: brfalse.s IL_000c

				IL_000a: br.s IL_000e

				IL_000c: br.s IL_0050

				IL_000e: ldarg.0
				IL_000f: ldfld class IlShape.ToyDevice IlShape.Shapes/'<ReadOneValueAsync>d__3'::d
				IL_0014: callvirt instance valuetype IlShape.ToyAwaitable IlShape.ToyDevice::ReadAsync()
				IL_0019: stloc.3
				IL_001a: ldloca.s 3
				IL_001c: call instance valuetype IlShape.ToyAwaiter IlShape.ToyAwaitable::GetAwaiter()
				IL_0021: stloc.2
				IL_0022: ldloca.s 2
				IL_0024: call instance bool IlShape.ToyAwaiter::get_IsCompleted()
				IL_0029: brtrue.s IL_006c

				IL_002b: ldarg.0
				IL_002c: ldc.i4.0
				IL_002d: dup
				IL_002e: stloc.0
				IL_002f: stfld int32 IlShape.Shapes/'<ReadOneValueAsync>d__3'::'<>1__state'
				IL_0034: ldarg.0
				IL_0035: ldloc.2
				IL_0036: stfld valuetype IlShape.ToyAwaiter IlShape.Shapes/'<ReadOneValueAsync>d__3'::'<>u__1'
				IL_003b: ldarg.0
				IL_003c: stloc.s 4
				IL_003e: ldarg.0
				IL_003f: ldflda valuetype [System.Runtime]System.Runtime.CompilerServices.AsyncValueTaskMethodBuilder`1<int32> IlShape.Shapes/'<ReadOneValueAsync>d__3'::'<>t__builder'
				IL_0044: ldloca.s 2
				IL_0046: ldloca.s 4
				IL_0048: call instance void valuetype [System.Runtime]System.Runtime.CompilerServices.AsyncValueTaskMethodBuilder`1<int32>::AwaitUnsafeOnCompleted<valuetype IlShape.ToyAwaiter, class IlShape.Shapes/'<ReadOneValueAsync>d__3'>(!!0&, !!1&)
				IL_004d: nop
				IL_004e: leave.s IL_00b1

				IL_0050: ldarg.0
				IL_0051: ldfld valuetype IlShape.ToyAwaiter IlShape.Shapes/'<ReadOneValueAsync>d__3'::'<>u__1'
				IL_0056: stloc.2
				IL_0057: ldarg.0
				IL_0058: ldflda valuetype IlShape.ToyAwaiter IlShape.Shapes/'<ReadOneValueAsync>d__3'::'<>u__1'
				IL_005d: initobj IlShape.ToyAwaiter
				IL_0063: ldarg.0
				IL_0064: ldc.i4.m1
				IL_0065: dup
				IL_0066: stloc.0
				IL_0067: stfld int32 IlShape.Shapes/'<ReadOneValueAsync>d__3'::'<>1__state'

				IL_006c: ldarg.0
				IL_006d: ldloca.s 2
				IL_006f: call instance int32 IlShape.ToyAwaiter::GetResult()
				IL_0074: stfld int32 IlShape.Shapes/'<ReadOneValueAsync>d__3'::'<>s__1'
				IL_0079: ldarg.0
				IL_007a: ldfld int32 IlShape.Shapes/'<ReadOneValueAsync>d__3'::'<>s__1'
				IL_007f: stloc.1
				IL_0080: leave.s IL_009c
			} // end .try
			catch [System.Runtime]System.Exception
			{
				IL_0082: stloc.s 5
				IL_0084: ldarg.0
				IL_0085: ldc.i4.s -2
				IL_0087: stfld int32 IlShape.Shapes/'<ReadOneValueAsync>d__3'::'<>1__state'
				IL_008c: ldarg.0
				IL_008d: ldflda valuetype [System.Runtime]System.Runtime.CompilerServices.AsyncValueTaskMethodBuilder`1<int32> IlShape.Shapes/'<ReadOneValueAsync>d__3'::'<>t__builder'
				IL_0092: ldloc.s 5
				IL_0094: call instance void valuetype [System.Runtime]System.Runtime.CompilerServices.AsyncValueTaskMethodBuilder`1<int32>::SetException(class [System.Runtime]System.Exception)
				IL_0099: nop
				IL_009a: leave.s IL_00b1
			} // end handler

			IL_009c: ldarg.0
			IL_009d: ldc.i4.s -2
			IL_009f: stfld int32 IlShape.Shapes/'<ReadOneValueAsync>d__3'::'<>1__state'
			IL_00a4: ldarg.0
			IL_00a5: ldflda valuetype [System.Runtime]System.Runtime.CompilerServices.AsyncValueTaskMethodBuilder`1<int32> IlShape.Shapes/'<ReadOneValueAsync>d__3'::'<>t__builder'
			IL_00aa: ldloc.1
			IL_00ab: call instance void valuetype [System.Runtime]System.Runtime.CompilerServices.AsyncValueTaskMethodBuilder`1<int32>::SetResult(!0)
			IL_00b0: nop

			IL_00b1: ret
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
			// Method begins at RVA 0x2688
			// Header size: 1
			// Code size: 1 (0x1)
			.maxstack 8

			IL_0000: ret
		} // end of method '<ReadOneValueAsync>d__3'::SetStateMachine

	} // end of class <ReadOneValueAsync>d__3

	.class nested private auto ansi sealed beforefieldinit '<ReadThreeAsync>d__2'
		extends [System.Runtime]System.Object
		implements [System.Runtime]System.Runtime.CompilerServices.IAsyncStateMachine
	{
		.custom instance void [System.Runtime]System.Runtime.CompilerServices.CompilerGeneratedAttribute::.ctor() = (
			01 00 00 00
		)
		// Fields
		.field public int32 '<>1__state'
		.field public valuetype [System.Runtime]System.Runtime.CompilerServices.AsyncTaskMethodBuilder`1<int32> '<>t__builder'
		.field public class IlShape.ToyDevice d
		.field private int32 '<a>5__1'
		.field private int32 '<b>5__2'
		.field private int32 '<c>5__3'
		.field private int32 '<>s__4'
		.field private int32 '<>s__5'
		.field private int32 '<>s__6'
		.field private valuetype IlShape.ToyAwaiter '<>u__1'

		// Methods
		.method public hidebysig specialname rtspecialname 
			instance void .ctor () cil managed 
		{
			// Method begins at RVA 0x268a
			// Header size: 1
			// Code size: 8 (0x8)
			.maxstack 8

			IL_0000: ldarg.0
			IL_0001: call instance void [System.Runtime]System.Object::.ctor()
			IL_0006: nop
			IL_0007: ret
		} // end of method '<ReadThreeAsync>d__2'::.ctor

		.method private final hidebysig newslot virtual 
			instance void MoveNext () cil managed 
		{
			.override method instance void [System.Runtime]System.Runtime.CompilerServices.IAsyncStateMachine::MoveNext()
			// Method begins at RVA 0x2694
			// Header size: 12
			// Code size: 480 (0x1e0)
			.maxstack 3
			.locals init (
				[0] int32,
				[1] int32,
				[2] valuetype IlShape.ToyAwaiter,
				[3] valuetype IlShape.ToyAwaitable,
				[4] class IlShape.Shapes/'<ReadThreeAsync>d__2',
				[5] valuetype IlShape.ToyAwaiter,
				[6] valuetype IlShape.ToyAwaiter,
				[7] class [System.Runtime]System.Exception
			)

			IL_0000: ldarg.0
			IL_0001: ldfld int32 IlShape.Shapes/'<ReadThreeAsync>d__2'::'<>1__state'
			IL_0006: stloc.0
			.try
			{
				IL_0007: ldloc.0
				IL_0008: switch (IL_001b, IL_001d, IL_0022)

				IL_0019: br.s IL_0027

				IL_001b: br.s IL_006d

				IL_001d: br IL_00e9

				IL_0022: br IL_0163

				IL_0027: nop
				IL_0028: ldarg.0
				IL_0029: ldfld class IlShape.ToyDevice IlShape.Shapes/'<ReadThreeAsync>d__2'::d
				IL_002e: callvirt instance valuetype IlShape.ToyAwaitable IlShape.ToyDevice::ReadAsync()
				IL_0033: stloc.3
				IL_0034: ldloca.s 3
				IL_0036: call instance valuetype IlShape.ToyAwaiter IlShape.ToyAwaitable::GetAwaiter()
				IL_003b: stloc.2
				IL_003c: ldloca.s 2
				IL_003e: call instance bool IlShape.ToyAwaiter::get_IsCompleted()
				IL_0043: brtrue.s IL_0089

				IL_0045: ldarg.0
				IL_0046: ldc.i4.0
				IL_0047: dup
				IL_0048: stloc.0
				IL_0049: stfld int32 IlShape.Shapes/'<ReadThreeAsync>d__2'::'<>1__state'
				IL_004e: ldarg.0
				IL_004f: ldloc.2
				IL_0050: stfld valuetype IlShape.ToyAwaiter IlShape.Shapes/'<ReadThreeAsync>d__2'::'<>u__1'
				IL_0055: ldarg.0
				IL_0056: stloc.s 4
				IL_0058: ldarg.0
				IL_0059: ldflda valuetype [System.Runtime]System.Runtime.CompilerServices.AsyncTaskMethodBuilder`1<int32> IlShape.Shapes/'<ReadThreeAsync>d__2'::'<>t__builder'
				IL_005e: ldloca.s 2
				IL_0060: ldloca.s 4
				IL_0062: call instance void valuetype [System.Runtime]System.Runtime.CompilerServices.AsyncTaskMethodBuilder`1<int32>::AwaitUnsafeOnCompleted<valuetype IlShape.ToyAwaiter, class IlShape.Shapes/'<ReadThreeAsync>d__2'>(!!0&, !!1&)
				IL_0067: nop
				IL_0068: leave IL_01df

				IL_006d: ldarg.0
				IL_006e: ldfld valuetype IlShape.ToyAwaiter IlShape.Shapes/'<ReadThreeAsync>d__2'::'<>u__1'
				IL_0073: stloc.2
				IL_0074: ldarg.0
				IL_0075: ldflda valuetype IlShape.ToyAwaiter IlShape.Shapes/'<ReadThreeAsync>d__2'::'<>u__1'
				IL_007a: initobj IlShape.ToyAwaiter
				IL_0080: ldarg.0
				IL_0081: ldc.i4.m1
				IL_0082: dup
				IL_0083: stloc.0
				IL_0084: stfld int32 IlShape.Shapes/'<ReadThreeAsync>d__2'::'<>1__state'

				IL_0089: ldarg.0
				IL_008a: ldloca.s 2
				IL_008c: call instance int32 IlShape.ToyAwaiter::GetResult()
				IL_0091: stfld int32 IlShape.Shapes/'<ReadThreeAsync>d__2'::'<>s__4'
				IL_0096: ldarg.0
				IL_0097: ldarg.0
				IL_0098: ldfld int32 IlShape.Shapes/'<ReadThreeAsync>d__2'::'<>s__4'
				IL_009d: stfld int32 IlShape.Shapes/'<ReadThreeAsync>d__2'::'<a>5__1'
				IL_00a2: ldarg.0
				IL_00a3: ldfld class IlShape.ToyDevice IlShape.Shapes/'<ReadThreeAsync>d__2'::d
				IL_00a8: callvirt instance valuetype IlShape.ToyAwaitable IlShape.ToyDevice::ReadAsync()
				IL_00ad: stloc.3
				IL_00ae: ldloca.s 3
				IL_00b0: call instance valuetype IlShape.ToyAwaiter IlShape.ToyAwaitable::GetAwaiter()
				IL_00b5: stloc.s 5
				IL_00b7: ldloca.s 5
				IL_00b9: call instance bool IlShape.ToyAwaiter::get_IsCompleted()
				IL_00be: brtrue.s IL_0106

				IL_00c0: ldarg.0
				IL_00c1: ldc.i4.1
				IL_00c2: dup
				IL_00c3: stloc.0
				IL_00c4: stfld int32 IlShape.Shapes/'<ReadThreeAsync>d__2'::'<>1__state'
				IL_00c9: ldarg.0
				IL_00ca: ldloc.s 5
				IL_00cc: stfld valuetype IlShape.ToyAwaiter IlShape.Shapes/'<ReadThreeAsync>d__2'::'<>u__1'
				IL_00d1: ldarg.0
				IL_00d2: stloc.s 4
				IL_00d4: ldarg.0
				IL_00d5: ldflda valuetype [System.Runtime]System.Runtime.CompilerServices.AsyncTaskMethodBuilder`1<int32> IlShape.Shapes/'<ReadThreeAsync>d__2'::'<>t__builder'
				IL_00da: ldloca.s 5
				IL_00dc: ldloca.s 4
				IL_00de: call instance void valuetype [System.Runtime]System.Runtime.CompilerServices.AsyncTaskMethodBuilder`1<int32>::AwaitUnsafeOnCompleted<valuetype IlShape.ToyAwaiter, class IlShape.Shapes/'<ReadThreeAsync>d__2'>(!!0&, !!1&)
				IL_00e3: nop
				IL_00e4: leave IL_01df

				IL_00e9: ldarg.0
				IL_00ea: ldfld valuetype IlShape.ToyAwaiter IlShape.Shapes/'<ReadThreeAsync>d__2'::'<>u__1'
				IL_00ef: stloc.s 5
				IL_00f1: ldarg.0
				IL_00f2: ldflda valuetype IlShape.ToyAwaiter IlShape.Shapes/'<ReadThreeAsync>d__2'::'<>u__1'
				IL_00f7: initobj IlShape.ToyAwaiter
				IL_00fd: ldarg.0
				IL_00fe: ldc.i4.m1
				IL_00ff: dup
				IL_0100: stloc.0
				IL_0101: stfld int32 IlShape.Shapes/'<ReadThreeAsync>d__2'::'<>1__state'

				IL_0106: ldarg.0
				IL_0107: ldloca.s 5
				IL_0109: call instance int32 IlShape.ToyAwaiter::GetResult()
				IL_010e: stfld int32 IlShape.Shapes/'<ReadThreeAsync>d__2'::'<>s__5'
				IL_0113: ldarg.0
				IL_0114: ldarg.0
				IL_0115: ldfld int32 IlShape.Shapes/'<ReadThreeAsync>d__2'::'<>s__5'
				IL_011a: stfld int32 IlShape.Shapes/'<ReadThreeAsync>d__2'::'<b>5__2'
				IL_011f: ldarg.0
				IL_0120: ldfld class IlShape.ToyDevice IlShape.Shapes/'<ReadThreeAsync>d__2'::d
				IL_0125: callvirt instance valuetype IlShape.ToyAwaitable IlShape.ToyDevice::ReadAsync()
				IL_012a: stloc.3
				IL_012b: ldloca.s 3
				IL_012d: call instance valuetype IlShape.ToyAwaiter IlShape.ToyAwaitable::GetAwaiter()
				IL_0132: stloc.s 6
				IL_0134: ldloca.s 6
				IL_0136: call instance bool IlShape.ToyAwaiter::get_IsCompleted()
				IL_013b: brtrue.s IL_0180

				IL_013d: ldarg.0
				IL_013e: ldc.i4.2
				IL_013f: dup
				IL_0140: stloc.0
				IL_0141: stfld int32 IlShape.Shapes/'<ReadThreeAsync>d__2'::'<>1__state'
				IL_0146: ldarg.0
				IL_0147: ldloc.s 6
				IL_0149: stfld valuetype IlShape.ToyAwaiter IlShape.Shapes/'<ReadThreeAsync>d__2'::'<>u__1'
				IL_014e: ldarg.0
				IL_014f: stloc.s 4
				IL_0151: ldarg.0
				IL_0152: ldflda valuetype [System.Runtime]System.Runtime.CompilerServices.AsyncTaskMethodBuilder`1<int32> IlShape.Shapes/'<ReadThreeAsync>d__2'::'<>t__builder'
				IL_0157: ldloca.s 6
				IL_0159: ldloca.s 4
				IL_015b: call instance void valuetype [System.Runtime]System.Runtime.CompilerServices.AsyncTaskMethodBuilder`1<int32>::AwaitUnsafeOnCompleted<valuetype IlShape.ToyAwaiter, class IlShape.Shapes/'<ReadThreeAsync>d__2'>(!!0&, !!1&)
				IL_0160: nop
				IL_0161: leave.s IL_01df

				IL_0163: ldarg.0
				IL_0164: ldfld valuetype IlShape.ToyAwaiter IlShape.Shapes/'<ReadThreeAsync>d__2'::'<>u__1'
				IL_0169: stloc.s 6
				IL_016b: ldarg.0
				IL_016c: ldflda valuetype IlShape.ToyAwaiter IlShape.Shapes/'<ReadThreeAsync>d__2'::'<>u__1'
				IL_0171: initobj IlShape.ToyAwaiter
				IL_0177: ldarg.0
				IL_0178: ldc.i4.m1
				IL_0179: dup
				IL_017a: stloc.0
				IL_017b: stfld int32 IlShape.Shapes/'<ReadThreeAsync>d__2'::'<>1__state'

				IL_0180: ldarg.0
				IL_0181: ldloca.s 6
				IL_0183: call instance int32 IlShape.ToyAwaiter::GetResult()
				IL_0188: stfld int32 IlShape.Shapes/'<ReadThreeAsync>d__2'::'<>s__6'
				IL_018d: ldarg.0
				IL_018e: ldarg.0
				IL_018f: ldfld int32 IlShape.Shapes/'<ReadThreeAsync>d__2'::'<>s__6'
				IL_0194: stfld int32 IlShape.Shapes/'<ReadThreeAsync>d__2'::'<c>5__3'
				IL_0199: ldarg.0
				IL_019a: ldfld int32 IlShape.Shapes/'<ReadThreeAsync>d__2'::'<a>5__1'
				IL_019f: ldarg.0
				IL_01a0: ldfld int32 IlShape.Shapes/'<ReadThreeAsync>d__2'::'<b>5__2'
				IL_01a5: add
				IL_01a6: ldarg.0
				IL_01a7: ldfld int32 IlShape.Shapes/'<ReadThreeAsync>d__2'::'<c>5__3'
				IL_01ac: add
				IL_01ad: stloc.1
				IL_01ae: leave.s IL_01ca
			} // end .try
			catch [System.Runtime]System.Exception
			{
				IL_01b0: stloc.s 7
				IL_01b2: ldarg.0
				IL_01b3: ldc.i4.s -2
				IL_01b5: stfld int32 IlShape.Shapes/'<ReadThreeAsync>d__2'::'<>1__state'
				IL_01ba: ldarg.0
				IL_01bb: ldflda valuetype [System.Runtime]System.Runtime.CompilerServices.AsyncTaskMethodBuilder`1<int32> IlShape.Shapes/'<ReadThreeAsync>d__2'::'<>t__builder'
				IL_01c0: ldloc.s 7
				IL_01c2: call instance void valuetype [System.Runtime]System.Runtime.CompilerServices.AsyncTaskMethodBuilder`1<int32>::SetException(class [System.Runtime]System.Exception)
				IL_01c7: nop
				IL_01c8: leave.s IL_01df
			} // end handler

			IL_01ca: ldarg.0
			IL_01cb: ldc.i4.s -2
			IL_01cd: stfld int32 IlShape.Shapes/'<ReadThreeAsync>d__2'::'<>1__state'
			IL_01d2: ldarg.0
			IL_01d3: ldflda valuetype [System.Runtime]System.Runtime.CompilerServices.AsyncTaskMethodBuilder`1<int32> IlShape.Shapes/'<ReadThreeAsync>d__2'::'<>t__builder'
			IL_01d8: ldloc.1
			IL_01d9: call instance void valuetype [System.Runtime]System.Runtime.CompilerServices.AsyncTaskMethodBuilder`1<int32>::SetResult(!0)
			IL_01de: nop

			IL_01df: ret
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
			// Method begins at RVA 0x289c
			// Header size: 1
			// Code size: 1 (0x1)
			.maxstack 8

			IL_0000: ret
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
		.custom instance void [System.Runtime]System.Diagnostics.DebuggerStepThroughAttribute::.ctor() = (
			01 00 00 00
		)
		// Method begins at RVA 0x20dc
		// Header size: 12
		// Code size: 56 (0x38)
		.maxstack 2
		.locals init (
			[0] class IlShape.Shapes/'<ReadOneAsync>d__0'
		)

		IL_0000: newobj instance void IlShape.Shapes/'<ReadOneAsync>d__0'::.ctor()
		IL_0005: stloc.0
		IL_0006: ldloc.0
		IL_0007: call valuetype [System.Runtime]System.Runtime.CompilerServices.AsyncTaskMethodBuilder`1<!0> valuetype [System.Runtime]System.Runtime.CompilerServices.AsyncTaskMethodBuilder`1<int32>::Create()
		IL_000c: stfld valuetype [System.Runtime]System.Runtime.CompilerServices.AsyncTaskMethodBuilder`1<int32> IlShape.Shapes/'<ReadOneAsync>d__0'::'<>t__builder'
		IL_0011: ldloc.0
		IL_0012: ldarg.0
		IL_0013: stfld class IlShape.ToyDevice IlShape.Shapes/'<ReadOneAsync>d__0'::d
		IL_0018: ldloc.0
		IL_0019: ldc.i4.m1
		IL_001a: stfld int32 IlShape.Shapes/'<ReadOneAsync>d__0'::'<>1__state'
		IL_001f: ldloc.0
		IL_0020: ldflda valuetype [System.Runtime]System.Runtime.CompilerServices.AsyncTaskMethodBuilder`1<int32> IlShape.Shapes/'<ReadOneAsync>d__0'::'<>t__builder'
		IL_0025: ldloca.s 0
		IL_0027: call instance void valuetype [System.Runtime]System.Runtime.CompilerServices.AsyncTaskMethodBuilder`1<int32>::Start<class IlShape.Shapes/'<ReadOneAsync>d__0'>(!!0&)
		IL_002c: ldloc.0
		IL_002d: ldflda valuetype [System.Runtime]System.Runtime.CompilerServices.AsyncTaskMethodBuilder`1<int32> IlShape.Shapes/'<ReadOneAsync>d__0'::'<>t__builder'
		IL_0032: call instance class [System.Runtime]System.Threading.Tasks.Task`1<!0> valuetype [System.Runtime]System.Runtime.CompilerServices.AsyncTaskMethodBuilder`1<int32>::get_Task()
		IL_0037: ret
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
		.custom instance void [System.Runtime]System.Diagnostics.DebuggerStepThroughAttribute::.ctor() = (
			01 00 00 00
		)
		// Method begins at RVA 0x2120
		// Header size: 12
		// Code size: 56 (0x38)
		.maxstack 2
		.locals init (
			[0] class IlShape.Shapes/'<ReadLoopAsync>d__1'
		)

		IL_0000: newobj instance void IlShape.Shapes/'<ReadLoopAsync>d__1'::.ctor()
		IL_0005: stloc.0
		IL_0006: ldloc.0
		IL_0007: call valuetype [System.Runtime]System.Runtime.CompilerServices.AsyncTaskMethodBuilder`1<!0> valuetype [System.Runtime]System.Runtime.CompilerServices.AsyncTaskMethodBuilder`1<int32>::Create()
		IL_000c: stfld valuetype [System.Runtime]System.Runtime.CompilerServices.AsyncTaskMethodBuilder`1<int32> IlShape.Shapes/'<ReadLoopAsync>d__1'::'<>t__builder'
		IL_0011: ldloc.0
		IL_0012: ldarg.0
		IL_0013: stfld class IlShape.ToyDevice IlShape.Shapes/'<ReadLoopAsync>d__1'::d
		IL_0018: ldloc.0
		IL_0019: ldc.i4.m1
		IL_001a: stfld int32 IlShape.Shapes/'<ReadLoopAsync>d__1'::'<>1__state'
		IL_001f: ldloc.0
		IL_0020: ldflda valuetype [System.Runtime]System.Runtime.CompilerServices.AsyncTaskMethodBuilder`1<int32> IlShape.Shapes/'<ReadLoopAsync>d__1'::'<>t__builder'
		IL_0025: ldloca.s 0
		IL_0027: call instance void valuetype [System.Runtime]System.Runtime.CompilerServices.AsyncTaskMethodBuilder`1<int32>::Start<class IlShape.Shapes/'<ReadLoopAsync>d__1'>(!!0&)
		IL_002c: ldloc.0
		IL_002d: ldflda valuetype [System.Runtime]System.Runtime.CompilerServices.AsyncTaskMethodBuilder`1<int32> IlShape.Shapes/'<ReadLoopAsync>d__1'::'<>t__builder'
		IL_0032: call instance class [System.Runtime]System.Threading.Tasks.Task`1<!0> valuetype [System.Runtime]System.Runtime.CompilerServices.AsyncTaskMethodBuilder`1<int32>::get_Task()
		IL_0037: ret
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
		.custom instance void [System.Runtime]System.Diagnostics.DebuggerStepThroughAttribute::.ctor() = (
			01 00 00 00
		)
		// Method begins at RVA 0x2164
		// Header size: 12
		// Code size: 56 (0x38)
		.maxstack 2
		.locals init (
			[0] class IlShape.Shapes/'<ReadThreeAsync>d__2'
		)

		IL_0000: newobj instance void IlShape.Shapes/'<ReadThreeAsync>d__2'::.ctor()
		IL_0005: stloc.0
		IL_0006: ldloc.0
		IL_0007: call valuetype [System.Runtime]System.Runtime.CompilerServices.AsyncTaskMethodBuilder`1<!0> valuetype [System.Runtime]System.Runtime.CompilerServices.AsyncTaskMethodBuilder`1<int32>::Create()
		IL_000c: stfld valuetype [System.Runtime]System.Runtime.CompilerServices.AsyncTaskMethodBuilder`1<int32> IlShape.Shapes/'<ReadThreeAsync>d__2'::'<>t__builder'
		IL_0011: ldloc.0
		IL_0012: ldarg.0
		IL_0013: stfld class IlShape.ToyDevice IlShape.Shapes/'<ReadThreeAsync>d__2'::d
		IL_0018: ldloc.0
		IL_0019: ldc.i4.m1
		IL_001a: stfld int32 IlShape.Shapes/'<ReadThreeAsync>d__2'::'<>1__state'
		IL_001f: ldloc.0
		IL_0020: ldflda valuetype [System.Runtime]System.Runtime.CompilerServices.AsyncTaskMethodBuilder`1<int32> IlShape.Shapes/'<ReadThreeAsync>d__2'::'<>t__builder'
		IL_0025: ldloca.s 0
		IL_0027: call instance void valuetype [System.Runtime]System.Runtime.CompilerServices.AsyncTaskMethodBuilder`1<int32>::Start<class IlShape.Shapes/'<ReadThreeAsync>d__2'>(!!0&)
		IL_002c: ldloc.0
		IL_002d: ldflda valuetype [System.Runtime]System.Runtime.CompilerServices.AsyncTaskMethodBuilder`1<int32> IlShape.Shapes/'<ReadThreeAsync>d__2'::'<>t__builder'
		IL_0032: call instance class [System.Runtime]System.Threading.Tasks.Task`1<!0> valuetype [System.Runtime]System.Runtime.CompilerServices.AsyncTaskMethodBuilder`1<int32>::get_Task()
		IL_0037: ret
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
		.custom instance void [System.Runtime]System.Diagnostics.DebuggerStepThroughAttribute::.ctor() = (
			01 00 00 00
		)
		.param [1]
			.custom instance void [System.Runtime]System.Runtime.CompilerServices.NullableAttribute::.ctor(uint8) = (
				01 00 01 00 00
			)
		// Method begins at RVA 0x21a8
		// Header size: 12
		// Code size: 56 (0x38)
		.maxstack 2
		.locals init (
			[0] class IlShape.Shapes/'<ReadOneValueAsync>d__3'
		)

		IL_0000: newobj instance void IlShape.Shapes/'<ReadOneValueAsync>d__3'::.ctor()
		IL_0005: stloc.0
		IL_0006: ldloc.0
		IL_0007: call valuetype [System.Runtime]System.Runtime.CompilerServices.AsyncValueTaskMethodBuilder`1<!0> valuetype [System.Runtime]System.Runtime.CompilerServices.AsyncValueTaskMethodBuilder`1<int32>::Create()
		IL_000c: stfld valuetype [System.Runtime]System.Runtime.CompilerServices.AsyncValueTaskMethodBuilder`1<int32> IlShape.Shapes/'<ReadOneValueAsync>d__3'::'<>t__builder'
		IL_0011: ldloc.0
		IL_0012: ldarg.0
		IL_0013: stfld class IlShape.ToyDevice IlShape.Shapes/'<ReadOneValueAsync>d__3'::d
		IL_0018: ldloc.0
		IL_0019: ldc.i4.m1
		IL_001a: stfld int32 IlShape.Shapes/'<ReadOneValueAsync>d__3'::'<>1__state'
		IL_001f: ldloc.0
		IL_0020: ldflda valuetype [System.Runtime]System.Runtime.CompilerServices.AsyncValueTaskMethodBuilder`1<int32> IlShape.Shapes/'<ReadOneValueAsync>d__3'::'<>t__builder'
		IL_0025: ldloca.s 0
		IL_0027: call instance void valuetype [System.Runtime]System.Runtime.CompilerServices.AsyncValueTaskMethodBuilder`1<int32>::Start<class IlShape.Shapes/'<ReadOneValueAsync>d__3'>(!!0&)
		IL_002c: ldloc.0
		IL_002d: ldflda valuetype [System.Runtime]System.Runtime.CompilerServices.AsyncValueTaskMethodBuilder`1<int32> IlShape.Shapes/'<ReadOneValueAsync>d__3'::'<>t__builder'
		IL_0032: call instance valuetype [System.Runtime]System.Threading.Tasks.ValueTask`1<!0> valuetype [System.Runtime]System.Runtime.CompilerServices.AsyncValueTaskMethodBuilder`1<int32>::get_Task()
		IL_0037: ret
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
		.custom instance void [System.Runtime]System.Diagnostics.DebuggerStepThroughAttribute::.ctor() = (
			01 00 00 00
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
		// Method begins at RVA 0x21ec
		// Header size: 12
		// Code size: 56 (0x38)
		.maxstack 2
		.locals init (
			[0] class IlShape.Shapes/'<ReadOnePooledAsync>d__4'
		)

		IL_0000: newobj instance void IlShape.Shapes/'<ReadOnePooledAsync>d__4'::.ctor()
		IL_0005: stloc.0
		IL_0006: ldloc.0
		IL_0007: call valuetype [System.Runtime]System.Runtime.CompilerServices.PoolingAsyncValueTaskMethodBuilder`1<!0> valuetype [System.Runtime]System.Runtime.CompilerServices.PoolingAsyncValueTaskMethodBuilder`1<int32>::Create()
		IL_000c: stfld valuetype [System.Runtime]System.Runtime.CompilerServices.PoolingAsyncValueTaskMethodBuilder`1<int32> IlShape.Shapes/'<ReadOnePooledAsync>d__4'::'<>t__builder'
		IL_0011: ldloc.0
		IL_0012: ldarg.0
		IL_0013: stfld class IlShape.ToyDevice IlShape.Shapes/'<ReadOnePooledAsync>d__4'::d
		IL_0018: ldloc.0
		IL_0019: ldc.i4.m1
		IL_001a: stfld int32 IlShape.Shapes/'<ReadOnePooledAsync>d__4'::'<>1__state'
		IL_001f: ldloc.0
		IL_0020: ldflda valuetype [System.Runtime]System.Runtime.CompilerServices.PoolingAsyncValueTaskMethodBuilder`1<int32> IlShape.Shapes/'<ReadOnePooledAsync>d__4'::'<>t__builder'
		IL_0025: ldloca.s 0
		IL_0027: call instance void valuetype [System.Runtime]System.Runtime.CompilerServices.PoolingAsyncValueTaskMethodBuilder`1<int32>::Start<class IlShape.Shapes/'<ReadOnePooledAsync>d__4'>(!!0&)
		IL_002c: ldloc.0
		IL_002d: ldflda valuetype [System.Runtime]System.Runtime.CompilerServices.PoolingAsyncValueTaskMethodBuilder`1<int32> IlShape.Shapes/'<ReadOnePooledAsync>d__4'::'<>t__builder'
		IL_0032: call instance valuetype [System.Runtime]System.Threading.Tasks.ValueTask`1<!0> valuetype [System.Runtime]System.Runtime.CompilerServices.PoolingAsyncValueTaskMethodBuilder`1<int32>::get_Task()
		IL_0037: ret
	} // end of method Shapes::ReadOnePooledAsync

} // end of class IlShape.Shapes
