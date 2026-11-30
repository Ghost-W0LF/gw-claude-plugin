---
name: bugfix-playbook
description: Procedure for fixing bugs with one human gate. Use whenever the user reports a bug, crash, wrong behavior, error message or failing screen and wants it fixed. Step 1 (root cause + proposed fix) needs user confirmation; implement, verify, review and commit then run automatically.
---

# Bug fix playbook

**One human gate:** the user confirms Step 1 (root cause + proposed fix). Steps 2-6 then run automatically and stop only for a **critical decision**.

```
Step 0 Intake -> Step 1 Root cause + proposal -> USER CONFIRMS -> Steps 2-6 automatic
                                                  critical decision? -> stop, ask, resume
```

The project's own `CLAUDE.md` wins over anything here (architecture rules, l10n, analyzer/format commands, commit co-author lines).

## Step 0. Intake (automatic)

1. Read the bug description and repro steps.
2. **Open every attached file** (screenshots, logs) first. If a path fails, `ls` the folder and try the real filename (names can contain odd or leading spaces). If it still cannot be read, say so and continue from the text, noting what is unconfirmed.
3. Run `git status`. Note uncommitted work so it is never mixed into the fix.
4. Cost gate: if the task is likely to exceed **100k tokens**, say so and wait for a yes. Prefer direct reads over spawning agents; use fan-out only for genuinely wide searches.

## Step 1. Root cause and proposed fix (STOP: user confirms)

Read-only. No edits. One message, these parts in order:

1. **Symptom**: what the user sees, quoting exact error text from the screenshot/log.
2. **Root cause**: the mechanism with `file:line` references. State whether it is **confirmed** (reproduced in code/logs/screenshot) or a **hypothesis**, and what would confirm it.
3. **Data checks**: verify every value the fix relies on is actually populated (a cached id that is always `"null"` makes a fix keyed on it useless).
4. **Proposed fix**: the smallest change that fixes the cause, as a short numbered list with the files touched. Mention rejected alternatives only if they matter.
5. **Impact and risk**: what else uses the touched code; behavior change for existing installs/users.
6. **Decisions needed**: each with a recommended default. Ask only what the code and request cannot answer.
7. **Estimate**: files, agents (normally none), rough token cost.

Before waiting, save this report as `findings/<date>-<slug>.md` in the Obsidian vault (see the `obsidian-notes` skill; skip silently if no vault).

Then wait. The user's confirmation (or answers to the decisions) is the only required approval. If they change the plan, restate the revised plan in two or three lines and proceed; do not rerun the whole report.

## Steps 2-6: automatic after confirmation

### Step 2. Implement
- Make only the approved change. No drive-by refactors.
- Follow the project's `CLAUDE.md` rules (architecture layering, error handling, logging, idempotent handlers).
- New user-facing text goes through the project's localization setup, in every supported locale. Errors shown to users are localized messages, never raw exception text (a plain `Exception(msg)` stringifies as `"Exception: msg"`).
- Do not auto-format directories or files that are not already formatter-clean; it rewrites unrelated lines. Match surrounding style by hand.
- Run codegen only if annotated/source-of-generation files changed.

### Step 3. Static checks
- Run the project's analyzer/linter on exactly the touched files. Fix every new warning/error; ignore (but may mention) pre-existing issues in untouched code.
- Check `git diff --stat`: the diff must contain only the intended change. Revert unrelated churn (formatting, generated noise) and reapply the intended edits.

### Step 4. Independent review of the diff (read-only)
Review the diff against `CLAUDE.md` and the Step 1 plan. Look for:
- Rule violations (layering, l10n, logging, error typing, duplicate-action safety).
- Other code paths with the same bug (login, logout, forced logout, sign-in vs register, every locale).
- Stale state and races (cached data surviving logout, double requests, offline).
- Anything the fix assumes but did not verify.

Fix real in-scope findings and rerun Step 3. A finding that needs a design choice is a critical decision. Out-of-scope findings are reported, not fixed.

### Step 5. Commit (micro commits, local only)
- Follow the `commit-conventions` skill: one concern per commit, ordered so each commit builds (for example strings, then service/cache, then repository, then UI).
- Stage files by explicit path, never `git add -A`. Never commit untracked files that are not part of the fix.
- Confirming Step 1 authorizes these local commits. **Never push, open PRs or amend existing commits** unless asked.

### Step 6. Report
Append an `## Outcome` section to the finding note (commits, what was verified and not).

Then one short message:
- What was wrong and what changed (commit list).
- Check results, and clearly what was **not** verified (for example on-device behavior).
- Manual test steps.
- Anything needing the user: translation review, out-of-scope findings, follow-ups.

## Critical decisions

After Step 1 is confirmed, **stop and ask** only when one of these is true; otherwise choose the safest option, proceed, and mention it in the report.

| Stop and ask | Examples |
|-|-|
| Product or UX behavior not covered by the plan | Block vs replace an existing flow; new screens or copy beyond the agreed message |
| Scope grows materially | Different feature, a migration, or more than the approved files |
| Data loss, security or auth risk | Deleting stored credentials, changing token handling, touching Firebase/flavor/env config |
| API or backend contract change needed | Different request shape, new endpoint, server-side fix required |
| New dependency or version bump | Anything in the dependency manifest |
| Irreversible or outward-facing action | Push, PR, amending/rewriting commits, deleting branches or files |
| Root cause turns out different from Step 1 | New evidence contradicts the confirmed plan |
| Cost likely to exceed 100k tokens | Wide fan-out, large audit |
| Checks keep failing | Same error after two fix attempts |

**Do not ask about** naming, file placement that follows `CLAUDE.md`, code style, test steps, commit ordering, or anything with an obvious conventional default.

When stopping, ask once: what was found, the options, a recommended default, and what happens if the user just says "go".

## Standing rules

- Treat secrets and PII as private: never log tokens, never put them in requests or commits.
- Report outcomes faithfully: a check not run, or a path that failed to load, is stated as such.
- Translations written by Claude are always flagged for human review.
- Existing behavior for installs with missing data is preserved unless the plan says otherwise.
- Keep the working tree clean of unrelated changes.

## Checklist

- [ ] Step 0: attachments opened, `git status` checked
- [ ] Step 1: symptom, root cause (confirmed/hypothesis), fix, risk, decisions, estimate; saved to the vault; user confirmed
- [ ] Step 2: approved change only, l10n done, no bulk formatting
- [ ] Step 3: analyzer clean on touched files, diff has no noise
- [ ] Step 4: review done, in-scope findings fixed
- [ ] Step 5: micro commits, local only
- [ ] Step 6: report with unverified items and test steps; finding note in the Obsidian vault updated
