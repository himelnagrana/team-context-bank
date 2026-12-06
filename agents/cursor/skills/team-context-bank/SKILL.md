---
name: team-context-bank
description: Manages shared team decision journal. Read prior decisions at session start, write structured entries at session end. Auto-syncs to GitHub.
---

# Team Context Bank

Canonical store for durable technical decisions. Read before building; write after decision-heavy sessions.

## Configuration

Reads from universal config: `~/.team-context-bank/config.json`

If not found, falls back to Cursor-specific: `~/.cursor/team-context-bank-config.json`

Keys:
- `storagePath` — local memory folder
- `username` — contributor slug in filenames
- `remote` / `github.owner` + `github.repo` — set only after team adopts; `null` = local only
- `autoSync` — when true (default), push without asking

## Personal fallback

If neither config exists, use `~/.cursor/context-diary` via the `context-diary` skill.

## Session start — discover context

When the task touches a known domain, feature, ticket, or prior decision:

1. Infer `domain` and `topic` from request, open files, or branch.
2. Search `storagePath` for `<domain>/<topic>/INDEX.md`.
3. Read `INDEX.md` plus 2–3 newest `.md` entries.
4. Briefly state prior team decisions; skip for trivial tasks.

## Session end — write decisions

Write when architecture, implementation, process, or review decisions were finalized. Skip trivial chats.

Confirm it matters — if the work was straightforward with no alternatives or design choices, skip.

## Entry layout

```
<storagePath>/<domain>/<topic>/
  INDEX.md              — topic index with entry list
  YYYY-MM-DD-<username>-<slug>.md
  YYYY-MM-DD-<username>-<slug>.json
```

Update `INDEX.md` with date, author, summary, link same session.

## Required entry content

Both `.md` and `.json` must include:
- **context** — What problem or opportunity triggered the session?
- **decision** — What was decided?
- **why** — Reasons for the choice
- **alternativesConsidered** — Options rejected and why
- **followUps** — Remaining tasks or unknowns
- **references** — Code paths, tickets, or docs

Keep `.md` and `.json` consistent.

## Auto-sync

After writing or updating memory files:

1. **Do not ask** the user for permission when `autoSync` is true.
2. Run immediately: `bash ~/.team-context-bank/scripts/gh-sync.sh --quiet`
3. If `remote` is not configured (`null`), sync skips silently (local-only mode).

The Cursor `stop` hook also runs sync as a backup. Sync uses `gh`-authenticated git push.

## Templates

See `~/.team-context-bank/docs/` for full markdown and JSON templates.

