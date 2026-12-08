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
- `capture.holdPhrases` / `capture.keepPhrases` — natural-language marks. Defaults are in the write section.

## Personal fallback

If neither config exists, use `~/.cursor/context-diary` via the `context-diary` skill.

## Session start — discover context

When the task touches a known domain, feature, ticket, or prior decision:

1. Infer `domain` and `topic` from request, open files, or branch.
2. Search `storagePath` for `<domain>/<topic>/INDEX.md`.
3. Read `INDEX.md` plus 2–3 newest `.md` entries.
4. Briefly state prior team decisions; skip for trivial tasks.

## Session end - what to write

Bias toward a trail a later teammate can follow, including solo work and temporary calls. A later entry may override an earlier one. Keep the old entry. Point the `INDEX.md` summary at the current stance.

Write an entry when any of these happened:

- A decision or chosen path, including a temporary one.
- A discovery that is not already in the repo, the docs, or this topic index.
- The session used an external source (docs, website, community, forum, repository). Log sources even when no decision landed. If the session was only research, write a short sources entry.

One entry per decision, path, discovery, or source set. Distill into context, decision, why, alternatives, follow-ups, references. Do not archive the transcript.

Skip only open exploration that has not landed, and already-known tiny chatter: walkthroughs of known code, typo fixes, and implementation talk with no choice, no finding, and no source.

### Phrase marks

Match the meaning, including close variants. Read `capture.holdPhrases` and `capture.keepPhrases` from config when present. Otherwise use these defaults.

**Hold** (do not file this stretch of talk): "Let's brainstorm", "We need to figure this out first", "What others are doing", "Just thinking out loud", "Not a decision yet". A hold lasts until a decision lands or a keep phrase appears. Sources found inside a hold are still logged.

**Keep** (must store the conclusion around this phrase): "I think we need to remember this", "This seems like the way to go", "Let's go with this", "Lock this in", "We decided". A keep phrase wins over a hold.

### References

Every external source used in the session is an object on `references`: `url`, `title`, `kind` (`docs`, `site`, `forum`, `community`, or `repository`), `usedFor` (one line), `accessed` (`YYYY-MM-DD`). Store the pointer and our takeaway. Do not paste the page. Code paths and tickets may stay plain strings. No secrets or personal data.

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
- **kind** — `decision`, `path`, `discovery`, or `sources`
- **context** — What problem or opportunity triggered the session?
- **decision** — What was decided? For a sources-only entry, what the sources settled.
- **why** — Reasons for the choice
- **alternativesConsidered** — Options rejected and why
- **followUps** — Remaining tasks or unknowns
- **references** — External sources as objects (`url`, `title`, `kind`, `usedFor`, `accessed`). Code paths and tickets may be plain strings.

Keep `.md` and `.json` consistent.

## Auto-sync

After writing or updating memory files:

1. **Do not ask** the user for permission when `autoSync` is true.
2. Run immediately: `bash ~/.team-context-bank/scripts/gh-sync.sh --quiet`
3. If `remote` is not configured (`null`), sync skips silently (local-only mode).

The Cursor `stop` hook also runs sync as a backup. Sync uses `gh`-authenticated git push.

## Templates

See `~/.team-context-bank/docs/` for full markdown and JSON templates.

