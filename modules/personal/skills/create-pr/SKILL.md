---
name: create-pr
description: Open a pull request with a concise review format — draft, self-assigned, Spanish title and body by default, an issue ID prefix, the issue tracker's suggested branch when available, and a body under 180 words that opens with easy-to-read context and signposts the diff instead of summarizing it. Use when the user asks to create/open/raise a PR, says "PR this", "abre un PR", "subamos el PR", or runs `/create-pr`.
---

# Create PR

For a reading guide requested alongside a draft, use [prepare-for-human-review](../prepare-for-human-review/SKILL.md) for the guide. Keep the draft's title and body in the format below.

Treat any arguments the user passed as extra context about the change, and use them to enrich the body. They never replace reading the diff.

PR descriptions and commit messages must contain only relevant change information, with no acknowledgments or attribution to an LLM provider, model, or coding agent. Omit generated-by footers, promotional signatures, and AI `Co-authored-by` trailers, including those copied from templates or added by default tooling. Preserve genuine human authorship trailers.

## Git context

Inspect Git status, the current branch, and any existing PR before changing branches. Default base branch is `main`; use a different one when the user names it or an existing/stacked PR has a verified different base.

```sh
git branch --show-current
git diff {base}...HEAD      # current changes
git log {base}..HEAD --oneline    # recent commits on this branch
```

## Issue and branch

1. **Resolve the issue.** Use the issue supplied by the user or extract its ID from the current branch and uppercase it. Resolve conflicting IDs before proceeding. If neither is available, ask for the ID or use the issue-tracker integration to find/create the intended issue.
2. **Read the issue and its suggested branch.** Fetch the issue context and the exact suggested Git branch name through the available integration. Use that returned name whenever possible; do not invent a translation or reconstruct it from the title. For Linear conventions, read [references/fintoc.md](references/fintoc.md#linear-y-ramas).
3. **Choose the branch without losing work.** For new work, create the suggested branch if it is free. For local unpublished work, use that name when the workspace allows renaming. Preserve an existing PR's head or a branch whose name is fixed by the user/workspace; identify that exception and associate the issue through the PR title. Check local and remote branches before selecting a name; an existing branch is reusable only when it belongs to this same work. Preserve local changes and obey existing restrictions on branch operations.
4. **Support several PRs for one issue.** If the suggested branch already belongs to another PR or completed work, create a distinct branch by appending a short scope suffix to the suggested name, keeping the same issue ID. Link the additional PR to that same issue; do not create a duplicate issue just because it has several PRs. A request to update an existing PR keeps its branch.
5. **Handle unavailable integration explicitly.** If the suggested name cannot be retrieved, use one supplied by the user or retain the current branch and put the known issue ID in the PR title. State that the suggested name or linkage could not be verified; do not invent either.

Resolve the issue and branch before making the planned commits.

## One PR, one logical unit

A PR solves one part of the problem. Decide this from what the change does, not from its line count.

Say what the PR does in one sentence. It holds more than one unit when any of these is true:

- The sentence joins purposes: "adds X and also fixes Y".
- One part could merge, be reverted, or be rejected without the other.
- A refactor or migration prepares a behavior change, and each can be reviewed on its own.
- Reviewers need different context or judgment for different parts.

Then propose two or more sequential PRs. For each one give what it solves, what it depends on, and why the system still works if the next one never merges. Usual order: preparation without behavior change, the core behavior, the places that use it, removal of what it replaces. PRs that do not depend on each other start from the same base instead of a stack.

Keep it as one PR when the parts only make sense together: a behavior and its tests, a contract and the only caller that proves it, or a mechanical change repeated across many files. Do not split by layer or by file. A piece that does nothing alone and cannot be judged alone is not a unit.

Size is only a hint. A large diff is a reason to run this test again, never a reason to split by itself.

## Commits

The commits tell the reviewer a story: read in order, each one prepares the next, and together they lead from the problem to the solution. The sequence explains the final solution, not the chronology of attempts.

1. **Check the unit first.** Apply [One PR, one logical unit](#one-pr-one-logical-unit). If the branch holds more than one, propose the split and wait for the user's choice before creating anything.
2. **Plan the story before committing.** Write the commit titles in order. A useful order is preparation that changes no behavior, then the core of the change, then the places that use it, then removal of what it replaces. Skip the steps that do not apply. Someone reading only the titles should understand how the solution is built.
3. **Group by purpose, not by file or layer.** Keep a behavior change and its tests together. Separate preparation or refactoring only when it makes the following change easier to understand.
4. **Make each commit coherent on its own.** Give it one main intention. It must be understandable without reading later commits, and relevant checks must pass at each step. A small change may need only one commit.
5. **Let the idea set the size.** Divide a commit when it needs two explanations, not when it reaches a line count. Keep a long commit whole when it is one idea, such as a mechanical rename.
6. **Explain intent in the message.** The title states what the commit achieves. Use the body when needed to explain why it is necessary or a decision the diff cannot explain. Replace vague titles such as `fix`, `updates`, or `address feedback` with the concrete outcome.
7. **Reorganize a branch that does not tell the story.** A branch often arrives with all the work in one commit. Before publishing, divide it by purpose, fold corrections into the commit they correct, and remove changes later undone. Preserve commits that already read well, and unrelated work. Keep a reference to the original head and confirm that `git diff {original-head} HEAD` is empty. If the branch is already pushed, ask the user before rewriting it.
8. **Read the result as the reviewer will.** Go through the titles in order, then each diff, before showing the list to the user.

For a concrete sequence, read the [commit narrative example](references/fintoc.md#ejemplo-de-narrativa-de-commits). Use it as an illustration, not a required number of commits or a fixed layer order.

## Pull request

Use the available pull-request integration. Create the PR as a draft and assign the authenticated user. Write the PR title and description IN SPANISH BY DEFAULT, including section headings, regardless of the conversation, branch, commit, or template language. Apply an explicit language override only to the part the user names. A request for the whole PR in another language applies to both title and body. Keep issue IDs, code identifiers, commands, and product names unchanged.

**Before creating the PR:** show the user the proposed title and body, together with the commit list. State the logical unit in one sentence, then list the commits in order by title. Then ask:

1. **Ok** — proceed with creation
2. **Shorter** — cut it down further
3. **Missing something** — a section needs more detail
4. **Reorganize commits** — change how they are divided or ordered

Only create the PR after the user selects "Ok".

**Delegated mode:** when the user already approved opening this draft PR as part of a delegated batch, do not ask again. This covers the worker whose brief says so and the orchestrator that opens the PR for it. Create it within the approved unit and return the title, body and commit list with the URL. If the work holds more than one logical unit, stop and return the proposed split instead, unless the brief records that the user chose to keep them together.

### Title

Brief, starts with the issue ID in brackets, and names the action and affected object or concrete effect in Spanish by default. Omit vague introductions and merge-bot prefixes.

### Body

Read the PR template at `.github/pull_request_template.md` for the section structure. Preserve its structure and translate headings into Spanish unless the user explicitly requests another body language.

Prefer first-person singular from the PR author's perspective when describing changes or checks supported by the diff and session evidence, such as "Agregué", "Corregí", or "Verifiqué". Omit an unnecessary "yo". Keep problem statements and system behavior impersonal when that reads more naturally. Do not invent personal observations, manual testing, or shared authorship to force first person.

Use plain punctuation in PR titles and descriptions. Do not use semicolons (`;`), double hyphens (`--`), or em/en dashes as prose separators. Prefer short sentences with periods or commas, and use a colon only when needed. Preserve literal code, identifiers, command flags such as `--dry-run`, URLs, and Markdown syntax. This rule changes prose punctuation, not technical syntax.

Keep issue references exclusively in the PR title and branch. The description must contain no Linear/issue-tracker URLs or issue IDs, whether linked, plain text, parenthetical, or hidden in Markdown link definitions. If copied context ends with an issue reference in parentheses, remove that entire reference and the empty parentheses; retain only the explanation of the problem. Apply this to every section, including Contexto, even when the reference comes from the issue or PR template.

The body is a signpost, not a summary: it tells the reviewer what to expect and then gets out of the way. **The diff carries the detail.** Assume the reviewer has no project context, but trust them to read code. Explain why the change exists, not how the code works.

**Length budget: the whole body is at most 180 words, with Contexto at most 100.** These are ceilings, not quotas. Count before showing it to the user. If it is over, cut the other sections first, then background the reader does not need. Never compress Contexto into dense sentences to save words. Do not automatically post extra comments to fit the budget.

**Per section:**

- **Contexto** — two or three short paragraphs of one to three sentences each, separated by blank lines, in this order:
  1. **General context.** The project this PR belongs to, or the general problem: what is being built or how the system works today, and for whom.
  2. **Particular problem.** What is missing or fails, and its consequence. This is the part this PR solves.
  3. **What we want to do and why.** The approach in one idea and the reason for choosing it. Leave the list of concrete changes to the next section.

  Join two of these when the change is small. Write for a teammate outside the project who reads it once: one idea per sentence, everyday words, and any domain term explained on first use. Name code identifiers here only when the problem cannot be understood without them. Take the project and the justification from the issue, its parent project, the user, or the session. If they are missing, ask the user instead of inventing them. Leave out the history of attempts.
- **¿Qué hay de nuevo?** — usually 1-3 `- [x]` items, up to 5 only for distinct changes, **one line each, 15 words max**. State one concrete change or effect per item, naming a code identifier only when it helps locate the change. One useful bullet is enough for a small fix. Never justify the change inside the item, never wrap onto continuation lines.
- **Pruebas** — focus on the big picture: the user flow, business behavior, or important risk that was validated, and its outcome. In one or two lines, explain what confidence the verification adds, whether manual or automated. Omit test counts, test-file/case inventories, and routine results such as Sorbet, rubyfmt, lint, or "unit tests pass": the diff and CI already expose those details. Include only information that helps the reviewer assess the change; omit the section when it adds nothing. Ground every claim in checks actually performed and state a material validation gap when it affects confidence. This rule governs the PR description; still run the checks required for the change.
- **Consideraciones** — only what changes what the reviewer must do or know: stacked PR base, frontend coordination required, a non-obvious tradeoff, a scope limit, a concrete uncertainty to review, or a backwards-incompatible change. For preparatory work, say what this PR enables and what remains for the next one in a single sentence. Max 2 one-liners. If there's nothing, write `NA` or drop the section.
- **Reversión** — omit unless rollback is more than reverting the PR (data migration, cutover flip).

**Never include:** internal jargon (milestone names like `M0`/`M1`, codenames, acronyms), file-by-file walkthroughs, or restated code.

Read the [Fintoc writing examples](references/fintoc.md#ejemplos-de-redacción) before drafting. The rules above remain authoritative wherever an example differs from them.

## Verify delivery

Before creating or amending commits, check their messages against the attribution rule above. Before showing the proposed PR text and again before publishing, check title/body language, natural first-person wording, and prose punctuation, then check the complete description against the attribution and issue-reference rules above. Remove any remaining reference and recheck; do not merely turn a Markdown link into a plain issue ID. Associate the PR through its branch, title, or the tracker's PR-linking capability instead. This restriction applies to the PR description, not to the association stored on the issue.

After creation or update, verify the published title, body, base, and head, including language, voice, punctuation, and the body's attribution and issue-reference rules. Check the issue's linked PRs when the integration is available, including for an additional PR on the same issue. Report unverified linkage as unverified; a branch name alone is not proof that the integration completed the association. Return the PR URL.

## Follow the PR

After verifying a newly created PR, give the user its URL and continue with [babysit-pr](../babysit-pr/SKILL.md) on that PR. The finish line is that required checks pass, requested reviews arrive, and every finding is triaged. In `fintoc-com` repositories this includes requesting the draft reviews that skill describes, so mention it when asking for approval of the title and body.

Approval to create the PR covers mechanical fixes pushed to its branch. For a delegated unit it also covers fixes confirmed by the [review loop](../delegate/references/review-loop.md). Keep the PR as a draft. Marking it ready, merging it, or changing the agreed design still needs the user's decision.

Do not leave inline comments on the diff, either when creating the PR or while following it. This includes explanations of your own changes and replies in review threads. Put what the reviewer needs in the description, and report how each finding was resolved to the user in the chat. Post an inline comment only when the user asks for it. The one exception is replying in threads that review bots opened in `fintoc-com` repositories, as [babysit-pr describes](../babysit-pr/references/fintoc-drafts.md#replies-in-bot-threads). Threads from people always go through the user. The top-level comments that request the Fintoc draft reviews are still allowed.

Skip this step when the user asks only to create the PR, when another agent already follows it, or when the brief assigns the follow-up to another agent. Updating the text of an existing PR does not start it.
