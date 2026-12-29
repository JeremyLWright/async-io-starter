# Async I/O from First Principles: student starter pack

Labs, demos and reading for the video course *Async I/O from First Principles*: async I/O as a layered
architecture, from the device up to your `async` method, for senior .NET engineers on Apple Silicon Macs
(native arm64 Linux in a Podman VM). Everything .NET runs inside the course container, never on the macOS host.

**Published so far: R2.** The course ships in twelve releases; each release adds chapters, labs and
worksheets to this repository.

| Release | Chapters | Labs | Worksheets | Solutions and answer keys published |
|---|---|---|---|---|
| R1 | Overview, Glossary, Glossary2, Ch00, Ch01a, Ch01b | Lab00 | W00, W01, W04, W08, W09 | — |
| R2 | Ch02 | Lab01 | — | W00 key, W01 key |

## 1. Fork this repo

1. Click **Fork** (top right) and keep the default "copy the `main` branch only".
2. Clone your fork and register this repo as `upstream`:

```sh
git clone git@github.com:<you>/async-io-starter.git
cd async-io-starter
git remote add upstream https://github.com/JeremyLWright/async-io-starter.git
```

## 2. Set up the environment (once)

Requirements: Apple Silicon Mac (M1 or later, macOS 14+), [Homebrew](https://brew.sh), about 10 GiB free
disk. Intel Macs and emulation are not supported. Full guide: [docs/environment.md](docs/environment.md).

```sh
brew install podman docker-compose
podman machine init --cpus 8 --memory 8192   # fewer CPUs if your Mac has fewer cores
podman machine start
podman compose run --rm lab00                # builds the image (several minutes), then verifies it
```

Success is the last line `LAB00 OK: native arm64, musl, tooling and ABI verified` and exit code 0.
Then run `podman compose run --rm offline`: the whole course must build with no network.

## 3. Work through a release

- Watch the videos. The scripts are in `docs/chapters/` (`>>> DEMO n` marks where the terminal takes over).
- Chapter, lab and worksheet map: [docs/syllabus.md](docs/syllabus.md). Architecture diagrams: [docs/architecture.md](docs/architecture.md).
- Each lab has a `README.md` with its steps. Starters live in `LabNN-*/LabNN/`; the tests next to them fail
  until you fill in the `TODO`s. Run them like this (example, Lab01):

```sh
podman compose run --rm dev dotnet test Lab01-Syscalls/Lab01.Tests/Lab01.Tests.csproj -c Release
```

- Solutions are published **one release after the lab**, because later labs build on them. They appear in
  `solutions/` when they are due. Worksheet answer keys are published one release after the worksheet's
  chapter, in `solutions/homework/`.
- Evidence labels in the docs: `[SRC]` source at a pinned tag, `[RUN]` a capture in
  `docs/verification/captures/`, `[INF]` inference, `[UNV]` unverified. Pins: .NET SDK 10.0.403 / runtime
  10.0.14, Linux v6.12, Alpine 3.24.4, arm64 only.

## 4. Getting updates (corrections and new releases)

Corrections and new releases land on `main` of this repo, tagged `r1`, `r2`, … and listed in
[CHANGELOG.md](CHANGELOG.md).

- GitHub UI: open your fork, **Sync fork → Update branch**.
- Command line:

```sh
git fetch upstream
git merge upstream/main        # or: git rebase upstream/main
```

**Keep your work conflict-free.** The files you edit are the lab starters (`LabNN-*/LabNN/*.cs`). Those are
frozen once published: updates fix tests, READMEs and docs, or add new files. If a starter ever has to
change, the CHANGELOG says so and tells you how to merge. To be safe, work on a branch and keep `main`
equal to upstream:

```sh
git switch -c my-labs
# ... edit, commit ...
git switch main && git pull upstream main && git switch my-labs && git merge main
```

If a merge conflicts anyway, keep your side of `LabNN/*.cs` and take upstream's for everything else.

## 5. Found an error?

Open an issue with the **Errata** template (chapter, claim, what you observed, kernel and runtime versions).
Please do not open pull requests against lab starters; see [CONTRIBUTING.md](CONTRIBUTING.md).

## License

Code: MIT ([LICENSE](LICENSE)). Course text and docs: CC BY-NC-SA 4.0 ([LICENSE-docs](LICENSE-docs)).
