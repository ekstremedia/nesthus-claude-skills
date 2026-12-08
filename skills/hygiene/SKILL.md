---
name: hygiene
description: Repo hygiene. Merge minor version bumps and good forgotten pull requests, fix their conflicts, check production health, and run the full check on the result
argument-hint: "[extra instructions]"
disable-model-invocation: true
---

Typing `/hygiene` is the user's yes to merge the pull requests that pass §1's candidate rules, to push conflict resolutions and fixes to their branches, to run the project's full check, and to open one pull request with the fixes. A merge that deploys needs one more yes (§4). Extra instructions: $ARGUMENTS

## 0. Learn the project and set up

Read the project's agent instructions (`AGENTS.md`, `CLAUDE.md` and the files they import). Note:

- the merge method, and whether merged branches are deleted; none named: the one earlier pull requests used (`git log --first-parent` of the default branch), else a merge commit;
- the full check: commands and order; none named: the test, typecheck, lint and build scripts in `Makefile`, `package.json`, `composer.json`, `pyproject.toml` and the like;
- the branch, commit and pull request conventions, and the issue tracker's after-merge rule;
- **production:** whether the project runs a live site, how to reach its server, and where its logs and health checks are (log paths, error tracker, health URL);
- **live checkout:** whether this folder is the one the site runs from (the project says so; it sits on a server under a served path; its `.env` or equivalent sets a production environment);
- **merge deploys:** whether a merge to the default branch deploys (a workflow on push to it with a deploy step, a hosting platform's auto-deploy, the project says so).

The project's rules win wherever they differ from this skill.

Work in a fresh worktree outside the repository: `git fetch origin`, then `git worktree add <tmp>/hygiene origin/<default>` (the default branch from `gh repo view --json defaultBranchRef`). Every checkout, merge, install, build and test in this skill happens there, so the folder you started in stays exactly as it was. In a live checkout that is what keeps the site up: it gets no pull, checkout, install or build. Copy untracked config the full check needs (`.env`) from the starting folder, except from a live checkout: there, use the project's example or testing config. When the full check would reach production data or services, stop and ask.

Done when each item above has an answer and the worktree exists.

## 1. Inventory and candidates

`gh pr list --state open --limit 200 --json number,title,author,isDraft,isCrossRepository,mergeable,mergeStateStatus,reviewDecision,statusCheckRollup,updatedAt,headRefName,labels`. `mergeable` reads `UNKNOWN` for a while after any merge on the repository: query again before judging it. Put every pull request in one group:

- **Bump:** a dependency update (Dependabot, Renovate or by hand) in which every update is a patch or minor step at version 1.0 or later. Its diff holds only manifests, lockfiles, generated files and, for CI action updates, the version pins in workflow files.
- **Major bump:** a dependency update with any major step or any pre-1.0 minor step, alone or inside a grouped pull request.
- **Old:** untouched for 30 days or more, not a dependency update.
- **Other:** the rest.

A pull request is a **candidate** when it is not a draft or marked work in progress, its checks are green (a repository with no checks counts as green; say so), and:

- **Bump:** authored by Dependabot, Renovate or a **collaborator** (write access: `gh api repos/{owner}/{repo}/collaborators/<login>` answers 204). A hand-made bump's lockfile resolves only from registries the project already uses.
- **Old:** authored by a collaborator or one of those bots. You read the diff, and it is finished, still fits the default branch (no dead approach, nothing merged since that overlaps it, no open review request) and touches no CI workflow, install script or secret handling.

In doubt, it is not a candidate. Major bumps, Other, pull requests from anyone else and those a rule rejects stay open and go to the report with the reason; a major bump with its breaking changes from the changelog in one line.

Done when every open pull request is in one group and is a candidate or has a stated reason it is not.

## 2. Production health

Only when §0 found a live site; otherwise skip this step and say so. On production, only read: logs, metrics, health checks. Restarts, config changes and deploys stay with the user.

1. Logs, on every layer the site runs on:
   - the application's own log and its error tracker;
   - the web server (nginx, Apache, Caddy): its error log, and from the access log the rate of 5xx responses, the most frequent 404s, the slowest requests and bursts from single addresses or scanners;
   - the runtime (PHP-FPM, the Node or Python process manager), queue workers and the scheduler;
   - the database's error and slow-query logs;
   - the system: failed services (`systemctl --failed`), out-of-memory kills and disk errors in the journal.

   Where the project names no paths, find them in the server's own config (`nginx -T`, `apachectl -S`, the process manager's config). Take errors and warnings since the last deploy or the last 24 hours, whichever is shorter, grouped by message with counts, and separate new errors from long-running noise. A log you cannot read without a password: list it as not checked.
2. Health: the site answers, status codes and response times on its main routes, queue and scheduler state, failed jobs, disk and memory, log files that are not rotated, certificate expiry, runtime or dependency versions with known advisories.
3. Optimisation: slow queries, missing indexes, N+1 patterns, uncached heavy routes, oversized assets, debug mode on, noisy log lines that hide real errors, and web server and runtime settings (compression, cache headers on static files, HTTP/2, OPcache, worker pool sizes).

Sort each finding:

- **Small:** local, safe and clearly correct, and in the repository (a wrong config key, a log level, a missing index on a small table, an obvious query fix; server config only when the repository holds it). Commit the fix to `hygiene/<date>`, cut from `origin/<default>` in the worktree, in the project's commit format, with a test when behaviour changes.
- **Big:** touches data or the schema of a large table, infrastructure or cost, changes what users see, or is not clearly correct. Leave it unfixed; collect the evidence, the proposed fix and its risk for the report.

Done when every finding is a commit on `hygiene/<date>` or a question. Logs unreachable: say so and list what you could not check.

## 3. Check the combination

Only when there is a candidate or a commit on `hygiene/<date>`; otherwise skip to §5.

1. Create the local branch `hygiene/<date>-check` from `hygiene/<date>`, or from `origin/<default>` when §2 made no commits. Merge each candidate, bumps first, then old: `git fetch origin pull/<nr>/head`, then `git merge --no-ff FETCH_HEAD`. Lockfile conflicts: regenerate with the package manager. Code conflicts: resolve where the right result is clear from both sides; when the two disagree on behaviour, `git merge --abort`, drop the candidate and report the conflicting files.
2. Install the dependencies from clean, then run the full check in order.
3. Fix every failure at its cause. Find the merge that brings it in (rerun the failing test at each merge in turn, or `git bisect` over them):
   - **From a candidate:** commit the fix on the check branch and note it for that candidate's branch in §4. When the fix is not small, drop the candidate and report why.
   - **Already on the default branch:** commit the fix on `hygiene/<date>` and merge that into the check branch.

   Rerun the failing test, then the whole check from its first command. Skipping, deleting or weakening a test needs the user's OK.

Done when the full check is green in one run on the check branch. A candidate whose failure you cannot fix is dropped and reported. A failure already on the default branch that you cannot fix blocks nothing when it fails the same way without the candidates; report it with the failing test and why.

## 4. Land

When §0 found that merges deploy, list the candidates and ask once before the first merge, unless the extra instructions or the project's rules already allow it. Then, one candidate at a time in §3's order:

1. Bring it up to date when it conflicts, needs a fix from §3, or branch protection wants it current (`mergeStateStatus` `DIRTY` or `BEHIND`):
   - A Dependabot or Renovate pull request that needs no fix: ask the bot to rebase (comment `@dependabot rebase`, or tick the rebase box in a Renovate body) and wait for its push. Pushing to a bot's branch yourself makes the bot stop maintaining it.
   - Only behind: `gh pr update-branch <nr>`.
   - Otherwise: check its branch out in the worktree, merge `origin/<default>` into it with §3's resolution and fix, and push without `--force` unless the project's rules allow it. A fork branch you cannot push to: skip it and report it.
2. Wait for its checks (`gh pr checks <nr> --watch`). Red: skip it and report it.
3. Merge with the project's method (`gh pr merge <nr> --merge|--squash|--rebase`), then `git fetch origin`.
4. Close the issues it belongs to by the project's after-merge rule: the keys in its title, branch and body, and GitHub closing keywords. A project with no tracker skips this.

Then rebase `hygiene/<date>` onto `origin/<default>`. When `git diff hygiene/<date>-check hygiene/<date>` is empty, what landed is what §3 checked; otherwise rerun the full check on `hygiene/<date>` and fix as in §3. When `hygiene/<date>` has commits, push it and open one pull request in the project's format; merge it only when the project's rules send fixes to the default branch directly. Finally `git worktree remove` the worktree and delete the check branch.

Done when every candidate is merged or reported with a reason, and the fixes are in a pull request whose full check is green, or there were none.

## 5. Report

A short status report:

- **Merged:** each pull request, its group and merge commit; conflicts resolved and fixes added, and how; issues closed.
- **Left open:** each pull request and the reason (major bump, other, author, draft, red checks, unclear conflict, failing fix).
- **Production:** what was checked and what was fixed (with the pull request); or that it was skipped.
- **Full check:** the commands, the result, what was fixed and where; or that nothing was merged or changed, so it was not run.
- **Deploys:** which merges deployed, or that none did. No deploy was run by hand.
- **Questions:** the big findings and the pull requests that need a decision, each with a recommendation.
