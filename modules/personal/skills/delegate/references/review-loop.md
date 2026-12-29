# Review loop

Covers a code unit from the worker's DONE until its PR merges. The orchestrator runs it, chooses the reviewers and judges their findings. It does not replace the reviewers with its own reading.

**Unattended worker:** a worker that follows its own PR, as in Compose, runs this loop itself with read-only reviewers. Because it judges findings about its own code, it returns every dismissal with the evidence. The orchestrator confirms them, or they go in the final report to the user when no orchestrator is waiting.

## 1. Choose the reviews

First check the claim yourself: the branch and head exist, the diff stays inside the unit, and the brief's checks pass on that head. If not, return it to the worker before spending a review.

| Change | Reviewers |
| --- | --- |
| Trivial: wording, or a mechanical change that a tool verifies | None. Your check is enough. |
| Normal | One general [code-review](../../code-review/SKILL.md) |
| Money, stored data, permissions, concurrency, a public contract, or anything hard to undo | Two or three: the general review, plus [QA and regressions](../../code-review/references/review-qa.md) and, when boundaries change, [design](../../code-review/references/review-design.md) |

When in doubt between two rows, take the higher one. Distinct reviews find distinct problems. Several copies of the same one mostly repeat it.

## 2. Launch the reviewers

Reviewers are read-only and did not write the code. Run them in parallel as subagents of this session. When another provider's model is available and the user accepts it, prefer it for one of the reviews of a high-risk change.

Give each one the requirement, the repository, the exact base and head, and its review guide. Leave out the worker's report, your opinion, and the other reviews. In a stack the base is the parent branch. Ask for each finding with its location, a concrete trigger, the consequence and the evidence. "No supported findings" is a valid answer.

## 3. Judge the findings

A finding is a claim too. Check each one against the code and give it one result:

- **Fix:** real and inside the unit.
- **Dismiss:** a specific guard, test or requirement disproves it. Record which one.
- **Separate:** real but outside the unit. Report it to the user, do not grow this PR.
- **Decide:** it challenges the design, the contract or the scope. Bring the user one question with your recommendation.

## 4. Return the fixes

Send all the fixes together to the worker that wrote the code, by continuing its thread, tab or session. If it no longer exists, launch a new one with the original brief, the PR, the current head and the findings to fix. Replace "name to create" with the existing branch. Git does not check out one branch in two worktrees, so reuse the previous worktree, or remove it after confirming that you created it and that it holds no unpublished work.

**One writer per branch.** The worker owns the branch until it returns a commit. While it works, you do not push, rebase or fix there, not even something mechanical. When you hold the branch as the PR's follower, name the head you hand over. The writer fetches first and stops if the remote moved.

After the fix, verify the new head and review again only what changed and whether each finding was resolved. Give the new reviewer the earlier findings and their results, so dismissed ones are not reopened without new evidence.

Stop after two rounds of review and fix. The count starts again for a new event on the open PR. If a finding marked Fix is still open, or each round uncovers a new serious defect, bring it to the user: the unit or its design is probably wrong.

## 5. Changes after the PR is open

The branch and the PR stay the same. Follow the PR with babysit-pr. For delegated units, these routes replace its instructions to apply fixes:

- **Mechanical failure**, such as formatting or a generated file: the follower fixes it. If a worker holds the branch, pass it the failure or wait for its commit.
- **Bug, or a valid review comment:** judge it as in step 3 and return it as in step 4.
- **Design or scope change:** ask the user. A second logical unit becomes its own PR.
- **Base of a stack changed:** once it is fixed, the follower of the stack updates the PRs above it that use what changed. If a worker holds one of those branches, wait for its commit first.

A review covers one head. After a change in behavior, review that change before calling the PR ready. If the change makes the title or description false, update them.
