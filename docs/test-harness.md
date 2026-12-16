# Test harness

Vitest-based, lives entirely in `tests/`. Auto-discovers fixtures by filesystem
convention — no TypeScript edits needed to add tests.

## What gets tested

| Suite | What it asserts |
| --- | --- |
| `routes.test.ts` (structure) | route.yml exists; every route names a real pipeline; routes use `output: __group`; no falsy filter; no pipeline named `main` |
| `routes.test.ts` (dynamic flow) | Per route: a synthetic event matching its filter triggers the named pipeline and isn't dropped (uses live Cribl) |
| `pipelines.test.ts` | Per fixture: non-empty output; partial match against `<case>.expected.json` if present; required fields unless `.skip-required-fields` |
| `tarball-parity.test.ts` | `PACK_ROOT_ENTRIES` (tests/cribl-client.ts) matches `INCLUDE=` in shared `build-crbl.sh`; no release ships an untested tarball |
| `harness-teeth.test.ts` | Meta-tests: every assertion helper above actually throws on its target failure mode. Pure unit-level; no Cribl required. |

Adding a new assertion helper? Add a matching case to `harness-teeth.test.ts`
in the same PR — the `it()` names there are the source of truth for what each
guard catches.

## Fixture convention

```text
tests/fixtures/<pipeline-name>/<case>.json           # input event(s)
tests/fixtures/<pipeline-name>/<case>.expected.json  # optional partial-match expected output
tests/fixtures/.skip-required-fields                 # optional org-wide opt-out marker
```

The generic `pipelines.test.ts` auto-discovers and parametrizes one Vitest case
per `<case>.json`. Add a fixture → tests run automatically. Remove a fixture →
tests stop running. No code changes.

## Cribl version matrix

This template passes `cribl_versions: '[{"version":"4.20.4","required":true}]'` to the shared
`cribl-pack-test.yml` workflow in `jpe-cribl/.github`, so its pack tests run on
Cribl 4.20.4 only. The shared workflow keeps the matrix mechanism and posts its
usual per-version status check (`Test pack pipelines (Cribl <version>)`).

## Required-fields assertion

Edge packs are expected to set `sourcetype` and `index` (typically via an Eval
function in the pipeline). Stream packs set `host`, `source`, `_time`. The
assertion fires unconditionally on every pipeline test unless you opt out by
creating an empty `tests/fixtures/.skip-required-fields` file (use this for
pass-through packs whose downstream sets these fields).

## CriblClient API surface

`tests/cribl-client.ts` wraps the Cribl management API. Reference:

| Method | Purpose |
| --- | --- |
| `waitUntilReady()` | Block until `/health` returns 200 |
| `installPack(tarball, expectedId?)` | Upload `.crbl` + poll until pack registers |
| `deletePack(packId)` | Remove pack |
| `saveSample(name, events)` / `deleteSample(id)` | Sample lifecycle |
| `runPipeline(pipeline, sampleId, {pack})` | Execute via `/preview` (mode `pipe`); returns output events |
| `runRouteFlow(sampleId, events, {pack})` | Local route-matcher fallback (Cribl has no `mode:route`): finds the route in `route.yml`, runs its pipeline |
| `assertRequiredFields(events, packType?)` | Assert canonical fields per pack type |
| `startCapture(filter, ...)` / `readCapture(id, ...)` | Live capture primitives (reserved for future integration tests) |
| `createPackTarball(packRoot)` (static) | Build `.crbl` from on-disk pack contents |
