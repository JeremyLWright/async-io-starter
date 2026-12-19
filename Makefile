.PHONY: verify build test offline-check shim clean bib

# Lab00 acceptance: environment is native arm64, musl, tooling works, ABI shim agrees.
verify:
	bash Lab00-Environment/verify.sh

build:
	dotnet build AsyncIO.slnx -c Release

test:
	dotnet test AsyncIO.slnx -c Release

# Run by the `offline` compose service (network_mode: none).
offline-check:
	dotnet restore AsyncIO.slnx --configfile nuget.offline.config --locked-mode
	dotnet build AsyncIO.slnx -c Release --no-restore
	dotnet test AsyncIO.slnx -c Release --no-build
	dotnet counters --version
	dotnet ilspycmd --version

shim:
	gcc -O2 -Wall -o /usr/local/bin/epoll_abi shims/c/epoll_abi.c && /usr/local/bin/epoll_abi

clean:
	rm -rf .artifacts

# Bibliography (runs on the macOS host; needs pandoc + xelatex). Source: docs/references.yaml.
BIB_ARGS = docs/csl/bibliography.in.md --citeproc --bibliography docs/references.yaml --csl docs/csl/ieee.csl --lua-filter docs/csl/bibliography.lua
bib: docs/bibliography.md docs/bibliography.pdf
docs/bibliography.md: docs/references.yaml docs/csl/ieee.csl docs/csl/bibliography.lua docs/csl/bibliography.in.md
	pandoc $(BIB_ARGS) -t gfm-raw_html --wrap=none -o $@
docs/bibliography.pdf: docs/references.yaml docs/csl/ieee.csl docs/csl/bibliography.lua docs/csl/bibliography.in.md
	pandoc $(BIB_ARGS) --pdf-engine=xelatex -o $@
