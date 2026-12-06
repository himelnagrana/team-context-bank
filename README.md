# Team Context Bank

A shared decision journal for teams that use Cursor or Claude with AI agents. Agents read prior team decisions before they start work, and write new decisions when a session settles something important.

This repo holds the setup kit, not any team's decisions. Start with [PROPOSAL.md](PROPOSAL.md) to decide whether your team wants it. Use [ONBOARDING.md](ONBOARDING.md) after the team adopts it.

## What is in this repo

| Path | What it is |
|------|------------|
| `PROPOSAL.md` | The idea, the trade-offs, and the questions for your team |
| `ONBOARDING.md` | Steps for each developer after adoption |
| `cursor-setup/` | Interactive setup, Cursor rules, and skills |
| `scripts/` | Sync and repo-creation helpers (`gh` based) |

## Quick start (local only)

Run the setup and choose **local only** until your team agrees:

```bash
git clone <this-repo-url> ~/team-context-bank-kit
bash ~/team-context-bank-kit/cursor-setup/setup.sh
```

Detect what is installed without changing anything:

```bash
bash cursor-setup/detect-environment.sh
bash cursor-setup/detect-environment.sh --json
```

## Layout of a team's memory repo

Your team's memory repo holds decisions, not this kit. It uses one folder per domain and topic:

```
<domain>/<topic>/
  INDEX.md
  YYYY-MM-DD-<username>-<slug>.md
  YYYY-MM-DD-<username>-<slug>.json
```

Each entry records the context, the decision, why it was made, the alternatives, follow-ups, and references. Entries never hold secrets, tokens, or personal data.

## Connecting a GitHub repo (after adoption)

Create the team repo as **private**, then connect it on each machine:

```bash
gh auth login
bash ~/team-context-bank-kit/scripts/create-github-repo.sh
```

Set `storagePath`, `username`, and the remote in `~/.cursor/team-context-bank-config.json`. Use `cursor-setup/team-context-bank-config.example.json` as the starting point.

## Auto-sync

When `autoSync` is `true`, the agent runs `scripts/gh-sync.sh --quiet` after it writes an entry. Local-only mode (`remote: null`) skips the push without an error.

## Before you share your own copy

- Do not commit your personal entries, config, or `.env` files to a shared repo.
- Create the team repo as private unless the whole team has agreed to public.
- Review entries for employer, client, or customer details before pushing.

## Status

Idea and setup kit. Not adopted by any team yet.
