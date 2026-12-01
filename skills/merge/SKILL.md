---
name: merge
description: Merge the branch's pull request into the default branch and reconcile every issue it belongs to
argument-hint: "[pr-number]"
disable-model-invocation: true
---

Typing `/merge` is the user's yes to merge. Pull request: $ARGUMENTS, else the open pull request of the current branch (`gh pr view`). If neither gives exactly one, ask.

Read the project's agent instructions first (`AGENTS.md`, `CLAUDE.md` and the files they import) for its merge method, its deploy step and its after-merge rules for the issue tracker. The project's rules win wherever they differ from this skill.

## 1. Merge

1. Check the pull request: open, not draft, mergeable, checks green (`gh pr checks`). Anything red or pending: stop and report it with the output. A repository with no checks counts as green; say so.
2. Check that the working tree is clean (`git status`). Uncommitted changes: stop and ask; they may belong to the pull request.
3. Merge with the project's method, else the one earlier pull requests used (merge commits, squashes or rebases in `git log --first-parent` of the default branch), else a merge commit: `gh pr merge <nr> --merge|--squash|--rebase`. Keep the branch unless the project deletes merged branches.
4. Switch to the default branch (`gh repo view --json defaultBranchRef`) and `git pull --ff-only`.

Done when the pull request shows MERGED and the local default branch holds the merge. Merging deploys nothing: when the project has a deploy step, say it was not run.

## 2. Reconcile the tracker

Follow the project's after-merge rule in full. The issues are every key in the pull request's title, branch and body (`VI-123`, `Closes #12`), plus every issue that links this pull request (search the tracker for it). For each:

- Done status, with the merge commit's short hash and a dated note.
- Its epic or parent: done when this merge delivers its acceptance criteria (tick them), else a dated note on what is left.
- Work that remains (a deploy, a manual check, an open finding): its own new issue, linked to the parent.
- A user-visible feature added, removed or renamed: its line in the project's feature list, when it keeps one.

On GitHub Issues, check that the closing keywords closed what they name. A project with no tracker skips this step and says so.

Done when every issue found is done or has a stated reason it is not. If the tracker is unreachable, say so and list what is left to set.

## 3. Report

The merge commit, the issues closed, the issues created, whether the feature list changed, and that no deploy was run.
