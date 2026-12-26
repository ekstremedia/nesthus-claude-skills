# Nesthus Claude skills

My [Claude Code](https://claude.com/claude-code) skills, packaged so they work in any repository. Each skill holds a workflow; the project it runs in supplies the specifics (test commands, merge method, issue tracker) through its own `AGENTS.md` or `CLAUDE.md`.

## Skills

| Skill | What it does |
| --- | --- |
| [`/prepare`](skills/prepare/SKILL.md) `<issue or idea> [extra instructions]` | Makes a branch and worktree, commits a phased plan and stops before implementation. Where the project provides a local site, it sets up the options the task needs and checks the URL before handing it over. |
| [`/finish`](skills/finish/SKILL.md) `[extra instructions]` | Finishes the work in hand, runs the project's full check and fixes every failure, then commits, pushes and opens a pull request (as a draft if a failure cannot be fixed). Moves the issues to review. |
| [`/merge`](skills/merge/SKILL.md) `[pr-number]` | Merges the branch's pull request once it is open, mergeable and green, pulls the default branch, and reconciles every issue it belongs to: done, merge commit noted, follow-up work registered. Never deploys. |
| [`/hygiene`](skills/hygiene/SKILL.md) `[extra instructions]` | Repo hygiene: goes through every open pull request and merges patch and minor version bumps and good forgotten pull requests from trusted authors, after testing them together with the full check and fixing what fails. Resolves and pushes merge conflicts; leaves major bumps and fresh pull requests for you. On a production repo it also reads the application, web server, runtime, database and system logs and checks health, fixes small things in a pull request and asks about big ones. Works in a separate worktree, so a live checkout is never touched, and asks before a merge that deploys. |

All four run only when you type them; Claude never starts them on its own. Typing one is your yes to what it does (a worktree, a branch, a local site where supported and a committed plan for `/prepare`, the full check and a pull request for `/finish`, the merge for `/merge`, the merges and conflict pushes for `/hygiene`), and each stops and asks before anything it cannot undo safely: red checks, uncommitted changes, more than one candidate pull request, an issue somebody has already started, a merge that deploys.

## Preparing a task

Try `/prepare #123` or `/prepare show available bike rentals on the map`. You can add instructions such as `use the local sample catalogue`. The skill reads the project's setup rules to select the options it needs. It leaves the new site running and reports its URL, branch, worktree and plan. If setup is blocked, it tells you what is missing and how to resume.

## Install

Pick one of the two ways. Installing both gives you every skill twice.

### As a plugin

Inside Claude Code:

```text
/plugin marketplace add ekstremedia/nesthus-claude-skills
/plugin install nesthus@nesthus
```

The skills are then `/nesthus:prepare`, `/nesthus:finish`, `/nesthus:merge` and `/nesthus:hygiene`. A new release does not arrive on its own: see [Updating](#updating).

### As personal skills

```bash
git clone https://github.com/ekstremedia/nesthus-claude-skills.git
cd nesthus-claude-skills
./install.sh
```

This links each skill into `~/.claude/skills`, so it is available as plain `/prepare`, `/finish`, `/merge` and `/hygiene` in every project, and an edit in the clone takes effect at once. `./install.sh --uninstall` removes the links again; an existing skill of the same name is never overwritten.

A personal skill takes precedence over a project skill with the same name, so a repo's own `.claude/skills/merge` is shadowed while this one is installed.

### Updating

**Plugin:** Claude Code does not fetch new releases of this marketplace by itself, and running `/plugin marketplace add` or `/plugin install` again changes nothing once they are done. In a terminal:

```bash
claude plugin marketplace update nesthus
claude plugin update nesthus@nesthus
```

Then restart Claude Code. The plugin is installed per user, so this updates every project on the machine; repeat it on each machine.

**Personal skills:** `git pull` in the clone. When a release adds a skill, run `./install.sh` again: it links each skill by name, so a new one is not linked until then.

### Requirements

- Claude Code
- `git`, and the [GitHub CLI](https://cli.github.com/) (`gh`) signed in to the repository's host
- For issue tracking: the tracker's MCP server (Notion, Linear, Jira and so on) connected in Claude Code, or GitHub Issues

## Teaching a skill your project

The skills read the project's agent instructions (`AGENTS.md`, `CLAUDE.md` and the files they import) before doing anything, and those rules win over the skill's defaults. Spell out what you want and the skills follow it:

| The skill looks for | Used by | Fallback when the project says nothing |
| --- | --- | --- |
| The full check: commands and order | `/finish`, `/hygiene` | test, typecheck, lint and build scripts in `Makefile`, `package.json`, `composer.json`, `pyproject.toml` |
| Lint and format commands | `/finish` | the same scripts |
| Branch and commit conventions | `/prepare`, `/finish` | a descriptive branch name and message |
| Worktree command | `/prepare` | `git worktree add`, beside the main checkout |
| When to start a local site, how to start one in an existing worktree, which options or local data each task needs and how to verify readiness | `/prepare` | Skip site setup |
| Where plans live and their template | `/prepare` | `plans/<slug>.md`, with the skill's own list of contents |
| Pull request title and body | `/finish` | the shape of the last merged pull requests, else Why / What changed / Not in this PR / Tests |
| Merge method | `/merge`, `/hygiene` | the method earlier pull requests used, else a merge commit |
| Deploy step | `/merge` | none; it reports that nothing was deployed |
| Whether a merge to the default branch deploys | `/hygiene` | the repository's workflows and hosting config |
| Production site, how to reach its server and its health URL; whether this folder is the live checkout | `/hygiene` | none; the production step is skipped and the report says so |
| Log locations | `/hygiene` | the web server's, runtime's and system's own config |
| Issue tracker and its review and done rules | all four | issue keys in the title, branch and body; GitHub closing keywords; skipped when there is no tracker |

A minimal example:

```markdown
## Running checks

- Full check, in this order: `composer test`, `npm run typecheck`, `npm run build`.
- Lint: `vendor/bin/pint <files>`.

## Pull requests

- Branch `<type>/APP-<nr>-<slug>`, and `APP-<nr>` in every commit and the PR title.
- Merge with a merge commit; keep the branch.

## Issue tracker

- Linear, team APP. On a PR: set In Review and link it. After a merge: set Done with the merge commit.
```

## Adding a skill

Create `skills/<name>/SKILL.md`, follow the conventions in [`AGENTS.md`](AGENTS.md), add a row to the table above, and bump `version` in [`.claude-plugin/plugin.json`](.claude-plugin/plugin.json).

## License

[MIT](LICENSE)
