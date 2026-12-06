---
name: team-context-bank
description: Manages shared team decision journal. Read prior decisions at session start, write structured entries at session end. Auto-syncs to GitHub.
---

# Team Context Bank for Kiro

Canonical store for durable technical decisions. Read before building; write after decision-heavy sessions.

## Configuration

Reads from universal config at session start:
- `~/.team-context-bank/config.json` (universal)
- Fallback: `.kiro/settings/team-context-bank.json` (workspace)

Keys:
- `storagePath` — shared memory folder
- `username` — contributor slug in filenames
- `remote` — GitHub remote; `null` for local-only
- `autoSync` — when true, push without prompting

## Session start — discover context

When task relates to a known domain, feature, or decision:

1. Infer `domain` and `topic` from request, branch, or open files.
2. Search `storagePath/<domain>/<topic>/INDEX.md`.
3. Read INDEX.md plus 2–3 newest entries.
4. Summarize prior decisions; skip trivial tasks.

## Session end — write decisions

Write when session concluded with material architecture, implementation, process, or design decisions.

Skip if work was straightforward without alternatives or significant choices.

## Entry structure

```
<storagePath>/<domain>/<topic>/
  INDEX.md                           — topic index
  YYYY-MM-DD-<username>-<slug>.md    — decision record
  YYYY-MM-DD-<username>-<slug>.json  — structured data
```

Update `INDEX.md` same session with date, author, summary, link.

## Required content

Both `.md` and `.json` files must include:

- **context** — Problem or opportunity triggering the decision
- **decision** — What was decided and why
- **why** — Specific reasons
- **alternativesConsidered** — Options rejected and justification
- **followUps** — Remaining tasks or unknowns
- **references** — Code paths, issues, docs

## Auto-sync to GitHub

After writing entries:

1. Do not prompt when `autoSync` is true.
2. Run: `bash ~/.team-context-bank/scripts/gh-sync.sh --quiet`
3. If `remote` is `null`, sync skips silently (local-only).

Kiro hook can also run sync after agent completion.

## Setup

```bash
bash ~/.team-context-bank/setup.sh
```

This generates workspace config and installs Kiro skills.

## Templates and details

See `~/.team-context-bank/docs/` for full entry templates.

