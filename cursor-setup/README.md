# Team Context Bank — Cursor Setup

**For you:** run interactive setup on your machine.  
**For your team:** share [PROPOSAL.md](../PROPOSAL.md) first — adoption is their choice.

## Interactive setup

```bash
bash ~/.cursor/team-context-bank/cursor-setup/setup.sh
```

Detects:

- `~/.cursor` — rules, skills, context-diary entry count
- Git `user.name` / `user.email` → suggested username
- `gh auth status` → GitHub login
- Claude paths (`~/.claude`, `~/Library/Application Support/Claude`) when present

Offers:

1. **Local only** — evaluate / present proposal (no GitHub repo)
2. **Create GitHub repo** — via `gh api` when authenticated
3. **Connect existing repo**

Installs rules, skills, config, and a `stop` hook that auto-runs `gh-sync.sh` after each agent session.

## Detect only

```bash
bash cursor-setup/detect-environment.sh
bash cursor-setup/detect-environment.sh --json
```

## After team adopts GitHub

```bash
gh auth login
bash ~/.cursor/team-context-bank/scripts/create-github-repo.sh
```

## Auto-sync

When `autoSync: true` in config (default):

- Agents run `scripts/gh-sync.sh --quiet` after writing entries — **no user prompt**
- Cursor `stop` hook runs the same script as backup

Local-only mode (`remote: null`) skips push silently.

## Legacy

`install.sh` delegates to `setup.sh`.
