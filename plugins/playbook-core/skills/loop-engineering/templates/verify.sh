#!/usr/bin/env bash
# Scoped checks for the loop. Edit the CHECKS section for this feature.
# Rules: only check what the feature touches; never the whole project's tests;
# exit non-zero on failure; never loosen a check to get a pass.
set -u
cd "$(dirname "$0")/../.." || exit 1
fail=0

# --- CHECK 0: tamper guard. A pass must never change the verifier or the loop config. ---
tampered=$(git diff --name-only HEAD -- tool/loop/verify.sh tool/loop/config.env tool/loop/REVIEW_PROMPT.md tool/loop/PASS_PROMPT.md)
if [ -n "$tampered" ]; then echo "FAIL: loop files modified: $tampered"; fail=1; fi

# --- CHECK 0b: scope guard, enforced mechanically (not just in the spec). ---
# Fail if the working tree or the loop's commits touch forbidden paths.
# forbidden='^(ios/|android/|.*\.g\.dart$)'
# bad=$( { git diff --name-only HEAD; git ls-files --others --exclude-standard; } | grep -E "$forbidden" || true)
# if [ -n "$bad" ]; then echo "FAIL: out-of-scope files: $bad"; fail=1; fi

# --- CHECK 1: a count that must not go up (example: leftover hard-coded values) ---
# count=$(grep -rnE 'PATTERN' src/feature | wc -l | tr -d ' ')
# base_file=tool/loop/.baseline
# [ -f "$base_file" ] || echo "$count" > "$base_file"
# base=$(cat "$base_file"); echo "count: $count (baseline $base)"
# if [ "$count" -gt "$base" ]; then echo "FAIL: count increased"; fail=1; else echo "$count" > "$base_file"; fi

# --- CHECK 2: static analysis on changed files only ---
# changed=$( { git diff --name-only --diff-filter=d HEAD; git ls-files --others --exclude-standard; } | grep -E '\.EXT$' | sort -u)
# # Use the analyzer's EXIT CODE, not a grep of its output (a crash would otherwise pass).
# [ -n "$changed" ] && { ANALYZER $changed || fail=1; }

# --- CHECK 3: this feature's tests only ---
# # Require the tests to exist: 'no tests' must FAIL once the spec needs them.
# ls tests/feature/*_test.* >/dev/null 2>&1 || { echo "FAIL: feature tests missing"; fail=1; }
# grep -rnE 'skip:|xit\(|@Skip|\.skip\(' tests/feature && { echo "FAIL: skipped tests"; fail=1; }
# TEST_COMMAND tests/feature || fail=1

[ $fail -eq 0 ] && echo "VERIFY: PASS" || echo "VERIFY: FAIL"
exit $fail
