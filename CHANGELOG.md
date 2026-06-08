# Changelog

All notable changes to fzf-skill are documented here.

Format follows Keep a Changelog style. Version tags use SemVer.

## [0.1.0] - 2026-06-08

### Added

- Initial release. A skill that wraps the local `fzf` binary in non-interactive
  filter mode (`fzf -f`) so agents locate files by fuzzy name/path instead of
  writing a throwaway script.
- `skills/fzf-skill/SKILL.md` — the playbook: overview, the "never run bare
  fzf" rule, wrapper quick start, raw recipes, gotchas, and the `/fzf` command.
- `skills/fzf-skill/scripts/fzf-find.sh` — non-interactive wrapper. Candidate
  source priority `fd` > `rg --files` > `find`; flags `-d` (root), `-n` (limit),
  `-e` (exact), `-z` (NUL-safe), `-s` (scoring scheme); exits `0` on zero
  matches.
- `skills/fzf-skill/commands/fzf.md` — `/fzf` slash command.
- `install.sh` — installer that detects Claude Code / Cursor at project or
  global scope and copies the skill, helper script, and command file. HTTPS-only
  fetch, no sudo, refuses to write outside `.claude/` and `.cursor/`.
- `README.md`, `LICENSE` (MIT), `CLAUDE.md`/`AGENTS.md`, CI version-sync workflow.
