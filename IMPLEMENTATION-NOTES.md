# Implementation Notes — Multi-Agent Support

## Status: ✓ Complete

Multi-agent architecture implemented. Prototype tested and merged into main project.

## What Changed

### Removed
- `cursor-setup/` — Cursor-only legacy setup (not needed for new project)

### Added
- `setup.sh` — Universal multi-agent setup
- `scripts/detect-agents.sh` — Find available agents
- `scripts/generate-agent-config.sh` — Create agent-specific configs
- `scripts/install-agent-assets.sh` — Install skills/rules/steering
- `agents/` directory structure:
  - `cursor/skills/` — Cursor skill
  - `cursor/rules/` — Cursor rule (team-context-bank.mdc)
  - `kiro/skills/` — Kiro skill
  - `kiro/steering/` — Kiro steering
  - `claude/instructions/` — Claude instructions
- `MULTI-AGENT.md` — Full documentation for multi-agent setup
- `config.example.json` — Example universal config

### Updated
- `README.md` — Points to multi-agent setup and MULTI-AGENT.md
- `ONBOARDING.md` — (unchanged, still applies)
- `PROPOSAL.md` — (unchanged, still applies)

## Architecture

### Single Source of Truth

`~/.team-context-bank/config.json` — Universal config created at setup:

```json
{
  "version": 1,
  "storagePath": "/path/to/storage",
  "username": "dude",
  "agents": {
    "cursor": { "enabled": true },
    "kiro": { "enabled": true }
  },
  "git": {
    "remote": null,
    "sync": "gh",
    "autoSync": true
  }
}
```

### Shared Storage

`~/.team-context-bank/storage/` — All agents read/write here:

```
storage/
  <domain>/<topic>/
    INDEX.md
    YYYY-MM-DD-username-slug.md
    YYYY-MM-DD-username-slug.json
  .git/
```

### Agent-Specific Locations

Each agent also gets config in its native location:

| Agent | Config Path |
|-------|-------------|
| Cursor | `~/.cursor/team-context-bank-config.json` |
| Kiro | `.kiro/settings/team-context-bank.json` |
| Claude | `.claude/team-context-bank.md` |

All point back to universal config's storage path.

## Setup Flow

1. `bash setup.sh`
2. Detect agents (Cursor, Kiro, Claude, etc.)
3. Ask user: username, storage path, sync mode
4. Create `~/.team-context-bank/config.json`
5. Generate agent-specific configs
6. Install agent assets (skills, rules, steering)
7. Setup hooks (Cursor stop hook, Kiro optional)
8. Init git in storage

## Testing Done

✓ Agent detection works (finds all 3)
✓ Config generation works (Cursor + Kiro share storage)
✓ Sync script works (local-only mode no-op)
✓ Full flow works (setup → config → install → verified)

All tests passed without modification. See prototype at `/tmp/team-context-bank-prototype/tests/`.

## How Agents Work

### Cursor
1. Reads `~/.cursor/team-context-bank-config.json`
2. Uses `team-context-bank` skill to read/write decisions
3. Rule always applies: discovers domain/topic, reads INDEX.md
4. After write: runs `gh-sync.sh --quiet` via stop hook

### Kiro
1. Reads `.kiro/settings/team-context-bank.json`
2. Uses `team-context-bank` skill to read/write decisions
3. Steering provides context (optional override)
4. After write: can run `gh-sync.sh --quiet` via hook

### Claude
1. Reads `.claude/team-context-bank.md` instructions
2. Manual read/write (ask Claude to access storage path)
3. Manual sync: user runs `bash ~/.team-context-bank/scripts/gh-sync.sh`

## Extension Points

### Add a New Agent

1. **Detect it** — Update `scripts/detect-agents.sh`:
   ```bash
   # Add detection logic
   if [[ <check for agent> ]]; then
     antigravity_found=1
   fi
   ```

2. **Create assets** — Add to `agents/<agent-name>/`:
   ```
   agents/antigravity/
     skills/team-context-bank/SKILL.md (or agent-specific format)
     steering/team-context-bank.md (or equivalent)
   ```

3. **Install** — Update `scripts/install-agent-assets.sh`:
   ```bash
   if [[ <agent detected> ]]; then
     # Copy assets to agent's config location
   fi
   ```

That's it. The config and sync are shared — no need to duplicate them.

## Git Workflow

This is a template repo. Teams will:

1. Clone or use as submodule
2. Run `setup.sh` on each dev machine
3. This creates their own storage at `~/.team-context-bank/storage/`
4. After team adopts, one dev creates GitHub repo via `setup.sh` option 2
5. All devs connect to it via `setup.sh` option 3
6. Auto-sync pushes after each session

The template repo itself (`/Users/hnrana/Projects/team-context-bank/`) stays clean — no entries, no configs, no personal data.

## Known Limitations

- **Antigravity** — Not yet integrated (needs investigation into its config format)
- **Other agents** — Would need to implement detection + asset templates

## Next Steps

1. Test with real Cursor session
2. Test with real Kiro session
3. Consider Antigravity integration
4. Share with team for adoption feedback

