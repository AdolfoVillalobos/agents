# Always open PRs as draft

**Create every pull request as a draft.** Use `gh pr create --draft` (or the
draft option of whatever PR tool you use). Never open a PR as
ready-for-review by default.

**Why:** in Fintoc repos a ready PR auto-assigns reviewers and pulls people in
before Adolfo has had a chance to review what was done. Opening as draft leaves
him time to look first.

**Only mark a PR ready when Adolfo explicitly asks** (`gh pr ready <number>`).
If you ever open one as non-draft by mistake, convert it back immediately:
`gh pr ready <number> --undo`.

This is a standing rule — it has been a repeated correction. Default to draft, every time.
