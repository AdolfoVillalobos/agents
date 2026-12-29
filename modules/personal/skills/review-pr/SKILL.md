---
name: review-pr
allowed-tools: Bash, Read, Grep, Glob, AskUserQuestion
description: Review a teammate's pull request in any language or stack with senior/staff-engineer judgment — design and product altitude first, then correctness, then maintainability — and draft kind, severity-labeled comments in the team's language. Use when Adolfo asks to review a PR, look at a teammate's change, or wants a second opinion on a review he's writing.
---

# Review a PR like a staff engineer

Review a teammate's PR the way strong reviewers at Google/Stripe do: top-down (right problem → right design → correct code → maintainable code), kind, fast, and calibrated. Draft comments for Adolfo to post — **never post anything without his approval**.

## The standard (memorize this)

From Google's code review guide: **approve once the change definitively improves the overall health of the codebase, even if it isn't perfect.** Both failure modes are real:

- Demanding perfection blocks teammates, breeds resentment, and slows the team for marginal gain.
- Rubber-stamping lets code health decay one "it's fine" at a time.

There is no such thing as perfect code — only better code. Also: **review latency is a team-velocity killer** (Orosz). A good-enough review in two hours beats an exhaustive one in two days; when Adolfo asks for a review, treat it as interrupt-priority work.

## Step 0 — Load the conventions of *this* repo

The review standard is the same in every language; the specifics are not. Before
reading the diff, gather them in this order — each layer beats the ones below it:

1. **The repo's own instructions.** `CLAUDE.md`, `CLAUDE.local.md`, `AGENTS.md`, `CONTRIBUTING.md`, `docs/` at the repo root. These are the team's stated rules and outrank anything in this skill.
2. **The stack's reference file**, if this skill has one for what the repo uses (`references/` next to this file):
   - `ruby-rails.md` — `fintoc-rails`, `pacioli`, `cowry`, `hermes`, `money-juggler`
   - `vue-nuxt-typescript.md` — `dashboard`, `wizard-web`, `payment-links-app`, `customer-portal`, `fintoc-node`
   - No file for this stack (Python SDK, Terraform, Go…)? Review on the general passes below plus what the repo's own conventions and linters say. Do not import habits from another language.
3. **What the code already does.** The dominant pattern in the surrounding files is the convention, whether or not anyone wrote it down. Consistency with it beats what I'd personally prefer.
4. **The linters.** Read the config names only (`.rubocop.yml`, `eslint.config.js`, `pyproject.toml`, `.editorconfig`) to know what is already enforced — never comment on something a linter catches.

Also apply the always-on design rules in
`~/.claude/rules/code-design-and-clarity.md`
— the "junior tells" and "correctness reflexes" lists are review checklists too.

## Step 1 — Context before code

- **Second round?** If Adolfo already reviewed this PR, follow [Later rounds](#later-rounds) instead of starting over.
- `gh pr view <n>` for title, description, and linked Linear issue; read the issue if linked. You are reviewing against **intent** — if you can't tell what the PR is for, that's the first (blocking) comment.
- Check size: a PR mixing a refactor with a behavior change, or too big to review well, deserves a kind "¿se puede partir?" — reviewing it badly helps nobody.

## Step 2 — Altitude pass: should this change exist, like this?

Before reading any diff line by line, answer at the design/product level:

- **Right problem?** Does this actually solve what the issue asks? Does it handle the user's real flow, or only the happy path? What does the user see on failure?
- **Right place?** Does the logic live on the object that owns the data? Is it reusing the existing flow, or adding a parallel abstraction that will drift? (This is the team's most repeated review theme.)
- **Right size of solution?** Over-engineering is a defect, not a virtue: solving problems we don't have yet, speculative generality, a new pattern where a method would do.
- **Product blind spots:** rollout (does this need a flag or gradual enablement?), backward compatibility (existing API consumers, stored data), observability (will we know if it breaks in prod?), and for Fintoc: money units, idempotency under retries, concurrency, multi-country behavior.

**If the design is wrong, stop here.** Raise only the design issue and suggest talking synchronously ("¿lo vemos en una llamada?"). Do not attach 20 nits to a PR that needs a redesign — it wastes both people's time and buries the real issue. Architecture debates don't belong in comment threads.

## Step 3 — Correctness pass: does it work?

Read **beyond the diff** — the bugs live in the interaction between the change and the code that didn't change. Read callers, callees, and surrounding code with Read/Grep; the diff alone is not enough.

Hunt specifically for:

- The other side of a contract: when the PR changes or calls an endpoint, event or job payload, read the code that consumes or serves it, even in another repo. Compare names, response shape and error codes. Tests miss these mismatches when each side mocks the other.
- Sibling PRs: open PRs for the same issue or the same files. Do they handle the same cases the same way?
- Edge cases: nil/empty, zero amounts, duplicated events, out-of-order delivery.
- Concurrency and retries: can two workers hit this at once? Is the write idempotent on a unique index rather than a blind create? Are state transitions locked?
- Error handling: what happens when the external call fails halfway? Is a partial write possible?
- Data migrations: safe on the real table size? Replay-safe? Reversible?
- Security: authorization on new endpoints, injection, secrets, PII in logs.
- Tests: do they test **behavior, not implementation**? Would they fail if the code were broken? Missing tests for exactly the edge cases above are a finding.

Apply the stack-specific traps from the reference file loaded in Step 0 — the
failure modes differ (Rails: N+1, callbacks, migration locks; Vue/Nuxt: SSR vs
client, reactivity, unhandled promise rejections).

### Prove the bugs

A suspicion is not a finding yet. For each one that could block:

- Confirm that this PR causes it, not the base branch.
- Reproduce it with a small throwaway test in a temporary worktree of the PR's head, using the repo's own commands. Run only that test, then delete the test and the worktree. If the environment is not ready, do not set it up.
- Never run code from a fork: it would use Adolfo's credentials.
- If you could not reproduce it, a precise trace through the code can support it. Without either, write it as a `[pregunta]`.

Tell Adolfo how each blocking finding was checked: by test or by reading the code.

## Step 4 — Maintainability pass: can we live with it?

- Will a reader **six months from now** understand this without the PR context? Naming carries most of that weight.
- Consistency with how the codebase already does it beats personal preference — including yours. Style is RuboCop's job, not the reviewer's; don't comment on what a linter should catch.
- Comments should explain *why*, not *what*; leftover debug/AI artifacts and dead code go.
- Simplification opportunities: can this be less code using something that already exists?

## Step 5 — Draft the comments

In the team's language (Spanish at Fintoc), following the global writing rules. Every comment gets a severity prefix so the author knows what's negotiable:

- **`[bloqueante]`** — must change before merge: correctness, security, money, data loss, wrong design. Sparingly and only with a concrete reason.
- **`[sugerencia]`** — would improve it; author decides. Say why.
- **`[nit]`** — minor; explicitly fine to ignore.
- **`[pregunta]`** — genuine question, not a disguised order. If it's an order, use `[bloqueante]` or `[sugerencia]` honestly.
- **`[elogio]`** — call out genuinely good decisions. Reviews teach the whole team what good looks like, not just what's wrong.

Comment craft:

- Comment on the **code, never the author**: "esto puede duplicar el cobro si…", not "duplicaste el cobro".
- **Explain the why** — a reason teaches; a bare instruction just annoys.
- Offer the concrete alternative (a `suggestion` block when it's small).
- Deliver **one complete round**, not a drip of comments across days.
- Don't pile on: if the same issue repeats 8 times, one comment noting "aplica en varios lados" is enough.

## Step 6 — Verdict and delivery

Present to Adolfo:

1. **Verdict** by the standard above: approve / approve with comments / request changes — with a one-line justification.
2. The **draft comments**, grouped by severity, each anchored to `file:line`.
3. **"Judgment calls"** — a short coaching note: the 2–3 most valuable findings and which lens caught each (altitude, correctness-beyond-the-diff, over-engineering…), plus anything a weaker review would have missed or wrongly blocked on. The goal is to sharpen Adolfo's own reviewing, not just this PR.

Wait for approval before posting anything with `gh`.

## Step 7 — Before posting

1. Read the PR's head again. If it moved since the review, check what changed and whether each comment still holds. If any comment changes, show the new text and wait for a new approval.
2. Check every factual claim and line against the code at that head. Tone down whatever says more than the evidence does.
3. Post one review with all the comments, following [the posting guide](../review-comments/references/github-posting.md). Use `COMMENT` unless Adolfo asked to approve or request changes. Return its URL.

## Later rounds

The question is whether the earlier comments were handled.

1. Read Adolfo's earlier threads with their replies, and the commits pushed since that review.
2. Classify each thread as fixed, fixed in another way, postponed with a reason, or unanswered. Check the code: neither a reply that says it is done nor an outdated thread proves it.
3. Review only the new commits for new problems. Do not add nits about code that was already there.
4. Present the verdict, the state of each thread, and any new finding. Wait for approval before replying or resolving.
