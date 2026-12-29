---
name: reduce-pr-risk
description: Find out why a PR is risky and propose the cheapest changes that lower that risk without over-engineering. Starts from the risk engine's own reasons when the repository has one, and estimates them otherwise. Use when the user asks how to lower a PR's risk level, make it pass AI-only review, or what to change before opening it or after a high risk verdict.
---

# Reduce PR risk

Explain what makes a pull request risky and what would make it less risky. The output is advice: edit code, push, or update the PR or issue only when the user asks.

## 1. Get the reasons

Identify the PR from the user's link, number, or the current branch. Read its description, its full diff against the real base, and the linked issue, which says what was asked for.

- **The repository has a risk engine and it scored the current head:** use its reasons. For repositories owned by `fintoc-com`, follow [Dexter's risk detail](references/fintoc.md).
- **There is no verdict yet, or it cannot be read:** estimate with the questions below. Say that this is your own reading and why the verdict is missing. Never present an estimate as the engine's answer.

Check each reason against the code before proposing anything. If the engine misread the change, say so with `file:line`: the fix may be a clearer description.

Questions for an estimate. Answer them for the effect this change introduces, not for how sensitive the area sounds:

1. **Reach:** who is affected by a plausible worst failure? Money, permissions, personal data, public contracts and availability weigh most.
2. **Way back:** does a revert or a flag restore everything, or is there data to repair or an effect that cannot be undone?
3. **Detection:** would a test, an exception or an alert show the failure, or would it produce wrong values that look valid?
4. **Scope:** is it one unit with few consumers, or several areas and shared contracts?
5. **Review effort:** is it a known pattern, or does it need domain knowledge, concurrency or numeric reasoning?
6. **History:** does `git log` show repeated reverts or production fixes in these files?

## 2. Propose changes

Work only on the reasons that raise the level. Prefer them in this order:

1. **Missing evidence:** a test that fails without the change, or a description that explains the mechanism and how to go back. Claim only what the diff supports.
2. **Unrelated or mechanical changes:** move them to their own PR.
3. **An effect that cannot be undone:** make it reversible, or put it behind a flag that is off and checked in the code.
4. **A sequence of PRs:** only when each one can reach production alone and still makes sense to its reviewer. If `split-by-risk` is available, hand the split to it. Otherwise list the PRs in merge order: preparation without behavior change, new logic turned off, then the sensitive part with tests of the enabled flow.

For each proposal give the concrete change with its files, the reason it addresses, whether you expect the level to drop, and its cost. The engine decides the final level, so state expectations, not promises.

Say plainly when the risk is inherent. A change that moves money or grants access can stay high after every improvement. Keep that part small and well tested, and send it to a human. Do not propose a split, flag or guard whose only purpose is a lower score, and do not hide a sensitive change by separating it from the PR that activates it.

## 3. Report

Write in the user's language. Lead with the recommendation, then the level and where it came from, the reasons that raise it with their files, the proposals ordered by benefit for their cost, and anything you could not read. Skip the reasons that are already low.
