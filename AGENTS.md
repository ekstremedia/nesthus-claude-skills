# nesthus-claude-skills

Terje Nesthus's personal Claude Code skills, published as the plugin `nesthus` and installable as personal skills through `install.sh`. This file is the rule book for any agent working in this repo; `CLAUDE.md` only imports it.

## Layout

- `skills/<name>/SKILL.md`: one folder per skill; the folder name is the command (`/<name>`, or `/nesthus:<name>` from the plugin).
- `.claude-plugin/plugin.json`: the plugin. `.claude-plugin/marketplace.json`: the one-plugin marketplace that lets `/plugin marketplace add ekstremedia/nesthus-claude-skills` find it.
- `install.sh`: links the skills into `~/.claude/skills`.

## Writing a skill

- **Portable.** A skill holds the workflow; the project it runs in holds the specifics. Commands, conventions, merge method and tracker rules come from that project's `AGENTS.md` / `CLAUDE.md`, which the skill reads first and which wins on conflict, with a named fallback when a project says nothing. A skill names no project, path, URL or person.
- **User-invoked by default:** `disable-model-invocation: true` and a one-line, human-facing `description`. Make a skill model-invoked only when Claude must reach it on its own; then the description carries its triggers.
- **Steps end on a «Done when» line** that tells done from not-done. Stopping points (red checks, uncommitted changes, an unreachable tracker) say what to report.
- **Public repo:** no secrets, e-mail addresses or private URLs in any file.
- English.

## Releasing

1. Add or update the skill's row in the table in `README.md`.
2. Bump `version` in `.claude-plugin/plugin.json` (semver: a new skill is minor, a wording fix is patch). Installed plugins update only when the version changes.
3. Run `claude plugin validate .` before pushing.
