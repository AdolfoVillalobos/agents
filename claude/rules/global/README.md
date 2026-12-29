# Global rules

Any `*.md` file you drop in this directory loads into **every** Claude Code
session on this machine, because `~/.claude/rules` is a symlink to this folder.

Keep this for genuinely cross-project rules (e.g. universal style or workflow
preferences). Repo-specific rules belong in `../projects/` and are imported
per-project from that repo's `CLAUDE.local.md` instead — that keeps them out of
unrelated projects' context.

Heads-up: path-scoped rules (YAML `globs:`/`paths:` frontmatter) are currently
buggy in Claude Code and load globally regardless — don't rely on them for
scoping. Use the project-import mechanism instead.
