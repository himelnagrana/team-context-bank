# Agent Support Overview

Team Context Bank supports 9 major AI agents/editors. The setup script auto-detects which ones are installed and installs appropriate assets for each.

## Supported Agents

### Primary (with native skills)

| Agent | Config Path | Asset Type | Auto-Sync | Detection |
|-------|-------------|------------|-----------|-----------|
| **Cursor** | `~/.cursor/` | Skill + Rule (SKILL.md, .mdc) | Via stop hook | `~/.cursor` exists |
| **Kiro** | `.kiro/` | Skill + Steering | Optional hook | `~/.kiro` exists or `kiro` CLI |

### Secondary (with rules/instructions)

| Agent | Config Path | Asset Type | Auto-Sync | Detection |
|-------|-------------|------------|-----------|-----------|
| **Claude** | `.claude/` or Desktop | Instructions (Markdown) | Manual | `~/.claude` or `~/Library/.../Claude` |
| **Windsurf** | `.devin/` | Rules (Markdown) | Optional hook | `~/.windsurf` or `~/.devin` |
| **Cline** | `.clinerules/` | Rules (Markdown) | Optional hook | `~/.cline` or `~/.clinerules` |
| **Roo** | `.roo/` | Rules (Markdown) | Optional hook | `~/.roo` or `roo` CLI |
| **Continue** | `.continue/` | Rules (Markdown) | Optional hook | `~/.continue` or `continue` CLI |
| **Copilot** | `.copilot/` | Instructions (Markdown) | Manual | `copilot` CLI or `~/.config/copilot-cli/` |
| **Antigravity** | `.antigravity/` | Instructions (Markdown) | Manual | `antigravity` CLI or `~/.antigravity` |

## Asset Types Explained

### Skill (Cursor/Kiro)
- Native to the agent's extension system
- Reusable procedures
- Can be invoked on demand
- File: `SKILL.md`

### Rule (.mdc for Cursor)
- Always-on guidance
- Applies to every session
- Provides context automatically
- File: `.mdc` (Markdown code block format)

### Steering (Kiro)
- Global guidance for the agent
- Influences how decisions are made
- File: `.md` (Markdown)

### Rules (Windsurf/Cline/Roo/Continue)
- Configuration for the agent
- Read at session start
- File: `.md` (Markdown)

### Instructions (Claude/Copilot/Antigravity)
- System-level guidance
- Instructs the agent on what to do
- Manual read by the user or agent
- File: `.md` (Markdown)

## Setup Process

```bash
bash setup.sh
```

1. **Detect agents** — Finds all installed agents
2. **Ask user** — Username, storage path, sync mode
3. **Create universal config** — `~/.team-context-bank/config.json`
4. **Generate agent configs** — Each agent's native location
5. **Install assets** — Copy skills/rules/steering/instructions
6. **Setup hooks** — Auto-sync where applicable

## How Each Agent Works

### Cursor
1. Reads `~/.cursor/team-context-bank-config.json`
2. Rule always active (`team-context-bank.mdc`)
3. Skill available on demand (`team-context-bank` skill)
4. Auto-sync via `stop` hook after session ends

### Kiro
1. Reads `.kiro/settings/team-context-bank.json`
2. Steering provides guidance (`.kiro/steering/team-context-bank.md`)
3. Skill available on demand (`team-context-bank` skill)
4. Manual or optional auto-sync via hook

### Claude
1. Reads `.claude/team-context-bank.md` instructions
2. Manual discovery of storage at `~/.team-context-bank/storage/`
3. Manual sync: user asks Claude or runs script

### Windsurf/Cline/Roo/Continue
1. Each reads rules from their config directory
2. Manual discovery of storage
3. Optional auto-sync hook (similar to Kiro)

### Copilot/Antigravity
1. Each reads instructions from their config directory
2. Manual discovery of storage
3. Manual sync required

## Adding a New Agent

1. **Create assets directory:**
   ```
   agents/<agent-name>/
     rules/team-context-bank.md
     (or instructions/, or skills/, depending on agent)
   ```

2. **Update detection** in `scripts/detect-agents.sh`:
   ```bash
   if [[ -d "${HOME}/.agent-config" ]] || command -v agent-cli &>/dev/null; then
     agent_found=1
   fi
   ```

3. **Update installation** in `scripts/install-agent-assets.sh`:
   ```bash
   if [[ -d "${HOME}/.agent-config" ]] || command -v agent-cli &>/dev/null; then
     echo "Installing Agent assets..."
     install_agent_asset "agent" "rules" \
       "${PROTO}/agents/agent/rules/team-context-bank.md" \
       ".agent-config/team-context-bank.md"
   fi
   ```

4. **Add to documentation** (this file and others)

That's it. The universal config and sync script are shared — no duplication needed.

## Status

✓ All 9 agents implemented
✓ Detection scripts working
✓ Asset templates created
✓ Documentation complete

Ready for teams to use with any of these agents.

