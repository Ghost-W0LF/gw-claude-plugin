---
name: loop-engineering
description: Design and run an unattended agent loop for a multi-slice feature: a spec with checkbox slices, file-based memory, a scripted verifier, an independent read-only reviewer and a runner with stop rules. Use when the user wants to build a feature "with a loop", "loop engineering", "ralph loop", run slices unattended, or scaffold tool/loop in a project.
---

# Loop engineering

Instead of prompting turn by turn, design the system that prompts the agent. The loop does one small slice per pass, checks it with something other than the agent's own opinion, records state on disk, and stops when it should.

## The parts (all file-based; every pass starts with no memory)

| Part | File | Job |
|---|---|---|
| Spec | the feature spec (`SPEC` in `config.env`) | Acceptance criteria, scope guard, ordered slices as `[ ]`/`[x]`. Slices tagged **REVIEW** stop the loop for a human look. |
| Memory | `tool/loop/progress.md` + checkboxes + git history | What each pass did and what the next one must know. Append-only. |
| Action | `tool/loop/PASS_PROMPT.md` | One pass: first unchecked slice only, verify, tick, commit; or write `BLOCKED`. |
| Verifier | `tool/loop/verify.sh` | Scripted, **scoped** checks (never the whole project). Exit non-zero on failure. |
| Reviewer | `tool/loop/REVIEW_PROMPT.md` | Separate, read-only agent reviews each pass's commits and ends with `VERDICT: PASS` or `VERDICT: FAIL`. |
| Auditor | `tool/loop/VERIFY_AUDIT_PROMPT.md` | Run once, before the first pass: a separate read-only agent audits `verify.sh` and the spec for gaps and false passes (`AUDIT: PASS`/`FAIL`). |
| Runner | `tool/loop/loop.sh` + `config.env` | Fresh `claude -p` per pass, tool allow-list, max passes, stop on signal files. |

```
loop.sh -> pass (PASS_PROMPT) -> verify.sh -> commit -> reviewer
   reviewer FAIL        -> REVIEW_FAIL, stop (revert or fix, delete file, re-run)
   verify fails twice   -> BLOCKED, stop
   REVIEW slice done    -> STOP_REVIEW, human looks, deletes file, re-run
   all slices ticked    -> DONE
   otherwise            -> next pass, up to max passes
```

## Scaffolding a project

Run the `/playbook-core:loop-init` command, or do it by hand:
1. Copy every file in this skill's `templates/` folder to `tool/loop/` in the project (`spec-template.md` becomes the spec file, see below). Never overwrite an existing file without asking.
2. Fill `config.env`: `SPEC` path, `ALLOWED_TOOLS_EXTRA` (stack commands such as `flutter analyze`), `VERIFY` command.
3. Write the spec with the user (use `grill-me` if scope is unclear). Slices must be small, ordered, each verifiable on its own.
4. Replace the placeholder checks in `verify.sh` with the project's real, scoped checks.
5. `bash -n` the scripts, run `bash tool/loop/verify.sh` once for a baseline, then **audit the verifier**: a fresh read-only subagent runs `VERIFY_AUDIT_PROMPT.md` and must end `AUDIT: PASS`. Fix gaps by tightening checks (never loosening), re-audit (max 2 rounds). Only then commit the scaffold and start `bash tool/loop/loop.sh [max_passes]`.

## Rules that make a loop trustworthy

- **One slice per pass, one commit per slice.** Any slice can be reverted alone.
- **Scope the verifier.** Check only what the feature touches (a count that must not go up, changed files only, the feature's own tests). Whole-project suites make a loop fail for reasons it did not cause. Record pre-existing failures instead of fixing them silently.
- **A number that must only go down** (for example hard-coded values left to migrate) is the best progress signal.
- **Never let the agent edit the verifier, skip tests or lower a baseline** to get a pass. Say so in the pass prompt and have the reviewer check it.
- **Audit the verifier before the first pass.** Whoever wrote `verify.sh` also wrote its blind spots. The audit looks for checks that cannot fail (wrong paths, ignored exit codes, "no tests" counted as pass), uncovered acceptance criteria and gaming routes. The template's CHECK 0 fails any pass that edits the verifier or loop config.
- **Maker is not checker.** Always run the independent reviewer. A scripted check cannot see that a symbol the diff relies on is undefined: in a real run the reviewer caught theme color roles that were used but never defined and silently fell back to the framework's default colors, after every scripted check had passed.
- **Human gates only where a script cannot judge** (how it looks, product decisions): tag those slices REVIEW.
- **Scope guard in the spec**: the files the loop may and must not touch (generated code, platform folders, unrelated logic).
- **Budget**: set a max pass count. The reviewer roughly doubles tokens per pass; set `REVIEW_MODEL` only if a stronger reviewer is worth it.
- **Stay the engineer.** "Done" is a claim, not proof. Read the commits and run the result before merging; a smooth loop grows the gap between what exists and what you understand.

## Signal files (in `tool/loop/`, removed by the runner at start)

`DONE`, `BLOCKED`, `STOP_REVIEW`, `REVIEW_FAIL`. Add `.color_baseline`-style baseline files to `.gitignore` if the verifier writes them.

## Running

```
bash tool/loop/loop.sh          # default max passes from config.env
bash tool/loop/loop.sh 12
REVIEW_MODEL=opus bash tool/loop/loop.sh
```

Interactive alternative: `/loop` with the contents of `PASS_PROMPT.md`. For a timer-based loop use `/schedule`. Prefer `loop.sh` for a fixed spec, because it gives fresh context per pass and enforces the reviewer.
