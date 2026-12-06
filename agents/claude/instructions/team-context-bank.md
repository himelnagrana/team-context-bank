# Team Context Bank — Claude Instructions

Shared decision journal for this project. Read at session start, write at session end.

## Configuration

Reads from `~/.team-context-bank/config.json`:
- `storagePath` — shared memory folder
- `username` — contributor slug in filenames
- `remote` — GitHub remote; `null` for local-only
- `autoSync` — when true, push without prompting

## Session start

Infer domain and topic from the request or open files. Search `storagePath/<domain>/<topic>/INDEX.md` for prior decisions.

Read INDEX.md and 2-3 newest entries to understand prior team stance. Mention relevant context at session start.

## Session end

Write decisions to `storagePath/<domain>/<topic>/` when session involved material architecture, implementation, or design choices.

Create:
- `YYYY-MM-DD-<username>-<slug>.md`
- `YYYY-MM-DD-<username>-<slug>.json`

Include context, decision, why, alternatives, follow-ups, references in both files.

Update `INDEX.md` with date, author, summary, link.

## Manual sync

After writing entries, run:

```bash
bash ~/.team-context-bank/scripts/gh-sync.sh --quiet
```

This commits and pushes to GitHub if `remote` is configured.

## Setup

```bash
bash ~/.team-context-bank/setup.sh
```

This generates workspace config and installs Claude instructions.

## Full documentation

See `~/.team-context-bank/docs/` for templates and details.

