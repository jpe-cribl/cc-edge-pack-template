#!/usr/bin/env bash
set -euo pipefail

: "${GH_TOKEN:?GH_TOKEN must be set to move the latest tag}"
: "${RELEASE_TAG:?RELEASE_TAG must contain the release tag}"

gh auth setup-git --hostname github.com --force
# Retries let concurrent runs converge on the newest published stable release.
for attempt in 1 2 3 4 5; do
  git fetch --force --tags origin
  LATEST_NOW=$(git ls-remote origin refs/tags/latest | awk 'NR == 1 { print $1 }')
  NEWEST=$(gh api --paginate 'repos/{owner}/{repo}/releases?per_page=100' \
    --jq '.[] | select(.draft == false and .prerelease == false) | .tag_name' \
    | awk '/^v[0-9]+\.[0-9]+\.[0-9]+$/' \
    | sort -V \
    | tail -n 1)

  if [[ -z "$NEWEST" ]]; then
    printf 'No published stable releases exist; latest is unchanged.\n'
    exit 0
  fi

  NEWEST_COMMIT=$(git rev-parse "$NEWEST^{commit}")

  if [[ "$LATEST_NOW" == "$NEWEST_COMMIT" ]]; then
    printf 'latest already points to %s.\n' "$NEWEST"
    exit 0
  fi

  git tag -f latest "$NEWEST_COMMIT"
  if git push origin latest --force-with-lease="refs/tags/latest:${LATEST_NOW}"; then
    printf 'Moved latest to %s.\n' "$NEWEST"
    exit 0
  fi

  printf 'latest moved concurrently; retrying (%s/5).\n' "$attempt"
  if [[ "$attempt" -lt 5 ]]; then
    sleep 3
  fi
done

exit 1
