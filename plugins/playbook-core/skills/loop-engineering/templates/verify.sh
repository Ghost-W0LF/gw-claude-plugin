#!/usr/bin/env bash
# Scoped checks for the loop. Edit the CHECKS section for this feature.
# Rules: only check what the feature touches; never the whole project's tests;
# exit non-zero on failure; never loosen a check to get a pass.
set -u
cd "$(dirname "$0")/../.."
fail=0

# --- CHECK 1: a count that must not go up (example: leftover hard-coded values) ---
# count=$(grep -rnE 'PATTERN' src/feature | wc -l | tr -d ' ')
# base_file=tool/loop/.baseline
# [ -f "$base_file" ] || echo "$count" > "$base_file"
# base=$(cat "$base_file"); echo "count: $count (baseline $base)"
# if [ "$count" -gt "$base" ]; then echo "FAIL: count increased"; fail=1; else echo "$count" > "$base_file"; fi

# --- CHECK 2: static analysis on changed files only ---
# changed=$( { git diff --name-only HEAD; git ls-files --others --exclude-standard; } | grep -E '\.EXT$' | sort -u)
# [ -n "$changed" ] && { ANALYZER $changed || fail=1; }

# --- CHECK 3: this feature's tests only ---
# TEST_COMMAND tests/feature || fail=1

[ $fail -eq 0 ] && echo "VERIFY: PASS" || echo "VERIFY: FAIL"
exit $fail
