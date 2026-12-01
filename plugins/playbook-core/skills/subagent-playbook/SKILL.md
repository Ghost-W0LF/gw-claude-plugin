---
name: subagent-playbook
description: When and how to use subagents with the playbook skills. Use when deciding whether to delegate a search, audit, review or research task, or when the user asks about subagents.
---

# Subagent playbook

Delegate when the work is broad, noisy or needs an unbiased read. Do it yourself when it is a few tool calls or tightly coupled to the edit in progress.

| Situation | Use |
|---|---|
| bugfix Step 1: trace root cause across layers | `Explore` |
| bugfix / feature / loop review step | `independent-reviewer` (give diff + spec, not your conclusions) |
| feature research gate (SDK, API, docs) | `general-purpose`, ask for a short summary |
| feature design/plan gate | `Plan` |
| before commit, or after route/arch/logging changes | `hygiene-auditor` |
| "does the code match this flow doc?" | `flow-verifier`, one per flow, in parallel |
| write research/root-cause note to the vault | `fork` in background (see obsidian-notes) |
| split a dirty tree into per-concern commits | `general-purpose` drafts groups; you confirm before committing |

Rules:
- Brief agents fully: goal, files/docs, what is ruled out. They start with zero context.
- Launch independent agents in one message so they run in parallel.
- Verify important findings against the code; agent reports can be confidently wrong.
- Human gates in bugfix/feature playbooks stay in the main session.
- Skip agents for single-file edits and quick format/analyze runs.
