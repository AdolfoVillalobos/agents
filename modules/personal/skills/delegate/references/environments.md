# Environments

Checked on 2026-12-26. Tools change: the definitions available in the session win over this file.

## Subagents in this session

Use the harness's own subagent tool, such as `Agent` in Claude Code or `spawn_agent` in Codex. Give a worker that writes code its own worktree. If the tool cannot create one, run the writers one at a time.

Subagents end with the session, so the orchestrator follows their PRs. Without a subagent tool, do the units in order yourself and do not claim that independent agents ran.

## T3 Code

Available when the `t3-code` tools are present. T3 can run a delegated task as a child agent, on this provider or another.

- **Delegated task (default):** `orchestrator_capabilities` once, then `delegate_task` per unit. Use `isolation: "worktree"` for code. The checkout starts from the parent's commit without uncommitted edits, so the brief must name the base when it differs. Completion wakes the parent: no polling.
- **Continue a worker:** `t3_thread_send` to its thread. **Stop it:** `task_cancel`.
- **New top-level session:** `t3_thread_launch`, only when the user asks for a separate thread or session. It lives in the sidebar on its own. `notifyOnCompletion` brings the result back.
- **PRs:** children return the PR URL, head and check state. The parent links each PR and uses `watch_pull_request`. Children do not watch PRs.

## WorktreeManager

A desktop app that owns worktrees, driven by the `wtm` CLI. A **task** is one branch with a worktree per repository, usually linked to a Linear issue. Available when `wtm task list` answers. If the CLI exists but the app is closed, ask the user to open it.

`wtm --help` is the reference. If the app's own `wtm`, `wtm-start-task` and `wtm-split-work` skills are installed, follow them for creating tasks and issues.

1. **Look first.** `wtm workspace list` gives workspace and repository IDs. `wtm task list` shows whether the issue already has a task: use that one.
2. **Create one task per unit** with `wtm task create --input -` and JSON holding `workspaceId`, `branchName`, `repoIds` and `linearIssue`. Name `repoIds`, because omitting it includes every repository. With an issue, use Linear's exact branch name. Report the `warnings`.
3. **Set the base of a sequential unit.** The documented input has no base field and new branches start from the default branch. Before sending the brief, move the new, still empty branch onto the previous unit's branch with Git inside its worktree.
4. **Launch** with `wtm task chat <id> --agent <claude|codex|opencode|grok> --name <issue> --message @brief.md --subagent`. `--subagent` links the worker to your chat when you run inside a WorktreeManager chat. Save the printed tab and conversation IDs. Omit `--subagent` when the user will drive the task personally.
5. **Wait and read.** `--wait` blocks until the reply, so run it in the background for parallel units. Without it, `wtm task attention` shows who needs input, approval or has an error, and `wtm task conversation <id> <conversation>` prints the result.
6. **Follow up** with `wtm task chat <id> --agent <agent> --tab <tab> --message <text>`.

The user sees every task in the app. After a timeout, read `wtm task list` and `wtm task tabs <id>` before repeating anything. Never add or remove its worktrees with Git. Leave finished tasks in place: `wtm task delete` needs the user's request, and so does `wtm task pr-ready`.

Source: `wtm` CLI help and the vault-kit skills in `pibahamondesw/WorktreeManager` at `3c02c94` (v0.53.0). Read from the source, not run.

**Another worktree manager:** find its tools or CLI help and confirm that it can create a task with a prompt, read its state and receive a follow-up. Without that, give the user one ready-to-paste brief per task. Creating a Git worktree by hand does not create a task in the manager.

## Compose (Fintoc)

Fintoc's cloud harness. Use it only for `fintoc-com` repositories. Its workers run in a remote sandbox: they see pushed branches and connected services, never local files.

- **From a Compose session:** `spawn-child`, one child per unit, with `title`, `repo`, `mode: sandbox` and `prompt`. If the launch times out, a session may exist: report it for review instead of launching again.
- **From another environment:** use a Compose tool only if this session has one. Otherwise give the user the finished brief to paste in `https://compose.fintoc.dev`, and state that it has not been launched.
- **Planned Linear project:** when Fintoc's `agentic-dispatcher` is available and the user wants the ready issues launched, use it instead of rebuilding its queue. It launches `agentic-loop` per issue, which has its own PR and review steps. Do not add a second follower to those PRs.
- **Unattended:** nobody answers questions there. A worker that needs a decision stops, records it in the issue, and returns. It runs the [review loop](review-loop.md) with read-only reviewers in its own session and follows its own draft PR, including the reviews in [babysit-pr's Fintoc procedure](../../babysit-pr/references/fintoc-drafts.md).

Source: `agentic-dispatcher` and `agentic-loop` in `fintoc-com/fintoc-skills` at `925d97c`.
