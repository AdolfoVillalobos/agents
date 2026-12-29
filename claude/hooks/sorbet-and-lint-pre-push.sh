#!/usr/bin/env bash
# PreToolUse hook (Bash, scoped to `git push*` via the `if` field in settings.json).
#
# Runs the two checks CI runs on every push that are cheap to run locally —
# Sorbet type checking and RuboCop on the branch's changed Ruby files — and
# blocks the push when either fails. CI takes minutes to report the same thing;
# `srb tc` takes about 3 seconds.
#
# Self-scoping, like rubocop-on-edit.sh: the hook decides whether it applies by
# looking at the shape of the repo (sorbet/config, sorbet in Gemfile.lock), not
# at any per-repo config. In a non-Sorbet project it exits 0 in silence, so it
# is safe to install globally.
#
# `srb tc` runs through `bundle exec`, not `make sorbet`: the Makefile wraps it
# in `doppler run` and type checking needs no secrets, so a fresh worktree
# without Doppler configured would otherwise be blocked from pushing for an
# infrastructure reason unrelated to the code.
#
# RuboCop offenses are filtered to added lines by rubocop-added-lines.py; see
# that file for why.

set -uo pipefail

HOOK_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"

cat >/dev/null  # consume the hook JSON on stdin; the `if` filter already scoped us to git push

git rev-parse --is-inside-work-tree >/dev/null 2>&1 || exit 0
root="$(git rev-parse --show-toplevel 2>/dev/null)" || exit 0
[ -n "$root" ] || exit 0

# Only a Sorbet-typed Ruby repo. Anything else is none of this hook's business.
[ -f "$root/sorbet/config" ] || exit 0
[ -f "$root/Gemfile.lock" ] || exit 0
grep -q "sorbet" "$root/Gemfile.lock" 2>/dev/null || exit 0

cd "$root" || exit 0

# --- Sorbet ---------------------------------------------------------------
# Conductor workspaces keep sibling checkouts under .context/; their RBI copies
# would show up as duplicate definitions, so they are excluded like CI does.
sorbet_out="$(bundle exec srb tc --ignore=/.context 2>&1)"
# Block only on real type errors. A missing bundle, a broken gem or any other
# infrastructure failure must not stop a push, so require Sorbet's own summary
# line ("Errors: 3") before treating the run as a failure. A clean run prints
# "No errors! Great job." and no summary line at all.
if printf '%s\n' "$sorbet_out" | grep -qE '^Errors: [0-9]+'; then
  {
    echo "Sorbet fails on this branch. CI's sorbet job will fail the same way — fix it before pushing:"
    echo ""
    printf '%s\n' "$sorbet_out" | head -40
    echo ""
    echo "Full output: bundle exec srb tc"
  } >&2
  exit 2
fi

# --- RuboCop on the lines the branch added --------------------------------
base="$(git merge-base HEAD origin/main 2>/dev/null \
       || git merge-base HEAD origin/master 2>/dev/null \
       || true)"
[ -n "$base" ] || exit 0

report="$(BASE="$base" /usr/bin/python3 "$HOOK_DIR/rubocop-added-lines.py" 2>/dev/null || true)"

if [ -n "$report" ]; then
  {
    echo "RuboCop flags lines this branch added. CI reports these on the PR — fix them before pushing:"
    echo ""
    printf '%s\n' "$report"
    echo ""
    echo "Auto-correctable ones: bundle exec rubocop -a --force-exclusion <file>"
  } >&2
  exit 2
fi

exit 0
