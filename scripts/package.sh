#!/usr/bin/env bash
# Build the release package for the eli5 skill.
#   scripts/package.sh [--tag vX.Y.Z] [OUT_DIR]
# Writes to OUT_DIR (default: dist/ at the repo root):
#   eli5-<version>.zip         the skill folder: eli5/SKILL.md, eli5/references/, eli5/LICENSE.
#                              This is the layout skill directories and upload forms expect.
#   eli5-<version>.zip.sha256  its SHA-256 checksum
#   release-notes.md           the CHANGELOG.md section for <version>
# <version> comes from .claude-plugin/plugin.json and must match marketplace.json's eli5
# entry. With --tag, fails unless the tag is v<version>. Everything (version, notes, files)
# is read from the committed HEAD, never the working tree, so uncommitted edits can't slip
# in; the zip is byte-for-byte reproducible.
# Symlinks and submodules under skills/eli5 are refused.
# Requires: git, jq, zip, unzip, awk, and sha256sum or shasum (bash 3.2+ compatible).
set -euo pipefail

usage() {
  echo "usage: $0 [--tag vX.Y.Z] [OUT_DIR]" >&2
  exit 2
}

die() {
  printf 'package: %s\n' "$1" >&2
  exit 1
}

root=$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)
tag=""
out=""
while [ $# -gt 0 ]; do
  case "$1" in
    --tag) [ $# -ge 2 ] || usage; tag=$2; shift 2 ;;
    -h|--help) usage ;;
    -*) usage ;;
    *) [ -z "$out" ] || usage; out=$1; shift ;;
  esac
done
out=${out:-$root/dist}

rev=$(git -C "$root" rev-parse --verify "HEAD^{commit}") || die "no commit to package"
show() { git -C "$root" show "$rev:$1"; }
if [ -n "$(git -C "$root" status --porcelain -- skills/eli5 LICENSE CHANGELOG.md .claude-plugin)" ]; then
  echo "package: note: uncommitted changes are not included; packaging ${rev:0:7}" >&2
fi

version=$(show .claude-plugin/plugin.json | jq -r '.version // ""')
grep -Eq '^[0-9]+\.[0-9]+\.[0-9]+(-[0-9A-Za-z.-]+)?$' <<<"$version" \
  || die "plugin.json version \"$version\" is not semver (X.Y.Z)"
mversion=$(show .claude-plugin/marketplace.json \
  | jq -r '[.plugins[]? | select(.name == "eli5")][0].version // ""')
[ "$mversion" = "$version" ] \
  || die "marketplace.json eli5 version \"$mversion\" != plugin.json version \"$version\""
if [ -n "$tag" ] && [ "$tag" != "v$version" ]; then
  die "tag \"$tag\" does not match plugin.json version (expected v$version)"
fi

# Release notes: the lines between "## [<version>]" and the next "## [" heading,
# without leading blank lines (command substitution drops the trailing ones).
notes=$(awk -v h="## [$version]" '
  index($0, h) == 1 { on = 1; next }
  on && /^## \[/ { exit }
  on && NF { started = 1 }
  started { print }
' <<<"$(show CHANGELOG.md)")
[ -n "$notes" ] || die "CHANGELOG.md has no entry for $version"

stage=$(mktemp -d)
trap 'rm -rf "$stage"' EXIT
mkdir -p "$stage/eli5"

# Records are "<mode> <type> <object>\t<path>", read NUL-delimited (-z) so paths arrive
# raw, never quoted. Only regular files (100644/100755) ship.
count=0
have_skill=0
while IFS= read -r -d '' rec; do
  meta=${rec%%$'\t'*}
  f=${rec#*$'\t'}
  case "$meta" in
    "100644 blob "*|"100755 blob "*) ;;
    *) die "$f is a symlink or submodule; only regular files can be packaged" ;;
  esac
  [ "$f" = skills/eli5/SKILL.md ] && have_skill=1
  rel=${f#skills/eli5/}
  mkdir -p "$stage/eli5/$(dirname "$rel")"
  show "$f" >"$stage/eli5/$rel"
  count=$((count + 1))
done < <(git -C "$root" ls-tree -r -z "$rev" -- skills/eli5)
[ "$count" -gt 0 ] || die "no committed files under skills/eli5"
[ "$have_skill" = 1 ] || die "skills/eli5/SKILL.md is not committed"
show LICENSE >"$stage/eli5/LICENSE"

# Fixed modes and timestamps so the same commit always gives the same zip.
find "$stage/eli5" -type d -exec chmod 755 {} +
find "$stage/eli5" -type f -exec chmod 644 {} +
find "$stage/eli5" -exec env TZ=UTC touch -t 198001010000 {} +

mkdir -p "$out"
out=$(cd "$out" && pwd)
name="eli5-$version.zip"
rm -f "$out/$name" "$out/$name.sha256"
(cd "$stage" && find eli5 -type f | LC_ALL=C sort | TZ=UTC zip -X -D -q "$out/$name" -@)

# Sanity check: SKILL.md sits at eli5/SKILL.md and nothing is outside eli5/.
listing=$(unzip -Z1 "$out/$name")
grep -Fxq eli5/SKILL.md <<<"$listing" || die "zip is missing eli5/SKILL.md"
if grep -qv '^eli5/' <<<"$listing"; then
  die "zip has entries outside eli5/"
fi

if command -v sha256sum >/dev/null 2>&1; then
  (cd "$out" && sha256sum "$name" >"$name.sha256")
else
  (cd "$out" && shasum -a 256 "$name" >"$name.sha256")
fi
printf '%s\n' "$notes" >"$out/release-notes.md"

echo "Built $out/$name from ${rev:0:7} ($(wc -l <<<"$listing" | tr -d ' ') files)"
echo "  $out/$name.sha256"
echo "  $out/release-notes.md"
