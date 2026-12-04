# Reviews for Fintoc drafts

Use the PR host's base repository owner and draft state. A fork or local remote name does not establish the target owner.

1. On an active babysit of an open `fintoc-com` draft, request both reviews before recommending it for human review. Post each command as a separate top-level PR comment containing exactly the command:

   ```text
   fin review
   ```

   ```text
   fin security review
   ```

2. Check each review independently before posting. Reuse a request, running job or completed result for the current head. If one is missing, request just that one. When a posted command has no acknowledgement yet, retain its comment link and head across wakeups. If the revision or bot support is unclear, inspect the run, review commit or repo instructions and report any uncertainty. Honor documented repo-specific commands or unavailable bots.
3. Wait for both outcomes and triage their summaries and inline findings using the parent skill. After an authorized fix, verify the pushed head, recheck the draft state, then request any reviews still missing for that revision. Gather independent fixes into one push where practical.
4. Recommend ready for human review once both applicable reviews cover the final head, each blocker is fixed or disproved, and the other agreed gates are satisfied. Keep a required review pending if its result is unavailable or inconclusive. Change draft status only when authorized. Once the PR is ready, follow the checks and reviews the host reports.
