#!/usr/bin/env bash
set -euo pipefail

# Exercise the publication boundary without credentials or network access.
work=$(mktemp -d)
trap 'rm -r -- "$work"' EXIT
export GITHUB_OUTPUT="$work/outputs" GITHUB_REPOSITORY=fixture/project
export GITHUB_REF=refs/heads/main
GITHUB_SHA=$(git rev-parse HEAD)
export GITHUB_SHA
gh() {
  case "$*" in
    *git/ref/heads/main*) echo "${TIP:-$GITHUB_SHA}" ;;
    *matching-refs*) echo "${EXISTING:-}" ;;
    *commits/*) echo "${TARGET:-$GITHUB_SHA}" ;;
    *releases\?*) echo "${PUBLISHED:-cli-demo-2026-12}" ;;
    "release create "*) echo "$*" > "$work/call" ;;
    *) return 1 ;;
  esac
}
export work
export -f gh
bash scripts/release.sh candidate
RELEASE_TAG=$(sed -n 's/^tag=//p' "$GITHUB_OUTPUT")
export RELEASE_TAG
[[ "$RELEASE_TAG" =~ ^v[1-9][0-9]*\.[0-9]+\.[0-9]+$ ]]
: > "$GITHUB_OUTPUT"
TIP=obsolete bash scripts/release.sh candidate
PUBLISHED="$RELEASE_TAG" bash scripts/release.sh candidate
[[ ! -s "$GITHUB_OUTPUT" ]]
if GITHUB_REF=refs/tags/v0.0.0 bash scripts/release.sh candidate; then exit 1; fi
if EXISTING=yes TARGET=conflict bash scripts/release.sh candidate; then exit 1; fi
GITHUB_REF="refs/tags/$RELEASE_TAG" EXISTING=yes bash scripts/release.sh candidate
grep -Fx "tag=$RELEASE_TAG" "$GITHUB_OUTPUT"

# Use a temporary tree so tests never overwrite a developer's packages.
mkdir -p "$work/scripts"
cp scripts/release.sh "$work/scripts/"
cp --parents README.md LICENSE* Cargo.toml "$work/"
cd "$work"
printf '#!/bin/sh\necho "guard %s"\n' "${RELEASE_TAG#v}" > guard
chmod +x guard
bash scripts/release.sh package ./guard
(cd dist && sha256sum -c SHA256SUMS && tar -tzf ./*.tar.gz | grep -Fx guard)
git() { [[ "$*" == "rev-parse HEAD" ]] && echo "$GITHUB_SHA"; }
export -f git
bash scripts/release.sh publish
grep -F "release create $RELEASE_TAG --repo $GITHUB_REPOSITORY --target $GITHUB_SHA" "$work/call"
: > "$work/call"
echo damaged >> dist/SHA256SUMS
if bash scripts/release.sh publish; then exit 1; fi
[[ ! -s "$work/call" ]]
