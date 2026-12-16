# Release process

Bump `version` in `package.json` on `main`. The thin release caller invokes
[`cribl-pack-tag.yml@v0`](https://github.com/jpe-cribl/.github), which tags the
version, builds and attaches the `.crbl`, publishes the release, and moves the
`latest` tag.

Never create release tags by hand.
