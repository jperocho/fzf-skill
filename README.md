# fzf-skill

[![version](https://img.shields.io/badge/version-0.1.0-blue.svg)](CHANGELOG.md)
[![license](https://img.shields.io/badge/license-MIT-green.svg)](LICENSE)

A tiny agent **skill** that wraps the local [`fzf`](https://github.com/junegunn/fzf)
fuzzy finder so your coding agent can locate files by fuzzy name or path with a
single command — **instead of writing a throwaway Python/shell script** to walk
the tree.

The trick: `fzf` has a non-interactive filter mode (`fzf -f QUERY`) that reads
candidate paths from stdin, prints fuzzy-ranked matches to stdout, and exits. No
TTY, no UI. Perfect for an agent.

## Contents

- [What it does](#what-it-does)
- [Is this for me?](#is-this-for-me)
- [Prerequisites](#prerequisites)
- [Install](#install)
- [Slash command](#slash-command)
- [Quick start](#quick-start)
- [Recipes](#recipes)
- [What it will and won't do](#what-it-will-and-wont-do)
- [Troubleshooting / FAQ](#troubleshooting--faq)
- [Files](#files)
- [Version](#version)

## What it does

You tell your agent "find the router handler" and, with this skill loaded, it
runs:

```bash
scripts/fzf-find.sh "router handler"
```

which expands to roughly:

```text
fd --type f | fzf -f "router handler" --scheme=path | head -n 20
```

and returns the ranked file paths. No temp script, no directory-walk boilerplate.

## Is this for me?

Yes, if your agent regularly writes one-off scripts just to find files by name,
or hangs trying to run interactive `fzf`. This skill gives it the
non-interactive pattern and a stable wrapper.

No, if you need to search file **contents** (use `ripgrep`/`rg`) or want
interactive selection (this skill is non-interactive by design).

## Prerequisites

- **`fzf`** on `PATH` (required). Install: <https://github.com/junegunn/fzf>.
  The skill does not install fzf — it only drives it.
- Optional: **`fd`** and/or **`ripgrep` (`rg`)** for faster, `.gitignore`-aware
  candidate lists. Without them the wrapper falls back to `find`.

## Install

Clone and run the installer from inside the repo (no network needed):

```bash
git clone https://github.com/jperocho/fzf-skill
cd fzf-skill
./install.sh
```

Or download-then-inspect-then-run (recommended over pipe-to-shell):

```bash
curl -fsSLO https://raw.githubusercontent.com/jperocho/fzf-skill/v0.1.0/install.sh
less install.sh        # read it
bash install.sh        # then run it
```

The installer detects Claude Code (`.claude/`) and Cursor (`.cursor/`) at
project scope (default) or global scope (`--global`), and copies `SKILL.md`, the
`scripts/fzf-find.sh` helper, and the `/fzf` command. It only writes under
`.claude/` and `.cursor/`, never uses `sudo`, and asks before overwriting a
changed file. Flags: `--claude`, `--cursor`, `--project`, `--global`, `-y`,
`-f/--force`, `--dry-run`, `--ref <tag>`.

Claude Code loads skills at session start — restart or `/clear` after installing.

## Slash command

`/fzf QUERY [-d DIR] [-n N] [-e] [-z]` — runs the wrapper and reports ranked
paths. No args → shows usage.

## Quick start

The path-independent one-liner (needs only `fzf` on `PATH`) — this is what the
skill tells the agent to reach for first:

```bash
fd --type f --hidden --exclude .git | fzf -f "QUERY" --scheme=path | head -n 20
```

The bundled wrapper does the candidate-source pick and output cap for you. It
lives in the skill directory, so invoke it by path
(`skills/fzf-skill/scripts/fzf-find.sh` in this repo; the skill's base dir once
installed):

```bash
W=skills/fzf-skill/scripts/fzf-find.sh
"$W" "QUERY"              # fuzzy search, top 20
"$W" -d src -n 5 "config" # subtree, max 5
"$W" -e "package.json"    # exact / substring match
"$W" -n 1 "main entry"    # single best match
"$W" -z "weird name"      # NUL-safe (spaces/newlines)
```

Flags: `-d DIR` (root, default `.`), `-n N` (max results, default 20, `0` = all),
`-e` (exact), `-z` (NUL-safe), `-s SCHEME` (`path`|`default`|`history`, default
`path`), `-h` (help). Exit status is `0` even with zero matches — empty output
means "no file matched", not an error.

## Recipes

Compose the pipeline yourself when you need to:

```bash
# path-optimized fuzzy (candidate source: fd > rg --files > find)
fd --type f --hidden --exclude .git | fzf -f "QUERY" --scheme=path | head -n 20

# exact match
rg --files | fzf -e -f "config" | head -n 20

# NUL-safe paths
fd --type f -0 | fzf --read0 --print0 -f "QUERY" | head -z -n 20

# which files contain X, ranked by path relevance
rg -l "PATTERN" | fzf -f "QUERY"
```

## What it will and won't do

- **Will:** rank file paths by fuzzy match, non-interactively, fast.
- **Won't:** run interactive `fzf`, search file contents, or install `fzf`.

## Troubleshooting / FAQ

- **It hangs.** You ran bare `fzf` (no input, no `-f`) — it opened the
  interactive UI on a TTY. Always pipe candidates into `fzf -f` or use the
  wrapper.
- **Empty output.** No file matched. Broaden the query or the `-d` root; don't
  retry the identical query. This is exit `0`, not an error.
- **`fzf: command not found`.** Install fzf (see Prerequisites).
- **Results look wrong for paths.** Use `--scheme=path` (the wrapper's default).

## Files

```
skills/fzf-skill/SKILL.md            ← the product (playbook)
skills/fzf-skill/scripts/fzf-find.sh ← non-interactive wrapper
skills/fzf-skill/commands/fzf.md     ← /fzf slash command
install.sh                           ← installer
README.md                            ← this file
CHANGELOG.md                         ← release notes (Keep a Changelog + SemVer)
LICENSE                              ← MIT
CLAUDE.md / AGENTS.md                ← agent guidance (AGENTS.md symlinks CLAUDE.md)
```

## Version

Current version: `v0.1.0`. See [CHANGELOG.md](CHANGELOG.md).
