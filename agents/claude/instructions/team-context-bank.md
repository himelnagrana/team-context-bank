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

Create under `storagePath/<domain>/<topic>/`:
- `YYYY-MM-DD-<username>-<slug>.md`
- `YYYY-MM-DD-<username>-<slug>.json`

Set `kind` to `decision`, `path`, `discovery`, or `sources`. Keep both files consistent.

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

