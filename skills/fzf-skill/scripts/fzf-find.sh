#!/usr/bin/env bash
#
# fzf-find.sh — non-interactive fuzzy file search for coding agents.
#
# Wraps the local `fzf` binary in FILTER mode (`fzf -f`): it builds a candidate
# file list, pipes it through fzf's fuzzy matcher, and prints the top-ranked
# matches to stdout. No TTY, no interactive UI — safe to call from an agent.
#
# Use this instead of writing a throwaway script to locate files by fuzzy
# name or path.
#
# Usage:
#   fzf-find.sh [options] QUERY
#
# Options:
#   -d DIR      Search root (default: .)
#   -n N        Max results to print (default: 20; 0 = no limit)
#   -e          Exact-match mode (fzf -e)
#   -z          NUL-safe: handle paths with spaces/newlines (read0/print0)
#   -s SCHEME   Scoring scheme: path | default | history (default: path)
#   -h          Show this help and exit.
#
# Candidate source, first available wins: fd  ->  rg --files  ->  find.
# (fd and rg honor .gitignore and are faster; find is the always-present floor.)
#
# Exit status:
#   0  always on a successful run, INCLUDING zero matches (empty stdout).
#      An empty result is "no file matched", not an error — agents should not
#      treat it as a failure.
#   2  usage error (bad flag / missing query).

set -euo pipefail

DIR="."
LIMIT=20
EXACT=0
NUL=0
SCHEME="path"

usage() { sed -n '2,33p' "$0" | sed 's/^#\{0,1\} \{0,1\}//'; }

while getopts ":d:n:s:ezh" opt; do
  case "$opt" in
    d) DIR="$OPTARG" ;;
    n) LIMIT="$OPTARG" ;;
    s) SCHEME="$OPTARG" ;;
    e) EXACT=1 ;;
    z) NUL=1 ;;
    h) usage; exit 0 ;;
    \?) echo "fzf-find: unknown option -$OPTARG" >&2; exit 2 ;;
    :)  echo "fzf-find: option -$OPTARG needs a value" >&2; exit 2 ;;
  esac
done
shift $((OPTIND - 1))

QUERY="${1:-}"
[ -n "$QUERY" ] || { echo "fzf-find: missing QUERY" >&2; usage >&2; exit 2; }
case "$LIMIT" in
  ''|*[!0-9]*) echo "fzf-find: -n needs a non-negative integer, got: $LIMIT" >&2; exit 2 ;;
esac
command -v fzf >/dev/null 2>&1 || { echo "fzf-find: fzf not found on PATH" >&2; exit 2; }
[ -d "$DIR" ] || { echo "fzf-find: not a directory: $DIR" >&2; exit 2; }

# Pick the candidate generator. Emit NUL- or newline-delimited paths to match
# the fzf mode below.
gen() {
  if command -v fd >/dev/null 2>&1; then
    if [ "$NUL" -eq 1 ]; then fd --type f --hidden --exclude .git -0 . "$DIR"
    else fd --type f --hidden --exclude .git . "$DIR"; fi
  elif command -v rg >/dev/null 2>&1; then
    if [ "$NUL" -eq 1 ]; then rg --files --hidden --glob '!.git' "$DIR" -0
    else rg --files --hidden --glob '!.git' "$DIR"; fi
  else
    if [ "$NUL" -eq 1 ]; then find "$DIR" -type f -not -path '*/.git/*' -print0
    else find "$DIR" -type f -not -path '*/.git/*' -print; fi
  fi
}

# Assemble fzf flags.
fzf_args=(--filter "$QUERY" --scheme="$SCHEME")
[ "$EXACT" -eq 1 ] && fzf_args+=(-e)
[ "$NUL" -eq 1 ] && fzf_args+=(--read0 --print0)

# Limit output. `head` closing the pipe early is expected — guard against the
# resulting SIGPIPE so `set -o pipefail` does not report a spurious failure.
limit() {
  if [ "$LIMIT" -eq 0 ]; then cat
  elif [ "$NUL" -eq 1 ]; then head -z -n "$LIMIT"
  else head -n "$LIMIT"; fi
}

# fzf exits 1 when nothing matches; that is a normal empty result, not an error.
set +o pipefail
gen | fzf "${fzf_args[@]}" | limit
exit 0
