# Worker brief

Fill every line that applies and delete the rest. A brief that cannot be filled means the unit is not ready to delegate.

```text
Outcome: <what is true when this is finished, in one or two sentences>
Context: <why it matters, with links or paths to the issue, spec and relevant code>
Decisions already made: <each one with its reason>

Repository and base: <org/repo, base branch or commit>
Branch: <name to create>
Owns: <files or modules this unit may change>
Out of scope: <neighboring work it must leave alone, and who has it>

Verify with: <commands or observable behavior>
May publish: <nothing | push its branch | open a draft PR | request the draft reviews | comment on its issue>
PR follow-up: <the orchestrator | you, until checks and requested reviews finish>

Stop and return DECISION NEEDED, without pushing or opening a PR, if:
- a product, contract or design choice is missing or contradicts the code
- the work turns out to contain two logical units and this brief does not say the user keeps them together
- you need to change something outside "Owns"

Work directly. Do not delegate further.
This branch is yours until you return. If its remote head moves without you, stop and report it.

Return: DONE, DECISION NEEDED or FAILED. Then branch, head commit, PR URL if any,
checks run with their results, deviations from this brief, and what remains unverified.
```

- **Research and review:** drop the repository lines you do not need, say "read only", and ask for the answer with its evidence and a length limit.
- **PR authorized:** add "The user approved opening this draft PR, use create-pr's delegated mode", and the issue ID for the title. If the worker may not have that skill, include the title, body and attribution rules it must follow.
- **Worker follows its PR:** if it may not have babysit-pr, include the finish line, the exact review commands, and that it may push mechanical fixes and fixes confirmed by the review loop, and never marks the PR ready or merges it. It also runs the review loop on its unit, so replace "Do not delegate further" with permission to launch read-only reviewers only, and include the loop's rules. When it returns, the follow-up passes to the orchestrator. If none is waiting, it reports that the PR has no follower and how to resume.
- **No secrets.** Name the credential the worker needs and where it is configured, never its value.
- **Unpublished work.** If the unit needs local commits, use a destination that shares this repository or push the branch first with authorization.
