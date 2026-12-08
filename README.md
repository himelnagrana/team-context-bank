# Team Context Bank

A shared decision journal for teams. Works with any LLM agent: Cursor, Kiro, Claude, Windsurf, Cline, Roo, Continue, Copilot, Antigravity, and more. Agents read prior team decisions before work and write decisions, chosen paths, discoveries, and the external sources a session used.

This repo holds the setup kit, not team decisions. Start with [PROPOSAL.md](PROPOSAL.md) to decide whether your team wants it. Use [ONBOARDING.md](ONBOARDING.md) after the team adopts.

## What is in this repo

| Path | What it is |
|------|------------|
| `PROPOSAL.md` | The idea, trade-offs, and questions for your team |
| `ONBOARDING.md` | Steps for each developer after adoption |
| `MULTI-AGENT.md` | Setup guide for all supported agents |
| `agents/` | Agent-specific assets (skills, rules, steering, instructions) |
| `scripts/` | Setup, detection, and sync scripts |
| `LICENSE` | MIT license |

## Quick Start

```bash
bash setup.sh
```

Auto-detects installed agents, creates universal config at `~/.team-context-bank/config.json`, and installs agent-specific assets for each one found.

See [MULTI-AGENT.md](MULTI-AGENT.md) for full setup details.

## How it works

1. **Session start** — Agent discovers prior decisions from shared storage
2. **Session end** — Agent writes a decision, path, discovery, or the sources that were used. Open brainstorms and already-known tiny chatter stay out. Say "this seems like the way to go" to force a write, or "let's brainstorm" to hold that stretch.
3. **Auto-sync** — Changes push to GitHub automatically (if configured)

## Storage layout

Your team's memory holds decisions in domain/topic folders:

```
<storagePath>/<domain>/<topic>/
  INDEX.md                    ← topic summary
  YYYY-MM-DD-<username>-<slug>.md
  YYYY-MM-DD-<username>-<slug>.json
```

Each entry records: context, decision, why, alternatives, follow-ups, references. External sources store a URL, title, kind, one-line takeaway, and the date accessed. Never store secrets, personal data, or pasted page content.

## Setup on each machine

After team adopts:

```bash
bash setup.sh
```

Choose: local-only (evaluate), create GitHub repo, or connect existing repo. Setup installs assets for all detected agents.

## 9 Supported Agents

Cursor, Kiro, Claude, Windsurf, Cline, Roo, Continue, Copilot, Antigravity — setup auto-detects which are installed and configures each one.

See [MULTI-AGENT.md](MULTI-AGENT.md) for agent details and [AGENT-SUPPORT.md](AGENT-SUPPORT.md) for compatibility matrix.

## GitHub Integration (Optional)

After team adopts, one person creates a private GitHub repo:

```bash
gh auth login
# Run setup.sh and choose option 2: Create GitHub repo
```

Others connect to it:

```bash
bash setup.sh
# Choose option 3: Connect existing GitHub repo
# Paste the remote URL
```

Auto-sync pushes after each session when configured. For local-only mode, skip GitHub entirely.

## Before sharing

- Never commit personal entries or config to public repos
- Create team repo as private
- Review entries for sensitive details before pushing

## Inspiration

The capture rule (store decisions, chosen paths, discoveries, and sources; leave open exploration out; keep an older entry when a later one overrides it) was inspired by [mbank](https://github.com/PavlovicDzFilip/mbank). mbank is a separate MCP memory server. This repo does not include its code.

## License

[MIT](LICENSE). Copyright (c) 2026 Himel Nag Rana.

## Status

Setup kit ready for teams using any supported agent. Not yet adopted by any team.
