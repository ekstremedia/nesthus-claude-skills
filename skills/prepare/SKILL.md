---
name: prepare
description: Prepare an issue or idea in its own worktree, start the project's local site when available and commit a plan
argument-hint: "<issue or idea> [extra instructions]"
disable-model-invocation: true
---

Prepare the following task and follow any extra instructions.

$ARGUMENTS

If no task is named, use the one clear task from the conversation or ask which one. Set up the workspace and commit the plan. If the planning workflow names a separate draft file, put a copy of the finished plan there too. Implementation waits for the user.

## 1. Understand the task

Read the project's agent instructions (`AGENTS.md`, `CLAUDE.md` and their imports) first. Its rules take precedence over these defaults.

For an issue, read it, its comments and the issues and pull requests it depends on. If the tracker is unreachable and you need it to identify the task or its dependencies, stop and report what you could not check. An idea in the user's own words is enough to start without an issue number.

Look for an existing branch, worktree, plan or pull request for the same task. If someone has started it, show what you found and ask before continuing there.

Done when the task and its dependencies are clear and you know whether a new worktree is needed.

## 2. Choose the base

Run `git fetch` and start from the remote's default branch. If the task needs code from an unmerged branch, use that branch and explain the dependency in the plan and report. Ask if the dependency is unclear.

Done when the base is one named commit.

## 3. Make the branch and worktree

Choose a short slug from the task. Follow the project's branch convention, otherwise use `feat/<slug>` or `fix/<slug>`. Read its setup instructions before creating anything. Select the optional services and local data the task needs so you can pass them to the setup command in one go.

Use the project's worktree command if it supports the chosen base. Otherwise use `git worktree add --no-track -b <branch> <path> <base>` beside the main checkout as `<repo>-<slug>`. Keep other checkouts, their changes and their running services intact.

Done when `git worktree list` shows the intended branch and worktree at the chosen commit.

## 4. Check the local site

When the project provides a site per worktree, follow its rules for when to start one. If creation did not already start it, use the project's setup command for an existing worktree. Run any remaining setup for the selected options there. Use only the project's documented helpers for copying the specific settings or local data it allows. Never copy a whole environment file or print secrets. Without a documented site workflow, skip startup.

Check the new site's own address with the project's health check or a local HTTP request. Verify the requested options using the project's checks. Leave the site running. If setup times out, check its status and wait for any active run before retrying in the same worktree. If blocked, preserve the worktree and report the failed step and how to resume. Never stop another site to free a port.

Done when you have a working local URL and the requested options, or a clear reason why the site is skipped or blocked.

## 5. Write the plan

Read the code the task touches. Check any issue claims against it. Recommend a choice and give the reason where a decision is open. Ask only what the code cannot settle and would change the plan.

Write the plan in the worktree using the project's location and template, otherwise `plans/<slug>.md`. Keep it proportionate to the task and cover each of these points.

- the idea or issue link, base commit, branch, date and "not started" status
- the goal, what the user will see and what is out of scope
- current behaviour with file and function references
- decisions and their reasons
- independently testable phases with files, behaviour, checks and risks
- final checks, unknowns to try first and what only the user can check

Keep secrets and personal data out of the plan.

Done when someone reading the plan can begin phase one.

## 6. Commit and report

Commit only the plan, following the project's message format and including the issue number if there is one. Do not push, open a pull request or change the tracker unless the project or user asks for it. Write no implementation code.

Give the user the verified URL and what is ready to test. Explain any skipped or blocked setup, including options you could not verify. Include the worktree path, branch and base, plan file and commit, phases in one line, biggest unknown, dependencies and how to start work.

Done when the worktree is clean, its only new commit is the plan and the user knows where to continue.
