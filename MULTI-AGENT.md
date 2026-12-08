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

Write when the session landed a decision or chosen path (including a temporary one), a discovery that is not already in the repo or the topic index, or used an external source. Sources are logged even when no decision landed. A later entry may override an earlier one. Keep the old entry and point `INDEX.md` at the current stance.

Skip open exploration and already-known tiny chatter. Natural-language marks:

- Hold (do not file that stretch): "Let's brainstorm", "We need to figure this out first", "What others are doing", "Just thinking out loud", "Not a decision yet". Sources found inside a hold are still logged.
- Keep (must store the conclusion): "I think we need to remember this", "This seems like the way to go", "Let's go with this", "Lock this in", "We decided". A keep phrase wins over a hold.

Match close variants. Lists are overridable via `capture.holdPhrases` and `capture.keepPhrases` in config.

1. Write entry to `~/.team-context-bank/storage/<domain>/<topic>/`
   - `YYYY-MM-DD-<username>-<slug>.md`
   - `YYYY-MM-DD-<username>-<slug>.json`
2. Update `INDEX.md` with entry metadata
3. Auto-sync runs (if `autoSync: true`)

External sources on `references` are objects: `url`, `title`, `kind` (`docs`, `site`, `forum`, `community`, `repository`), `usedFor`, `accessed`. Store the pointer and our takeaway. Do not paste the page.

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

### Primary (with native skills)
- **Cursor** — Detects `~/.cursor`, installs skill + rule, auto-sync via stop hook
- **Kiro** — Detects `.kiro/`, installs skill + steering, optional auto-sync hook

### Secondary (with instructions/rules)
- **Claude** — Detects Claude Desktop paths, installs instructions, manual sync
- **Windsurf** — Detects `.devin/`, installs rules, optional auto-sync hook
- **Cline** — Detects `.clinerules/`, installs rules, optional auto-sync hook
- **Roo** — Detects `.roo/`, installs rules, optional auto-sync hook
- **Continue** — Detects continue config, installs rules, optional auto-sync hook
- **Copilot** — Detects GitHub Copilot config, installs instructions, manual sync
- **Antigravity** — Detects Antigravity config, installs instructions, manual sync

### Extensible

To add a new agent:

1. **Detect it** — Update `scripts/detect-agents.sh` with detection logic
2. **Create assets** — Add agent-specific files to `agents/<agent-name>/`
3. **Install** — Update `scripts/install-agent-assets.sh` with install logic

That's it. Config and sync are shared — no duplication needed.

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
- `IMPLEMENTATION-NOTES.md` — Technical details
- Agent skill/rule/steering docs — See `agents/<agent-name>/`

