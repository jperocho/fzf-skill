---
name: fzf-skill
description: "Use when you need to locate files by fuzzy name or path — \"find the file\", \"where is X\", \"open the config\". Wraps the local fzf binary in non-interactive filter mode to rank file paths. Use this INSTEAD OF writing a temporary Python/shell script to walk the tree. Supports the /fzf slash command."
version: 0.1.0
author: jperocho
license: MIT
metadata:
  tags: [file-search, fzf, fuzzy-finder, code-navigation, agent-skill, productivity]
  related_skills: [ripgrep-search, code-navigation, find-files]
---

# fzf-skill

## Overview

fzf-skill is a thin playbook over the locally-installed [`fzf`](https://github.com/junegunn/fzf)
fuzzy finder. It exists for one job: **let an agent find files by fuzzy name or
path with a single shell command, instead of writing a throwaway script.**

The key fact: `fzf` has a non-interactive **filter mode** —

```
fzf -f QUERY      # alias: fzf --filter QUERY
```

It reads candidate lines from **stdin**, prints the fuzzy-ranked matches to
**stdout**, and exits. No TTY, no interactive UI, no key handling. That is
exactly what an agent needs: deterministic, pipe-friendly, scriptable.

Mental model:

```text
candidate list (fd | rg --files | find)  ->  fzf -f QUERY  ->  ranked matches  ->  head -n N
```

## When to use this

- "Find the file called roughly `usr serv`" → fuzzy path lookup.
- "Where is the auth config?" → rank paths by relevance.
- "Open the main entrypoint" → best single match.
- Any time you would otherwise write a temp `*.py`/`*.sh` to walk directories
  and string-match filenames. Reach for this first.

Not for: searching file **contents** (use `ripgrep`/`rg`), or interactive
selection (this skill is non-interactive only).

## The one rule

**Never run bare `fzf`.** With no input and no `-f`, fzf opens its interactive
UI and blocks waiting on a TTY — which hangs an agent. Always either pipe a
candidate list into `fzf -f QUERY`, or call the wrapper script. Always cap the
output.

## Quick start (the one-liner — use this first)

This needs nothing but `fzf` on `PATH` and works from any directory — no script
path to resolve. Prefer it:

```bash
# fuzzy file search, ranked, top 20 (candidate source: fd > rg --files > find)
fd --type f --hidden --exclude .git | fzf -f "QUERY" --scheme=path | head -n 20
```

Pick the candidate generator that exists (`fd`, else `rg --files`, else `find`)
— see Raw recipes below. Exit code `1` from `fzf` just means "no match"; that is
not an error.

## Optional wrapper script

The skill also ships `scripts/fzf-find.sh`, one entrypoint that picks the
candidate generator for you and caps output. **Path note:** it lives in *this
skill's directory* (the "Base directory for this skill" shown when the skill
loads), not the current working directory — invoke it by that path, e.g.
`<skill-dir>/scripts/fzf-find.sh "QUERY"`. If you are unsure of the skill dir,
use the one-liner above instead — it has no path dependency.

```bash
SK=<skill-dir>   # the skill's base directory (shown at load time)
"$SK/scripts/fzf-find.sh" "QUERY"            # fuzzy, top 20
"$SK/scripts/fzf-find.sh" -d src -n 5 "router handler"  # subtree, max 5
"$SK/scripts/fzf-find.sh" -e "config.yaml"   # exact / substring
"$SK/scripts/fzf-find.sh" -n 1 "main entry"  # single best match
"$SK/scripts/fzf-find.sh" -z "weird name"    # NUL-safe (spaces/newlines)
```

Flags: `-d DIR` (root, default `.`), `-n N` (max results, default 20, `0` =
all), `-e` (exact), `-z` (NUL-safe), `-s SCHEME` (`path`|`default`|`history`,
default `path`), `-h` (help).

Exit status is `0` even when nothing matches — empty stdout means "no file
matched", not an error. Do not treat an empty result as a failure.

## Raw recipes (no wrapper)

When you want to compose the pipeline yourself:

**1. Fuzzy path search (default).** Candidate source priority `fd` > `rg --files`
> `find` — first two honor `.gitignore` and are faster; `find` always works:

```bash
fd --type f --hidden --exclude .git | fzf -f "QUERY" --scheme=path | head -n 20
rg --files --hidden --glob '!.git'  | fzf -f "QUERY" --scheme=path | head -n 20
find . -type f -not -path '*/.git/*' | fzf -f "QUERY" --scheme=path | head -n 20
```

**2. Path-optimized scoring.** `--scheme=path` makes fzf weight path components
sensibly for filenames — prefer it for file search.

**3. Exact / substring match.** `-e` switches off fuzzy expansion:

```bash
rg --files | fzf -e -f "config" | head -n 20
```

**4. NUL-safe (spaces / newlines in paths).** Use `--read0 --print0` and a
NUL-delimited candidate stream:

```bash
fd --type f -0 | fzf --read0 --print0 -f "QUERY" | head -z -n 20
```

**5. Content → file.** "Which files contain X, ranked by path relevance" —
`rg` finds content, `fzf` ranks the hits by path:

```bash
rg -l "PATTERN" | fzf -f "QUERY"
```

**6. Single best match.** Append `| head -n 1`.

## Rules / gotchas

- Always feed candidates via stdin (or use the wrapper). Never bare `fzf`.
- Always cap output (`head -n N`); the full ranked list is rarely needed.
- `fzf -f` returns exit code `1` when there is no match — that is normal, not
  an error. The wrapper absorbs this and exits `0`.
- Empty stdout = no match. Broaden the query or the search root; do not retry
  identically.
- Prefer `fd` > `rg --files` > `find` for candidates: speed and `.gitignore`
  awareness, with `find` as the universal floor.
- This skill requires `fzf` on `PATH`; it does not install it. If `fzf` is
  missing, fall back to `rg`/`find` directly.

## /fzf slash command

`/fzf QUERY [-d DIR] [-n N] [-e] [-z]` → run `scripts/fzf-find.sh` with those
arguments and report the ranked paths. No args → show this skill's usage.

## Files

```
skills/fzf-skill/SKILL.md            ← this playbook (the product)
skills/fzf-skill/scripts/fzf-find.sh ← non-interactive wrapper
skills/fzf-skill/commands/fzf.md     ← /fzf slash command
```
