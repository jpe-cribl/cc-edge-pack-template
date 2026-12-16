# `.github/` — workflow callers for Cribl packs

This directory contains thin event callers. Pack validation and tests use the
reusable `cribl-pack-test.yml` workflow in
[jpe-cribl/.github](https://github.com/jpe-cribl/.github); releases use its
`cribl-pack-tag.yml` workflow. Local testing obtains the shared harness under
`.gh-shared/`.

## Usage

- `test.yml` runs on pull requests and pushes to `main`. It calls the shared pack-test workflow and retains the `pack-tests` required-check gate.
- `release.yml` runs when `package.json` changes on `main` and calls the shared tag-and-release workflow.
- `ci-gate.yml` and `review-thread-resolver.yml` remain thin callers for organization-level checks.

## Caller workflows in this repo

| File | Trigger | Calls |
| --- | --- | --- |
| `workflows/test.yml` | PR + push to main | `cribl-pack-test.yml` (`jpe-cribl/.github`) |
| `workflows/release.yml` | package version change on main | `cribl-pack-tag.yml` (`jpe-cribl/.github`) |
| `workflows/ci-gate.yml` | PR opened, synchronized, or reopened | `_ci-gate.yml` (`JacobPEvans/.github`) |
| `workflows/review-thread-resolver.yml` | PR synchronized or review submitted | `review-thread-resolver.yml` (`JacobPEvans/.github-ai`) |

## Updating shared workflow inputs

Adding or renaming an input can affect every consumer pack. Keep input defaults
backward compatible whenever possible.

## Pinning external actions

Per [`SECURITY.md`](https://github.com/JacobPEvans/.github/blob/main/SECURITY.md):

- Trusted (`actions/*`, `pnpm/action-setup`):
  semver tag pins (`@v4`, etc.)
- Untrusted (everything else): SHA pins. Renovate (per its
  `renovate.json`) auto-converts version tags to SHA on first run.
