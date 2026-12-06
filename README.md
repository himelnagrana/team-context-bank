# Team Context Bank

A shared decision journal for teams. Works with Cursor, Kiro, Claude, and other LLM agents. Agents read prior team decisions before they start work, and write new decisions when a session settles something important.

This repo holds the setup kit, not any team's decisions. Start with [PROPOSAL.md](PROPOSAL.md) to decide whether your team wants it. Use [ONBOARDING.md](ONBOARDING.md) after the team adopts it.

## What is in this repo

| Path | What it is |
|------|------------|
| `PROPOSAL.md` | The idea, the trade-offs, and the questions for your team |
| `ONBOARDING.md` | Steps for each developer after adoption |
| `MULTI-AGENT.md` | Setup for Cursor, Kiro, Claude, and other agents |
| `agents/` | Agent-specific assets (skills, rules, steering) |
| `scripts/` | Shared sync and agent detection |

## Quick Start

```bash
bash setup.sh
```

Detects your installed agents (Cursor, Kiro, Claude, etc.), creates a universal config at `~/.team-context-bank/config.json`, and installs agent-specific assets.

See [MULTI-AGENT.md](MULTI-AGENT.md) for full details.

## Layout of team memory

Your team's memory repo holds decisions in one folder per domain and topic:

```
<storagePath>/<domain>/<topic>/
  INDEX.md
  YYYY-MM-DD-<username>-<slug>.md
  YYYY-MM-DD-<username>-<slug>.json
```

Each entry records context, decision, why, alternatives, follow-ups, and references. Never store secrets, tokens, or personal data.

## Setup

1. Run `bash setup.sh`
2. Answer prompts: username, storage path, sync mode
3. Agents will auto-detect and install their own skills/rules/steering
4. Start a session with any agent and use the `team-context-bank` skill

## Supported Agents

- **Cursor** — skill + rule + auto-sync hook
- **Kiro** — skill + steering + optional hook
- **Claude** — instructions + manual sync

Add more agents by extending `scripts/detect-agents.sh` and `agents/` directory.

## GitHub Integration

After team adopts, connect a GitHub repo:

```bash
gh auth login
# Edit config: set remote in ~/.team-context-bank/config.json
```

Auto-sync pushes after each session when `autoSync: true`.

For local-only mode, set `remote: null` in config.

## Before You Share

- Do not commit personal entries or config to public repos
- Create team repo as private
- Review entries for sensitive details before pushing

## Status

Idea and setup kit. Not adopted by any team yet.
