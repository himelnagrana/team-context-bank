# Team Context Bank — Storage Setup

## Before adoption

Use **local only** (`remote: null`). Share [PROPOSAL.md](../../../PROPOSAL.md) with the team. No GitHub repo required.

## After adoption: GitHub (recommended)

```bash
gh auth login
bash ~/.cursor/team-context-bank/cursor-setup/setup.sh   # option 2
# or
bash ~/.cursor/team-context-bank/scripts/create-github-repo.sh
```

Creates a private repo via `gh api`, wires config, pushes initial content.

### Config

```json
{
  "storagePath": "/Users/you/.cursor/team-context-bank",
  "username": "jdoe",
  "remote": "git@github.com:YOUR_ORG/team-context-bank.git",
  "sync": "git",
  "autoSync": true,
  "github": { "owner": "YOUR_ORG", "repo": "team-context-bank" }
}
```

### Auto-sync

`scripts/gh-sync.sh` commits and pushes via `gh`-authenticated git. Runs:

- After every memory write (agent rule — no user prompt)
- On Cursor `stop` hook (session end backup)

## Alternatives

| Backend | Notes |
|---------|-------|
| Google Drive | Set `storagePath` to synced folder; `autoSync` may not apply |
| In-project `.cursor/team-context-bank` | Colocate with product repo |

## Interactive detection

`cursor-setup/setup.sh` reads your local Cursor install, git identity, and `gh` auth automatically.
