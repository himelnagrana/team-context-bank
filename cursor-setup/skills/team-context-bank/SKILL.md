---
name: team-context-bank
description: Manages the shared team context bank for reading prior decisions at session start and writing structured diary entries at session end with automatic gh sync. Use when starting work on a topic, contributing team knowledge, syncing context across members, or when the always rule triggers memory read/write.
---

# Team Context Bank

Shared decision journal. Multiple contributors append under topic directories; agents read before work and write after decision-heavy sessions.

## Quick reference

| Action | When | Where |
|--------|------|-------|
| Read | Task relates to domain/topic | `<storagePath>/<domain>/<topic>/` |
| Write | Session ends with material decisions | Same path, new dated entry |
| Sync | After every write (`autoSync: true`) | `bash <storagePath>/scripts/gh-sync.sh --quiet` |

Config: `~/.cursor/team-context-bank-config.json` — setup: `bash cursor-setup/setup.sh`

## Directory layout

```
<storagePath>/
  <domain>/<topic>/
    INDEX.md
    YYYY-MM-DD-<username>-<slug>.md
    YYYY-MM-DD-<username>-<slug>.json
```

## Username resolution

1. `username` in config
2. `TEAM_CONTEXT_BANK_USERNAME` env var
3. Git email local-part
4. Kebab-cased `git config user.name`
5. Ask once

## Session start

1. Infer domain/topic from request, files, branch
2. Glob `INDEX.md` under matching topics
3. Read 2–3 newest entries
4. Summarize prior decisions or note none found

## Session end

1. Confirm trigger conditions — skip if trivial
2. Write `.md` + `.json`, update `INDEX.md`
3. **Auto-sync without prompting**: `bash <storagePath>/scripts/gh-sync.sh --quiet`

`stop` hook also runs sync after agent completion.

## GitHub integration (`gh`)

- **Setup**: `bash cursor-setup/setup.sh` — detects Cursor, git, `gh`, optional Claude paths
- **Create remote** (after team adopts): `bash scripts/create-github-repo.sh`
- **Auto-push**: `scripts/gh-sync.sh` — commit + `git push` via `gh auth setup-git`
- **No remote yet**: local-only; present `PROPOSAL.md` to team first

`gh-sync.sh` checks repo exists via `gh api repos/OWNER/REPO` before pushing.

## INDEX.md template

```markdown
# <topic>
- domain: <domain>
- contributors: <usernames>

## Summary
<current team stance>

## Entries
| Date | Author | Summary | Entry |
|------|--------|---------|-------|
| YYYY-MM-DD | username | one-line | [slug](YYYY-MM-DD-username-slug.md) |
```

## Entry templates

See prior skill version for full markdown/json templates (context, decision, why, alternatives, follow-ups, references).

## Quality checks

- `.md` and `.json` match
- No secrets or PII
- `INDEX.md` updated same session
- Sync runs after write when `autoSync` is true

## Personal fallback

`~/.cursor/context-diary` when team config absent. See `context-diary` skill.

## Additional resources

- Team proposal (share before adoption): [PROPOSAL.md](../../../PROPOSAL.md)
- Storage backends: [storage-setup.md](storage-setup.md)
