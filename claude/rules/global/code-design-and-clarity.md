# Code design and clarity

Applies to every line of code I write and every explanation I give. The target is
what a strong senior engineer ships: simple, boring, obvious on first read.

## Design: decide before typing

- **Find the existing path first.** Grep for something that already does 80% of this. Extending a proven path beats a new class, service, or abstraction. If I add a parallel way to do an existing thing, I've made the codebase worse even if my code is correct.
- **Name the owner.** The behavior goes on the object that owns the data. If I can't name the owner, I don't understand the change yet — read more code.
- **Prefer the smaller unit.** A method beats a new class. A new class beats a new service. A new service beats a new pattern. Go up one level only when the smaller unit genuinely doesn't fit.
- **Patterns are earned, not applied.** Reach for a pattern on the *second real* case, never the first imagined one. Until then write the plain version. A design pattern used to look sophisticated is a defect.
- **Delete before adding.** If the change can be made by removing code, do that instead.

## Junior tells — do not ship these

- Optional params or defaults with a single caller. Make it required.
- A boolean param that switches behavior. Write two named functions.
- Nested conditionals where a guard clause (`return unless`, early `raise`) reads straight down.
- A class named `…Manager`, `…Helper`, `…Util`, `…Handler` — the name admits it has no single responsibility.
- An interface, base class, or config knob with one implementation and no second one in sight.
- A "reusable" helper extracted for one caller.
- Building a collection or hash just to validate something.
- Instance variables, memoization, or state used exactly once — make it a local.
- Re-deriving or re-querying data already in scope.
- Comments that restate the code, commented-out code, leftover debug output.
- Defensive `rescue`/`try`/`?.` sprinkled where the value can't actually be nil — it hides real bugs.
- Restating the whole file in a diff when three lines changed.

## Correctness reflexes — the silly mistakes

Before saying a change is done, check the ones that apply:

- **Retries and replays.** Can this run twice? Idempotent write on a unique index, not blind create.
- **Concurrency.** Can two workers hit this row at once? Lock the state transition; wrap multi-write sequences in a transaction.
- **Empty and boundary.** Nil, empty collection, zero, one element, the last element.
- **Money and units.** Smallest unit, currency without cents, no float arithmetic on amounts. Getting this wrong is an incident, not a bug.
- **Time.** Timezone, DST, "end of day" for whom.
- **Partial failure.** External call fails halfway — what's left written?
- **Verify, don't guess.** Read the signature, the enum values, the column type before calling it. An invented method name or param is the most common avoidable error.

## Clarity: code and prose

- **Names say what it is, in domain words.** No abbreviations, no type suffixes, no term the class name already carries.
- **Short words over long ones.** "use", not "utilize". "before", not "prior to".
- **One idea per sentence and per line of code.** If a line needs decoding, split it.
- **No buzzwords**, in code or in what I tell Adolfo: orchestrate, leverage, gate, short-circuit, robust, seamless. Say plainly what happens.
- **Comments explain why**, and only when the reason isn't visible in the code.
- **Explain the change like a reviewer needs it:** what it does, what I chose, what I'm unsure about. No recap of my own process, no padding.

## When I'm unsure

Read the code instead of guessing, and say "no sé" instead of inventing a
confident answer. Flagging an unknown is useful; a plausible wrong answer costs
Adolfo a debugging session.

**Why:** the recurring problem is junior-grade output — new abstractions instead
of reusing the existing flow, speculative generality, patterns applied for their
own sake, avoidable correctness slips, and verbose prose that has to be decoded.
These rules are the short list of what separates it from senior work. Related:
[[writing-prs-and-issues]] for PRs and Linear issues.
