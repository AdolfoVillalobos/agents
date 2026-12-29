#!/usr/bin/env bash
# PostToolUse hook: lint a just-edited Ruby file with RuboCop so violations
# self-correct before CI. Self-scoping: only runs when the file lives in a repo
# that has a .rubocop.yml, so it stays silent in non-RuboCop projects.
set -euo pipefail

input="$(cat)"
file="$(printf '%s' "$input" | /usr/bin/python3 -c 'import json,sys; print(json.load(sys.stdin).get("tool_input",{}).get("file_path",""))' 2>/dev/null || true)"

[ -z "$file" ] && exit 0
[ -f "$file" ] || exit 0
case "$file" in
  *.rb) ;;
  *) exit 0 ;;
esac

# Walk up from the file to find the repo root (nearest .rubocop.yml).
dir="$(cd "$(dirname "$file")" && pwd)"
root=""
d="$dir"
while [ "$d" != "/" ]; do
  if [ -f "$d/.rubocop.yml" ]; then root="$d"; break; fi
  d="$(dirname "$d")"
done
[ -z "$root" ] && exit 0

cd "$root"
if [ -f Gemfile ] && grep -q rubocop Gemfile.lock 2>/dev/null; then
  runner="bundle exec rubocop"
else
  runner="rubocop"
fi

# --force-exclusion respects the repo's AllCops/Exclude for this path.
out="$($runner --force-exclusion --format simple "$file" 2>/dev/null || true)"

if printf '%s' "$out" | grep -q "offenses detected" && ! printf '%s' "$out" | grep -q "no offenses"; then
  {
    echo "RuboCop flagged the file you just edited ($file). Fix these before moving on:"
    echo ""
    printf '%s\n' "$out"
    echo ""
    echo "Auto-correctable ones: $runner -a --force-exclusion \"$file\""
  } >&2
  exit 2
fi
exit 0
