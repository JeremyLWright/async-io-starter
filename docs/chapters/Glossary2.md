# Glossary 2 — Between your code and the kernel (4 min) — D0 zoom

Skippable orientation video, the second glossary. Companion: the vocabulary page, [`docs/vocabulary.md`](../vocabulary.md) ("libc and platform words"), which the wording here comes from. No measured numbers appear in this video, so every claim is [SRC] or [INF]. io_uring is not named here (Ch09 only).

Total ≈ 548 words at 130 wpm. The voice-over is generated from this script (`make voice CH=glossary2`); visual cues are timed from its transcript.

---

## 0:00 — One call, down

Slide: the shared D0, then a zoom into the gap between your code and the kernel: C# `read` → generated P/Invoke stub → libc wrapper → kernel. Your code at the top, kernel below, hardware at the bottom. Cards: **libc**, **System call wrapper**, **System call**, **errno**.

**Narration.** Between your C# and the kernel is a layer with its own words. This second glossary names them; you can skip it and come back any time. Follow one `read`. The course's C# binding calls through P/Invoke, platform invoke, into *libc*, the C library of a Linux system. *glibc*, the GNU C library, and *musl*, which our container runs, are two implementations. The function we land in is a *system call wrapper*. It places the arguments in registers and enters the kernel. That request to the kernel is a *system call*. On failure, the wrapper returns minus one and leaves the reason in `errno`. The error codes are the kernel's. The variable that holds them is libc's.

`[SRC src/Shared/LinuxInterop/Libc.cs: LibraryImport("libc", SetLastError = true)]` `[SRC @doc:ms-pinvoke-source-generation]` `[SRC @src:glibc-2.41]` `[SRC @doc:musl-design]` `[SRC @man:syscall.2]` `[SRC @src:musl-1.2.6 src/unistd/read.c, arch/aarch64/syscall_arch.h:5, src/internal/syscall_ret.c:4-11]` `[SRC @man:errno.3]` `[SRC @src:linux-6.12 include/uapi/asm-generic/errno-base.h: the codes]`

## 0:54 — Before Main

Slide: the loader between the executable and libc; two layouts side by side, musl as one file, glibc as two. Then the RID `linux-musl-arm64` beside `linux-arm64`. Cards: **Loader**, **RID**.

**Narration.** Before `Main` runs, the *loader* connects the program to its libc. The executable names it. It maps the shared libraries into the process, and connects the names the program uses to the functions that provide them. With musl, the loader and libc are the same file. With glibc, they are two files that ship as a pair. .NET records which libc it needs in the *RID*, the runtime identifier: its name for a platform. Ours is `linux-musl-arm64`. Plain `linux-arm64` means glibc.

`[SRC @src:linux-6.12 fs/binfmt_elf.c:868: PT_INTERP]` `[SRC @man:ld.so.8]` `[SRC @doc:musl-design]` `[SRC @src:glibc-2.41]` `[SRC @src:dotnet-runtime-10.0.14 src/libraries/Microsoft.NETCore.Platforms/src/runtime.json:2108-2113]` `[SRC @lander2018netcore21]`

## 1:31 — Two promises

Slide: two lines at two moments. API holds at compile time: source → compiler. ABI holds at load and run time: binary → binary. POSIX sits on the API line. Cards: **ABI** (with API), **POSIX**.

**Narration.** Code depends on two kinds of promise. An API is what source code assumes: names, arguments, behaviour. Keep that promise, and the source compiles again. An *ABI*, application binary interface, is what compiled code assumes about other compiled code: symbol names, layouts, registers. Keep that one, and the program you already built still runs. Each libc has its own ABI, so the libc is part of the RID. *POSIX*, the Portable Operating System Interface, is the standard for the operating system interface, and a promise of the first kind. It covers moving source code between systems, not compiled programs. It is not another word for Linux, or for libc.

`[SRC @src:linux-6.12 Documentation/ABI/README]` `[SRC @src:glibc-2.41 csu/Versions]` `[INF: one ABI per libc, from the RID split in runtime.json]` `[SRC @spec:posix1-2024]`

## 2:21 — The same jobs on Windows

Slide: two stacks by job, software at the top, kernel and hardware at the bottom: C library, OS API, enter the kernel. Linux: one box, libc, spans all three. Windows: UCRT, Win32, native API. A tag reads "[INF] jobs, not files". Cards: **Native API**, **Win32**, **UCRT**, **Subsystem**.

**Narration.** Windows draws the lines differently. This is an analogy, so compare jobs, not files. Three jobs: enter the kernel, offer the operating system's API, and offer the C library. On Linux, libc does all three. On Windows, entering the kernel belongs to the *native API*, in `ntdll`. The operating system's API is *Win32*: the documented Windows API, whichever file holds a given function. The C library is the *UCRT*, the Universal C Runtime. It sits above Win32, so calling it Windows' libc is fair only if you add that. The same jobs, arranged two ways.

`[INF: the job-by-job comparison, from the sources below]` `[SRC @doc:ms-libraries-headers]` `[SRC @doc:ms-low-level-binaries]` `[SRC @doc:ms-api-sets]` `[SRC @doc:ms-ucrt]` `[SRC @src:ms-ucrt-10.0.22621.3 ucrt/lowio/read.cpp:560]` `[SRC @lucovsky1989subsystem; @doc:ms-wsl-overview: subsystem card]`

## 3:05 — Around and in front

Slide: the zoomed path again. A vDSO box inside the process answers a clock read without crossing the kernel line. Then a second function slides in ahead of libc's `read`, labelled `LD_PRELOAD`; a direct system call passes it by. Cards: **vDSO**, **Interposition**, **Observe / block**.

**Narration.** The path can differ from the one we traced. Some calls never enter the kernel. The kernel maps a little of its own code into every process: the *vDSO*, the virtual dynamic shared object. Reading the clock can run there. And something can stand in front of libc. Ask the loader to load another library first, and its function of the same name gets the call. That is *interposition*. A program that makes its own system calls passes it by. A tool that watches a program has two powers: it can *observe*, or it can *block*.

`[SRC @src:linux-6.12 Documentation/ABI/stable/vdso, arch/arm64/kernel/vdso/vdso.lds.S:100-111]` `[SRC @src:musl-1.2.6 arch/aarch64/syscall_arch.h:74-76]` `[SRC @man:vdso.7]` `[SRC @man:ld.so.8: LD_PRELOAD]` `[INF: a direct system call resolves no libc symbol]` `[SRC @man:fanotify.7: notification and permission events]`

## 3:49 — Where to look things up

Slide: a card pointing to `docs/vocabulary.md` in the public starter repo; the first glossary beside it.

**Narration.** These words are on the vocabulary page in the public starter repository; the link is in the description. The first glossary covers the rest of D0. Why the C library gets so much say over your program is a Deep Dive, still to come. For now, you have the names.

`[SRC docs/vocabulary.md]`
