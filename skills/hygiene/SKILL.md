---
name: hygiene
description: Repo hygiene. Go through every open pull request, merge the safe ones, fix conflicts, check production health, then run the full test suite on the result
argument-hint: "[extra instructions]"
disable-model-invocation: true
---

Typing `/hygiene` is the user's yes to merge the pull requests that §2 names as safe, to push conflict resolutions to their branches, and to run the project's full check. Extra instructions: $ARGUMENTS

## 0. Learn the project's rules

Read the project's agent instructions (`AGENTS.md`, `CLAUDE.md` and the files they import). Note:

- the merge method, and whether merged branches are deleted;
- the full check: commands and order;
- whether this checkout is the **production repo** (the project says so, or names a production host, deploy target, log location or health URL), and where its logs and health checks live;
- the project's rules for dependency updates and for who may merge what.

The project's rules win wherever they differ from this skill. Where they name no merge method, use the one earlier pull requests used (`git log --first-parent` of the default branch), else a merge commit.

Check that the working tree is clean (`git status`) and switch to the default branch (`gh repo view --json defaultBranchRef`), then `git pull --ff-only`. Uncommitted changes: stop and ask; they may be the user's work.

Done when you know the merge method, the full check, and whether this is the production repo.

## 1. Inventory

`gh pr list --state open --limit 200 --json number,title,author,isDraft,mergeable,statusCheckRollup,createdAt,updatedAt,headRefName,labels`. Sort every pull request into one group:

- **Version bump:** a dependency update (Dependabot, Renovate or by hand) whose change is a patch or minor step. Read the title and the changed manifest lines; a lockfile-only change counts.
- **Major bump:** a dependency update across a major version, or a pre-1.0 minor step, which can break.
- **Old:** untouched for 30 days or more, not a version bump.
- **Other:** the rest.

Drafts and pull requests marked work in progress are never merged; list them in the report.

Done when every open pull request is in exactly one group.

## 2. Merge

Take the groups in this order: version bumps, then old, then other. Merge a pull request only when all of these hold:

- Not draft, mergeable, checks green (`gh pr checks`; a repository with no checks counts as green, and you say so).
- Version bumps: patch or minor only, and nothing in the diff beyond manifests, lockfiles and generated files.
- Old and other: you read the diff and it is small, finished and still fits the code on the default branch: no dead approach, no overlap with something merged since, no unresolved review request. When in doubt, leave it and put it in the report with the reason. «Other» pull requests that are fresh and in review belong to their author: leave them unless the user's extra instructions say otherwise.

Merge one at a time with the project's method: `gh pr merge <nr> --merge|--squash|--rebase`. After each merge `git pull --ff-only` and recheck the next pull request, since the merge can make it conflict or turn its checks red.

**Conflicts.** A pull request that is otherwise a candidate but conflicts: check out its branch, merge the default branch into it (`git merge origin/<default>`), resolve, rerun the project's fast checks, push (`git push`, never `--force` unless the project's rules say so), wait for the checks, then merge it as above. For lockfiles, regenerate with the package manager rather than hand-editing. Resolve only where the right result is clear from both sides. When two changes disagree on behaviour, abort (`git merge --abort`), leave the pull request and report the conflicting files. Branches from forks you cannot push to: report them.

Major bumps are never merged here. Each goes to the report with the changelog's breaking changes in one line.

Done when every pull request is merged, or has a stated reason it was not. Record the merge commits for §5. When nothing was merged, skip §4 and say so in the report.

## 3. Production health

Only when §0 says this is the production repo; otherwise skip this step and say so. Work read-only on production: read logs and metrics, run health checks. Do not restart services, change config or deploy.

1. Logs: errors and warnings since the last deploy or the last 24 hours, whichever is shorter, grouped by message, with counts. Separate new from long-running noise.
2. Health: the site answers, status codes, response times on its main routes, queue and scheduler state, disk and memory, failed jobs, expired certificates, outdated runtime or dependency versions with known advisories.
3. Optimisation: slow queries, missing indexes, N+1 patterns, uncached heavy routes, oversized assets, debug mode on, noisy log lines that hide real errors.

Sort each finding as:

- **Small:** a fix that is local, safe and clearly correct (a typo in a config key, a log level, a missing index on a small table, an obvious query fix). Fix it on a branch `hygiene/<date>` in the project's commit format, with a test when behaviour changes, and open a pull request. A fix to the repo is not a deploy: say that it is not deployed.
- **Big:** anything that touches data, schema on a large table, infrastructure, costs money, changes behaviour users see, or is not clearly correct. Do not fix it. Collect each with the evidence, the proposed fix and its risk, and ask the user at the end.

Done when every finding is fixed on a branch or listed as a question. Logs unreachable: say so and list what you could not check.

## 4. Full check on the result

Only when §2 merged anything. On the default branch, up to date with everything merged and with the §3 fixes merged in or checked out on top, run the project's full check in order, including a clean install of the dependencies so the new versions are what is tested.

Fix every failure at its cause, whether the merges caused it or not: on a branch `hygiene/<date>` (the same one as §3), rerun the failing test, then the whole check from its first command. Skipping, deleting or weakening a test needs the user's OK. A failure caused by one merged pull request: say which, and offer to revert it (`git revert -m 1 <merge>`) when the fix is not small. Push the branch and open a pull request in the project's format; do not push to the default branch unless the project's rules say fixes go there directly.

Done when every command is green in one run. When a failure cannot be fixed: stop, push what is green, open the pull request as **draft** and report the failing test and why.

## 5. Report

A short status report:

- **Merged:** each pull request, its group, its merge commit; conflicts resolved and how.
- **Left open:** each pull request and the reason (major bump, draft, red checks, unclear conflict, in review).
- **Production:** what was checked, what was fixed (with pull request), what is a question for the user. Or that it was skipped.
- **Full check:** the commands, the result, what was fixed; or that nothing was merged and it was not run.
- **Not done:** no deploy was run, even where a merge or fix would normally lead to one.
- **Questions:** the big findings and the pull requests that need a decision, each with a recommendation.
