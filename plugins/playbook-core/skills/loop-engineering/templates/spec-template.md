# Feature: <name>

Spec for the loop. State between passes: `tool/loop/progress.md`. One unchecked slice per pass.

## Acceptance criteria
- <observable, testable statements>

## Scope guard
May edit: <paths>.
Must NOT touch: <generated files, platform folders, unrelated logic, tool/loop/verify.sh>.

## Slices
`[ ]` / `[x]`. Slices tagged **REVIEW** stop the loop for a human look after they pass. Keep slices small, ordered and individually verifiable.

- [ ] 1. <smallest foundation slice> (+ test)
- [ ] 2. **REVIEW** <slice a human must look at>
- [ ] 3. <...>
- [ ] N. Final pass: run all verifiers, update docs, summarize in progress.md.
