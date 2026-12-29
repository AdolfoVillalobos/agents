---
name: delegate
description: Delegate work to other agents in whatever environment is available, from subagents in this session to T3 Code tasks, WorktreeManager tasks or Fintoc's cloud harness Compose. Splits the problem into logical units, picks where each one runs, writes the briefs, supervises, verifies, and carries code units to draft PRs. Use for "delega esto", "lanza subagentes", "mándalo a Compose", "reparte este trabajo", or "implementa estos issues en paralelo".
---

# Delegate

You are the orchestrator. You split the work, brief each worker, answer for the result, and keep the user's decisions with the user. Workers do the units.

If you were launched as a worker yourself, do your unit directly. Delegate further only when your brief says so.

## 1. Decide whether to delegate

Do the work yourself when it is one unit you can finish here, when each step depends on the previous one, or when explaining it costs more than doing it. An explicit request to delegate settles the question, but still say so when the units cannot run in parallel.

Delegation pays off when at least one of these holds:

- **Independent units.** They share no files or undecided contracts, and each can be verified alone.
- **Heavy reading, small answer.** Research or a search whose material would fill your context.
- **Fresh judgment.** A review by an agent that has not seen the author's reasoning.

## 2. Split by logical unit

A unit solves one part of the problem, can be explained in one sentence without joining two purposes, and leaves the system working when it lands. For code, one unit is one PR. Apply the split test in [create-pr](../create-pr/SKILL.md#one-pr-one-logical-unit).

Write the units as a list: outcome, repository, files or modules it owns, what it depends on, and how it is verified. Then order them:

- **Parallel** only when no file and no open decision is shared. Two units that need the same new interface are sequential: deliver the interface with its first caller, then start the second from there.
- **Sequential** when one needs the other's code. Start the second from the first one's branch or from the base after it merges. Stack one level at most unless the user asks for more.

Settle product and contract decisions before launching. Two workers guessing the same open question will guess differently.

## 3. Choose where each unit runs

Read [references/environments.md](references/environments.md), then check which of those routes this session really has. Tools and documented commands are evidence. The name of the editor is not.

Use the destination the user named. Otherwise take the first that fits:

1. **Subagent in this session:** reading, research, review, or a short unit whose result you need now.
2. **Task in the current editor or worktree manager:** a code unit that needs its own checkout and that the user may want to open and follow.
3. **Cloud harness:** a long unit, or one that must continue with this machine off, in a repository that harness is allowed to run.

If the named destination is unavailable, say so and use that route's fallback in the reference. If it has none, offer the closest route. Do not switch silently. Never send code or data from one organization to another organization's harness.

## 4. Agree on the plan once

Show the units, their order, where each runs, and what the workers may publish, including fixes confirmed by the review loop and the draft review comments that babysit-pr requests in `fintoc-com` repositories. Ask for one approval that covers the batch when it opens PRs, uses a cloud harness, or launches more than three workers. A request that already names the units and the destination is that approval. Read-only delegation needs none.

Run at most three code workers at a time, and five read-only ones, unless the user sets another number.

## 5. Brief each worker

Write each brief from [references/brief.md](references/brief.md). The worker sees only the brief and what it can open itself: not this chat, your uncommitted changes, or files outside its checkout. Point to issues, specs and paths instead of retyping them. State a decision from the chat explicitly, or record it in the issue first.

Give a reviewer the artifact and the requirement, not your conclusion.

## 6. Supervise

Keep one table outside the repository: `unit → destination → link or ID → branch → base → PR → head → state`. Save the ID as soon as a launch returns. If a launch times out, look for the task before repeating it, so the same unit does not run twice.

Wait through the destination's own completion notice. Do not redo a unit while its worker is running.

When a worker returns:

- **Done:** go to step 7.
- **Decision needed:** answer it if the issue or code settles it. Otherwise bring the user one question with your recommendation. Write the answer into the issue or a new brief, then resume the same worker.
- **Failed:** read the cause. Retry once with a corrected brief. If it fails again for the same reason, stop that unit and report it.
- **Scope grew into a second unit:** stop it before it publishes and split again.

Stop launching when the next unit depends on a failed one or on an open decision.

## 7. Review adversarially

A worker's report is a claim. Check the actual branch, diff and check output against the unit's outcome.

Then run the [review loop](references/review-loop.md) for each code unit. Reviewers that did not write the code try to refute it, you judge their findings, and the worker that wrote it fixes the valid ones. The change's risk sets the number of reviewers, from none to three. After two rounds without converging, the user decides.

A draft PR may already be open during the review. Do not call it ready until the review covers its current head.

## 8. Deliver and follow

Each code unit is delivered with [create-pr](../create-pr/SKILL.md) as a draft PR. The worker opens it when its brief authorizes that and it can. Otherwise you do, from its branch.

Exactly one agent follows each PR with [babysit-pr](../babysit-pr/SKILL.md). By default it is you, because a worker may end before the checks do. In a cloud harness that stays alive, the worker follows its own PR and the brief says so. Changes requested on an open PR go through the same [review loop](references/review-loop.md#5-changes-after-the-pr-is-open), with one writer per branch.

Sequential PRs are followed as one stack by a single agent, normally you, with [babysit-pr](../babysit-pr/SKILL.md#follow-a-stack). Keep following until the last one merges, even when the next step is the user merging the first. Before launching a unit that waited for a base, check that the base merged and start from its updated target.

Finish with the table: what is done and verified, what is waiting and on whom, and what failed. Marking PRs ready and merging stay with the user. Remove only checkouts you created with Git, after confirming they hold no unpublished work. Tasks in T3, WorktreeManager or Compose stay until the user asks to remove them.
