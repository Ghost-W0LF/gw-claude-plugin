#!/usr/bin/env bash
# Unattended loop. Fresh Claude context per pass; state lives in files.
# Usage: bash tool/loop/loop.sh [max_passes]
set -u
cd "$(dirname "$0")/../.."
L=tool/loop
# shellcheck disable=SC1091
source "$L/config.env"
MAX=${1:-${MAX_PASSES:-8}}
rm -f "$L/BLOCKED" "$L/DONE" "$L/STOP_REVIEW" "$L/REVIEW_FAIL"
mkdir -p "$L/reviews"

CTX="Spec file: $SPEC
Loop directory: $L (progress.md, verify.sh, signal files)."

# Independent, read-only reviewer for the commits a pass just made.
review_pass() {
  local from="$1" to="$2" out="$L/reviews/${2:0:7}.md"
  echo "--- reviewer: ${from:0:7}..${to:0:7} ---"
  claude -p "$(cat "$L/REVIEW_PROMPT.md")

$CTX
Commit range to review: ${from}..${to}" \
    ${REVIEW_MODEL:+--model "$REVIEW_MODEL"} \
    --allowedTools "Read" "Bash(git show:*)" "Bash(git diff:*)" "Bash(git log:*)" "Bash(grep:*)" "Bash(ls:*)" \
    < /dev/null > "$out" 2>&1
  cat "$out"
  tail -n 1 "$out" | grep -q '^VERDICT: PASS$'
}

for i in $(seq 1 "$MAX"); do
  echo "=== pass $i/$MAX ==="
  before=$(git rev-parse HEAD)
  claude -p "$(cat "$L/PASS_PROMPT.md")

$CTX" --permission-mode acceptEdits \
    --allowedTools "Read" "Edit" "Write" "Bash(bash $L/verify.sh)" \
    "Bash(git add:*)" "Bash(git commit:*)" "Bash(git status:*)" "Bash(git diff:*)" "Bash(grep:*)" "Bash(ls:*)" \
    "${ALLOWED_TOOLS_EXTRA[@]+"${ALLOWED_TOOLS_EXTRA[@]}"}" < /dev/null
  after=$(git rev-parse HEAD)
  if [ "$before" != "$after" ]; then
    if ! review_pass "$before" "$after"; then
      cp "$L/reviews/${after:0:7}.md" "$L/REVIEW_FAIL"
      echo "Reviewer did not pass this slice (commit ${after:0:7}). See $L/REVIEW_FAIL."
      echo "Fix it, or revert with: git revert ${after:0:7}. Delete $L/REVIEW_FAIL and re-run to continue."
      exit 1
    fi
  fi
  [ -f "$L/DONE" ]        && { echo "All slices done."; exit 0; }
  [ -f "$L/BLOCKED" ]     && { echo "Blocked:"; cat "$L/BLOCKED"; exit 1; }
  [ -f "$L/STOP_REVIEW" ] && { echo "Review needed:"; cat "$L/STOP_REVIEW"; echo "Delete $L/STOP_REVIEW and re-run to continue."; exit 0; }
done
echo "Reached max passes ($MAX)."
