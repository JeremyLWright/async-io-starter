# Overview — What this course builds, why, and how to take it (~7.5 min) — D0 — LIVE ON CAMERA

Diagram: **D0** (`docs/architecture.md`). No terminal demo. **This is the only video with Jeremy on camera**: half-screen on the RIGHT (960×1080), visuals on the LEFT (960×1080); one section (releases) cuts to full-frame visuals with the voice continuing. Audio is the camera mic. Homework: none. Lab: none (Lab00 ships with R1). Release: R1 (`tools/project/releases.json`). Visuals: `visuals/src/overview/`; timing: `visuals/timing/overview.anchors.json`.

**This script is the V2 take.** It is a cleaned transcript of the recorded take (`footage/overview.v2.mov`, published at https://youtu.be/Iw3Y0amXb-8), not a pre-written teleprompter script. The take departs from the V1 script (archived in git history before commit c361c38): no cold-open numbers at the start, no environment section, no outcomes section. The north-star numbers now land in the closing section only. Section times are the compose EDL's (frames ÷ 60); the take runs ≈146 spoken words/min (1,109 words in 7:36), faster than the course's ~130 target [RUN: `timing/overview.words.json`].

Evidence labels: [SRC] pinned source or reference; [RUN] a capture; [INF] inference with its basis; [UNV] unverified. No new measurement is made for this video. Every number named on screen is Ch00's north star (`docs/verification/Ch00.md`): 10,000 operations, about 17 threads, 20,001 epoll registrations, 0 CPU ticks idle [RUN].

**Cue phrases.** The visuals are retimed to the phrases in each table (`make transcribe CH=overview`, then `make retime`). If a re-take changes a phrase, change the anchor in `timing/overview.anchors.json` and the table here together. **SPLIT**: visual panel LEFT, camera RIGHT. **FULL**: full-frame visual, camera hidden, voice continues.

**Content caveat.** The take says C# "invented" the async/await pattern. F# async workflows (F# 2.0, 2010) predate C# 5 (2012) [UNV: dates from memory; cite before the on-screen text relies on it]. The visuals avoid "invented"; if re-recording, say "popularised".

---

## 0:00 — Title: what this video is

Slide: [SPLIT] Title card, then "Overview", "Syllabus", "Day 1", then the plan, what you learn, milestones as each is named.

**Narration.** I am super excited to bring you this course. This is the Overview. We're going to go over what is effectively the syllabus. When I was teaching at university, this would be day one. We're going to go over the plan, what you can learn, and the big milestones of the course. And we're really going to dive in. I'm really excited about what this is going to bring, and I want to tell you a little about what motivated me to bring you this.

| Cue phrase | Visual |
|---|---|
| "i am super excited" | title |
| "this is the overview" | Overview |
| "effectively the syllabus" | Syllabus |
| "this would be day one" | Day 1 |
| "going to go over the plan" / "what you can learn" / "the big milestones of the course" | plan, learn, milestones |

## 0:25 — Why I built this

Slide: [SPLIT] Industry strip (fintech, embedded, industrial control, aviation), then "unreasonably effective" over "the layers beneath you", then .NET async/await, other languages, Linux.

**Narration.** I've had a lot of experience over the years across a number of industries. I'm in fintech now, and I've been in embedded systems, industrial control, aviation. Across the board, one thing is always true: you can be unreasonably effective if you understand the abstractions, and the layers that are beneath you. When I think about asynchronicity in .NET, and how C# put the async/await pattern at the centre of how the rest of the ecosystem and modern languages think about async: let's study how it works, and let's study it in the context of Linux. Let me go through the big chunks of what we're going to look at in this course.

| Cue phrase | Visual |
|---|---|
| "i have had a lot of experience" | title |
| "im in fintech now" / "ive been in embedded systems" / "industrial control" / "aviation and" | industry strip, one per mention |
| "unreasonably effective" | keyword |
| "the layers that are beneath you" | layers |
| "asynchronicity in net" / "async await pattern" / "modern languages think about async" | .NET, async/await, other languages |
| "in the context of linux" | Linux |

## 1:22 — The path in: from C and embedded to the runtime

Slide: [SPLIT] "C / embedded" → IL → managed language → VM/runtime → patterns.

**Narration.** When I first met async in C#, I came from C and embedded systems. I started studying intermediate language, and how C# realised asynchronicity in an incredibly high-level, managed language while the performance opportunity was still present. I was deeply intrigued by how they achieved that, via the virtual machine, via the runtime. And when I started digging in, I started to see the patterns that exist in the runtime.

| Cue phrase | Visual |
|---|---|
| "when i first met async in c" | title |
| "i came from c and embedded" | C / embedded |
| "intermediate language" / "a managed language" | IL, managed |
| "via the virtual machine via the runtime" | VM, runtime |
| "patterns that exist in the runtime" | patterns |

## 1:59 — Top half and bottom half

Slide: [SPLIT] Two columns, "top half" / "bottom half": the compiler's state machine next to kernel drivers; then Windows (completion port) against Linux (readiness) on the same D0 stack; then the ISR, Linux kernel and state machine rows; then immediate vs deferred work, and "suspend or not".

**Narration.** The top half and the bottom half of the state machines that the Roslyn compiler builds for you is very much akin to the top half and the bottom half of kernel drivers in the Linux kernel. When I went looking for resources in this world (how does async work, how does it work across the runtime and across the user-space/kernel-space boundary) the documentation was all Windows-based. Windows is completion-port I/O style. Linux is readiness I/O style. We'll dive into later chapters on what the difference between those two means.

That top half / bottom half idea is a core hardware idea. You see it in interrupt service routines. You see it in the Linux kernel. And you see it in the state machine the C# compiler builds, which gives you the top half and the bottom half: the immediate work, and the deferred work. You may not suspend every single time you call an asynchronous method in C#, and you may. That difference is what you'll understand: what the top half and bottom half of the state machine are, and how we realise them in C#. Let's step into how the course works.

| Cue phrase | Visual |
|---|---|
| "the top half and the bottom half of the state machines" | title |
| "very much akin to the top half" | kernel drivers |
| "when i went to go look for resources" / "documentation talks were all windows based" | docs gap, Windows |
| "completion port io style" / "readiness io style" | completion vs readiness |
| "this core hardware idea" / "interrupt service routines" / "you see it in the linux kernel" / "state machine of the c runtime" | ISR, kernel, state machine rows |
| "the immediate work and the deferred work" | immediate / deferred |
| "you may not suspend every single time" / "and that difference" | suspend or not |

## 3:27 — How the course works

Slide: [SPLIT] Terminal icon, "Linux", then the four evidence tags SRC / RUN / INF / UNV, then "no number comes from a blog".

**Narration.** Every chapter is live-coded. There is a real Linux implementation. And every claim across the entire course is tagged with four flags: source (pinned sources), run (a capture), inf (inference: something we have a basis for), and unverified. No number comes from a blog. This is very important.

| Cue phrase | Visual |
|---|---|
| "every chapter is live coded" | terminal |
| "a real linux implementation" | Linux |
| "tagged with four flags" | tag row |
| "so source pinned" / "run a capture and repo" / "inference something that we have a basis for" / "and unverified" | SRC, RUN, INF, UNV |
| "no number comes from a blog" | rule |

## 3:54 — One thread through every layer

Slide: [SPLIT] D0 drawn layer by layer, bottom (hardware) up, with the thread line traced through each band; ends on the goal.

**Narration.** I want to teach these ideas from first principles so you can trace every thread up through the entire stack. This is one of the challenges of studying this kind of architecture. You try to understand the high-level language, and the ecosystem it makes available to you. It then exposes the runtime: you have to understand how the runtime and its intermediate language work. You dive into the user-space layer like libc, and across the kernel boundary, and now you're in the kernel. And now you're in the hardware, and how the hardware's asynchronous behaviour realises those things to the kernel, that realises them to user space, to the runtime, and up to your application. Trying to understand all of those layers independently is an insurmountable task. But it is realisable if we have a goal. Our goal is to understand how asynchronicity works in C# applications, and then we use that thread and that motivation to defer what we need to learn in order to understand comprehensively.

| Cue phrase | Visual |
|---|---|
| "i want to teach these ideas from first principles" | map |
| "trace every thread up through the entire layer" | thread line |
| "you try and understand the high level language" / "you have to understand how the runtime" / "user space layer like libc" / "across the kernel boundary" / "then youre in the kernel" / "now youre in the hardware" | bands light in spoken order |
| "that realizes those things to the kernel" | thread climbs back up |
| "insurmountable task" / "if we have a goal" / "that thread and that motivation" | hard, goal, thread |

## 5:09 — Twelve releases

Slide: [FULL] Full-frame release roadmap R1–R12; R6 and R9 highlighted; D0 filling in by R12. Camera hidden; the voice continues into the next section.

**Narration.** There are twelve releases. Each of these builds up the system from hardware all the way up into the runtime. By R6 you'll have a reactor: the kernel idea of what asynchronicity is, at the runtime level. By R9 you'll have a builder of asynchronous methods; you'll understand the state machine the Roslyn compiler builds for you. Every single release has code that runs with it. By chapter twelve you will have built every single box on D0, from the read all the way up, including the reactor, and you'll

| Cue phrase | Visual |
|---|---|
| "there are twelve releases" | R1–R12 |
| "by r6 youll have a reactor" | R6 |
| "by r9 youll have a builder" | R9 |
| "release has code that runs with it" | code marker |
| "by chapter twelve you will have built" | D0 complete |

Release contents are `tools/project/releases.json` [SRC]; R6 = Ch06 (Reactor, Lab04 M1), R9 = Ch08 (MiniTask builder, Lab05 M2).

## 5:44 — Where you end up: diagnose

Slide: [SPLIT] "Diagnose": slow → queues grow → workers asleep (starvation) vs workers running and full (saturation) → tools.

**Narration.** …be able to diagnose when these systems go wrong. When things slow down, when queues start to grow, when workers fall asleep, that's starvation. When they're running and you're completely full, that's saturation. And you'll understand the tools, from Linux or from .NET, to realise and diagnose these systems. Lastly: how to take this course.

| Cue phrase | Visual |
|---|---|
| "be able to diagnose when these systems go wrong" | title |
| "when things slow down" / "when queues start to grow" | slow, queue |
| "when workers fall asleep" | starvation |
| "completely full" | saturation |
| "understand the tools" | tools |

Starvation = queue in front of asleep workers; saturation = queue in front of running workers (`docs/vocabulary.md`) [SRC].

## 6:09 — How to take it

Slide: [SPLIT] Two terminals side by side (video + lightweight local model as search/Q&A/syntax check); then the do-the-work loop: tests fail → build the layer → pass → check against a solution → read the difference.

**Narration.** Here's how I would take it. Watch the video with a terminal open. I'd have a second terminal with a lightweight, local model (Haiku-class): something you use like a search engine, question-and-answer, syntax check. But I encourage you to write this code yourself, because that slowness, that deliberateness, that focused intent of thinking through the process is what's going to make these ideas permanent, and help you understand the abstractions, to bring you that unreasonable effectiveness. Then go do the work after the video: the worksheet or the lab. The tests fail. You build the layer. They pass. Check against a solution, and read the difference. The difference is either something to learn from, or another valid solution. Move accordingly.

| Cue phrase | Visual |
|---|---|
| "heres how i would take it" | title |
| "watch the video with a terminal open" / "a second terminal" | terminals |
| "a lightweight model a local model" / "search engine question answer syntax check" | model role |
| "write this code yourself" / "that slowness that deliberateness" | write it yourself |
| "then go do the work after the video" / "the tests fail" / "you build the layer they pass" / "check against a solution" / "read the difference" | loop |

## 7:05 — Close: where is the thread

Slide: [SPLIT] Glossary card ("3 min, skippable" → Ch00); then "Where are we right now?"; "built nothing yet"; "one question"; nine layers × twelve releases; the Ch00 field of 10,000 operations with the four counters; the question again.

**Narration.** And if you want the vocabulary first, the glossary is a three-minute video, and it's skippable. Otherwise go straight to Chapter 0. So, where are we right now? We've built nothing yet. We have one question. We map nine layers across twelve releases. Chapter 0 is where those ten thousand operations are, and where is the thread. Let's dive in.

| Cue phrase | Visual |
|---|---|
| "if you want the vocabulary first" / "its skippable" | glossary card |
| "so where are we right now" / "weve built nothing yet" | status |
| "we have one question" | question |
| "we map nine layers across twelve releases" | grid |
| "chapter zero is where those ten thousand operations" | Ch00 counters: 10,000 operations, about 17 threads, 20,001 registrations, 0 CPU ticks [RUN] |
| "and where is the thread" | question, Ch00 line |

---

## Chapter summary card

| | |
|---|---|
| **Invariant** | Pending state lives in objects, not on stacks (D0, all nine layers). |
| **Failure mode** | A thread per pending operation; thread count, not CPU, becomes the limit (Ch11). |
| **Who is running?** | Not asked here; Ch00 answers it. |
| **Numbers to remember** | 10,000 operations · about 17 threads · 20,001 epoll registrations · 0 CPU ticks idle [RUN]. |
| **Format** | The only on-camera video (split screen). Others: live-coded video → worksheet or lab → solution check. Linux first. |
| **Releases** | R1–R12; R1 = Overview, Glossary, Ch00, Ch01a/b, Lab00, W00, W01. |
| **Lab mapping** | None; Lab00 ships with R1. |

## Evidence index for this script

| Claim | Label | Where |
|---|---|---|
| 10,000 connections, about 17 threads all asleep, 0 CPU ticks over 3 s, 20,001 registrations | [RUN] | `Ch00.northstar.txt` (`visuals/data/ch00.json`) |
| Nine layers, band colours | [SRC] | `docs/architecture.md` D0 |
| Twelve releases; R6 = Reactor, R9 = MiniTask builder | [SRC] | `tools/project/releases.json` |
| Starvation vs saturation definitions | [SRC] | `docs/vocabulary.md`; `docs/syllabus.md` §2.2 (Ch11) |
| Windows completion-port vs Linux readiness I/O | [INF] | Jeremy's claim on camera; argued in later chapters, cite there |
| Roslyn builds a state machine with immediate and deferred work; may complete synchronously | [INF] | Jeremy's framing; the source evidence is in the Ch08 script |
| Jeremy's background, motivation, audience, top-half/bottom-half analogy | [INF] | Jeremy, stated on camera (V2 take) |
| C# "invented" async/await | [UNV] | F# async workflows predate C#; avoid the word on screen |
| ≈146 words/min, 1,109 words, 7:36 | [RUN] | `visuals/timing/overview.words.json`, `overview.json` |
