# Changelog

Newest first. **Manual merge** entries are the only ones that can conflict with your lab work.

## r2.1: second glossary, libc and platform words

- `docs/chapters/Glossary2.md`: the script of the second glossary video, "Between your code and the kernel".
- `docs/vocabulary.md` and `docs/glossary-index.md`: the libc and platform words.
- `docs/caveats.md`: new caveats #74 to #85 on libc and the system call boundary, and a corrected #30.
- `docs/references.yaml` and the rendered bibliography: the sources for the above. Docs only.
- Manual merge: none.

## r2: Syscall boundary (Ch02, Lab01)

- Ch02 script, verification note and captures.
- Lab01 (syscalls, `O_NONBLOCK`, `EAGAIN`, partial I/O): starter and tests. The solution is published in r3.
- Demos for Ch02: `EagainLoop` and `PartialWrite`.
- Answer keys for worksheets W00 and W01.
- Docs: seven new bibliography entries for Ch02, plus the Linux Device Drivers entry that the rendered
  bibliography was missing. The Ch02 card in the syllabus now says the spinning reader uses about 97 % of
  one core, not 100 %.
- Manual merge: none.

## r1.4: Glossary script and term index

- `docs/chapters/Glossary.md` matches the published video: https://youtu.be/0D0MHReaNQk
- `docs/glossary-index.md` now covers the whole of `docs/vocabulary.md`. Docs only.
- Manual merge: none.

## r1.3: Overview and Ch01b scripts

- `docs/chapters/Overview.md` now matches the published video, and the opening of
  `docs/chapters/Ch01b.md` is updated to match its narration. Docs only.
- Manual merge: none.

## r1.2: pointers to unpublished files

- Backtick references to files that are not in your release now say so: "(available in Rn)" for
  content that ships later, "(not published)" for material that stays private. Docs only.
- Manual merge: none.

## r1.1: all worksheets

- Worksheets W04, W08 and W09 are published now alongside W00 and W01, so you can read ahead. They
  refer to chapters, labs and demos that ship in later releases; those arrive with their release.
- Homework answer keys (`solutions/homework/Wnn.md`) are published one release after the worksheet's
  chapter: W00 and W01 in r2, W04 in r5, W08 in r10, W09 in r11.
- Manual merge: none.

## r1: Overview, Glossary, Ch00, Ch01a/b

- Environment: `Dockerfile`, `compose.yaml`, `Makefile`, pinned tool manifest, ABI shim.
- Lab00 (environment acceptance), `src/Shared/LinuxInterop`.
- Worksheets W00, W01. Demos for Ch00 and Ch01.
- Docs: syllabus, architecture, vocabulary, caveats, research, bibliography, verification captures.
- Manual merge: none.
