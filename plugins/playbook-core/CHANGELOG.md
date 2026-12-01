# Changelog — playbook-core

## 0.8.0 — 2026-12-01
### Added
- `agents/independent-reviewer`: read-only diff/slice reviewer for bugfix, feature and loop review steps.
- `agents/hygiene-auditor`: read-only check of changelog upkeep, docs drift and secrets/PII in logs.
- `agents/flow-verifier`: read-only check that code matches a documented flow or API contract.
- `skills/subagent-playbook`: maps playbook steps to the right subagent and sets briefing rules.
### Decisions
- Agents here stay stack-agnostic and read project rules from CLAUDE.md; stack-specific audits live in the stack packs (see `playbook-flutter-stacked`).

## 0.7.0 — 2026-11-30
### Added
- Loop engineering: audit the loop verifier before the first pass.

Earlier versions (0.1.2–0.5.1) predate this changelog.
