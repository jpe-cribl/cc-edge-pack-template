# Release process

This template repository itself does not publish releases; only repositories
created from it do.

In a repository created from this template, change `version` in `package.json`
in a normal pull request, then merge it to `main`. A major version bump is made
only by a human maintainer.

Allowed versions use `MAJOR.MINOR.PATCH` with an optional `-RCn` or `-TCn` suffix.

When the version changes in a repository created from this template, the
tag-release workflow compares it with the version before the push. It creates
and pushes the `v<version>` tag, then starts the Release workflow with the
previous version tag for the release notes.

Every Release run validates that its tag matches the `package.json` version at
the checked-out commit, including directly pushed tags. Publish updates the
release and then moves `latest` to the newest published stable release, retrying
if another run moves it concurrently:

1. **Draft** — creates a draft release with generated notes since the previous
   tag. An existing draft is reused. If the release is already published, pack
   is skipped and publish skips editing the release.
2. **Pack** — calls
   `jpe-cribl/.github/.github/workflows/cribl-pack-release.yml@v0`, which
   builds the `.crbl` with the shared `build-crbl.sh` script and attaches it
   to the draft release.
3. **Publish** — publishes the draft release and points the rolling `latest` tag
   at the newest published stable release.

Cribl can use `latest` for **Import from Git**. Never create tags by hand.
