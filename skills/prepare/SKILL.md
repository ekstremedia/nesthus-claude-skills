---
name: prepare
description: Make a branch, a worktree and a committed plan for an issue, then stop before the work itself
argument-hint: "<issue or description> [extra instructions]"
disable-model-invocation: true
---

Typing `/prepare` is the user's ask for a branch, a worktree and a plan committed on that branch, and for nothing more. The work itself starts when the user says so. Task: $ARGUMENTS

If no issue or task is named, use the one this conversation is about; if that is not exactly one, ask.

This ask covers creating the worktree and committing the plan, also where a hook or a planning mode says to only draft a plan. When one names a file for the draft, put a copy of the finished plan there too.

## 1. Understand the task

1. Read the project's agent instructions (`AGENTS.md`, `CLAUDE.md` and the files they import) for its rules on branches, worktrees, plans, commits and the issue tracker. The project's rules win wherever they differ from this skill.
2. Read the whole issue with its comments, and the issues and pull requests it names as blocking it or building on it.
3. Look for work already under way: a branch, worktree, plan or open pull request for the same issue. If there is one, stop and show it; ask whether to continue there.

Done when you can say what the task is, what it depends on, and that nobody has started it.

## 2. Choose the base

`git fetch`, then start from the remote's default branch. When the task needs code that is only on another unmerged branch, start from that branch and say so in the plan and the report. When that dependency is unclear, ask.

Done when the base is one named commit, with the reason if it is not the default branch.

## 3. Make the branch and the worktree

Use the project's own worktree command when it has one and it can start from the chosen base. Otherwise run `git worktree add --no-track -b <branch> <path> <base>`, with the project's branch convention, else `feat/<slug>` or `fix/<slug>`, and the path beside the main checkout as `<repo>-<slug>`.

Leave the current checkout as it is: its branch, its uncommitted changes and its running processes. Never copy an `.env` or other secrets into the worktree. Skip installs, builds and a running site unless the project's command does them itself; name the command that sets them up in the report.

Done when `git worktree list` shows the new worktree on the new branch at the base commit.

## 4. Write the plan

Read the code the task touches before writing, so that the plan names real files and functions and says what they do today. Check the issue's claims against the code and note where they no longer hold. Where a choice is open, make a recommendation and give the reason; ask only what the code cannot settle and would change the plan.

Write it in the worktree, where the project keeps its plans and in its template, else as `plans/<slug>.md`. In proportion to the task, it holds:

- the issue, the base commit, the branch, the date, and "not started" as status;
- the goal, what the user will see, and what is not part of it;
- what the code does today, with file references;
- the decisions made, each open to change before the work starts;
- phases that can each be tested alone: files, behaviour, tests, risk;
- the checks to run at the end;
- risks, unknowns to try first, and what only the user can check.

Link to the issue for what it already says in full. No secrets or personal data.

Done when someone who has read only the plan and the issue could start on phase 1.

## 5. Commit and stop

Commit the plan alone, in the project's message format with the issue's number. Do not push, open a pull request or change the issue unless the project's rules or the extra instructions say so. Write no code.

Done when the worktree is clean and its only new commit is the plan.

## 6. Report

Briefly: the worktree's path, the branch and its base, the plan's file and commit, the phases in one line, the biggest unknown, anything that must merge first, and how to start the work.
