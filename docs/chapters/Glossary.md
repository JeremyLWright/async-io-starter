# Glossary — How to read this course (3 min) — D0 grammar

Skippable orientation video, placed before Ch00. Companion: the poster and cheat sheet (`visuals/out/glossary/`), and short term inserts at first use in each chapter (`docs/glossary-index.md`). Wording comes from `docs/vocabulary.md`; no measured numbers appear in this video, so every claim is [SRC] or [INF]. io_uring is not named here (Ch09 only).

Total ≈ 390 spoken words at 130 wpm. Visuals only: voice-over is recorded to this script, cues are retimed afterwards.

---

## 0:00 — The map has a grammar

Slide: D0 appears as a skeleton, then one box lights as "component", one solid and one dashed arrow light as "boundary / contract", and the double-bordered boxes light as "state / owner".

**Narration.** One diagram carries this whole course: D0, nine boxes from the device up to your async method. Each box is a *component*: one responsibility. An arrow is a *boundary*, a contract: what crosses, and what each side may assume. Solid arrows are calls. Dashed arrows are wakeups. A double border marks *state* that outlives a call, and the question to ask is always: who owns it, who may mutate it, who frees it?

## 0:30 — Three colours

Slide: four rows: BLOCKED, RUNNING, NOT NEEDED (dashed, no thread), FAILURE MODE.

**Narration.** Every thread-shaped question gets one of three answers, and each has one colour. *Blocked*: asleep in a wait queue, off the CPU, costing nothing. *Running*: on a CPU. And the third answer, *not needed*: no thread is associated with the operation at all. That one is dashed, because there is nothing to draw. When I say *execution context*, I mean which thread, if any, runs this piece of work. The .NET `ExecutionContext` type is a different thing, and I will always say its full name.

## 1:05 — The operation object

Slide: the operation object glyph with four slots (buffer lease, result, continuation, token); beside it a thread chip with a cross over it.

**Narration.** The record of one pending read is an *operation object*: a buffer lease, a result, a *continuation*, and a *token*. The continuation is the callback to run when the operation completes. The token is the lease id that makes a reused object safe: use it after `Reset` and it is stale. Hold on to the main point: this object is data. It is not a thread, and no thread waits on it.

## 1:45 — Readiness and completion

Slide: two columns. Left: fd → "ready, try now" (readiness). Right: OS → "done + result" (completion). Under the left: reactor.

**Narration.** Two words that sound alike. *Readiness* says an attempt would not block now. *Completion* says the operation has finished, with this result. epoll gives you readiness, so somebody still has to perform the I/O. On Linux that somebody is the *reactor*: the loop that waits for readiness and performs the I/O. Windows completion ports are the other model; we use them only as contrast.

## 2:15 — Register, then check

Slide: two timelines. Check → event → register: the event falls in the gap, marked FAILURE MODE: lost wakeup. Register → check: no gap.

**Narration.** One rule comes back in every layer. *Register, then check*: install the continuation first, then re-test the condition. Check first and there is a gap: the event arrives between the check and the registration, nobody is listening, and you have a *lost wakeup*. That is what the course calls an invariant and its failure mode: a rule a component relies on, and what breaks when it is violated.

## 2:40 — Evidence, and where to look things up

Slide: four evidence tags with meanings; a card "poster · cheat sheet · term inserts".

**Narration.** Claims carry labels. *SRC* means read from the pinned source. *RUN* means executed on the pinned image. *INF* means I inferred it, with the basis shown. *UNV* means not verified. The rest of the vocabulary is on the poster and the cheat sheet, and each term shows up again, briefly, where it is first used. You can skip this video and come back any time.
