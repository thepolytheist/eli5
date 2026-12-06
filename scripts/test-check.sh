#!/usr/bin/env bash
# Regression tests for scripts/check.sh: run it on small ELI5.md fixtures and compare the
# outcome with what's expected.
#   scripts/test-check.sh
# Requires: the same tools as check.sh (bash 3.2+ compatible).
set -euo pipefail

check="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)/check.sh"
work=$(mktemp -d)
trap 'rm -rf "$work"' EXIT
failures=0
count=0

# expect NAME pass|fail: lint the fixture on stdin as an ELI5.md with check.sh --eli5-only.
expect() {
  local name=$1 want=$2 dir got out
  count=$((count + 1))
  dir="$work/$count"
  mkdir -p "$dir"
  { echo '<!-- eli5:generated commit=abc1234 -->'; cat; } >"$dir/ELI5.md"
  if out=$(bash "$check" --eli5-only "$dir" 2>&1); then got=pass; else got=fail; fi
  if [ "$got" = "$want" ]; then
    printf 'ok    %s\n' "$name"
  else
    printf 'FAIL  %s: expected %s, got %s\n%s\n' "$name" "$want" "$got" "$out"
    failures=$((failures + 1))
  fi
}

expect "link in a plain fenced block is ignored" pass <<'EOF'
# T
```
[x](missing.md)
```
EOF

expect "link after a closed block is checked" fail <<'EOF'
# T
```
code
```
[x](missing.md)
EOF

expect "shorter backtick fence inside a longer block doesn't close it (issue #6)" pass <<'EOF'
# T
`````markdown
````markdown
```
inner
```
[x](missing.md)
````
`````
EOF

expect "an unpaired shorter fence inside a longer block doesn't close it" pass <<'EOF'
# T
````
```
[x](missing.md)
````
EOF

expect "tilde fence inside a backtick block doesn't close it" pass <<'EOF'
# T
```
~~~
[x](missing.md)
```
EOF

expect "backtick fence inside a tilde block doesn't close it" pass <<'EOF'
# T
~~~
```
[x](missing.md)
~~~
EOF

expect "a fence with an info string doesn't close a block" pass <<'EOF'
# T
```
```js
[x](missing.md)
```
EOF

expect "a longer, indented closing fence closes the block" fail <<'EOF'
# T
```
code
  `````
[x](missing.md)
EOF

expect "a backtick line with backticks after it is inline code, not a fence" fail <<'EOF'
# T
````text ````
```text ```
[x](missing.md)
EOF

expect "a tilde fence's info string may hold backticks" pass <<'EOF'
# T
~~~ `info`
[x](missing.md)
~~~
EOF

expect "a multi-backtick span holding single backticks hides its link" pass <<'EOF'
# T
````text `code` [x](missing.md) ````
EOF

expect "a double-backtick span holding a single backtick hides its link" pass <<'EOF'
# T
See `` a ` [x](missing.md) `` here.
EOF

expect "an unmatched backtick run is plain text, so the link is checked" fail <<'EOF'
# T
A lone `` run then [x](missing.md) and ` one.
EOF

expect "an escaped backtick doesn't open a span, so the link is checked" fail <<'EOF'
# T
Write \`` then [x](missing.md); `` is unmatched.
EOF

expect "a backslash inside a span is literal and the span still closes" pass <<'EOF'
# T
Use `C:\` then `[x](missing.md)` as text.
EOF

expect "inline code spans are ignored" pass <<'EOF'
# T
Write `[x](missing.md)` to link.
EOF

if [ "$failures" -gt 0 ]; then
  printf '%s of %s test(s) failed\n' "$failures" "$count" >&2
  exit 1
fi
echo "OK ($count tests)"
