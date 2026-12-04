# Review behavior end to end

Find reachable failures introduced by the selected change. Prefer one demonstrated bug over a list of hypothetical weaknesses.

First read the [shared review protocol](review-protocol.md). It defines scope selection, evidence, severity, and reporting for this pass. Resolve that path relative to this document, not the repository being reviewed.

## Trace before reporting

For each affected flow, follow the entry point through callers, services, persistence, and external effects. Build a compact map of the boundaries that actually exist: authentication and authorization, state writes, idempotency/replay, external I/O, failure handling, and observability. Account for each changed file, including tests and configuration; mark unrelated bug classes inapplicable rather than manufacturing checks.

Check reachable failure scenarios:

- Incorrect state transitions, empty or boundary inputs, lost updates, and incompatible return/error contracts.
- Partial success, effects that survive a failed transaction, retries that repeat a non-idempotent action, and concurrent check-then-act sequences. Concurrent writers include other browser tabs, devices, and processes sharing the same storage, not only server workers. Look for existing transactions, unique constraints, locks, and downstream deduplication before reporting a gap.
- Failure of each write or side effect the diff adds. Follow the failure result (an ignored `false`, a quota or permission error, a rejected promise) to what the user sees next. When the code reads its state back from that store, a failed write can leave the interface stuck or repeat the same action.
- State whose lifetime or scope the change extends: persisted across reloads, or shared across components, tabs, or users. Find every existing reader and every flow that relied on the old reset or default (search, filters, deep links, defaults for new items), and check each with a remembered non-default value.
- Time zones, date boundaries, ordering, and serialization when the changed behavior depends on them.
- Cross-user or cross-tenant access, injection, secrets in logs, or attacker-controlled external requests. Show the input-to-impact path. Missing validation, rate limiting, or a security mechanism alone is not a vulnerability; a concrete introduced exploit remains in scope.
- Swallowed failures or lost correlation that make a reachable incident undetectable or unrecoverable. State the operational consequence rather than requesting a metric by default.

When the flow handles payments or ledgers, read the [payment invariants](payment-invariants.md). Derive the actual money representation and guarantees from this repository.

## Verify the suspected failure

Find the repository's documented test commands and run the smallest relevant checks when the environment permits. Trace what their assertions prove: can the test still pass when the claimed invariant is broken? Check whether mocks remove the failing boundary or assertions mirror the new implementation. Report a coverage gap only with the distinct failure it leaves undetected; do not request test counts or duplicate existing coverage.

Use a focused reproduction when it can distinguish the bug from its strongest counterargument. Keep experimental files in a disposable location and use local fixtures or sandbox services. Review does not authorize production writes, real charges, or sending notifications. If a check cannot run, record why and use code evidence where sufficient; do not claim executed behavior.

For each blocker or major finding, supply numbered reproduction steps with expected versus actual behavior, or a precise code-only trace that establishes the failure. Passing tests and confidence scores do not replace that explanation.

## Review a fix as new code

When the diff answers an earlier review finding, confirm the finding is closed, then run the whole checklist above on the fix itself. A fix for a race often moves the source of truth (memory to storage, cache to database) or reorders reads and writes; check the new source's failure, staleness, and concurrency paths. Report a failure the fix introduces as a finding of this pass, even when the original finding is resolved.

## Deliver the QA pass

Use the shared report format and add a short **Flujos recorridos** section containing the actual flow map. Separate executed checks from code tracing, including important paths not exercised.

Report only by default. If the user explicitly requests fixes (including `--fix`), first establish the failure, then make the smallest correction and rerun the relevant check. Preserve unrelated work and report the final diff separately from the original findings; this does not authorize committing or publishing.
