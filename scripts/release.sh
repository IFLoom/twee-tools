#!/bin/sh
# A release goes through a pull request, as every change to main does, in two steps:
#
#   scripts/release.sh 0.2.0   on main: sets the version, turns the changelog's Unreleased section into that version,
#                              checks, commits on a release/v0.2.0 branch, pushes it and opens its pull request
#   scripts/release.sh tag     on main, once that pull request is merged: tags the merge with the version Cargo.toml
#                              gives and pushes the tag, which starts the release workflow
set -eu
cd "$(dirname "$0")/.."

if [ "${1:-}" = tag ]; then
  if [ -n "$(git status --porcelain)" ] || [ "$(git branch --show-current)" != "main" ]; then
    echo "Tag from a clean checkout of main." >&2
    exit 1
  fi
  git pull -q --ff-only origin main
  version=$(sed -n 's/^version = "\(.*\)"/\1/p' Cargo.toml | head -1)
  if git rev-parse -q --verify "refs/tags/v$version" >/dev/null; then
    echo "v$version is already tagged." >&2
    exit 1
  fi
  if ! grep -q "^## \[$version\]" CHANGELOG.md; then
    echo "CHANGELOG.md has no section for $version: merge its release pull request first." >&2
    exit 1
  fi
  git tag -a "v$version" -m "twee-tools $version"
  git push -q origin "v$version"
  echo "Pushed v$version: the release workflow builds and publishes it."
  exit 0
fi

version="${1:-}"
case "$version" in
  [0-9]*.[0-9]*.[0-9]*) ;;
  *) echo "Give the version to release, x.y.z: scripts/release.sh 0.2.0 (or scripts/release.sh tag)" >&2; exit 2 ;;
esac

if [ -n "$(git status --porcelain)" ]; then
  echo "Commit or stash your changes first: a release is made from a clean checkout." >&2
  exit 1
fi
if [ "$(git branch --show-current)" != "main" ]; then
  echo "Release from main." >&2
  exit 1
fi
git pull -q --ff-only origin main
if git rev-parse -q --verify "refs/tags/v$version" >/dev/null; then
  echo "v$version is already tagged." >&2
  exit 1
fi
# The Unreleased section must say what's in the release.
unreleased=$(awk '/^## \[Unreleased\]/{on=1; next} /^## \[/{on=0} on' CHANGELOG.md | grep -c '[^[:space:]]' || true)
if [ "$unreleased" -eq 0 ]; then
  echo "CHANGELOG.md's Unreleased section is empty: say what's in $version first." >&2
  exit 1
fi

# The version, in the one place it lives, and the lock file that repeats it.
sed -i.bak "s/^version = \"[^\"]*\"/version = \"$version\"/" Cargo.toml && rm Cargo.toml.bak
cargo update --workspace --offline -q
# The changelog: a fresh Unreleased section above the new version's.
today=$(date -u +%Y-%m-%d)
awk -v v="$version" -v d="$today" '{ print } /^## \[Unreleased\]$/ { print ""; print "## [" v "] - " d }' CHANGELOG.md >CHANGELOG.md.new
mv CHANGELOG.md.new CHANGELOG.md

cargo test -q --locked >/dev/null
git switch -q -c "release/v$version"
git add Cargo.toml Cargo.lock CHANGELOG.md
git commit -q -m "Release $version"
git push -q -u origin "release/v$version"
git switch -q main
if command -v gh >/dev/null; then
  gh pr create --base main --head "release/v$version" --title "Release $version" \
    --body "Sets the version to $version and closes its changelog section. Once merged, run \`scripts/release.sh tag\` on main."
else
  echo "Pushed release/v$version: open its pull request, and once it's merged run scripts/release.sh tag on main."
fi
