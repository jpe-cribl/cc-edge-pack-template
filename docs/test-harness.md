# Test harness

The shared Vitest harness lives in
[`jpe-cribl/.github/harness/`](https://github.com/jpe-cribl/.github/tree/v0/harness).
The reusable [test workflow](https://github.com/jpe-cribl/.github/blob/v0/.github/workflows/cribl-pack-test.yml)
validates pack structure and runs the harness against configured Cribl versions.

Pack repositories keep test-specific files in `tests/fixtures/**`. Add a fixture
to create cases; remove it to stop running those cases. The shared harness
discovers fixtures by filesystem convention.

## Fixture convention

```text
tests/fixtures/<pipeline-name>/<case>.json           # input event(s)
tests/fixtures/<pipeline-name>/<case>.expected.json  # optional partial-match expected output
tests/fixtures/.skip-required-fields                 # optional opt-out marker
```

## Cribl version matrix

This template passes `cribl_versions: '[{"version":"4.20.4","required":true}]'` to the shared test workflow. It runs required pack tests on Cribl 4.20.4.

## Required fields

The shared harness checks required fields for Edge and Stream packs: `sourcetype`
and `index` for Edge, and `host`, `source`, and `_time` for Stream. A
pass-through pack can opt out by adding an empty
`tests/fixtures/.skip-required-fields` file.

## Local execution

`make install` clones or reuses `jpe-cribl/.github` at `v0` under `.gh-shared/`
and installs the harness dependencies. `make test` runs Vitest with `PACK_DIR`
set to the pack repository.
