# Course container (OCI, built by `podman build`): native arm64 Alpine/musl, .NET 10 — matches production
# (AWS Graviton3, mcr.microsoft.com/dotnet/aspnet:10.0-alpine). Never build or run
# this with --platform linux/amd64, QEMU or Rosetta.
#
# PINS (update together; record the result in docs/verification/Lab00.md):
#   SDK_DIGEST  = arm64 *manifest* digest of mcr.microsoft.com/dotnet/sdk:10.0-alpine
#                 (not the multi-arch index digest). Resolve with:
#                   podman manifest inspect mcr.microsoft.com/dotnet/sdk:10.0-alpine \
#                   | jq -r '.manifests[] | select(.platform.architecture=="arm64" and .platform.os=="linux") | .digest'
#   RUNTIME_TAG = dotnet/runtime tag matching the runtime inside that image (`dotnet --list-runtimes`).
#
# Resolved 2026-11-06: image ships SDK 10.0.403 / runtime 10.0.14 / Alpine 3.24.4;
# dotnet/runtime v10.0.14 = 6aa72daa24f66c01c3d7b6a32519e9d21396deec.
ARG SDK_DIGEST=sha256:0e48c2842016564ae999d6c8e76962662f7acfb36b33da1e8d44c16fdebdc6fc

# ---------------------------------------------------------------------------
# manifests: every *.csproj / packages*.lock.json / props / slnx, directory layout preserved,
# nothing else. Lets the restore layer below stay cached until a project file changes.
# ---------------------------------------------------------------------------
FROM mcr.microsoft.com/dotnet/sdk:10.0-alpine@${SDK_DIGEST} AS manifests
WORKDIR /src
COPY . .
RUN mkdir -p /manifests && \
    find . -path ./.artifacts -prune -o \
      \( -name '*.csproj' -o -name 'packages*.lock.json' -o -name 'Directory.*.props' -o -name 'Directory.*.targets' -o -name '*.slnx' \) \
      -type f -print | cpio -pdm /manifests 2>/dev/null

# ---------------------------------------------------------------------------
# course: Alpine / musl
# ---------------------------------------------------------------------------
FROM mcr.microsoft.com/dotnet/sdk:10.0-alpine@${SDK_DIGEST} AS course
ARG RUNTIME_TAG=v10.0.14
ARG RUNTIME_SHA=6aa72daa24f66c01c3d7b6a32519e9d21396deec
LABEL course.runtime_tag=${RUNTIME_TAG} course.runtime_sha=${RUNTIME_SHA} course.libc=musl

ENV DOTNET_NOLOGO=1 \
    DOTNET_CLI_TELEMETRY_OPTOUT=1 \
    DOTNET_USE_POLLING_FILE_WATCHER=true \
    NUGET_PACKAGES=/nuget/packages \
    TMPDIR=/tmp \
    PATH="${PATH}:/root/.dotnet/tools"

# BusyBox `ps` has no -T: procps-ng provides the real one. linux-headers gives <sys/epoll.h>
# et al. for the ABI shim; musl-dev gives the libc headers. bash/make for the lab scripts.
RUN apk add --no-cache \
      bash make jq \
      strace procps-ng util-linux sysstat lsof \
      gcc musl-dev linux-headers \
      libgcc libstdc++ libunwind

WORKDIR /work

# Global tools pinned by the manifest (diagnostics 10.0.750501, ilspycmd 11.2.0.10050).
COPY .config/dotnet-tools.json .config/
COPY nuget.config ./
RUN dotnet tool restore

# Prefetch every NuGet package the labs need so builds/tests work with network_mode: none.
# Only project manifests are copied (see the `manifests` stage); sources arrive via the bind mount.
COPY --from=manifests /manifests/ ./
RUN dotnet restore AsyncIO.slnx --locked-mode

# Required ABI shim, compiled natively inside the container.
COPY shims/ shims/
RUN gcc -O2 -Wall -o /usr/local/bin/epoll_abi shims/c/epoll_abi.c && /usr/local/bin/epoll_abi

CMD ["bash"]

