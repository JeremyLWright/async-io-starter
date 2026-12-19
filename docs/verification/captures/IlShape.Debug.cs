using System;
using System.Diagnostics;
using System.Runtime.CompilerServices;
using System.Threading.Tasks;

namespace IlShape
{
	public static class Shapes
	{
		[CompilerGenerated]
		private sealed class <ReadLoopAsync>d__1 : IAsyncStateMachine
		{
			public int <>1__state;

			public AsyncTaskMethodBuilder<int> <>t__builder;

			public ToyDevice d;

			private int <sum>5__1;

			private int <i>5__2;

			private int <>s__3;

			private int <>s__4;

			private ToyAwaiter <>u__1;

			private void MoveNext()
			{
				int num = <>1__state;
				int result;
				try
				{
					if (num != 0)
					{
						<sum>5__1 = 0;
					}
					try
					{
						if (num != 0)
						{
							<i>5__2 = 0;
							goto IL_00ca;
						}
						ToyAwaiter awaiter = <>u__1;
						<>u__1 = default(ToyAwaiter);
						num = (<>1__state = -1);
						goto IL_0098;
						IL_0098:
						<>s__4 = awaiter.GetResult();
						<sum>5__1 = <>s__3 + <>s__4;
						<i>5__2++;
						goto IL_00ca;
						IL_00ca:
						if (<i>5__2 < 3)
						{
							<>s__3 = <sum>5__1;
							awaiter = d.ReadAsync().GetAwaiter();
							if (!awaiter.IsCompleted)
							{
								num = (<>1__state = 0);
								<>u__1 = awaiter;
								<ReadLoopAsync>d__1 stateMachine = this;
								<>t__builder.AwaitUnsafeOnCompleted(ref awaiter, ref stateMachine);
								return;
							}
							goto IL_0098;
						}
					}
					finally
					{
						if (num < 0)
						{
							<sum>5__1 += 1000;
						}
					}
					result = <sum>5__1;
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
			}

			void IAsyncStateMachine.SetStateMachine([Nullable(1)] IAsyncStateMachine stateMachine)
			{
				//ILSpy generated this explicit interface implementation from .override directive in SetStateMachine
				this.SetStateMachine(stateMachine);
			}
		}

		[CompilerGenerated]
		private sealed class <ReadOneAsync>d__0 : IAsyncStateMachine
		{
			public int <>1__state;

			public AsyncTaskMethodBuilder<int> <>t__builder;

			public ToyDevice d;

			private int <>s__1;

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
							<ReadOneAsync>d__0 stateMachine = this;
							<>t__builder.AwaitUnsafeOnCompleted(ref awaiter, ref stateMachine);
							return;
						}
					}
					else
					{
						awaiter = <>u__1;
						<>u__1 = default(ToyAwaiter);
						num = (<>1__state = -1);
					}
					<>s__1 = awaiter.GetResult();
					result = <>s__1;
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
			}

			void IAsyncStateMachine.SetStateMachine([Nullable(1)] IAsyncStateMachine stateMachine)
			{
				//ILSpy generated this explicit interface implementation from .override directive in SetStateMachine
				this.SetStateMachine(stateMachine);
			}
		}

		[CompilerGenerated]
		private sealed class <ReadOnePooledAsync>d__4 : IAsyncStateMachine
		{
			public int <>1__state;

			public PoolingAsyncValueTaskMethodBuilder<int> <>t__builder;

			public ToyDevice d;

			private int <>s__1;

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
							<ReadOnePooledAsync>d__4 stateMachine = this;
							<>t__builder.AwaitUnsafeOnCompleted(ref awaiter, ref stateMachine);
							return;
						}
					}
					else
					{
						awaiter = <>u__1;
						<>u__1 = default(ToyAwaiter);
						num = (<>1__state = -1);
					}
					<>s__1 = awaiter.GetResult();
					result = <>s__1;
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
			}

			void IAsyncStateMachine.SetStateMachine([Nullable(1)] IAsyncStateMachine stateMachine)
			{
				//ILSpy generated this explicit interface implementation from .override directive in SetStateMachine
				this.SetStateMachine(stateMachine);
			}
		}

		[CompilerGenerated]
		private sealed class <ReadOneValueAsync>d__3 : IAsyncStateMachine
		{
			public int <>1__state;

			public AsyncValueTaskMethodBuilder<int> <>t__builder;

			public ToyDevice d;

			private int <>s__1;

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
							<ReadOneValueAsync>d__3 stateMachine = this;
							<>t__builder.AwaitUnsafeOnCompleted(ref awaiter, ref stateMachine);
							return;
						}
					}
					else
					{
						awaiter = <>u__1;
						<>u__1 = default(ToyAwaiter);
						num = (<>1__state = -1);
					}
					<>s__1 = awaiter.GetResult();
					result = <>s__1;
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
			}

			void IAsyncStateMachine.SetStateMachine([Nullable(1)] IAsyncStateMachine stateMachine)
			{
				//ILSpy generated this explicit interface implementation from .override directive in SetStateMachine
				this.SetStateMachine(stateMachine);
			}
		}

		[CompilerGenerated]
		private sealed class <ReadThreeAsync>d__2 : IAsyncStateMachine
		{
			public int <>1__state;

			public AsyncTaskMethodBuilder<int> <>t__builder;

			public ToyDevice d;

			private int <a>5__1;

			private int <b>5__2;

			private int <c>5__3;

			private int <>s__4;

			private int <>s__5;

			private int <>s__6;

			private ToyAwaiter <>u__1;

			private void MoveNext()
			{
				int num = <>1__state;
				int result;
				try
				{
					ToyAwaiter awaiter3;
					ToyAwaiter awaiter2;
					ToyAwaiter awaiter;
					switch (num)
					{
					default:
						awaiter3 = d.ReadAsync().GetAwaiter();
						if (!awaiter3.IsCompleted)
						{
							num = (<>1__state = 0);
							<>u__1 = awaiter3;
							<ReadThreeAsync>d__2 stateMachine = this;
							<>t__builder.AwaitUnsafeOnCompleted(ref awaiter3, ref stateMachine);
							return;
						}
						goto IL_0089;
					case 0:
						awaiter3 = <>u__1;
						<>u__1 = default(ToyAwaiter);
						num = (<>1__state = -1);
						goto IL_0089;
					case 1:
						awaiter2 = <>u__1;
						<>u__1 = default(ToyAwaiter);
						num = (<>1__state = -1);
						goto IL_0106;
					case 2:
						{
							awaiter = <>u__1;
							<>u__1 = default(ToyAwaiter);
							num = (<>1__state = -1);
							break;
						}
						IL_0106:
						<>s__5 = awaiter2.GetResult();
						<b>5__2 = <>s__5;
						awaiter = d.ReadAsync().GetAwaiter();
						if (!awaiter.IsCompleted)
						{
							num = (<>1__state = 2);
							<>u__1 = awaiter;
							<ReadThreeAsync>d__2 stateMachine = this;
							<>t__builder.AwaitUnsafeOnCompleted(ref awaiter, ref stateMachine);
							return;
						}
						break;
						IL_0089:
						<>s__4 = awaiter3.GetResult();
						<a>5__1 = <>s__4;
						awaiter2 = d.ReadAsync().GetAwaiter();
						if (!awaiter2.IsCompleted)
						{
							num = (<>1__state = 1);
							<>u__1 = awaiter2;
							<ReadThreeAsync>d__2 stateMachine = this;
							<>t__builder.AwaitUnsafeOnCompleted(ref awaiter2, ref stateMachine);
							return;
						}
						goto IL_0106;
					}
					<>s__6 = awaiter.GetResult();
					<c>5__3 = <>s__6;
					result = <a>5__1 + <b>5__2 + <c>5__3;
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
			}

			void IAsyncStateMachine.SetStateMachine([Nullable(1)] IAsyncStateMachine stateMachine)
			{
				//ILSpy generated this explicit interface implementation from .override directive in SetStateMachine
				this.SetStateMachine(stateMachine);
			}
		}

		[NullableContext(1)]
		[AsyncStateMachine(typeof(<ReadOneAsync>d__0))]
		[DebuggerStepThrough]
		public static Task<int> ReadOneAsync(ToyDevice d)
		{
			<ReadOneAsync>d__0 stateMachine = new <ReadOneAsync>d__0();
			stateMachine.<>t__builder = AsyncTaskMethodBuilder<int>.Create();
			stateMachine.d = d;
			stateMachine.<>1__state = -1;
			stateMachine.<>t__builder.Start(ref stateMachine);
			return stateMachine.<>t__builder.Task;
		}

		[NullableContext(1)]
		[AsyncStateMachine(typeof(<ReadLoopAsync>d__1))]
		[DebuggerStepThrough]
		public static Task<int> ReadLoopAsync(ToyDevice d)
		{
			<ReadLoopAsync>d__1 stateMachine = new <ReadLoopAsync>d__1();
			stateMachine.<>t__builder = AsyncTaskMethodBuilder<int>.Create();
			stateMachine.d = d;
			stateMachine.<>1__state = -1;
			stateMachine.<>t__builder.Start(ref stateMachine);
			return stateMachine.<>t__builder.Task;
		}

		[NullableContext(1)]
		[AsyncStateMachine(typeof(<ReadThreeAsync>d__2))]
		[DebuggerStepThrough]
		public static Task<int> ReadThreeAsync(ToyDevice d)
		{
			<ReadThreeAsync>d__2 stateMachine = new <ReadThreeAsync>d__2();
			stateMachine.<>t__builder = AsyncTaskMethodBuilder<int>.Create();
			stateMachine.d = d;
			stateMachine.<>1__state = -1;
			stateMachine.<>t__builder.Start(ref stateMachine);
			return stateMachine.<>t__builder.Task;
		}

		[AsyncStateMachine(typeof(<ReadOneValueAsync>d__3))]
		[DebuggerStepThrough]
		public static ValueTask<int> ReadOneValueAsync([Nullable(1)] ToyDevice d)
		{
			<ReadOneValueAsync>d__3 stateMachine = new <ReadOneValueAsync>d__3();
			stateMachine.<>t__builder = AsyncValueTaskMethodBuilder<int>.Create();
			stateMachine.d = d;
			stateMachine.<>1__state = -1;
			stateMachine.<>t__builder.Start(ref stateMachine);
			return stateMachine.<>t__builder.Task;
		}

		[AsyncStateMachine(typeof(<ReadOnePooledAsync>d__4))]
		[DebuggerStepThrough]
		[AsyncMethodBuilder(typeof(PoolingAsyncValueTaskMethodBuilder<>))]
		public static ValueTask<int> ReadOnePooledAsync([Nullable(1)] ToyDevice d)
		{
			<ReadOnePooledAsync>d__4 stateMachine = new <ReadOnePooledAsync>d__4();
			stateMachine.<>t__builder = PoolingAsyncValueTaskMethodBuilder<int>.Create();
			stateMachine.d = d;
			stateMachine.<>1__state = -1;
			stateMachine.<>t__builder.Start(ref stateMachine);
			return stateMachine.<>t__builder.Task;
		}
	}
}
