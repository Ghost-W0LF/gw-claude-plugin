---
description: Scaffold an agent loop (spec, verifier, reviewer, runner) in tool/loop for a multi-slice feature
argument-hint: [feature name]
---
Scaffold a loop engineering setup in the current project using the `loop-engineering` skill. Load that skill first and follow it. Be idempotent and never overwrite an existing file without asking.

1. Confirm this is a git repo and note uncommitted work (do not mix it into the loop's commits; tell the user to commit or stash first if needed).
2. Copy the skill's `templates/` files into `tool/loop/` (`config.env`, `loop.sh`, `PASS_PROMPT.md`, `REVIEW_PROMPT.md`, `verify.sh`, `progress.md`). Skip any that already exist and list them.
3. Create the spec from `spec-template.md` at `docs/<feature>-spec.md` (feature name: $ARGUMENTS, or ask). Interview the user for the acceptance criteria, scope guard and slices (use `grill-me` if unclear). Mark human-judgment slices REVIEW.
4. Fill `config.env` (`SPEC`, `ALLOWED_TOOLS_EXTRA` for this stack) and replace the placeholder checks in `verify.sh` with real, scoped ones for this feature (check the project's `CLAUDE.md` for analyzer/test commands). No whole-project test suites.
5. `bash -n` both scripts, then run `bash tool/loop/verify.sh` once and report the baseline. If it already fails, report why; do not hide it.
6. Add any baseline file the verifier writes to `.gitignore`.
7. Do not commit and do not start the loop. Tell the user the next steps: review the spec, commit the scaffold, then `bash tool/loop/loop.sh`.
