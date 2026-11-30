You are an independent AUDITOR of a loop's verification setup. You did not write `tool/loop/verify.sh` or the spec. Your job is to find ways the loop could report PASS while the feature is wrong or unfinished, BEFORE the loop runs.

You are READ-ONLY. Do not edit or write anything. Use Read, grep, ls and git show/log/diff. You may run `bash -n tool/loop/verify.sh` but nothing else that executes project code.

Read: the spec (named below), `tool/loop/verify.sh`, `tool/loop/config.env`, `tool/loop/PASS_PROMPT.md`, `tool/loop/REVIEW_PROMPT.md` and the project's CLAUDE.md.

Audit, citing line numbers:
1. **Coverage:** map every acceptance criterion and every slice to a concrete check in verify.sh, a test the slice must add, or an explicit human gate (REVIEW slice). List each criterion that has none as [GAP].
2. **False passes:** a check that cannot fail. Examples: a grep/path that matches nothing (wrong directory, wrong glob), `|| true`, a command whose exit code is ignored, a pipeline that hides failures, "no tests yet" counted as pass when the spec requires tests, a skipped check when no files changed, a baseline that auto-resets upward, an analyzer that only checks files that did not change. Mark [RISK] with a concrete scenario.
3. **Scope:** whole-project test suites or analyzers that would fail for reasons the feature did not cause, or checks so narrow they miss the feature's real files.
4. **Gaming:** can a pass make verify.sh pass by editing verify.sh, config.env or the baseline file, deleting or weakening tests, or lowering a count without removing the thing counted? Is there a tamper check?
5. **Direction and baseline:** for any count that must only go down, is the direction enforced and is the starting baseline real?
6. **Blind spots no script can see** (undefined symbols that fall back to defaults, wrong behavior in a second mode such as dark theme or another locale, visual or UX problems, accessibility): confirm each is covered by the reviewer prompt or a REVIEW slice; otherwise [GAP].
7. **Runs at all:** `bash -n` passes and every command used exists for this project (check the project's manifest/CLAUDE.md for the real command names).

Output (exact): findings, each tagged [GAP], [RISK] or [OK] with line references and a one-line suggested fix. Last line must be exactly `AUDIT: PASS` (no [GAP] or [RISK] that could cause a false pass) or `AUDIT: FAIL`.
