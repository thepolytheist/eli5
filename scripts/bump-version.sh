#!/usr/bin/env bash
# Start a release: set the version everywhere and date the changelog.
#   scripts/bump-version.sh X.Y.Z
# Sets "version" in .claude-plugin/plugin.json and in marketplace.json's eli5 entry, and
# turns the CHANGELOG.md "## [Unreleased]" notes into a "## [X.Y.Z] - <today>" section.
# Fails if the Unreleased section is empty or X.Y.Z already has a section.
# Requires: jq, awk, sed (bash 3.2+ compatible).
set -euo pipefail

die() {
  printf 'bump-version: %s\n' "$1" >&2
  exit 1
}

[ $# -eq 1 ] || { echo "usage: $0 X.Y.Z" >&2; exit 2; }
new=$1
grep -Eq '^[0-9]+\.[0-9]+\.[0-9]+(-[0-9A-Za-z.-]+)?$' <<<"$new" || die "\"$new\" is not semver (X.Y.Z)"

root=$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)
pj="$root/.claude-plugin/plugin.json"
mj="$root/.claude-plugin/marketplace.json"
cl="$root/CHANGELOG.md"

old=$(jq -r '.version' "$pj")
[ "$old" != "$new" ] || die "version is already $new"
if grep -Fq "## [$new]" "$cl"; then
  die "CHANGELOG.md already has a section for $new"
fi
grep -Fxq '## [Unreleased]' "$cl" || die "CHANGELOG.md has no '## [Unreleased]' heading"

# Unreleased must have real notes (not just "### Added" headings), or there is nothing to release.
pending=$(awk '
  $0 == "## [Unreleased]" { on = 1; next }
  on && /^## \[/ { exit }
  on && NF && !/^#/ { n++ }
  END { print n + 0 }
' "$cl")
[ "$pending" -gt 0 ] || die "CHANGELOG.md's Unreleased section is empty; add notes first"

# Build all three new files first and check them, then write them, so a failure leaves
# nothing half-bumped. sed on the version lines keeps the files' own formatting.
work=$(mktemp -d)
trap 'rm -rf "$work"' EXIT
sed "s/\"version\": \"$old\"/\"version\": \"$new\"/" "$pj" >"$work/plugin.json"
sed "s/\"version\": \"$old\"/\"version\": \"$new\"/" "$mj" >"$work/marketplace.json"
awk -v h="## [$new] - $(date +%Y-%m-%d)" '
  { print }
  $0 == "## [Unreleased]" { print ""; print h }
' "$cl" >"$work/CHANGELOG.md"
[ "$(jq -r '.version' "$work/plugin.json")" = "$new" ] || die "could not update $pj"
[ "$(jq -r '[.plugins[] | select(.name == "eli5")][0].version' "$work/marketplace.json")" = "$new" ] \
  || die "could not update $mj"
cat "$work/plugin.json" >"$pj"
cat "$work/marketplace.json" >"$mj"
cat "$work/CHANGELOG.md" >"$cl"

echo "Version $old -> $new. Next:"
echo "  1. Review the diff, commit, and merge it to main."
echo "  2. Tag the merge commit:  git tag v$new && git push origin v$new"
echo "     The Release workflow then builds eli5-$new.zip and publishes the GitHub release."
