# fzf-skill (`/fzf`)

Read and follow the **fzf-skill** skill (`SKILL.md`).

The user text after this command (if any) is a fuzzy file-search request. Parse it as:

- No args → show the skill's usage (the **Quick start** and **Raw recipes** sections).
- Else treat the text as `[options] QUERY` and run the search. Prefer the
  path-independent one-liner from the skill (`… | fzf -f "QUERY" --scheme=path |
  head -n N`); or call the wrapper at the skill's base dir
  (`<skill-dir>/scripts/fzf-find.sh`). Options:
  - `-d DIR` search root (default `.`)
  - `-n N` max results (default 20; `0` = all)
  - `-e` exact / substring match
  - `-z` NUL-safe (paths with spaces/newlines)
  - `-s SCHEME` scoring (`path`|`default`|`history`, default `path`)
  - everything not a flag is the fuzzy QUERY

Report the ranked file paths. Empty output means **no file matched** — that is a
normal result (exit 0), not an error; broaden the query or root rather than
retrying identically. Never run bare `fzf` (it blocks on a TTY); always go
through the wrapper or a `fzf -f` pipeline per the skill.

Examples: `/fzf router handler`, `/fzf -d src -n 5 config`, `/fzf -e package.json`, `/fzf -n 1 main entry`.

If the `caveman` skill is loaded, report results in caveman mode.
