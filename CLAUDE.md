# CLAUDE.md

Guidance for AI coding agents working in this repo.
`AGENTS.md` is a symlink to this file — edit only this one.

## What this repo is

A single distributable **agent skill**, not an application. The product is one
markdown playbook plus a thin shell wrapper:

```
skills/fzf-skill/SKILL.md            ← the product (fuzzy file-search playbook)
skills/fzf-skill/scripts/fzf-find.sh ← non-interactive fzf wrapper
skills/fzf-skill/commands/fzf.md     ← optional slash file (/fzf)
install.sh                           ← installer (detects agents, copies skill + script + command)
README.md                            ← user-facing description / install / usage
CHANGELOG.md                         ← release notes (Keep a Changelog + SemVer)
LICENSE                              ← MIT
CLAUDE.md / AGENTS.md                ← agent guidance (AGENTS.md symlinks CLAUDE.md)
```

## Core idea (do not lose this)

`fzf` has a non-interactive **filter mode**: `fzf -f QUERY` reads candidate
lines from stdin, prints fuzzy-ranked matches to stdout, and exits — no TTY.
That is the whole point of the skill: agents fuzzy-find files via a pipe instead
of writing a throwaway script. Never advise running bare `fzf` (it blocks on a
TTY).

## Editing rules

- `SKILL.md` is the source of truth. When it changes, update README and
  CHANGELOG to match.
- Match the existing voice: terse, imperative, bullet- and code-block-driven.
  No marketing prose.
- Keep the wrapper's contract: candidate source priority `fd` > `rg --files` >
  `find`; exit `0` on zero matches; never open interactive fzf.
- Keep `SKILL.md` frontmatter valid: `name`, `description`, `version`, `author`,
  `license`, `metadata.tags`, `metadata.related_skills`.

## Version bumps (do all together)

`version` is duplicated in five places — they must stay in sync:

1. `skills/fzf-skill/SKILL.md` frontmatter `version:`
2. `README.md` — version badge `version-X.Y.Z-blue.svg`
3. `README.md` — installer curl URL `.../fzf-skill/vX.Y.Z/install.sh`
4. `README.md` — `Current version: \`vX.Y.Z\``
5. `install.sh` — `DEFAULT_REF="vX.Y.Z"`

Add a new `## [X.Y.Z] - YYYY-MM-DD` section to `CHANGELOG.md` for every
user-visible change. Use SemVer.

## Verification

CI (`.github/workflows/ci.yml`) runs on every PR and push to main: it
shellchecks `install.sh` and `scripts/fzf-find.sh` (`bash -n` + `shellcheck`)
and enforces version sync across the files listed above. Beyond CI:

- Re-read `SKILL.md` for internal consistency (recipes, rules, flags must agree
  with the wrapper).
- Confirm README install/usage commands still match the skill and wrapper.

## Distribution

Installed via `install.sh` (detects Claude Code / Cursor, copies the skill,
`scripts/fzf-find.sh`, and the command file) or a manual copy. The installer
pins to a release tag (`DEFAULT_REF`) and fetches from
`raw.githubusercontent.com/...` when run outside a clone — bump `DEFAULT_REF`
and the README curl URL on every release. The source paths
`skills/fzf-skill/SKILL.md`, `skills/fzf-skill/scripts/`, and
`skills/fzf-skill/commands/` are hard-coded in the installer — don't move them.

Security stance for `install.sh`: keep `set -euo pipefail`, HTTPS-only fetch, no
`sudo`, and the guard that refuses writes outside `.claude/` and `.cursor/`.
