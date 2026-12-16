#!/usr/bin/env bash
set -euo pipefail

: "${GH_TOKEN:?GH_TOKEN must be set to create the GitHub Release}"
: "${RELEASE_TAG:?RELEASE_TAG must contain the release tag}"
: "${GITHUB_OUTPUT:?GITHUB_OUTPUT must be set by the GitHub Actions runner}"

VERSION=$(node -p "require('./package.json').version")
TAG_PATTERN='^v[0-9]+\.[0-9]+\.[0-9]+(-(RC|TC)[0-9]+)?$'
if [[ ! "$RELEASE_TAG" =~ $TAG_PATTERN || "$RELEASE_TAG" != "v$VERSION" ]]; then
  printf '::error::Release tag %s does not match package.json version %s.\n' "$RELEASE_TAG" "$VERSION"
  exit 1
fi

PUBLISHED=false

if RELEASE_IS_DRAFT=$(gh release view "$RELEASE_TAG" --json isDraft --jq .isDraft 2>/dev/null); then
  if [[ "$RELEASE_IS_DRAFT" == 'false' ]]; then
    PUBLISHED=true
    printf 'Release %s is already published; skipping pack and publish jobs.\n' "$RELEASE_TAG"
  else
    printf 'Draft release %s already exists; continuing with the shared pack workflow.\n' "$RELEASE_TAG"
  fi
else
  COMMAND=(release create "$RELEASE_TAG" --draft --verify-tag --generate-notes)
  if [[ "$RELEASE_TAG" =~ -(RC|TC)[0-9]+$ ]]; then
    COMMAND+=(--prerelease)
  fi
  if [[ -n "${PREVIOUS_TAG:-}" ]]; then
    if gh api "repos/{owner}/{repo}/git/ref/tags/$PREVIOUS_TAG" >/dev/null 2>&1; then
      COMMAND+=(--notes-start-tag "$PREVIOUS_TAG")
    else
      printf 'No earlier tag %s; notes cover the full history.\n' "$PREVIOUS_TAG"
    fi
  fi

  gh "${COMMAND[@]}"
  printf 'Created draft release %s.\n' "$RELEASE_TAG"
fi

printf 'published=%s\n' "$PUBLISHED" >> "$GITHUB_OUTPUT"
printf 'published=%s\n' "$PUBLISHED"
