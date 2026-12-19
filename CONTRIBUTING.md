# Contributing

This repo is the published copy of a course; the source of truth is maintained elsewhere and exported
here, so changes are made by the maintainer. What helps most:

- **Errata issues.** Use the Errata template: where (file and line, or chapter and timestamp), what is
  wrong, what you ran and saw. Include `uname -r`, `dotnet --version` and the output of
  `podman compose run --rm lab00`.
- **Environment reports.** Anything that makes `lab00` or `offline` fail on a clean Apple Silicon setup.
- **Questions** about a lab step: open an issue with the lab and step number.

Pull requests are not merged directly (the next export would overwrite them); the maintainer will apply an
accepted fix upstream and credit you in the CHANGELOG.

## Update contract for forks

- Files you edit (`LabNN-*/LabNN/**`) are frozen after publication. Fixes go into tests, READMEs, docs or
  new files.
- A change that cannot avoid a starter file is listed in the CHANGELOG under **Manual merge** with the exact
  edit.
- Releases are cumulative and tagged `rN`; point fixes are `rN.M`.
- Solutions for a lab appear one release later. A solution never replaces a file in a starter.
