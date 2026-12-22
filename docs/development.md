# Local development

## Requirements

- Node.js and pnpm: the versions in the `engines` and `packageManager` fields of
  the [shared harness](https://github.com/jpe-cribl/.github/blob/main/harness/package.json)
- Docker (for the local Cribl test container)

Install Node and pnpm via your package manager of choice. Common paths:

```sh
# macOS via Homebrew
brew install node pnpm

# Linux via the pnpm standalone installer
curl -fsSL https://get.pnpm.io/install.sh | sh -

# Or via Corepack (ships with Node 16+)
corepack enable pnpm
```

## First-time setup

```sh
git clone https://github.com/<owner>/cc-edge-<pack>-io.git
cd cc-edge-<pack>-io
nix develop -c make install # install the shared harness dependencies and pre-commit hook
```

`make install` obtains the shared harness from `jpe-cribl/.github` at tag `v0`, installs its dependencies in
`.gh-shared/harness/`, and registers the staged-file Biome check. Run it in the repo's Nix dev shell, which
provides Lefthook and Biome. Use `nix develop -c make install` or run `direnv allow` first.

## Iterating

```sh
make docker-up          # start cribl/cribl test container
make test               # run the shared Vitest harness against this pack
make typecheck          # type-check the shared harness
make lint               # lint the shared harness with Biome
make format             # format the shared harness with Biome
make docker-down        # stop cribl
make clean              # purge harness dependencies and .crbl artifacts, stop container
```

## Nix devShell

If you use Nix, the org's TypeScript devShell pins the toolchain so it is identical across machines:

```sh
nix develop "github:dryvist/nix-devenv?dir=shells/typescript&ref=vN"
```

Or via direnv:

```sh
direnv allow            # uses flake.nix at the repo root
```

Node and pnpm can be installed separately, but `make install` needs the repo's Nix dev shell for Lefthook and Biome.
