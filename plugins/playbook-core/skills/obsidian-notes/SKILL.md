---
name: obsidian-notes
description: Record research, findings, decisions and bug root causes as notes in the user's Obsidian vault while coding or researching. Use whenever you finish research, confirm a root cause, make a design decision, or learn something non-obvious about the project, so it is captured in the vault as well as the chat.
---

# Obsidian notes

The user keeps a personal knowledge vault (a git repo, synced between machines by the Obsidian Git plugin). Findings and research must land there **while the work happens**, not only in chat.

## Locate the vault

1. `$OBSIDIAN_VAULT` if set, else `~/Documents/Obsidian Vault`.
2. The session-start hook prints `Obsidian vault: <path>` when it exists. If it does not exist or is not writable, say so once, keep working, and skip note-writing. Never create a vault yourself.
3. If a write is denied because the path is outside the working directory, tell the user to run `/add-dir "<vault path>"`; do not retry in a loop.

## Layout

```
<vault>/<stack>/research/<topic>.md
<vault>/<stack>/findings/<YYYY-MM-DD>-<slug>.md
<vault>/<stack>/decisions/<YYYY-MM-DD>-<slug>.md
```

Notes are organized **by tech stack, not by project**, so knowledge is reusable across projects.

- `<stack>` is the primary framework or language of the work, lowercase: `flutter` (pubspec.yaml), `react`, `node`, `python`, `android`, `ios`, and so on. Detect it from the repo's manifests; reuse an existing vault folder when one matches.
- Notes about a tool rather than the app stack (Claude Code, git, Obsidian, CI) go in a folder named for that tool, e.g. `claude-code/`.
- A note spanning stacks goes in the main one and links to the others with `[[wikilinks]]`.
- The project it came from goes in frontmatter (`project:`) and tags, never in the folder path.
- Create missing folders. Slugs are lowercase-kebab.

## When to write (automatic, no need to ask)

| Moment | Note |
|-|-|
| Research finished (feature-playbook Gate 1, or any investigation) | `research/<topic>.md`: options, recommendation, sources with versions and dates |
| Root cause found (bugfix-playbook Step 1) | `findings/<date>-<slug>.md`: symptom, root cause with `file:line`, confirmed or hypothesis, proposed fix |
| Design decided (feature-playbook Gate 2) or a non-obvious choice made | `decisions/<date>-<slug>.md`: decision, alternatives rejected, why |
| Work finished or a hypothesis was proven wrong | Append an `## Outcome` section to the existing note (commits, what was verified and not) |

Update an existing note instead of making a duplicate. Do this as part of the step, not as a separate chore at the end.

## Note format

```markdown
---
date: YYYY-MM-DD
stack: <stack>
project: <project>   # repo the note came from, e.g. breathe-out
type: research | finding | decision
status: draft | confirmed | resolved | superseded
tags: [<stack>, <area>]
---

# <Title>

<body: short, scannable, headings and bullets>

## Related
- [[other-note]] links to notes in the vault
- Code: `path/to/file.dart:123` (repo-relative)
- Commits: short hashes
```

- Use `[[wikilinks]]` to related notes; link new notes from an existing one when it exists.
- Reference code as repo-relative `path:line`; do not paste large code blocks.
- Mark claims **confirmed** or **hypothesis**; keep source, version and date for research.

## Never

- Never write tokens, keys, passwords, PII or real user data into the vault. It syncs to other devices and a git remote. Redact or describe instead.
- Never delete or rewrite the user's own notes; only create notes in `<stack>/` and append to notes you created.
- Never commit or push the vault. Obsidian Git handles sync. Commit it only when the user asks, with a Conventional Commit message.
- Keep it short: a note records what the future reader needs, not a transcript.
