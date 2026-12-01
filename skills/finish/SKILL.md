---
name: finish
description: Finish the work in hand, run the project's full check and fix what it finds, then commit, push and open a pull request
argument-hint: "[extra instructions]"
disable-model-invocation: true
---

Typing `/finish` is the user's ask for the project's full check (also where the project keeps it for an explicit ask) and their yes to commit, push and open a pull request. Extra instructions: $ARGUMENTS

## 0. Learn the project's rules

Read the project's agent instructions: `AGENTS.md`, `CLAUDE.md` and the files they import or point to for testing, commits, pull requests and tracking. Note:

- the full check: its commands, their order, and how to run each without replacing a live build;
- the lint and format commands;
- the branch and commit conventions (issue keys, message format);
- the shape of a pull request's title and body;
- the issue tracker, if any (Notion, Linear, Jira, GitHub Issues), and its review status.

Where the instructions name nothing, fall back to the environment: the test, typecheck, lint and build scripts in `Makefile`, `package.json`, `composer.json`, `pyproject.toml` and the like. The project's rules win wherever they differ from this skill.

Done when each item above has a project rule, an environment fallback you will name in the report, or is known to be absent.

## 1. Finish the work

Continue the task in hand until every part of it is done: the plan's phases or the issue's acceptance criteria, each behaviour with its test, and every doc the project's rules require alongside the change. Keep the issue's status current as you go.

Done when nothing of the task is left to write. Items only the user can do (a visual check with no browser, a paid call they have not approved, a decision) stay unticked and are named in the pull request.

## 2. Full check

Run the full check in order, plus lint and format on every changed file.

Fix every failure at its cause, whether this work caused it or not; rerun the failing test, then the whole check from its first command. Skipping, deleting or weakening a test needs the user's OK. A failure unrelated to this work is also registered as its own issue.

Done when every command is green in one run. When a failure cannot be fixed: commit and push what is green, open the pull request as **draft**, and say which test fails and why in the pull request and on the issue.

## 3. Commit, push, pull request

1. Work on a feature branch: when on the default branch, create one named by the project's convention first. Commit in the project's message format, then `git push -u origin HEAD`.
2. Open the pull request with `gh pr create`; when the branch already has an open one, the push updates it. Title and body follow the project's rules, else the shape of the last merged pull requests (`gh pr list --state merged --limit 3`, then `gh pr view <nr>`), else these sections: Why, What changed, Not in this PR, Tests. Tests names the commands run and states that the full check is green.
3. Tracker: each issue to its review status, with the branch and the pull request linked.

Done when the pull request URL exists and every issue shows its review status with the pull request.

## 4. Report

The pull request URL, the check's result (with any environment fallback used), the issues touched or created, and anything left for the user.
