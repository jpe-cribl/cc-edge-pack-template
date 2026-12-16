# Local development

## Requirements

- Node.js 22.12+ in the 22.x line, 24.x, or 26+ (required by the shared Vitest harness)
- pnpm matching the shared harness `packageManager` field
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
make install            # clone/reuse shared harness at .gh-shared and install dependencies
```

`make install` obtains the shared harness from `jpe-cribl/.github` at tag `v0` and installs its dependencies in `.gh-shared/harness/`.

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

## Optional: Nix devShell

If you use Nix, the org's TypeScript devShell pins the toolchain so it is identical across machines:

```sh
nix develop "github:dryvist/nix-devenv?dir=shells/typescript&ref=vN"
```

Or via direnv:

```sh
direnv allow            # uses flake.nix at the repo root
```

The standard Node and pnpm setup works without Nix.
