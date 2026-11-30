---
name: feature-playbook
description: Procedure for researching, designing and building a new feature or module (a new screen flow, integration, payments, SDK). Use whenever the user asks to add capability rather than fix a bug. Two human gates (research direction, then design and plan); build, test, review and commit run automatically after.
---

# Feature / module playbook

Sibling of `bugfix-playbook`: bug fixes use that one; anything that adds capability uses this one. The project's `CLAUDE.md` wins over anything here (architecture, l10n, analyzer/format commands, commit lines).

**Two human gates.** The user confirms **Gate 1 (research findings and direction)** and **Gate 2 (design and plan)**. Everything after Gate 2 runs automatically and stops only for a [critical decision](#critical-decisions).

```
Step 0 Intake -> Step 1 Research -> GATE 1 -> Step 2 Design & plan -> GATE 2
Steps 3-9 automatic: setup -> build by milestone -> checks -> tests -> review -> commit -> report
critical decision at any point: stop, ask, resume
```

## Step 0. Intake (automatic)

1. Restate the request in 2-3 lines: goal, platforms/environments, who it is for. Unknowns go to Gate 1; do not guess scope silently.
2. Open every attachment and link: screenshots, design-tool URLs (use the matching tools), API docs, existing flow notes in the repo. If a path fails, `ls` the folder for the real name. Say so if something could not be read.
3. `git status`: note uncommitted work so it is never mixed into the feature.
4. **Survey what already exists** before proposing anything: grep for the feature's keywords, related services/repositories/view models, existing API contracts and models. Existing code is a constraint.
5. Cost gate: if research plus build is likely to exceed **100k tokens**, say so and wait for a yes. Prefer direct reads and searches; fan out only for many independent sources or files.

## Step 1. Research (read-only), then GATE 1

Goal: understand the problem and options well enough that the user can pick a direction.

**Do**
- Define the **problem, requirements, non-goals and success criteria**.
- List the **realistic options** (including "build it ourselves" and "do nothing/defer") in a table against criteria that matter: effort, cost, maintenance, platform fit, security, lock-in, time to first working version, team familiarity.
- **Primary sources first**: official docs, changelogs, platform/store policies, package pages. Note the **version and date** of every source. Label community posts _(community, unverified)_.
- Check the **actual package/SDK**: latest stable version, minimum language/framework/OS versions vs the repo's manifests and platform configs, maintenance activity.
- Identify **constraints**: environments/flavors, auth model, backend contracts, store/privacy/legal rules, accessibility, localization and RTL.
- Identify **external prerequisites** (accounts, consoles, keys, backend work) and their owner. Mark each _blocking_ (cannot test without it) or _non-blocking_ (can build behind an interface or fake).
- Record **risks and unknowns**. Never fill a gap with a guess.
- Ground repo claims with `file:line`; do not recommend a file, function or flag without checking it exists.

**Output (one report, in this order)**
1. Problem, requirements, non-goals.
2. What already exists in the repo.
3. Options table with a **recommendation** and why.
4. Constraints and external prerequisites (owner, blocking?).
5. Risks and unknowns.
6. **Questions for the user**, each with a recommended default. Ask only what research cannot answer.
7. Sources (with versions/dates).

Before stopping, save the report as `research/<topic>.md` in the Obsidian vault (see the `obsidian-notes` skill; skip silently if no vault). Update it if the user's answers change the findings.

**GATE 1: stop.** The user confirms findings, picks the direction, answers the questions. If answers change the picture materially, update the findings briefly; do not rerun the research.

## Step 2. Design and plan (read-only), then GATE 2

Design inside the project's rules in `CLAUDE.md` (layering, typed errors, localization, no secrets in logs).

**Output (one report, in this order)**
1. **Architecture**: new/changed files per layer, interfaces first; dependency-injection registration, routes, and whether codegen is needed.
2. **Data flow**: short sequence (who calls whom), including error, cancel, retry and offline paths, and the state shown at each step.
3. **Contracts**: SDK calls and API endpoints used with request/response shape. Anything the backend must provide is a **backend ask**.
4. **State and persistence**: what is cached, where (secure storage vs memory), and what is cleared on logout and forced logout. Account switching on a shared device must not leak the previous user's data.
5. **Config and secrets**: what is configured per environment; public key vs secret; where each lives. Secrets never enter the app or repo.
6. **UI**: screens/sheets/states, reuse of shared widgets first, strings in every locale and RTL, loading/empty/error states, duplicate-tap safety.
7. **Dependencies**: every package to add or upgrade (name, version, why). Approval at this gate covers them.
8. **Milestones**: vertical slices, each ending compiling and analyzer-clean, each its own set of micro commits. Mark which can be built without external prerequisites (interface plus fake/stub).
9. **Test plan**: unit tests where practical; manual device test steps per platform and environment; what cannot be verified without external setup.
10. **User actions**: checklist of things only the user/team can do (consoles, keys, backend, test accounts), with the milestone each unblocks.
11. **Decisions** with recommended defaults, and the **estimate** (files, milestones, rough token cost).

Before stopping, save the design as `decisions/<date>-<slug>.md` in the Obsidian vault and link it to the research note.

**GATE 2: stop.** The user confirms design, dependency list and decisions. This is the last required approval.

## Steps 3-9: automatic after Gate 2

### Step 3. Setup
Add approved dependencies, platform config and generated code. Never commit secrets; public client keys only where the design says so. Use placeholders and list them under User actions if real values are unavailable.

### Step 4. Build by milestone
For each milestone, in order: models and interfaces, service, repository, view model, view. Only what the design says; no drive-by refactors. Localize all user-facing text in every locale and regenerate. Show localized messages, never raw exception text (a plain `Exception(msg)` stringifies as `"Exception: msg"`). Do not bulk-format directories or partly-formatted files; match surrounding style by hand.

### Step 5. Static checks (per milestone)
Run the analyzer on touched files and fix every new issue. `git diff --stat` must contain only the intended change; revert unrelated churn.

### Step 6. Tests
Write and run the planned tests. Run the app only if the test plan says it can be exercised without external setup. State clearly what was **not** verified on a device.

### Step 7. Independent review (read-only)
Review the full diff against `CLAUDE.md` and the Gate 2 design:
- Layering and rule violations; typed errors; localization; logging of secrets/PII.
- Every platform and environment; every locale and RTL.
- Lifecycle and state: logout, forced logout, account switching, restart, backgrounding, duplicate taps, slow/offline network, cancelled or interrupted flows.
- Anything the design assumed but nobody verified.

Fix in-scope findings and rerun Steps 5-6. Out-of-scope findings are reported, not fixed. A finding that needs a product or architecture choice is a critical decision.

### Step 8. Commit (micro commits, local only)
Follow `commit-conventions`: one concern per commit, ordered so each builds (for example deps, l10n, service, repository, view model, UI). Stage files by explicit path. Gate 2 confirmation authorizes these local commits. **Never push, open PRs or amend** unless asked.

### Step 9. Report
Append an `## Outcome` section to the vault notes (commits, what was verified and not).

- What was built, by milestone and commit.
- Check and test results; what is **not verified** (device, store, sandbox).
- **User actions still open**, in the order they unblock work.
- Manual test steps per platform and environment.
- Items needing review (translations written by Claude are always flagged), out-of-scope findings, follow-ups.

## Critical decisions

After Gate 2, **stop and ask** only when one of these is true; otherwise choose the safest option, proceed and report it.

| Stop and ask | Examples |
|-|-|
| The approved design no longer works | SDK limitation, platform rule, or backend contract differs from research |
| Product or UX behavior not covered by the design | A new screen, extra flow or pricing copy beyond what was approved |
| Scope grows materially | New feature area, or well beyond approved files/milestones |
| Dependency not in the approved list, or major version change | Anything in the manifest outside Gate 2 |
| Money, auth, security or privacy risk | Granting purchases client-side, storing secrets, changing token handling |
| Unplanned backend change | New endpoint or changed contract |
| Irreversible or outward-facing action | Push, PR, amend, delete branches or files, touching live store/console settings |
| Blocking external prerequisite reached | No key, account or backend piece (continue other milestones first) |
| Cost likely to exceed 100k tokens | Wide fan-out |
| Checks keep failing | Same failure after two fix attempts |

**Do not ask about** naming, file placement that follows `CLAUDE.md`, code style, commit order, or anything decided at the gates.

When stopping, ask once: what was found, the options, a recommended default, and what happens if the user says "go".

## Standing rules

- Treat secrets and PII as private: never log, commit, or send them to outside services.
- **Money, entitlements and balances are granted server-side.** The client shows state and asks the server to refresh; it never decides what a user has paid for.
- Report outcomes faithfully: unrun checks, unreadable files and unverified claims are stated as such.
- Research claims carry a source, version and date; unverified claims are labelled.
- Existing behavior for current users and installs is preserved unless the design says otherwise.
- Documentation files are committed only when the user asks.

## Checklist

- [ ] Step 0: request restated, attachments opened, `git status`, existing code surveyed
- [ ] Step 1: options table, dated sources, prerequisites classified, questions with defaults; research note in the vault; **Gate 1 confirmed**
- [ ] Step 2: architecture, data flow, contracts, state, config/secrets, UI, deps, milestones, tests, user actions; **Gate 2 confirmed**
- [ ] Step 3: dependencies and platform config in place
- [ ] Steps 4-6: each milestone built, analyzer clean, tests run
- [ ] Step 7: independent review done, in-scope findings fixed
- [ ] Step 8: micro commits, local only
- [ ] Step 9: report with unverified items and open user actions; vault notes updated
