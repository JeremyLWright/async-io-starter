# Copilot instructions: student starter pack

This repo is the student copy of *Async I/O from First Principles*. The student is a senior .NET engineer:
talk to them as a peer.

- **Run .NET inside the container**, not on the macOS host: `podman compose run --rm dev <cmd>`
  (`constrained` for CPU-quota demos, `lab00` and `offline` for environment checks).
- **Platform:** Apple Silicon, Podman machine, native arm64 Alpine/musl. Never suggest `linux/amd64`,
  emulation, Docker Desktop or a glibc image.
- **Labs are the student's work.** Do not write the code for a `TODO(...)` in `LabNN-*/LabNN/`. Explain the
  layer, point at the chapter script and the primary source cited there, and review what they wrote. The
  starter tests are meant to fail until the student implements them.
- **Do not edit lab tests** to make them pass. Do not edit starter files outside the `TODO`s.
- Use the course vocabulary (`docs/vocabulary.md`) and cite caveats by number (`docs/caveats.md`).
- Evidence labels: `[SRC]` path:line at the pinned tag, `[RUN]` a capture, `[INF]` inference, `[UNV]`
  unverified. Never state a number that is not in a capture or measured by the student.
- Out of scope: eBPF/BCC/perf. io_uring is mentioned once, in Ch09.
- Keep forks mergeable: starters are frozen upstream; put extra notes in new files, not in upstream docs.
