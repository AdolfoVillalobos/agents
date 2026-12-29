# fintoc-rails — Ruby review conventions

Imported into `fintoc-rails/CLAUDE.local.md`, so it loads only in that repo.
RuboCop + `srb tc` enforce style/typing/migration-safety via a PostToolUse hook —
these are the rules a **human reviewer** flags.

## Structure & reuse
- Reuse the existing service/job/model flow. Do NOT add a new command/abstraction when a path already does the job. [#14411]
- Put logic on the object that owns the data: per-organization logic → `Organization`/its caller, not a Plans/product service. Custom errors → the engine's `errors.rb`. [#14066, #12411]
- Namespace a command where it belongs (e.g. `Chargebacks::`, not `CardIntents::`). [#14443]
- Commands: inherit `Command`, implement `execute`, call `.new(args).run` (never `.for()`). Set state in `initialize` — no memoization.
- Don't prefix a method with a term the class name already carries (`available_for_country?`, not `process_available?` in a `…ProcessService`). [#14389]

## Correctness
- Idempotent writes on uniquely-indexed rows: `find_or_create_by!`, never `create!`, when replay/retry/concurrency can reach the code. [#14411]
- Guard-clause early returns for inputs the downstream flow can't handle yet (`raise ArgumentError`/`return unless`), over nested conditionals or building maps/lists to validate. [#14443]
- Wrap every concurrent AASM transition in `with_lock`; pass `requires_new_transaction: false`.
- Country/business rules fail in business logic with a descriptive message, not in contract validation. Use `:unprocessable_entity` for business-rule violations; `:forbidden` is for permissions. [#13130]

## Jobs
- Take keyword args with a `sig` and load the records first. Transition inside `with_lock`, then `return unless transitioned` before any side effect.
- Pick the queue for per-record payments jobs at the call site: `.set(queue: Payments::Queue.for(record))`.

## Idioms
- `.blank?` already covers `nil`; prefer `a.presence || b`.
- Extract magic values to constants or `initialize`; interpolate enum values into SQL rather than hardcoding literals. [#11716, #14155]
- `find_by`, not `.where(...).first`. `Model.sum(:col)`, not `Model.sum(&:col)`. Batch + join in bulk ops/data migrations — no N+1.
- No instance variables used once — make them locals.
- Remove leftover AI/Codex output and dead lines. No comments unless explaining a genuinely non-obvious choice. [#13147, #10633]

## Money / multi-country
- `amount_cents` is the smallest unit. CLP has NO cents (`7005` = 7005 CLP); MXN/USD do (`7005` = 70.05). Getting this wrong charges 100x.
- Guard country branches with `cl_payment?` / `mx_payment?`.
- Consumer comms (email/SMS/push to payer) respect whitelabel — early return if `suppress_receipt_email?`. Internal/ops comms exempt.

## Specs
- `let_it_be` for records you don't mutate; `let!` only when the test mutates. Never create records inside `it`.
- One `def perform`; override only the `let` that changes per context — don't reconstruct the call.
- Merge `it` blocks that exercise the same action (integration setup is expensive). Assert "called once" and "called with X" as separate matchers.
- Stub `BATCH_SIZE` with a small value (e.g. 2) instead of creating many rows. [#14155]
- Test the error message and the precondition, not just the happy path. [#14066]
- `build_stubbed` over `build` when not touching the DB; test all 3 factory strategies. Use the shared hashid example: `it_behaves_like "model with hashid", :factory, "prefix_"`.
- shoulda-matchers for validations. Engine model specs live in the engine's spec dir. No `allow_any_instance_of` — stub the concrete object. `expect { perform }.to raise_error(...)`, never `rescue nil`.
- Don't `validates presence` of a hashid (HashidGenerator + not-null column make it redundant).
