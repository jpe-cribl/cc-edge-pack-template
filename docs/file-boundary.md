# Generic vs pack-specific files

A pack repository holds only pack content, `tests/fixtures/**`, and thin caller
workflows. CI, the test harness, and the release flow come from reusable
workflows in [jpe-cribl/.github](https://github.com/jpe-cribl/.github) on the
floating `v0` tag. Use native commands and maintained actions; do not add
scripts.

Keep template-managed tooling and workflows consistent across packs. Propose generic changes in this template so they can be adopted by consumer packs.

## Generic — do not modify in pack repos

- `biome.jsonc`, `.editorconfig`, and `.yamllint.yml`
- `Makefile` and `docker-compose.yml`
- `.github/workflows/test.yml` (caller; only `pack_type:` changes per pack)
- `.github/workflows/release.yml` (thin caller for the shared release flow)
- `.claude/settings.json` (imports the Cribl rules plugin)

If you need to change one of these files in a pack repository, make the change in this template first or express pack-specific behavior as fixture data.

## Pack-specific — free to modify per pack

- `package.json` metadata and version
- `default/pack.yml`, `default/inputs.yml`, `default/samples.yml`
- `default/pipelines/route.yml`
- `default/pipelines/<name>/conf.yml` (Eval, Drop, etc.)
- `data/samples/*.json`
- `tests/fixtures/<pipeline>/*.json`
- `tests/fixtures/.skip-required-fields` (optional opt-out marker)
- `README.md` and `LICENSE`
