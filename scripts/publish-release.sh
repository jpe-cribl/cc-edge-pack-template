#!/usr/bin/env bash
set -euo pipefail

: "${GH_TOKEN:?GH_TOKEN must be set to publish the GitHub Release}"
: "${RELEASE_TAG:?RELEASE_TAG must contain the release tag}"

if [[ "${ALREADY_PUBLISHED:-false}" == 'true' ]]; then
  printf 'Release %s is already published; skipping release edit.\n' "$RELEASE_TAG"
else
  gh release edit "$RELEASE_TAG" --draft=false
  printf 'Published release %s.\n' "$RELEASE_TAG"
fi

bash "$(dirname "$0")/move-latest-tag.sh"
