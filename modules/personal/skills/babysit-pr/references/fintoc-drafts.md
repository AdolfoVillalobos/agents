# Reviews for Fintoc drafts

Use the PR host's base repository owner and draft state. A fork or local remote name does not establish the target owner.

1. On an active babysit of an open `fintoc-com` draft, request both reviews before recommending it for human review. Post each command as a separate top-level PR comment containing exactly the command:

   ```text
   fin review
   ```

   ```text
   fin security review
   ```

   Any PR comment that contains the text `fin review` starts another review. Write it only in that command, never in a reply or another comment.

2. Check each review independently before posting. Reuse a request, running job or completed result for the current head. If one is missing, request just that one. When a posted command has no acknowledgement yet, retain its comment link and head across wakeups. If the revision or bot support is unclear, inspect the run, review commit or repo instructions and report any uncertainty. Honor documented repo-specific commands or unavailable bots.
3. Wait for both outcomes and triage their summaries and inline findings using the parent skill. After an authorized fix, verify the pushed head, recheck the draft state, then request any reviews still missing for that revision. Gather independent fixes into one push where practical.
4. Recommend ready for human review once both applicable reviews cover the final head, each blocker is fixed or disproved, and the other agreed gates are satisfied. Keep a required review pending if its result is unavailable or inconclusive. Change draft status only when authorized. Once the PR is ready, follow the checks and reviews the host reports.

## Replies in bot threads

`fin-review` does not approve while one of its findings is open. It reads the replies in its threads, answers them, and closes the thread itself when it accepts the fix or the reason. So this is the one exception to the rule against replying in review threads: while actively babysitting a `fintoc-com` PR, reply without asking in a thread that a review bot opened.

- **Fixed:** after the push, name the commit and what changed.
- **Dismissed:** give the reason and the `path:line` that proves it, in one or two sentences.
- **Out of scope:** when a fix would change what the PR covers, ask the user first. Reply with their decision.

Write in Spanish and start with `🤖 ` so people can tell who wrote it. Do not promise future work. Leave `fin-review` threads for the bot to close. If it keeps one open, answer its new argument with new evidence or a fix. If you have neither, take it to the user. Wait for its answers before requesting another review.

A thread or comment from a person always goes to the user, even when a bot also commented there. Do not reply, resolve it or react to it without their approval. Include every reply you posted in the report.
