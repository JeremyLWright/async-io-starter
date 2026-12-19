# Overview — What this course builds, why, and how to take it (~9 min) — D0 — LIVE ON CAMERA

Diagram: **D0** (`docs/architecture.md`), with **D-env** on the environment slide. No terminal demo. **This is the only video with Jeremy on camera**: half-screen on the RIGHT (960×1080), visuals on the LEFT (960×1080); one section cuts to full-frame visuals with the voice continuing. Audio is the camera mic. Every number on screen is Ch00's north star replayed from `visuals/data/ch00.json`. Homework: none. Lab: none (Lab00 comes with R1). Release: R1 (`tools/project/releases.json`). Visuals: `visuals/src/overview/`, data from `visuals/data/overview.json`.

Word budget ≈ 1,040 spoken words (130 words/min × 8 min). Evidence labels: [SRC] pinned source or reference (`docs/references.yaml`); [RUN] a capture under `docs/verification/captures/` (kernel `7.2.7-200.fc44.aarch64`, 8 vCPU, SDK 10.0.403 / runtime 10.0.14, `linux-musl-arm64`, `Seccomp: 2`); [INF] inference with its basis; [UNV] unverified. No new measurement is made for this video; every [RUN] figure is Ch00's (`docs/verification/Ch00.md`).

**How to read this script.** Each section is tagged on its `Slide:` line:
- **VERBATIM**: read from the teleprompter as written.
- **POINTS**: talk from the bullets in your own words. The **must-say cue phrases** (table under the section) are the only fixed words: the visuals are retimed to them from the transcript (`make transcribe CH=overview`), so say each one, in this order, close to as written.
- **SPLIT**: visual panel LEFT, camera RIGHT. **FULL**: full-frame visual, camera hidden, voice continues.

**Numbers vary run to run; narrate what is on screen.** Thread count differs between runs (the capture shows 17; other runs showed 16–18, Ch00 caveat #1) [INF]. What must hold every run: far fewer threads than operations, every thread asleep, 0 CPU ticks while idle. Say "about seventeen" for threads.

This video makes no claim that Ch00–Ch12 do not carry. If a chapter's script changes a figure quoted here, change it here too.

---

## 0:00 — Cold open: who I am, and the north star

Slide: [SPLIT · VERBATIM] Left panel: the Ch00 screen replayed: a field of 10,000 operations, then counters for threads, epoll registrations and CPU ticks stacked beneath. No D0 yet.

**Narration.** I'm Jeremy, and I'm excited to bring you this course. It is the culmination of a lot of conversations, a lot of time with flame graphs trying to understand bottlenecks in production applications, and a lot of time reading IL to see why `ConfigureAwait(false)` is a thing.

Here is where it starts. Ten thousand TCP connections. One process. Every connection has a read outstanding, and not one of them has data. Count the threads: about seventeen. [RUN] Every one of them is asleep. Sample the CPU for three seconds: zero ticks. [RUN] Ask epoll what it holds: twenty thousand and one registrations. [RUN]

So here is the question for the whole course. Ten thousand pending operations, about seventeen threads, all asleep. Where is each operation right now? That question is the course.

| Cue phrase (say it) | Visual |
|---|---|
| "ten thousand TCP connections, one process" | op grid fills |
| "not one of them has data" | grid dims and recovers |
| "count the threads" / "every one of them is asleep" | thread counter, then asleep |
| "sample the CPU" | CPU counter |
| "ask epoll what it holds" | registrations counter |
| "where is each operation right now" / "that question is the course" | question, then course line |

## 1:50 — Why I built this

Slide: [SPLIT · POINTS] Left panel: a title card, "Layers", then three short keyword lines that appear as each point is made. Keywords only; no numbers, no claims beyond the talking points.

**Talking points.**
- My background: Principal Engineer. Fintech, startups, games; AI engineering; firmware, FPGA, hardware.
- The pattern across all of it: at every layer of abstraction, you can be unreasonably effective if you understand the layers underneath you. Use a high-level language and still get exceptional performance, outcomes and insight.
- The problem: tracing .NET from your application, through the runtime, through the C library, across the user–kernel boundary, down to the hardware is a monumental task if you study every layer independently.
- The approach: one thin thread. Follow how `async` works and touch every layer on the path. Deep understanding without requiring comprehensive understanding.
- The audience: first, my colleagues. We have had a year of deep discussions about .NET async; this is the package for them. Then anyone, free, who wants to dive in.
- The gap: what I found on async was Windows and completion-port based. .NET is broadly deployed on Linux, and I did not find a Linux treatment. This course is Linux first.

| Cue phrase (say it) | Visual |
|---|---|
| "the layers you are standing on" | title "Layers" |
| "unreasonably effective" | keyword 1: understand the layers beneath |
| "one thin thread" | keyword 2: one thread through every layer |
| "Linux first" | keyword 3: Linux |

## 3:00 — The firmware instinct, and the misbelief

Slide: [SPLIT · POINTS] Left panel: two columns, "top half" and "bottom half", with the ISR analogy; then the line "No thread is waiting." Keep it to words; the analogy is [INF], not a measured claim.

**Talking points.**
- When I first met `async` and learned that the compiler rewrites your method into a state machine, I thought of top-half and bottom-half interrupt handlers: the small code that responds to a hardware event, then deferred work. The kernel follows the same split, and so on up the stack. [INF: analogy; the course shows where it holds and where it stops]
- The misbelief I hear from colleagues: .NET still has a thread blocked somewhere, "efficiently", like green threads in Go, and `async` is a convenient abstraction so you do not manage the thread yourself.
- The claim of the course: while the operation is pending, there is no thread waiting on it. The state lives in an object, the kernel holds the interest, and the hardware is what is actually asynchronous. Blocking is the abstraction. [INF; Ch00 puts numbers on it, Ch11 shows the failure mode]
- Say it as a promise, not a lecture: by the end you can say "there is no thread" and show it.

| Cue phrase (say it) | Visual |
|---|---|
| "top half and bottom half" | two-column ISR analogy |
| "there is no thread" | "No thread is waiting." |

## 4:00 — The map: nine layers

Slide: [SPLIT · POINTS] Left panel: D0 as a tall skeleton, bottom to top, one layer per beat; the three bands tinted; layer 5 ends lit. D0 is the stack, so it fits the 960×1080 panel.

**Talking points.**
- The answer to the question is a map: D0, nine layers, device to your `async` method. Name each layer in one phrase.
- One: the device, or a simulated one. Two: a kernel object with a wait queue (pipe, eventfd, socket). Three: epoll, the interest list and the ready list. Four: the reactor, the one `.NET Sockets` thread asleep in `epoll_pwait`. Five: the operation object: buffer, result, continuation, token. Six: the completion contract, `Task` and `IValueTaskSource`. Seven: continuation scheduling, the thread pool. Eight: the compiler's state machine. Nine: your `async` method.
- Three bands: hardware, kernel, user space. Solid arrows are calls. Dashed arrows are wakeups. A double border marks state that outlives a call.
- The answer: layer five. Ten thousand operations are ten thousand heap objects, and no thread holds any of them [SRC Ch00 evidence index]. Every chapter lights one box, shows what it stores, and says who may touch it.
- The invariant behind all nine: pending state lives in objects, not on stacks.

| Cue phrase (say it) | Visual |
|---|---|
| "the answer is a map" | skeleton |
| "one, the device" … "nine, your async method" | layers 1 to 9 light in order |
| "three bands" | bands tint |
| "solid arrows are calls" | legend |
| "the answer to the question" | layer 5 lit |
| "the invariant behind all nine" | invariant line |

## 5:50 — How the course works

Slide: [SPLIT · POINTS] Left panel: a terminal prompt typing `podman compose run --rm dev bash`; then the four evidence tags SRC, RUN, INF, UNV; then three tiles: video, lab or worksheet, solution.

**Talking points.**
- Every video is live-coded in a terminal on a real Linux, except this one. I type, it runs, the output is the evidence.
- Every non-obvious claim has a label: SRC pinned source, RUN a capture in the repo, INF inference with its basis, UNV unverified. No number comes from a blog.
- Behind each video: a lab (starter project, failing tests until you build the layer) or a worksheet (run commands, write down what they print). Each lab ships a solution.
- Linux first. Windows appears only as contrast, where it explains why Linux differs.

| Cue phrase (say it) | Visual |
|---|---|
| "live coded in a terminal" | terminal prompt |
| "every non-obvious claim has a label" | four tags |
| "no number comes from a blog" | tag emphasis |
| "behind each video sits a lab or a worksheet" | three tiles |

## 6:35 — Twelve releases

Slide: [FULL · POINTS] Full-frame: twelve release cards, R1 to R12, each with its chapters, labs and worksheets (`tools/project/releases.json`); each card lights as it is named. Camera hidden; voice continues.

**Talking points.**
- Twelve releases; each is a chapter or two with its lab. Say the headline of each, not the full contents; the cards carry the detail.
- R1: this overview, the Glossary, Ch00, Ch01a, Ch01b, Lab00, W00 and W01. R2: syscall boundary. R3: simulated device and a toy poller. R4: what `await` compiles to. R5: real epoll. R6: the reactor. R7: readiness to completion. R8: `ValueTask` and `IValueTaskSource`. R9: the `MiniTask` builder. R10: how .NET 10 does it on Linux. R11: making the path cheap. R12: diagnosis and the capstone.
- By R6 you have a reactor. By R9 you have your own builder for `async` methods. Every release adds code that runs.

| Cue phrase (say it) | Visual |
|---|---|
| "the course ships in twelve releases" | cards appear |
| "R one is where we start" … "R twelve is diagnosis and the capstone" | each card lights |
| "by R six you have a reactor" / "by R nine you have your own builder" | highlight spans |

## 7:20 — Where it runs

Slide: [SPLIT · POINTS] Left panel: D-env as four nested boxes: Apple silicon, Podman machine, Alpine and musl, .NET 10 with its runtime identifier.

**Talking points.**
- Everything runs natively: Apple silicon; a Podman machine (Linux VM, kernel 7.2.7 [RUN]); a container on Alpine 3.24 and musl 1.2.6 [RUN]; .NET 10: SDK 10.0.403, runtime 10.0.14, `linux-musl-arm64` [RUN].
- Arm64 end to end. No emulation, no amd64 image, no glibc comparison. One compose file gives you the shell; Lab00 asserts every one of those facts before Ch00.
- The code runs on the Podman VM's kernel (7.2.7). The kernel source we read and cite is a different tree: Linux v6.12, pinned so every path and line number can be checked. The mechanisms we teach are the same in both [INF]. dotnet/runtime is pinned at v10.0.14 [SRC].

| Cue phrase (say it) | Visual |
|---|---|
| "everything runs natively" | Apple silicon box |
| "inside it, a Podman machine" | Podman box |
| "inside that, a container on Alpine" | Alpine box |
| "inside that, .NET 10" | .NET box |
| "arm64 end to end" / "no emulation" | arm64, no-emulation tags |
| "one compose file gives you the shell" | compose line |
| "when we quote source, it is pinned" | pins |

## 7:50 — Where you end up

Slide: [SPLIT · POINTS] Left panel: three tiles, BUILD (a reactor for 10,000 pending reads, Lab04), EXPLAIN (the numbers on the opening screen), DIAGNOSE (starvation versus saturation, Lab07). The opening counters return.

**Talking points.**
- Build: by Ch12 you have built every box on D0, from `read(2)` up, including a reactor that serves ten thousand pending reads on one thread [INF: Lab04 acceptance, `docs/syllabus.md` §2.1].
- Explain: every number on the opening screen. Why about seventeen threads, not ten thousand. What twenty thousand and one registrations are. Why zero ticks.
- Diagnose: a service slows down and a queue grows. If the workers in front of it are asleep, that is starvation. If they are running, that is saturation. Name the failing component and prove it with `ps -T`, `dotnet counters`, `dotnet stack` and a dump [SRC `docs/syllabus.md` §2.2, Ch11 and Ch12].

| Cue phrase (say it) | Visual |
|---|---|
| "by Ch12 you will have built every box" | BUILD tile |
| "you will explain every number" | EXPLAIN tile, counters return |
| "and you will diagnose" | DIAGNOSE tile |
| "if the workers in front of it are asleep" / "if they are running" | starvation / saturation |

## 8:40 — How to take it, and the close

Slide: [SPLIT · VERBATIM] Left panel: a loop: WATCH → DO → CHECK → next video. Then the closing line.

**Narration.** Here is how I would take it. Watch the video with a terminal open. Then do the work before the next video: the worksheet, or the lab. The tests fail. You build the layer. They pass. Then check against the solution, and read the difference. A difference is either something to learn from, or another valid solution.

If you want the vocabulary first, the Glossary is three minutes and skippable. Otherwise go straight to Ch00.

**What we built:** nothing yet. We have a question, a map of nine layers, and twelve releases to fill it in. Next: Ch00, where we put those ten thousand operations under the microscope.

| Cue phrase (say it) | Visual |
|---|---|
| "watch the video with a terminal open" | WATCH |
| "then do the work" / "the tests fail" / "they pass" | DO |
| "then check against the solution" | CHECK |
| "something to learn from" | emphasis |
| "what we built: nothing yet" | closing line |
| "next, Ch00" | next-video card |

---

## Chapter summary card

| | |
|---|---|
| **Invariant** | Pending state lives in objects, not on stacks (D0, all nine layers). |
| **Failure mode** | A thread per pending operation; thread count, not CPU, becomes the limit (Ch11). |
| **Who is running?** | Not asked here; Ch00 answers it. Per operation: **not needed**. |
| **Numbers to remember** | 10,000 operations · about 17 threads · 20,001 epoll registrations · 0 CPU ticks idle [RUN]. |
| **Format** | The only on-camera video (split screen). Others: live-coded video → worksheet or lab → solution check. Linux first. |
| **Releases** | R1–R12; R1 = Overview, Glossary, Ch00, Ch01a/b, Lab00, W00, W01. |
| **Lab mapping** | None; Lab00 ships with R1. |

## Evidence index for this script

| Claim | Label | Where |
|---|---|---|
| About 17 threads, all asleep; 0 CPU ticks over 3 s; 20,001 registrations; 10,000 connections | [RUN] | `Ch00.northstar.txt` (`visuals/data/ch00.json`) |
| Nine layers, band colours, solid = call, dashed = wakeup, double border = state | [SRC] | `docs/architecture.md` D0 |
| Operations are heap objects, not threads | [SRC] | Ch00 evidence index (`Socket.Tasks.cs:1243-1261`; `AsyncTaskMethodBuilderT.cs:153-`) |
| Twelve releases and their chapters, labs, worksheets | [SRC] | `tools/project/releases.json` |
| Lab04: reactor serving 10,000 pending reads on one thread | [INF] | `docs/syllabus.md` §2.1 (Lab04 acceptance) |
| Starvation = queue in front of asleep workers; saturation = in front of running workers | [SRC] | `docs/vocabulary.md`; `docs/syllabus.md` §2.2 (Ch11) |
| Kernel 7.2.7, Alpine 3.24.4, musl 1.2.6, SDK 10.0.403, runtime 10.0.14, `linux-musl-arm64` | [RUN] | `docs/research.md` §1.0; `Lab00.run.txt` |
| Source pins: Linux v6.12, dotnet/runtime v10.0.14 | [SRC] | `docs/research.md` §1.0 |
| Lab00 asserts the environment | [RUN] | `docs/verification/Lab00.md` |
| Jeremy's background, motivation, audience, top-half/bottom-half analogy, "no thread" claim | [INF] | Jeremy, stated in person (2026-12-17); the analogy and the claim are argued in Ch00, Ch04, Ch11 |
