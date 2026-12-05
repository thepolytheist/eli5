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

# Unreleased must have something in it, or there is nothing to release.
pending=$(awk '
  $0 == "## [Unreleased]" { on = 1; next }
  on && /^## \[/ { exit }
  on && NF { n++ }
  END { print n + 0 }
' "$cl")
[ "$pending" -gt 0 ] || die "CHANGELOG.md's Unreleased section is empty; add notes first"

# Edit the version lines in place (keeps the files' own formatting).
tmp=$(mktemp)
trap 'rm -f "$tmp"' EXIT
for f in "$pj" "$mj"; do
  sed "s/\"version\": \"$old\"/\"version\": \"$new\"/" "$f" >"$tmp"
  cat "$tmp" >"$f"
done
[ "$(jq -r '.version' "$pj")" = "$new" ] || die "could not update $pj"
[ "$(jq -r '[.plugins[] | select(.name == "eli5")][0].version' "$mj")" = "$new" ] \
  || die "could not update $mj"

awk -v h="## [$new] - $(date +%Y-%m-%d)" '
  { print }
  $0 == "## [Unreleased]" { print ""; print h }
' "$cl" >"$tmp"
cat "$tmp" >"$cl"

echo "Version $old -> $new. Next:"
echo "  1. Review the diff, commit, and merge it to main."
echo "  2. Tag the merge commit:  git tag v$new && git push origin v$new"
echo "     The Release workflow then builds eli5-$new.zip and publishes the GitHub release."
