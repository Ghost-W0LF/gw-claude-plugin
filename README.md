# gw-claude-plugin

Reusable working rules for Claude Code, packaged as plugins. Install once in a new project instead of re-teaching Claude the same rules every time.

## Quick start (run this first)

Requires Claude Code. The repo is public, so no GitHub login or `gh` setup is needed.

**1. Add the marketplace and install the plugin.** Inside a Claude Code session in your project:

```
/plugin marketplace add Ghost-W0LF/gw-claude-plugin
/plugin install playbook-core@gw-claude-plugin
```

Flutter + Stacked project? Also install the Flutter pack:

```
/plugin install playbook-flutter-stacked@gw-claude-plugin
```

**2. Initialize the project:**

```
/playbook-core:init
/playbook-flutter-stacked:init     # Flutter projects only
```

**3. Check it worked:**
- `/plugin` → Installed tab lists the plugin(s).
- Start a new session; the core rules are injected automatically at session start.
- `CLAUDE.md` now has a `playbook-core` block and `docs/CHANGELOG.md` exists.

Done. From now on Claude follows the rules in this project without further teaching.

## What you get

| Plugin | Contents |
|---|---|
| `playbook-core` | Skills `bugfix-playbook`, `feature-playbook`, `changelog-upkeep`, `commit-conventions`, `project-hygiene`, `obsidian-notes`, `grill-me`, `loop-engineering`, `subagent-playbook`; agents `independent-reviewer`, `hygiene-auditor`, `flow-verifier`; a SessionStart hook that keeps the core rules always-on; `/playbook-core:init`, `/playbook-core:loop-init` |
| `playbook-flutter-stacked` (opt-in) | Skills `flutter-stacked-architecture`, `flutter-ui-conventions`, `flutter-ui-component`, `flutter-layer-commits`; agents `mvvm-auditor`, `l10n-checker`; `/playbook-flutter-stacked:init` |
| `playbook-research` (opt-in) | Skills `firecrawl-market-research`, `competitive-analysis-financial`, `competitive-analysis-office`, `lead-research-assistant`, `devtools-business-model` |

### The rules, in short

- **Module changelogs:** every feature module has a `CHANGELOG.md` at its root, created with the module and updated in the same change as the code (files, current behavior, chronological changes, decisions, known gaps).
- **App-level changelog:** a change touching more than one module also gets an entry in `docs/CHANGELOG.md`.
- **Docs in step with code:** update `CLAUDE.md` (and any screens/flows doc) when flow, architecture, tech or routes change.
- **Bug fixes (`bugfix-playbook`):** intake, then root cause + proposed fix, which the user confirms (the one gate). Implement, static checks, independent diff review, local micro-commits and a report then run automatically, stopping only for critical decisions (scope growth, auth/security risk, API contract change, new dependency, push/PR).
- **New features (`feature-playbook`):** intake, research with an options table and dated sources (Gate 1), design and plan with milestones, contracts and user actions (Gate 2). Setup, milestone builds, checks, tests, review, local micro-commits and a report then run automatically, stopping only for critical decisions.
- **Obsidian notes (`obsidian-notes`):** research, root-cause findings and design decisions are saved to the vault (`$OBSIDIAN_VAULT`, default `~/Documents/Obsidian Vault`) under `<stack>/research|findings|decisions` (organized by tech stack such as `flutter`, not by project) while the playbooks run. No secrets or PII; the vault is never committed or pushed unless asked (Obsidian Git syncs it).
- **Loop engineering (`loop-engineering`):** scaffold an unattended slice loop with `/playbook-core:loop-init`: a spec with checkbox slices, file-based memory, a scoped verifier script (audited by a separate read-only agent before the first pass), an independent read-only reviewer (`VERDICT: PASS|FAIL`) and a runner (`tool/loop/loop.sh`) that stops on `BLOCKED`, `STOP_REVIEW`, `REVIEW_FAIL` or `DONE`. One slice and one commit per pass; the reviewer catches what scripts can't (for example used-but-undefined symbols).
- **Commits:** Conventional Commits, small logical commits, only when asked, never push unless asked, never commit secrets.
- **Flutter pack:** strict MVVM (Service → Repository → ViewModel → View), `flutter_screenutil` sizing, color tokens only, reusable widgets in `base/widgets/`, one commit per architectural layer.

## What `init` does

`/playbook-core:init` is idempotent:
1. Adds (or refreshes) a block between `<!-- playbook-core:start -->` and `<!-- playbook-core:end -->` in the project's `CLAUDE.md`. Nothing outside the markers is touched.
2. Creates `docs/CHANGELOG.md` from the template if it doesn't exist.
3. Lists existing modules that have no `CHANGELOG.md` and asks before creating starter ones.
4. Never commits.

`/playbook-flutter-stacked:init` does the same for the Flutter block (`<!-- playbook-flutter-stacked:start/end -->`) and tells you if your project's package name, color-token class or base widget folder differ from the defaults.

Project-specific values (package name, folder names, token names) belong in the project's own `CLAUDE.md`; it wins over the plugin defaults.

## Updating the rules

1. Edit files in this repo, bump `version` in the affected `plugin.json` (installed copies only update when it changes), commit and push.
2. In each project: `/plugin marketplace update gw-claude-plugin`.
3. Re-run `/playbook-core:init` to refresh the `CLAUDE.md` block.

Third-party marketplaces have auto-update off by default; enable it under `/plugin` → Marketplaces if you want it.

## Try changes locally before pushing

```bash
claude plugin validate .
claude plugin validate plugins/playbook-core
claude plugin marketplace add ./path/to/gw-claude-plugin
```

## Troubleshooting

- **"Failed to clone" / network errors:** `owner/repo` shorthand tries SSH first. If you have no GitHub SSH key, launch Claude Code with `CLAUDE_CODE_PLUGIN_PREFER_HTTPS=1` (set before it starts). If you later make the repo private again, you need a working git credential for github.com (`gh auth login && gh auth setup-git`, or any stored HTTPS credential).
- **Plugin not found:** the part after `@` is the marketplace name (`gw-claude-plugin`), not the plugin name.
- **Rules not showing in a session:** start a fresh session (the hook runs at session start); `claude --debug` shows hook output.
- **Remove:** `claude plugin marketplace remove gw-claude-plugin`.

## Layout

```
.claude-plugin/marketplace.json
plugins/
  playbook-core/             skills/ agents/ commands/ hooks/ scripts/ context/
  playbook-flutter-stacked/  skills/ agents/ commands/
```

## Adding a stack pack

Copy `plugins/playbook-flutter-stacked`, rename it, replace its skills, update its `init` command (it embeds the CLAUDE.md block and markers), and add it to `.claude-plugin/marketplace.json`.
