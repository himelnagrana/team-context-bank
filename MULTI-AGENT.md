# Team Context Bank — Multi-Agent Support

Team Context Bank now works with Cursor, Kiro, Claude, and other LLM agents. Single shared memory, agent-specific configurations.

## Quick Start

```bash
bash setup.sh
```

Detects available agents, creates universal config, generates agent-specific assets.

## Architecture

### Universal Configuration

**File:** `~/.team-context-bank/config.json`

Single source of truth for all agents:

```json
{
  "version": 1,
  "storagePath": "/Users/YOU/.team-context-bank/storage",
  "username": "your-github-username",
  "agents": {
    "cursor": { "enabled": true },
    "kiro": { "enabled": true },
    "claude": { "enabled": false }
  },
  "git": {
    "remote": null,
    "sync": "gh",
    "autoSync": true
  }
}
```

### Shared Storage

```
~/.team-context-bank/storage/
  <domain>/<topic>/
    INDEX.md
    YYYY-MM-DD-<username>-<slug>.md
    YYYY-MM-DD-<username>-<slug>.json
  .git/
```

All agents read/write to same location. Cross-agent context discovery works.

### Agent-Specific Configs

Each agent also gets a config in its native location, auto-generated from universal config:

| Agent | Location | Format |
|-------|----------|--------|
| Cursor | `~/.cursor/team-context-bank-config.json` | JSON |
| Kiro | `.kiro/settings/team-context-bank.json` | JSON |
| Claude | `.claude/team-context-bank.md` | Markdown instructions |

These point back to the universal config storage path.

## Setup

### Interactive Setup

```bash
bash setup.sh
```

**What it does:**
1. Detects installed agents (Cursor, Kiro, Claude, etc.)
2. Asks for username, storage path, sync mode
3. Creates universal config at `~/.team-context-bank/config.json`
4. Generates agent-specific configs
5. Installs skills, rules, and steering files
6. Sets up auto-sync hooks

### Manual Setup (Advanced)

If you want to set up piece by piece:

```bash
# 1. Detect agents
bash scripts/detect-agents.sh

# 2. Create universal config manually
cp config.example.json ~/.team-context-bank/config.json
# Edit as needed

# 3. Generate agent configs from universal
bash scripts/generate-agent-config.sh

# 4. Install agent assets (skills, rules, steering)
bash scripts/install-agent-assets.sh
```

## Usage

### Session Start — Read Context

When starting work on a task related to a domain/topic:

1. Infer `domain` and `topic` from request, branch, or open files
2. Agent reads from `~/.team-context-bank/storage/<domain>/<topic>/INDEX.md`
3. Agent summarizes prior decisions

Both Cursor and Kiro have `team-context-bank` skill that does this automatically.

For Claude, manually check the storage path or ask the agent to read from it.

### Session End — Write Decision

When session involved material architecture, implementation, or design decisions:

1. Write entry to `~/.team-context-bank/storage/<domain>/<topic>/`
   - `YYYY-MM-DD-<username>-<slug>.md`
   - `YYYY-MM-DD-<username>-<slug>.json`
2. Update `INDEX.md` with entry metadata
3. Auto-sync runs (if `autoSync: true`)

Both Cursor and Kiro have `team-context-bank` skill that creates proper structure.

For Claude, manually write to storage or ask the agent to do it.

## Sync

### Auto-Sync (Default)

When `autoSync: true` in config (default):

- Agents run `bash ~/.team-context-bank/scripts/gh-sync.sh --quiet` after writing entries
- Cursor `stop` hook also runs sync as backup
- No user prompt — happens silently if remote is configured

### Manual Sync

```bash
bash ~/.team-context-bank/scripts/gh-sync.sh
```

Commits and pushes all changes to configured remote (if any).

### Local-Only Mode

If `remote: null` in config, sync skips silently. You can still use Team Context Bank for local decision tracking.

## GitHub Integration

### First Time (Local-Only)

```bash
bash setup.sh
# Choose option 1: Local only
```

Evaluate locally first. Share `PROPOSAL.md` with team.

### Once Team Adopts

```bash
gh auth login
bash setup.sh
# Choose option 2: Create GitHub repo
# or option 3: Connect existing repo
```

After that, all agents auto-sync to GitHub.

## Supported Agents

### Cursor ✓

- Detects `~/.cursor` directory
- Installs skill + rule
- Reads/writes via `team-context-bank` skill
- Auto-sync via `stop` hook

### Kiro ✓

- Detects `~/.kiro` directory or `kiro` CLI
- Installs skill + steering
- Reads/writes via `team-context-bank` skill
- Auto-sync via optional hook

### Claude ✓

- Detects `~/.claude` or Claude app directory
- Installs instructions markdown
- Manual read/write (ask Claude to access storage)
- Manual sync via script

### Others (Antigravity, etc.)

Extensible architecture. To add a new agent:

1. Create `agents/<agent-name>/` directory
2. Add asset templates (skills, rules, instructions, etc.)
3. Update `scripts/detect-agents.sh` to find the agent
4. Update `scripts/install-agent-assets.sh` to install assets

## Troubleshooting

### "Config not found"

Make sure you've run `bash setup.sh`. Check:

```bash
ls -la ~/.team-context-bank/config.json
```

### "No agents detected"

Install Cursor or Kiro first. Check what's installed:

```bash
bash scripts/detect-agents.sh
```

### Sync fails

If `gh-sync.sh` fails during push:

1. Check GitHub auth: `gh auth status`
2. If needed: `gh auth login`
3. Verify remote: `git -C ~/.team-context-bank/storage remote -v`

For local-only mode (no GitHub), sync silently skips.

### Agents not reading shared storage

Verify all configs point to same `storagePath`:

```bash
# Cursor
cat ~/.cursor/team-context-bank-config.json | grep storagePath

# Kiro
cat .kiro/settings/team-context-bank.json | grep storagePath
```

Both should point to `~/.team-context-bank/storage` (or your configured path).

## Documentation

- `PROPOSAL.md` — Why this matters, share with team
- `README.md` — Project overview
- `cursor-setup/skills/team-context-bank/storage-setup.md` — Storage backend details
- `agents/cursor/skills/team-context-bank/SKILL.md` — Cursor skill docs
- `agents/kiro/skills/team-context-bank/SKILL.md` — Kiro skill docs

