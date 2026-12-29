---
name: prepare-for-human-review
description: Give a human reviewer a short reading guide to a PR, branch, or local diff. Use for “prepáralo para lectura humana”, “¿por dónde empiezo a leer este diff?” or a reviewer walkthrough.
---

# Prepare for human review

Read the change as someone arriving without the author's conversation. For a PR use its actual base and head, including a stack's parent. For local changes include the requested working tree edits and relevant new files. If the selected diff is empty, say so.

1. Read the diff and any existing title and body. Trace the changed behavior from its entry point to its observable effect. Use the issue or design notes to resolve intent when needed. Flag a consequential assumption if a reader could only learn it outside the diff.
2. Start the guide at the file, symbol or commit that best explains the change. Point to the next stop only when it answers a different question. Anchor the decision worth examining in a concrete consequence, example or test.
3. Choose the smallest explanation that works. For a one-line fix, one sentence with the location and effect is enough. For a flow spanning several components, a before/after sketch or call tree can replace paragraphs. Use the reader's requested visual format when given.

Deliver the guide to the requester. Preparing it is a read-only task. Keep the guide separate from the published PR description unless the user asks to put it there.
