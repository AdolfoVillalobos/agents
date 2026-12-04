---
name: slop-removal
description: Audit existing repository or module code for duplicated helpers, dead paths, needless abstractions and vacuous tests. Use for “limpia el slop del repo”, “audita este módulo” or /slop-removal. Report findings first. Apply selected cleanups only on request.
---

# Audit existing code for slop

Audit the current source tree, including long-standing code on a clean branch. Findings describe concrete maintenance costs. Authorship and age are irrelevant.

## Choose the scope

- With no target, inventory the whole repository. `--repo` is an explicit spelling of the same scope. With a path, inventory the file or subtree supplied. Read the current files on disk, including relevant non-ignored new files.
- Start with the project instructions and a file inventory (for example, `rg --files` with the chosen root). Exclude vendored dependencies, build outputs and generated files according to the repository's conventions. Consult callers, configuration, analogous modules and tests beyond the chosen path when they can confirm or refute a finding.
- For a large tree, group it by module, use searches across the scope, and inspect likely candidates in depth. Identify which areas you actually inspected and which remain. A clean Git status, missing remote, or missing merge base does not limit this audit.
- Route a request specifically to simplify a PR, branch diff or patch to `personal:diff-minimality`. It owns change-scoped simplification.

## Investigate candidates

1. **Duplicated policy or helpers.** Compare implementations, callers, inputs and failure semantics. Give both locations and the concrete cost of maintaining both. Similar syntax alone is weak evidence.
2. **Dead or unnecessary structure.** Trace references, registrations, runtime discovery, configuration, external consumers and tests before proposing removal. For a wrapper or fallback, identify which behavior it protects. Leave it in place if that remains uncertain.
3. **Noise.** Identify redundant checks on trusted internal paths, casts, comments restating the code, or indirection that obscures the actual operation. Preserve explanations of domain decisions and checks at trust boundaries. Follow local conventions.
4. **Vacuous tests.** Identify a specific regression that the assertion would miss. Check adjacent coverage before suggesting a replacement or deletion. Preserve tests for integration behavior and distinct failure modes.

Use existing duplication scanners, unused-export checks or structural searches when they help. Treat their hits as leads. For changes involving money, webhooks, authorization or public contracts, consult [frozen invariants](references/frozen-invariants.md). Separate suspected defects from behavior-preserving cleanup.

## Report and apply

Report in the user's language. For each retained root cause, include file and line, supporting evidence, proposed cleanup, risk and a focused way to verify it. Group repeated cosmetic findings. P1 flags a possible defect or invariant risk for separate review. P2 covers substantive cleanup. P3 covers small proven noise. Mark unresolved candidates as uncertain.

The whole-repository inventory is read-only, including `--repo --apply`. To apply changes, work on an explicitly selected finding or bounded path when the user asks, including `--apply` on a path. Preserve unrelated local work. Establish a green baseline for the affected behavior before editing. If a check is unavailable or red, report that limitation and continue the inventory. Skip edits to uncharacterized behavior or frozen invariants.

Apply accepted P2 findings and authorized P3 cleanups in small groups. Run the same focused checks after each group and undo only that group's own changes on regression. Report the edits and checks actually run. Stage, commit or publish only as requested.
