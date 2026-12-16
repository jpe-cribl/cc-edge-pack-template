#!/usr/bin/env bash
set -euo pipefail

: "${BEFORE_SHA:?BEFORE_SHA must contain the previous main commit}"
: "${GITHUB_SHA:?GITHUB_SHA must contain the pushed commit}"
: "${GH_TOKEN:?GH_TOKEN must be set for GitHub release workflow dispatch}"

VERSION=$(node -p "require('./package.json').version")
VERSION_PATTERN='^[0-9]+\.[0-9]+\.[0-9]+(-(RC|TC)[0-9]+)?$'
if [[ ! "$VERSION" =~ $VERSION_PATTERN ]]; then
  printf '::error::package.json version %s is not MAJOR.MINOR.PATCH[-RCn|-TCn]; not tagging.\n' "$VERSION"
  exit 1
fi

if [[ "$BEFORE_SHA" =~ ^0+$ ]]; then
  printf 'No previous main commit; nothing to release.\n'
  exit 0
fi

gh auth setup-git --hostname github.com --force
git fetch -q --depth=1 origin "$BEFORE_SHA"
BEFORE=$(git show "$BEFORE_SHA:package.json" | node -p "JSON.parse(require('fs').readFileSync(0, 'utf8')).version")

if [[ "$VERSION" == "$BEFORE" ]]; then
  printf "Version %s wasn't bumped; nothing to release.\n" "$VERSION"
  exit 0
fi

key() { printf '%s' "${1//-/\~}"; }

if [[ -n "$BEFORE" ]] && [[ "$(printf '%s\n%s\n' "$(key "$BEFORE")" "$(key "$VERSION")" | sort -V | tail -n 1)" != "$(key "$VERSION")" ]]; then
  printf '::error::Version %s is not greater than %s; not tagging.\n' "$VERSION" "$BEFORE"
  exit 1
fi

TAG="v$VERSION"
PREVIOUS_TAG="v$BEFORE"

printf 'Version changed from %s to %s.\n' "$BEFORE" "$VERSION"
printf 'TAG=%s\n' "$TAG"
printf 'BEFORE=%s\n' "$BEFORE"

if RELEASE_IS_DRAFT=$(gh release view "$TAG" --json isDraft --jq .isDraft 2>/dev/null); then
  if [[ "$RELEASE_IS_DRAFT" == 'false' ]]; then
    printf '%s is already released.\n' "$TAG"
    exit 0
  fi
  printf 'A draft release exists for %s; starting Release again to finish it.\n' "$TAG"
fi

if [[ "${TAG_RELEASE_DRY_RUN:-false}" == 'true' || "${TAG_RELEASE_DRY_RUN:-false}" == '1' ]]; then
  printf 'Dry run: skipping creation and push of %s.\n' "$TAG"
  printf 'Dry run: skipping Release dispatch for %s.\n' "$TAG"
else
  if ! git ls-remote --exit-code --tags origin "refs/tags/$TAG" >/dev/null; then
    git tag "$TAG" "$GITHUB_SHA"
    git push origin "$TAG"
    printf 'Pushed tag %s.\n' "$TAG"
  else
    printf 'Tag %s already exists; starting the release workflow again.\n' "$TAG"
  fi

  gh workflow run release.yml --ref "$TAG" -f "previous_tag=$PREVIOUS_TAG"
  printf 'Started Release for %s with notes since %s.\n' "$TAG" "$PREVIOUS_TAG"
fi
