# cc-edge-pack-template

Template repository for new Cribl Edge / Stream packs. It provides example pack
content, fixture data, thin GitHub Actions callers, and a Makefile for local
development. The shared Vitest harness and release workflows live in
[jpe-cribl/.github](https://github.com/jpe-cribl/.github).

## What's in the box

- **Pack content** — example pipelines and configuration under `default/` and `data/`
- **Test fixtures** — pack-specific inputs and expected outputs under `tests/fixtures/`
- **CI callers** — thin workflows call the reusable test and release workflows
- **Lint/format** — Biome checks through the development environment

## Installation

```sh
GH_TOKEN=<org-admin-token> \
  gh repo create <owner>/cc-edge-<source>-io \
    --template <template-owner>/cc-edge-pack-template \
    --public --clone

cd cc-edge-<source>-io
make install            # clones/reuses the shared harness at .gh-shared and installs dependencies
```

Org-repo creation needs a token with `Administration: Read & write` on the
target org (standard user PATs typically can't). `make install` needs the Node.js
and pnpm versions that the [shared harness](https://github.com/jpe-cribl/.github/blob/main/harness/package.json) names.
Docker is only needed for `make test`. See
[`docs/development.md`](docs/development.md) for the dev shell.

## After scaffolding

Replace template placeholders before opening your first PR:

- `package.json` — `name`, `displayName`, `description`, `tags`, `author`
- `.github/workflows/test.yml` — set `pack_type:` to `stream` for a Cribl Stream pack (default is `edge`)
- `default/pack.yml` — optional: replace the empty `logo:` with a base64 PNG for the Cribl UI

Then replace the demo passthrough pipeline (`default/pipelines/passthrough/`) and
its fixtures (`tests/fixtures/passthrough/`) with your pack's real pipelines and
fixtures.

## Usage

```sh
make docker-up          # start cribl/cribl test container
make install            # fetch shared harness and install its dependencies
make test               # run shared Vitest harness against this pack
make typecheck          # type-check the shared harness
make lint               # lint the shared harness
make format             # format the shared harness
make build              # build .crbl artifact
make docker-down        # stop test container
```

Add a fixture under `tests/fixtures/<pipeline>/<case>.json` and `make test`
picks it up automatically without test code changes.

## Releases

Bump `version` in `package.json` on `main`. The thin release caller invokes the
shared workflow to tag the version, build and attach the `.crbl`, publish the
release, and move `latest`. See [`docs/release-process.md`](docs/release-process.md).

## Documentation

| Doc | What it covers |
| --- | --- |
| [`docs/development.md`](docs/development.md) | Local dev setup and Make targets |
| [`docs/test-harness.md`](docs/test-harness.md) | Shared harness and fixture conventions |
| [`docs/file-boundary.md`](docs/file-boundary.md) | Generic vs pack-specific files |
| [`docs/release-process.md`](docs/release-process.md) | Version bump release flow |
| [`docs/validator-rules.md`](docs/validator-rules.md) | Pack-structure validation rules |
| [`.github/README.md`](.github/README.md) | Reusable workflow callers |

## Contributing

Conventional commits required (`feat:`, `fix:`, `chore:`, `docs:`). Branches
must start with `feat/`, `fix/`, `chore/`, etc. (org ruleset). PRs against
`main` are squash-merged.

Changes here propagate to every downstream pack — tread carefully. See
[`AGENTS.md`](AGENTS.md) and [`docs/file-boundary.md`](docs/file-boundary.md).

## License

Apache-2.0 — see [`LICENSE`](LICENSE).
