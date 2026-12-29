#!/bin/bash
# WorktreeCreate hook: create Claude Code worktrees under ~/.claude/worktrees/<repo>/
# instead of the default <repo>/.claude/worktrees/ (which pollutes the repo for
# editors, indexers, and VCS tools).
set -euo pipefail

input=$(cat)
# Debug: keep the last input around — the harness has renamed these fields before
# (a null name/ref created a worktree literally called "null").
mkdir -p "$HOME/.claude/hooks"
printf '%s' "$input" > "$HOME/.claude/hooks/last-worktree-input.json"
name=$(jq -r '.worktree_name // .name // empty' <<<"$input")
[ -n "$name" ] || name="wt-$(date +%s)"
source_ref=$(jq -r '.source_ref // .base_ref // .ref // empty' <<<"$input")
[ -n "$source_ref" ] || source_ref=HEAD
cwd=$(jq -r '.cwd' <<<"$input")

cd "$cwd"
repo=$(basename "$(git rev-parse --show-toplevel)")
worktree_path="$HOME/.claude/worktrees/$repo/$name"

if [ -e "$worktree_path" ]; then
  echo "Worktree path already exists: $worktree_path" >&2
  exit 1
fi

mkdir -p "$(dirname "$worktree_path")"

if git show-ref --verify --quiet "refs/heads/$name"; then
  # Branch already exists — check it out in the new worktree
  git worktree add "$worktree_path" "$name" >&2
else
  git worktree add -b "$name" "$worktree_path" "$source_ref" >&2
fi

# Link gitignored personal context files from the main worktree into the new one.
# Symlink (not copy) so edits in the main repo propagate to every worktree with no
# staleness. These files are in .gitignore, so the links won't show as untracked.
# The main worktree is always the first entry of `git worktree list`.
main_root=$(git worktree list --porcelain | awk '/^worktree /{print $2; exit}')
for f in CLAUDE.local.md; do
  if [ -f "$main_root/$f" ]; then
    ln -sfn "$main_root/$f" "$worktree_path/$f"
    echo "Linked $f -> $main_root/$f" >&2
  fi
done

echo "$worktree_path"
