---
name: plan-project
description: Plan work like a staff engineer, at two sizes — a single change or PR (design the approach, pick the pattern, slice into reviewable PRs) or a whole project (ERD/design doc with risk-ordered milestones). Use when Adolfo is about to start coding something non-trivial, wants to plan his own PR or development, is starting a new project, writing a design doc/ERD, breaking down an epic, or asks to plan, scope, or estimate work.
---

# Plan like a staff engineer

Turn a fuzzy problem into a plan a senior team would approve. The plan is a communication and de-risking tool, not paperwork — its value is in the thinking it forces and the review it enables (Gergely Orosz: the point of an RFC is the conversation, not the document).

## Pick the mode first

**Mode CAMBIO** — one feature or fix, days not weeks, no formal review needed. This is the default when Adolfo is about to code something himself. Run: Phase 1 (compressed to a few sentences), Phase 2, Phase 3, Phase 4, then **Slicing into reviewable PRs**. No document — the output is a short plan in chat plus the PR slices. Cheap, but do not skip Phase 2: reading the code before designing is where the junior/senior gap shows up.

**Mode PROYECTO** — multi-week, touches several repos or teams, needs an ERD and sync review. Run all phases in order.

If it's unclear which one, ask in one line. When in doubt run CAMBIO and escalate: discovering in Phase 2 that the change touches three repos is itself the signal to switch to PROYECTO.

Either way: **do not skip to solutions**, and apply the always-on rules in `~/.claude/rules/code-design-and-clarity.md` — this skill plans the work, that file governs how the code comes out.

## Phase 1 — Understand the problem (before any solution)

Work backwards from the user (Amazon). Before proposing anything, be able to answer:

- **What problem, for whom?** A solution statement ("we need a new service") is not a problem statement. Ask why until you reach a user or business outcome.
- **What does success look like?** A measurable outcome (metric, SLA, cost, revenue), not "it's shipped".
- **Why now?** What breaks or is lost if we do nothing for 6 months? This calibrates the appetite.
- **What's the appetite?** (Shape Up) Fixed time, variable scope: "this is worth 2 weeks" is a scoping tool, not an estimate. If the ideal solution doesn't fit the appetite, shrink the solution, not the quality.
- **Hard constraints?** Deadlines, compliance, dependencies on other teams, API contracts that can't break.

If any of these are unknown, ask Adolfo — briefly, all at once. Don't invent answers.

## Phase 2 — Study the terrain

Read the actual code before designing. Specifically look for:

- **Prior art to reuse.** An existing flow, service, or pattern that already does 80% of this. Extending a proven path beats a new abstraction (this is also the team's own review convention).
- **What the current system actually does** — not what people say it does. Trace the real flow.
- **Who else touches this.** Other teams, cron jobs, webhooks, consumers of the data you'll change.

## Phase 3 — Scope: goals and explicit non-goals

- Write **goals** as outcomes, and **non-goals** explicitly. Non-goals are the highest-leverage section of a design doc — they prevent scope creep and pre-answer "but what about X?" in review.
- Find the **earliest useful slice**: the smallest version that a real user can use end-to-end (walking skeleton / tracer bullet, *The Pragmatic Programmer*). "Useful" beats "complete".
- Name the **rabbit holes and no-gos** (Shape Up): parts that look small but can eat a week, and tempting extensions you're deliberately not doing.

## Phase 4 — Design with real alternatives

- Present **at least two genuinely viable options**, not one option and a straw man. For each: how it works, what it costs, what it forecloses.
- **At CAMBIO scale the alternatives are small and concrete:** extend the existing flow vs add a new command; a method on the model that owns the data vs a new service; reuse the running job vs enqueue a new one; a column vs a new table. Still name two and say which wins and why — a single option is a decision that hasn't been examined. Name the pattern only if the second real case already exists; otherwise write the plain version.
- Pick one and say why. Bias toward:
  - **The simplest design that works.** Complexity is a cost you pay every day after shipping.
  - **Boring technology** (Dan McKinley): innovation tokens are scarce; spend them on the product, not the stack.
  - **Reversibility** (Bezos' two-way doors): prefer decisions that are cheap to undo; reserve heavyweight process for the one-way doors, and label which is which.
- Cover cross-cutting concerns where relevant: security, data privacy, observability, performance at 10x current load, multi-country behavior.

## Phase 5 — Order milestones by risk, not convenience

- Identify the **riskiest assumption** — the thing that, if false, kills or reshapes the project (an integration that may not work, a query that may not scale, a product bet). Attack it **first**, with a spike or prototype if needed. Risk-first, not easy-first: easy-first feels productive and discovers the fatal problem in week 5.
- Every milestone must be **shippable or at least demoable** — something that works end-to-end, however thin. "Phase 1: build the models" is not a milestone; nothing is proven until the pieces meet.
- No big-bang cutovers. For migrations use **expand → migrate → contract** (Will Larson: derisk, enable, finish): new path behind a flag, dual-write/backfill, verify parity, then remove the old path.

## Phase 6 — Plan the rollout, not just the build

The project isn't the code; it's the change landing safely in production:

- Feature flag / gradual rollout / per-organization enablement.
- Data migration and backfill plan, and whether it's replay-safe (idempotent).
- Monitoring: which metric or alert tells us it works — and which tells us it doesn't.
- **Rollback plan**: concretely, what do we do if it misbehaves at 2am? If the answer is "complicated", the design needs work.
- Fintech-specific: money amounts, idempotency under retries, concurrent state transitions — a correctness bug here is an incident, not a bug.

## Phase 7 — Pre-mortem, then break down

- **Pre-mortem** (Gary Klein): "It's three months from now and this project failed — why?" List the top 3 causes and add a mitigation for each to the plan.
- Break milestones into tasks of **≤ 2–3 days each**. A task that can't be split that small is hiding an unknown — make the unknown an explicit, time-boxed spike task instead of padding the estimate.
- Mark dependencies and what can go in parallel. Estimates should include review, QA, and rollout time, not just coding — those routinely double the calendar time.

## Slicing into reviewable PRs

The unit a reviewer actually judges is the PR, not the milestone. Both modes end here.

- **One idea per PR.** A refactor and a behavior change in the same PR forces the reviewer to diff two things at once — split them, refactor first.
- **Each PR merges on its own** and leaves main working. If PR 2 is never merged, PR 1 must still be correct and harmless (dead-but-unreachable code behind a flag is fine; a half-migrated table is not).
- **Self-consistent:** a PR never references a prop, method, column, or endpoint that a later PR introduces.
- **Small enough to review well** — roughly a few hundred lines of real change. If it can't be that small, say why in the description, or find a seam: schema first, then behavior, then the surface that exposes it.
- **Order:** schema/migration → domain logic + its tests → API or UI surface → flag flip / rollout. Backfills go in their own PR.
- For a stack of dependent PRs, hand off to `/git:merge-pr-stack` at merge time; the rebase cascade after each squash-merge is not optional.
- Say for each slice what its PR description will claim it does — if that sentence needs an "and", the slice is two PRs.

Then, before pushing each one: `pre-push-review` for the team's design conventions, `/fin-review` for bugs. Both read the diff, so run them on a clean, complete slice.

## Phase 8 — Write the doc (PROYECTO only)

Short beats complete: 1–2 pages that get read beat 10 that don't. Write it in **Spanish** (follow the global writing rules).

For Fintoc work the document is an **ERD in Notion**, and its official template is the authority on sections. Read it from the installed `erd-review` plugin — the version directory changes on update, so glob for it:

```bash
ls ~/.claude/plugins/cache/fin-claude-plugins/erd-review/*/skills/erd-review/references/erd-template.md
```

Follow that template, including which sections are mandatory (📌) and which reviewers the impact requires. Don't invent a parallel format. When the draft is ready, review it with `/erd-review` before sending it to the sync.

Outside Fintoc (or for a quick internal write-up), this shape covers the same thinking:

```
# <Nombre del proyecto>

## Contexto y problema
## Objetivos            (medibles)
## No-objetivos
## Propuesta            (con diagrama si ayuda)
## Alternativas consideradas   (y por qué no)
## Hitos                (cada uno demostrable, ordenados por riesgo)
## Riesgos y mitigaciones      (incluye el pre-mortem)
## Rollout y reversibilidad
## Preguntas abiertas
```

Drop sections that are genuinely empty. "Preguntas abiertas" is a feature, not a weakness — flagging what you don't know is what makes the review useful.

## Phase 9 — Teach while delivering

After presenting the plan, add a short **"Judgment calls"** note for Adolfo: the 2–3 decisions in this plan where a less experienced plan would have gone differently, and which principle drove each (e.g. "milestone 1 attacks the bank-API risk before any UI — risk-first ordering"). The goal is that he internalizes the principles, not just receives the plan.
