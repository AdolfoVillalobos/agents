# Ruby / Rails review reference

Repos: `fintoc-rails` (modular monolith), `pacioli`, `cowry`, `hermes`,
`money-juggler`.

The authoritative convention list is
`~/.agents/claude/rules/projects/fintoc-rails-ruby.md`
(distilled from real review comments, with issue numbers). **Read it for a
`fintoc-rails` review** — it covers commands, logic placement, specs, money and
multi-country. Everything below is the Rails-level failure modes to hunt for on
top of it.

## Queries and data

- N+1: any `.each` that touches an association without `includes`/`preload`. Look inside serializers and view partials too, not just the diff.
- A `where` on a column with no index — assume the table has millions of rows. Same for a removed or narrowed index: check every existing `find_by`/`where`/`pluck`/`joins` on that column still has covering index.
- `update`/`destroy` in a loop where one `update_all`/`delete_all` (or a batched job) belongs. And the reverse: `update_all` skips validations and callbacks — is that intended?
- Migrations: adding a column with a default or an index on a big table without `algorithm: :concurrently` locks writes. Backfills belong in a job, not the migration.
- `default_scope`, and scopes that silently `order` — they leak into every caller.

## Lifecycle and control flow

- Callback chains (`after_save`, `after_create_commit`) doing real work: order is implicit and hard to test. A single explicit entry point is the convention.
- Work enqueued inside a transaction — the job can start before the commit lands. Enqueue after commit.
- `rescue` without a class (swallows `StandardError`), or `rescue nil`.
- Strong params: a new permitted attribute is an API surface change. Is it meant to be settable?
- Authorization on new controller actions and new routes — not just authentication.

## Ruby idioms

- `&.` and `try` where the value can't be nil — it hides the real bug.
- `.present?`/`.blank?` cover nil already; `a.presence || b` over ternaries.
- Symbol vs string keys crossing a JSON boundary (params, webhooks, Sidekiq args come back as strings).
- Mutating a frozen or shared constant; `dup` vs deep copy on nested hashes.
- Sorbet: a new `T.unsafe` or a lowered `# typed:` level needs a reason in the PR.

## Specs

Conventions (`let_it_be`, factory strategies, engine spec location) are in the
rules file above. What to judge here: would the test **fail** if the code were
broken? A spec that stubs the method under test, or asserts on a mock's return
value, proves nothing. Missing specs for the edge cases found in the correctness
pass are a finding.
