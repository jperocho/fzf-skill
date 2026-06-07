#!/usr/bin/env bash
#
# Smoke tests for scripts/fzf-find.sh. No network. Requires fzf on PATH.
# Run: bash skills/fzf-skill/tests/test_fzf_find.sh

set -euo pipefail

HERE="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
FIND="$HERE/../scripts/fzf-find.sh"
PASS=0
FAIL=0

ok()   { printf 'ok   - %s\n' "$1"; PASS=$((PASS+1)); }
bad()  { printf 'FAIL - %s\n' "$1"; FAIL=$((FAIL+1)); }

command -v fzf >/dev/null 2>&1 || { echo "SKIP: fzf not on PATH"; exit 0; }
[ -f "$FIND" ] || { echo "FAIL: wrapper not found at $FIND"; exit 1; }

# Build an isolated sample tree.
TMP="$(mktemp -d)"
trap 'rm -rf "$TMP"' EXIT
mkdir -p "$TMP/src/utils" "$TMP/docs" "$TMP/test"
: > "$TMP/src/main.py"
: > "$TMP/src/utils/helper.py"
: > "$TMP/docs/readme.md"
: > "$TMP/test/test_main.py"
: > "$TMP/config.yaml"
: > "$TMP/a file with spaces.txt"

# 1. fuzzy filter returns a ranked subset containing the obvious match.
out="$("$FIND" -d "$TMP" "mainpy")"
if printf '%s\n' "$out" | grep -q 'src/main.py'; then
  ok "fuzzy match finds src/main.py"
else
  bad "fuzzy match for 'mainpy' (got: $out)"
fi

# 2. exact match narrows to the literal substring.
out="$("$FIND" -d "$TMP" -e "config.yaml")"
if printf '%s\n' "$out" | grep -q 'config.yaml' \
   && ! printf '%s\n' "$out" | grep -q 'main.py'; then
  ok "exact match isolates config.yaml"
else
  bad "exact match for 'config.yaml' (got: $out)"
fi

# 3. -n 1 returns exactly one line.
n="$("$FIND" -d "$TMP" -n 1 "py" | grep -c .)"
if [ "$n" -eq 1 ]; then
  ok "limit -n 1 returns one line"
else
  bad "limit -n 1 returned $n lines"
fi

# 4. no match -> empty stdout, exit 0 (not a failure).
set +e
out="$("$FIND" -d "$TMP" "zzz_no_such_file_zzz")"; rc=$?
set -e
if [ "$rc" -eq 0 ] && [ -z "$out" ]; then
  ok "no match -> empty output, exit 0"
else
  bad "no match: rc=$rc out='$out'"
fi

# 5. NUL-safe mode round-trips a path containing a space.
out="$("$FIND" -d "$TMP" -z "file with spaces" | tr '\0' '\n')"
if printf '%s\n' "$out" | grep -q 'a file with spaces.txt'; then
  ok "NUL-safe mode finds path with spaces"
else
  bad "NUL-safe match (got: $out)"
fi

# 6. missing query is a usage error (exit 2).
set +e
"$FIND" -d "$TMP" >/dev/null 2>&1; rc=$?
set -e
if [ "$rc" -eq 2 ]; then
  ok "missing query -> exit 2"
else
  bad "missing query returned rc=$rc (want 2)"
fi

echo "-----"
echo "passed=$PASS failed=$FAIL"
[ "$FAIL" -eq 0 ]
