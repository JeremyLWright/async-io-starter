using System;
using System.Diagnostics;
using System.Runtime.CompilerServices;
using System.Runtime.InteropServices;
using System.Threading.Tasks;

namespace IlShape
{
	public static class Shapes
	{
		[StructLayout(LayoutKind.Auto)]
		[CompilerGenerated]
		private struct <ReadLoopAsync>d__1 : IAsyncStateMachine
		{
			public int <>1__state;

			public AsyncTaskMethodBuilder<int> <>t__builder;

			public ToyDevice d;

			private int <sum>5__2;

			private int <i>5__3;

			private int <>7__wrap3;

			private ToyAwaiter <>u__1;

			private void MoveNext()
			{
				int num = <>1__state;
				int result2;
				try
				{
					if (num != 0)
					{
						<sum>5__2 = 0;
					}
					try
					{
						if (num != 0)
						{
							<i>5__3 = 0;
							goto IL_00b0;
						}
						ToyAwaiter awaiter = <>u__1;
						<>u__1 = default(ToyAwaiter);
						num = (<>1__state = -1);
						goto IL_008a;
						IL_008a:
						int result = awaiter.GetResult();
						<sum>5__2 = <>7__wrap3 + result;
						<i>5__3++;
						goto IL_00b0;
						IL_00b0:
						if (<i>5__3 < 3)
						{
							<>7__wrap3 = <sum>5__2;
							awaiter = d.ReadAsync().GetAwaiter();
							if (!awaiter.IsCompleted)
							{
								num = (<>1__state = 0);
								<>u__1 = awaiter;
								<>t__builder.AwaitUnsafeOnCompleted(ref awaiter, ref this);
								return;
							}
							goto IL_008a;
						}
					}
					finally
					{
						if (num < 0)
						{
							<sum>5__2 += 1000;
						}
					}
					result2 = <sum>5__2;
				}
				catch (Exception exception)
				{
					<>1__state = -2;
					<>t__builder.SetException(exception);
					return;
				}
				<>1__state = -2;
				<>t__builder.SetResult(result2);
			}

			void IAsyncStateMachine.MoveNext()
			{
				//ILSpy generated this explicit interface implementation from .override directive in MoveNext
				this.MoveNext();
			}

			[DebuggerHidden]
			private void SetStateMachine([Nullable(1)] IAsyncStateMachine stateMachine)
			{
				<>t__builder.SetStateMachine(stateMachine);
			}

			void IAsyncStateMachine.SetStateMachine([Nullable(1)] IAsyncStateMachine stateMachine)
			{
				//ILSpy generated this explicit interface implementation from .override directive in SetStateMachine
				this.SetStateMachine(stateMachine);
			}
		}

		[StructLayout(LayoutKind.Auto)]
		[CompilerGenerated]
		private struct <ReadOneAsync>d__0 : IAsyncStateMachine
		{
			public int <>1__state;

			public AsyncTaskMethodBuilder<int> <>t__builder;

			public ToyDevice d;

			private ToyAwaiter <>u__1;

			private void MoveNext()
			{
				int num = <>1__state;
				int result;
				try
				{
					ToyAwaiter awaiter;
					if (num != 0)
					{
						awaiter = d.ReadAsync().GetAwaiter();
						if (!awaiter.IsCompleted)
						{
							num = (<>1__state = 0);
							<>u__1 = awaiter;
							<>t__builder.AwaitUnsafeOnCompleted(ref awaiter, ref this);
							return;
						}
					}
					else
					{
						awaiter = <>u__1;
						<>u__1 = default(ToyAwaiter);
						num = (<>1__state = -1);
					}
					result = awaiter.GetResult();
				}
				catch (Exception exception)
				{
					<>1__state = -2;
					<>t__builder.SetException(exception);
					return;
				}
				<>1__state = -2;
				<>t__builder.SetResult(result);
			}

			void IAsyncStateMachine.MoveNext()
			{
				//ILSpy generated this explicit interface implementation from .override directive in MoveNext
				this.MoveNext();
			}

			[DebuggerHidden]
			private void SetStateMachine([Nullable(1)] IAsyncStateMachine stateMachine)
			{
				<>t__builder.SetStateMachine(stateMachine);
			}

			void IAsyncStateMachine.SetStateMachine([Nullable(1)] IAsyncStateMachine stateMachine)
			{
				//ILSpy generated this explicit interface implementation from .override directive in SetStateMachine
				this.SetStateMachine(stateMachine);
			}
		}

		[StructLayout(LayoutKind.Auto)]
		[CompilerGenerated]
		private struct <ReadOnePooledAsync>d__4 : IAsyncStateMachine
		{
			public int <>1__state;

			public PoolingAsyncValueTaskMethodBuilder<int> <>t__builder;

			public ToyDevice d;

			private ToyAwaiter <>u__1;

			private void MoveNext()
			{
				int num = <>1__state;
				int result;
				try
				{
					ToyAwaiter awaiter;
					if (num != 0)
					{
						awaiter = d.ReadAsync().GetAwaiter();
						if (!awaiter.IsCompleted)
						{
							num = (<>1__state = 0);
							<>u__1 = awaiter;
							<>t__builder.AwaitUnsafeOnCompleted(ref awaiter, ref this);
							return;
						}
					}
					else
					{
						awaiter = <>u__1;
						<>u__1 = default(ToyAwaiter);
						num = (<>1__state = -1);
					}
					result = awaiter.GetResult();
				}
				catch (Exception exception)
				{
					<>1__state = -2;
					<>t__builder.SetException(exception);
					return;
				}
				<>1__state = -2;
				<>t__builder.SetResult(result);
			}

			void IAsyncStateMachine.MoveNext()
			{
				//ILSpy generated this explicit interface implementation from .override directive in MoveNext
				this.MoveNext();
			}

			[DebuggerHidden]
			private void SetStateMachine([Nullable(1)] IAsyncStateMachine stateMachine)
			{
				<>t__builder.SetStateMachine(stateMachine);
			}

			void IAsyncStateMachine.SetStateMachine([Nullable(1)] IAsyncStateMachine stateMachine)
			{
				//ILSpy generated this explicit interface implementation from .override directive in SetStateMachine
				this.SetStateMachine(stateMachine);
			}
		}

		[StructLayout(LayoutKind.Auto)]
		[CompilerGenerated]
		private struct <ReadOneValueAsync>d__3 : IAsyncStateMachine
		{
			public int <>1__state;

			public AsyncValueTaskMethodBuilder<int> <>t__builder;

			public ToyDevice d;

			private ToyAwaiter <>u__1;

			private void MoveNext()
			{
				int num = <>1__state;
				int result;
				try
				{
					ToyAwaiter awaiter;
					if (num != 0)
					{
						awaiter = d.ReadAsync().GetAwaiter();
						if (!awaiter.IsCompleted)
						{
							num = (<>1__state = 0);
							<>u__1 = awaiter;
							<>t__builder.AwaitUnsafeOnCompleted(ref awaiter, ref this);
							return;
						}
					}
					else
					{
						awaiter = <>u__1;
						<>u__1 = default(ToyAwaiter);
						num = (<>1__state = -1);
					}
					result = awaiter.GetResult();
				}
				catch (Exception exception)
				{
					<>1__state = -2;
					<>t__builder.SetException(exception);
					return;
				}
				<>1__state = -2;
				<>t__builder.SetResult(result);
			}

			void IAsyncStateMachine.MoveNext()
			{
				//ILSpy generated this explicit interface implementation from .override directive in MoveNext
				this.MoveNext();
			}

			[DebuggerHidden]
			private void SetStateMachine([Nullable(1)] IAsyncStateMachine stateMachine)
			{
				<>t__builder.SetStateMachine(stateMachine);
			}

			void IAsyncStateMachine.SetStateMachine([Nullable(1)] IAsyncStateMachine stateMachine)
			{
				//ILSpy generated this explicit interface implementation from .override directive in SetStateMachine
				this.SetStateMachine(stateMachine);
			}
		}

		[StructLayout(LayoutKind.Auto)]
		[CompilerGenerated]
		private struct <ReadThreeAsync>d__2 : IAsyncStateMachine
		{
			public int <>1__state;

			public AsyncTaskMethodBuilder<int> <>t__builder;

			public ToyDevice d;

			private int <a>5__2;

			private int <b>5__3;

			private ToyAwaiter <>u__1;

			private void MoveNext()
			{
				int num = <>1__state;
				int result3;
				try
				{
					ToyAwaiter awaiter;
					int result;
					switch (num)
					{
					default:
						awaiter = d.ReadAsync().GetAwaiter();
						if (!awaiter.IsCompleted)
						{
							num = (<>1__state = 0);
							<>u__1 = awaiter;
							<>t__builder.AwaitUnsafeOnCompleted(ref awaiter, ref this);
							return;
						}
						goto IL_0079;
					case 0:
						awaiter = <>u__1;
						<>u__1 = default(ToyAwaiter);
						num = (<>1__state = -1);
						goto IL_0079;
					case 1:
						awaiter = <>u__1;
						<>u__1 = default(ToyAwaiter);
						num = (<>1__state = -1);
						goto IL_00e8;
					case 2:
						{
							awaiter = <>u__1;
							<>u__1 = default(ToyAwaiter);
							num = (<>1__state = -1);
							break;
						}
						IL_00e8:
						result = awaiter.GetResult();
						<b>5__3 = result;
						awaiter = d.ReadAsync().GetAwaiter();
						if (!awaiter.IsCompleted)
						{
							num = (<>1__state = 2);
							<>u__1 = awaiter;
							<>t__builder.AwaitUnsafeOnCompleted(ref awaiter, ref this);
							return;
						}
						break;
						IL_0079:
						result = awaiter.GetResult();
						<a>5__2 = result;
						awaiter = d.ReadAsync().GetAwaiter();
						if (!awaiter.IsCompleted)
						{
							num = (<>1__state = 1);
							<>u__1 = awaiter;
							<>t__builder.AwaitUnsafeOnCompleted(ref awaiter, ref this);
							return;
						}
						goto IL_00e8;
					}
					int result2 = awaiter.GetResult();
					result3 = <a>5__2 + <b>5__3 + result2;
				}
				catch (Exception exception)
				{
					<>1__state = -2;
					<>t__builder.SetException(exception);
					return;
				}
				<>1__state = -2;
				<>t__builder.SetResult(result3);
			}

			void IAsyncStateMachine.MoveNext()
			{
				//ILSpy generated this explicit interface implementation from .override directive in MoveNext
				this.MoveNext();
			}

			[DebuggerHidden]
			private void SetStateMachine([Nullable(1)] IAsyncStateMachine stateMachine)
			{
				<>t__builder.SetStateMachine(stateMachine);
			}

			void IAsyncStateMachine.SetStateMachine([Nullable(1)] IAsyncStateMachine stateMachine)
			{
				//ILSpy generated this explicit interface implementation from .override directive in SetStateMachine
				this.SetStateMachine(stateMachine);
			}
		}

		[NullableContext(1)]
		[AsyncStateMachine(typeof(<ReadOneAsync>d__0))]
		public static Task<int> ReadOneAsync(ToyDevice d)
		{
			<ReadOneAsync>d__0 stateMachine = default(<ReadOneAsync>d__0);
			stateMachine.<>t__builder = AsyncTaskMethodBuilder<int>.Create();
			stateMachine.d = d;
			stateMachine.<>1__state = -1;
			stateMachine.<>t__builder.Start(ref stateMachine);
			return stateMachine.<>t__builder.Task;
		}

		[NullableContext(1)]
		[AsyncStateMachine(typeof(<ReadLoopAsync>d__1))]
		public static Task<int> ReadLoopAsync(ToyDevice d)
		{
			<ReadLoopAsync>d__1 stateMachine = default(<ReadLoopAsync>d__1);
			stateMachine.<>t__builder = AsyncTaskMethodBuilder<int>.Create();
			stateMachine.d = d;
			stateMachine.<>1__state = -1;
			stateMachine.<>t__builder.Start(ref stateMachine);
			return stateMachine.<>t__builder.Task;
		}

		[NullableContext(1)]
		[AsyncStateMachine(typeof(<ReadThreeAsync>d__2))]
		public static Task<int> ReadThreeAsync(ToyDevice d)
		{
			<ReadThreeAsync>d__2 stateMachine = default(<ReadThreeAsync>d__2);
			stateMachine.<>t__builder = AsyncTaskMethodBuilder<int>.Create();
			stateMachine.d = d;
			stateMachine.<>1__state = -1;
			stateMachine.<>t__builder.Start(ref stateMachine);
			return stateMachine.<>t__builder.Task;
		}

		[AsyncStateMachine(typeof(<ReadOneValueAsync>d__3))]
		public static ValueTask<int> ReadOneValueAsync([Nullable(1)] ToyDevice d)
		{
			<ReadOneValueAsync>d__3 stateMachine = default(<ReadOneValueAsync>d__3);
			stateMachine.<>t__builder = AsyncValueTaskMethodBuilder<int>.Create();
			stateMachine.d = d;
			stateMachine.<>1__state = -1;
			stateMachine.<>t__builder.Start(ref stateMachine);
			return stateMachine.<>t__builder.Task;
		}

		[AsyncStateMachine(typeof(<ReadOnePooledAsync>d__4))]
		[AsyncMethodBuilder(typeof(PoolingAsyncValueTaskMethodBuilder<>))]
		public static ValueTask<int> ReadOnePooledAsync([Nullable(1)] ToyDevice d)
		{
			<ReadOnePooledAsync>d__4 stateMachine = default(<ReadOnePooledAsync>d__4);
			stateMachine.<>t__builder = PoolingAsyncValueTaskMethodBuilder<int>.Create();
			stateMachine.d = d;
			stateMachine.<>1__state = -1;
			stateMachine.<>t__builder.Start(ref stateMachine);
			return stateMachine.<>t__builder.Task;
		}
	}
}
