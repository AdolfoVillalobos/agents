#!/usr/bin/env bash
# PostToolUse hook: auto-format a just-edited Ruby file with rubyfmt (format-on-save)
# so layout matches CI before it ever reaches a commit. Formatting is mechanical, so
# this fixes in place silently instead of blocking (unlike the RuboCop hook).
# Self-scoping: only runs in repos that vendor rubyfmt (a bin/install-rubyfmt exists),
# and only if a rubyfmt binary is available. Never fails the edit.
set -euo pipefail

input="$(cat)"
file="$(printf '%s' "$input" | /usr/bin/python3 -c 'import json,sys; print(json.load(sys.stdin).get("tool_input",{}).get("file_path",""))' 2>/dev/null || true)"

[ -z "$file" ] && exit 0
[ -f "$file" ] || exit 0
case "$file" in
  *.rb) ;;
  *) exit 0 ;;
esac

# Walk up to the repo root; only act where rubyfmt is the enforced formatter.
dir="$(cd "$(dirname "$file")" && pwd)"
root=""
d="$dir"
while [ "$d" != "/" ]; do
  if [ -f "$d/bin/install-rubyfmt" ]; then root="$d"; break; fi
  d="$(dirname "$d")"
done
[ -z "$root" ] && exit 0

# Resolve a rubyfmt binary (PATH, then common install dirs used by bin/install-rubyfmt).
if command -v rubyfmt >/dev/null 2>&1; then
  fmt="rubyfmt"
elif [ -x "$HOME/.local/bin/rubyfmt" ]; then
  fmt="$HOME/.local/bin/rubyfmt"
elif [ -x "/usr/local/bin/rubyfmt" ]; then
  fmt="/usr/local/bin/rubyfmt"
else
  exit 0
fi

# Format in place; never fail the edit (e.g. on a mid-edit syntax error).
"$fmt" --in-place "$file" >/dev/null 2>&1 || true
exit 0
