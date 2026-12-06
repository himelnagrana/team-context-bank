# Team Context Bank — Kiro Steering

Canonical store for durable technical decisions. Read before building; write after decision-heavy sessions.

## Configuration

Reads from universal config: `~/.team-context-bank/config.json`

Fallback: `.kiro/settings/team-context-bank.json`

- `storagePath` — shared memory folder
- `username` — contributor slug in filenames
- `remote` — GitHub remote; `null` = local-only
- `autoSync` — when true (default), push without asking

## Session start — discover context

When task relates to domain, feature, or prior decision:

1. Infer `domain` and `topic` from request, branch, or files.
2. Search `storagePath` for `<domain>/<topic>/INDEX.md`.
3. Read INDEX.md plus 2–3 newest entries.
4. Briefly state prior team decisions; skip trivial tasks.

## Session end — write decisions

Write when session finalized material architecture, implementation, or design decisions.

Skip trivial work with no alternatives.

## Entry layout

```
<storagePath>/<domain>/<topic>/
  INDEX.md
  YYYY-MM-DD-<username>-<slug>.md
  YYYY-MM-DD-<username>-<slug>.json
```

Update INDEX.md with date, author, summary, link same session.

## Required entry content

Both files must include:
- Context — what triggered the decision
- Decision — what was decided and why
- Alternatives considered — options rejected and why
- Follow-ups — remaining tasks
- References — code paths, tickets, docs

## Auto-sync

After writing entries, run without prompting (when `autoSync: true`):

```bash
bash ~/.team-context-bank/scripts/gh-sync.sh --quiet
```

If `remote` is `null`, sync skips silently (local-only mode).

## Setup

```bash
bash ~/.team-context-bank/setup.sh
```

