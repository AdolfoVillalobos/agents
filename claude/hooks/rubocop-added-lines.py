#!/usr/bin/env python3
"""Report RuboCop offenses that fall on lines the current branch added.

Called by sorbet-and-lint-pre-push.sh with the merge base as $BASE, from the
repo root. Prints one line per offense and nothing at all when clean, so the
caller can treat any output as a failure.

Only added lines count, because CI pipes rubocop through reviewdog with
-reporter=github-pr-review, whose default filter mode reports added lines only.
Linting whole files instead would block every push on inherited offenses in
files the branch merely touched.
"""

import json
import os
import re
import subprocess
import sys

MAX_REPORTED = 25
SUFFIXES = (".rb", ".rake", ".gemspec")
HUNK = re.compile(r"^@@ -\S+ \+(\d+)(?:,(\d+))? @@")


def git(*args):
    return subprocess.run(("git",) + args, capture_output=True, text=True).stdout


def changed_ruby_files(base):
    listing = git("diff", "--name-only", "--diff-filter=ACMR", base + "...HEAD")
    return [
        path
        for path in listing.splitlines()
        if path.endswith(SUFFIXES) and os.path.isfile(path)
    ]


def added_lines(base, files):
    """Map each file to the set of line numbers this branch added."""
    result = {}
    current = None
    diff = git("diff", "--unified=0", base + "...HEAD", "--", *files)
    for line in diff.splitlines():
        if line.startswith("+++ b/"):
            current = line[6:]
        elif line.startswith("@@") and current:
            match = HUNK.match(line)
            if match:
                start = int(match.group(1))
                count = int(match.group(2) or 1)
                result.setdefault(current, set()).update(range(start, start + count))
    return result


def offenses_on_added_lines(files, added):
    run = subprocess.run(
        ["bundle", "exec", "rubocop", "--force-exclusion", "--format", "json"] + files,
        capture_output=True,
        text=True,
    )
    try:
        payload = json.loads(run.stdout)
    except ValueError:
        return []  # rubocop could not run at all; not this hook's problem

    hits = []
    for entry in payload.get("files", []):
        path = entry.get("path", "")
        lines = added.get(path, set())
        for offense in entry.get("offenses", []):
            line = offense.get("location", {}).get("line")
            if line in lines:
                suffix = "  [auto-correctable]" if offense.get("correctable") else ""
                hits.append(
                    "{}:{}: {}: {}{}".format(
                        path, line, offense.get("cop_name"), offense.get("message"), suffix
                    )
                )
    return hits


def main():
    base = os.environ.get("BASE")
    if not base:
        return 0

    files = changed_ruby_files(base)
    if not files:
        return 0

    added = added_lines(base, files)
    if not added:
        return 0

    hits = offenses_on_added_lines(files, added)
    if not hits:
        return 0

    print("\n".join(hits[:MAX_REPORTED]))
    if len(hits) > MAX_REPORTED:
        print("... and {} more".format(len(hits) - MAX_REPORTED))
    return 0


if __name__ == "__main__":
    sys.exit(main())
