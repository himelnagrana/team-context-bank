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
- References — external sources as objects (`url`, `title`, `kind`, `usedFor`, `accessed`). Code paths and tickets may be plain strings.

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

