# Reference architecture diagram set

Phase 1 deliverable 3. One diagram per chapter, building up to the full stack. Node ids are stable so later diagrams add nodes without renaming. Solid arrows = data/calls; dashed = notification/wakeup; `[[…]]` = state that outlives a call. Source citations for every box are in `docs/research.md` §1.2 (Linux v6.12, dotnet/runtime v10.0.14); observed counts are from `docs/verification/Lab00.md`.

**Orientation:** Hardware is at the bottom; above/below follow the stack, as in OSI. D0 and the D1 drawing put the device lowest and your async method highest; arrows still point the way data or control moves.

Legend used in every "Who is running?" box: **running** (on a CPU, user or kernel mode) · **blocked** (off the run queue, in a wait queue; costs no CPU) · **not needed** (no thread holds this operation; its state is in an object).


### D0 — Full stack (shown in Ch00, re-shown in Ch12)
Every chapter opens on this diagram with its own layers highlighted: chapter-to-nodes map in `visuals/src/shared/orientation.json`; `visuals/scripts/d0.test.mjs` checks the drawn D0 against the block below.
```mermaid
flowchart BT
  subgraph HW[Hardware]
    DEV[1. Device / simulated device]
  end
  subgraph KERNEL[Kernel]
    KO[[2. Kernel object + wait queue<br/>pipe · eventfd · timerfd · socket]]
    EP[[3. epoll: interest list · ready list]]
  end
  subgraph USER[User space]
    RX[4. Reactor thread<br/>epoll_pwait loop]
    Q[[per-fd per-direction pending queues]]
    OP[[5. Operation object<br/>buffer · result · continuation · token]]
    VTS[6. IValueTaskSource / Task]
    SCHED[7. Continuation scheduling<br/>thread pool]
    SM[[8. Compiler state machine<br/>&lt;&gt;1__state · hoisted locals]]
    APP[9. Your async method]
  end
  DEV -->|DMA + IRQ| KO
  KO -.->|ep_poll_callback| EP
  EP -.->|ready events| RX
  RX -->|read/write syscall| KO
  RX --> Q --> OP
  OP -->|SetResult| VTS
  VTS -->|OnCompleted/Signal| SCHED
  SCHED -->|MoveNext| SM
  SM <--> APP
  APP -->|await ReadAsync| OP
```

### D1 — Ch01a/Ch01b: device, interrupt, sleeping thread
```mermaid
flowchart LR
  DEV[Device] -->|DMA writes bytes| BUF[[kernel buffer]]
  DEV -.->|IRQ| TOP[hardirq top half]
  TOP -.-> BH[softirq / NAPI]
  BH -->|enqueue| BUF
  BH -.->|wake_up| WQ[[wait_queue_head<br/>entries: flags · private=task · func]]
  WQ -.->|mark runnable| T[blocked thread<br/>TASK_INTERRUPTIBLE]
  T -->|schedule| CPU[(CPU)]
```

### D2 — Ch02: syscall boundary
```mermaid
sequenceDiagram
  participant A as App thread (user)
  participant K as Kernel (same thread, kernel mode)
  participant P as Pipe ring
  A->>K: read(fd, buf, n)   [buffer pinned by fixed]
  alt data present
    K->>P: copy_to_user
    K-->>A: bytes (may be < n)
  else empty, blocking
    K->>K: add to rd_wait, schedule()  (asleep)
  else empty, O_NONBLOCK
    K-->>A: -1, errno=EAGAIN
  end
```

### D3 — Ch03: simulated device (eventfd-backed completion source + userspace poller)
```mermaid
flowchart LR
  PROD[sim-device timeline thread] -->|write 8 bytes| EFD[[SimDevice eventfd<br/>kernel counter + wait queue]]
  CONS[Consumer] -->|ReadinessPoller.Register fd,callback| WQ[[userspace wait queue<br/>List of fd,callback]]
  POLL[Toy poller thread] -->|loop: non-blocking read per registered fd| EFD
  POLL -.->|readable → invoke| WQ
  CONS -->|TryRead → value or EAGAIN| EFD
```

### D4 — Ch04: language lowering over the toy device
```mermaid
flowchart TB
  APP[async Task&lt;int&gt; M] -->|compiler| SM[[struct M_d__0 : IAsyncStateMachine<br/>&lt;&gt;1__state · &lt;&gt;t__builder · &lt;&gt;u__1 · hoisted locals]]
  SM -->|GetAwaiter| AW[SimDeviceAwaiter]
  AW -->|IsCompleted false| B[AsyncTaskMethodBuilder.AwaitUnsafeOnCompleted]
  B -->|first incomplete await| BOX[[AsyncStateMachineBox&lt;T&gt; : Task&lt;T&gt;<br/>heap, holds copy of struct]]
  B -->|awaiter.UnsafeOnCompleted MoveNextAction| WQ[[SimDevice wait queue]]
  WQ -.->|callback| BOX
  BOX -->|MoveNext → state N| SM
```

### D5 — Ch05: epoll
```mermaid
flowchart LR
  subgraph K[Kernel]
    F1[[pipe]] & F2[[eventfd count]] & F3[[timerfd ticks]]
    RB[[interest list rbtree<br/>epitem per file,fd]]
    RL[[ready list rdllist]]
    EPWQ[[ep->wq]]
  end
  T[thread] -->|epoll_ctl ADD events,data| RB
  RB -->|ep_insert: add ep_poll_callback to file wq, then poll| F1 & F2 & F3
  F1 & F2 & F3 -.->|waker ctx: ep_poll_callback| RL
  RL -.->|wake| EPWQ
  T -->|epoll_pwait: sleep on ep->wq| EPWQ
  RL -->|ep_send_events: copy; LT re-add · ET no · ONESHOT mask| T
```

### D6 — Ch06: reactor
```mermaid
flowchart TB
  C[Caller] -->|ReadAsync / ReadTaskAsync<br/>one pending read per fd| TRY{try syscall}
  TRY -->|bytes| DONE[complete op]
  TRY -->|EAGAIN| Q[[per-fd per-dir queue<br/>+ readable flag + generation]]
  Q -->|ensure EPOLL_CTL_ADD/MOD ET| EP[[epoll]]
  EP -.->|events| LOOP[Reactor thread<br/>epoll_pwait loop<br/>EINTR retry]
  LOOP -->|for each ready fd: pop op, syscall, pin for one call| TRY2{result}
  TRY2 -->|bytes / 0=EOF / error| DONE
  TRY2 -->|EAGAIN| Q
  TRY2 -->|no op pending| FLAG[set readable flag]
  LOOP -->|recheck after enqueue| Q
```

### D7 — Ch07a/07b: operation → completion contract → scheduling
```mermaid
sequenceDiagram
  participant App as async method (state machine)
  participant Src as Operation : IValueTaskSource (MRVTSC)
  participant R as Reactor thread
  participant TP as Thread pool worker
  App->>Src: ReadAsync → ValueTask(src, token)
  App->>Src: OnCompleted(cont, state, token)  [CAS _continuation]
  Note over App: no thread holds App now
  R->>Src: SetResult(n)  [CAS sentinel; version check]
  alt continuation already registered
    Src->>TP: queue (RunContinuationsAsynchronously)
  else registration arrives later
    Src-->>TP: OnCompleted sees sentinel → queue itself
  end
  TP->>App: MoveNext → GetResult(token) → Reset()
```

### D8 — Ch08: MiniTask builder (two objects: `MiniTask<T>` + struct `MiniTaskMethodBuilder<T>`; boxed state machine)
```mermaid
flowchart LR
  COMP[Compiler] -->|requires| BLD[MiniTaskMethodBuilder&lt;T&gt;<br/>Create · Start · SetStateMachine · SetResult · SetException<br/>AwaitOnCompleted · AwaitUnsafeOnCompleted · Task]
  BLD -->|Start: MoveNext inline| SM[[state machine struct]]
  BLD -->|first suspension: box the state machine| BOX[[boxed state machine<br/>heap copy of the struct]]
  BOX -->|awaiter.UnsafeOnCompleted| AW[any awaiter]
  AW -.->|MoveNext on the box| BOX
  BLD -->|Task property| MT[MiniTask&lt;T&gt;<br/>result · exception · continuation]
  BLD -->|SetResult / SetException| MT
  MT -->|GetAwaiter| MA[MiniTaskAwaiter]
```

### D9 — Ch09: .NET 10 on Linux (names from v10.0.14 source [SRC]; thread counts observed [RUN])
```mermaid
flowchart TB
  SOCK[Socket.ReceiveAsync Memory] --> SAEA[[AwaitableSocketAsyncEventArgs<br/>MRVTSC, cached per socket]]
  SAEA --> CTX[[SocketAsyncContext<br/>receive/send OperationQueue<br/>_sequenceNumber]]
  CTX -->|try first: recvfrom/sendto from the worker, fixed| K[(kernel socket)]
  CTX -->|EWOULDBLOCK: enqueue AsyncOperation| CTX
  CTX -->|register once: managed Read+Write, native ORs EPOLLET| ENG[[SocketAsyncEngine<br/>'.NET Sockets' thread<br/>count = Max 1, Round ProcessorCount/8 on arm64<br/>8 vCPUs → 1 engine; INLINE_COMPLETIONS → 8]]
  ENG -.->|epoll_pwait up to 1024 events → ConcurrentQueue<br/>EnsureWorkerScheduled: one worker at a time| TPW['.NET TP Worker'<br/>Execute: ≤15 ms batch of HandleEvents<br/>syscall + completion]
  TPW -->|continuation inline on the worker<br/>no RunContinuationsAsynchronously| APP[your async method]
  ENG -.->|INLINE_COMPLETIONS=1: HandleEventsInline| APP
  FILE[RandomAccess.ReadAsync] -->|pread on worker| TPW
  TMR[Timer] --> TT['.NET Timer' thread<br/>WaitOne] -.-> TPW
```

### D10 — Ch10: where each cost lives
```mermaid
flowchart LR
  A[Allocation] --- A1[state-machine box · Task · operation object · delegate]
  S[Syscall] --- S1[epoll_ctl · epoll_pwait · read per attempt]
  H[Thread hop] --- H1[reactor → pool → continuation]
  C[Copy] --- C1[kernel→user · user buffer→app buffer]
  A1 -->|ValueTask + pooled source, pooled ops, PoolingAsync builder| A2[fewer, but token/reuse rules]
  S1 -->|try-first, one ET registration, bigger reads| S2[fewer, but more user-space bookkeeping]
  H1 -->|inline completions| H2[none, but HOL blocking / stall risk]
  C1 -->|ArrayPool · Pipelines · POH| C2[fewer copies, but ownership discipline]
```

### D11/D12 — Ch11/12: diagnosis map (symptom → component → evidence)
```mermaid
flowchart TB
  SYM[Symptom: latency up] --> Q1{dotnet.thread_pool.queue.length growing?}
  Q1 -->|yes, CPU low, workers S/futex| ST[Pool starvation<br/>evidence: counters, ps -T, dotnet-stack blocked frames]
  Q1 -->|yes, CPU ~100%, workers R| SAT[CPU saturation<br/>evidence: counters, top, sampled stacks hot]
  Q1 -->|no| Q2{reactor loop latency / epoll wakeups?}
  Q2 -->|reactor thread not in epoll_wait: S, wchan poll_schedule_timeout [RUN]; R only if it burns CPU| RXS[Stalled or overloaded reactor<br/>evidence: op timings, strace on reactor tid]
  Q2 -->|reactor asleep, fds registered not ready| UP[Upstream not sending<br/>evidence: fdinfo, dumpasync states, op IDs]
```

### D-loopback — Ch05/Ch09 aside: who delivers a loopback packet (Linux v6.12 [SRC]; placement conclusion [INF])
```mermaid
sequenceDiagram
  participant S as Sender thread (send syscall)
  participant BH as softirq (same CPU, same task context)
  participant RX as Receiver's socket + epoll
  participant W as Waiter in epoll_pwait
  S->>S: tcp_sendmsg → … → __dev_queue_xmit (BH disabled)
  S->>S: loopback_xmit → __netif_rx → enqueue_to_backlog(this CPU) → raise NET_RX_SOFTIRQ
  S->>BH: local_bh_enable() at exit of __dev_queue_xmit → do_softirq()
  BH->>RX: net_rx_action → process_backlog → ip_rcv → tcp_v4_rcv → tcp_rcv_established → tcp_data_ready
  RX->>RX: sock_def_readable → wake_up_interruptible_sync_poll(EPOLLIN)
  RX->>RX: ep_poll_callback: add epitem to rdllist
  RX-->>W: wake_up(&ep->wq) → try_to_wake_up (WF_SYNC hint)
  Note over S,W: The receive-side work runs in the sender's syscall before it returns.<br/>Exceptions: RPS/RFS, threaded NAPI, PREEMPT_RT, already in softirq.
```

### D-env — Lab00: what you are actually running on ([RUN])
```mermaid
flowchart LR
  MAC[macOS host, Apple silicon<br/>Podman 6.1.4] --> VM[podman machine: libkrun VM<br/>Fedora CoreOS 44, kernel 7.2.7, arm64, 8 vCPUs<br/>Yama ptrace_scope=0]
  VM --> CT[Container: Alpine 3.24.4 / musl 1.2.6<br/>SDK 10.0.403, runtime 10.0.14, RID linux-musl-arm64<br/>Podman default seccomp → Seccomp: 2, no extra caps]
  CT --> P[dotnet process<br/>main · .NET Sockets ×1 · .NET TP Worker ×n · .NET Timer · .NET TP Gate · …<br/>managed stacks 1.5 MiB, not musl's 128 KiB]
```
