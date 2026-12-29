#!/usr/bin/env bash
set -euo pipefail

version=$(python3 -c 'import tomllib; print(tomllib.load(open("Cargo.toml", "rb"))["package"]["version"])')
[[ "$version" =~ ^[1-9][0-9]*\.(0|[1-9][0-9]*)\.(0|[1-9][0-9]*)$ ]] || exit 1
tag="v$version"
archive="guardwsl-$tag-linux-amd64.tar.gz"

check_candidate() {
  [[ "$(git rev-parse HEAD)" == "$GITHUB_SHA" ]] || exit 1
  case "$GITHUB_REF" in
    refs/heads/main|"refs/tags/$tag") ;;
    *) echo "Unexpected branch or version tag" >&2; exit 1 ;;
  esac
  api="repos/$GITHUB_REPOSITORY"
  main=$(gh api "$api/git/ref/heads/main" --jq .object.sha)
  if [[ "$main" != "$GITHUB_SHA" ]]; then
    echo "Superseded by a newer main commit."
    exit 0
  fi
  releases=$(gh api --paginate "$api/releases?per_page=100" --jq '.[].tag_name')
  if grep -Fxq "$tag" <<< "$releases"; then
    echo "$tag already has a release."
    exit 0
  fi
  existing=$(gh api "$api/git/matching-refs/tags/$tag" --jq '.[] | select(.ref == "refs/tags/'"$tag"'") | .ref')
  if [[ -n "$existing" ]]; then
    commit=$(gh api "$api/commits/$tag" --jq .sha)
    [[ "$commit" == "$GITHUB_SHA" ]] || { echo "Tag belongs to another commit" >&2; exit 1; }
  fi
}

case "${1:-}" in
  candidate)
    check_candidate
    echo "tag=$tag" >> "$GITHUB_OUTPUT"
    ;;
  package)
    [[ "$RELEASE_TAG" == "$tag" ]]
    reported=$("$2" --version)
    [[ "$reported" == "guard $version" || "$reported" == "guard $version (commit "*")" ]]
    mkdir -p dist
    tar -czf "dist/$archive" README.md LICENSE* -C "$(dirname "$2")" guard
    (cd dist && sha256sum "$archive" > SHA256SUMS)
    ;;
  publish)
    [[ "$RELEASE_TAG" == "$tag" ]]
    check_candidate
    cd dist
    sha256sum "$archive" | cmp - SHA256SUMS
    gh release create "$tag" --repo "$GITHUB_REPOSITORY" --target "$GITHUB_SHA" \
      --title "GuardWSL $tag" --generate-notes "$archive" SHA256SUMS
    ;;
  *) exit 2 ;;
esac
