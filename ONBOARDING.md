# Team Context Bank — Onboarding

Use this after the team accepts [PROPOSAL.md](PROPOSAL.md) and creates a GitHub repo (or decides on local-only).

## For each developer

### Step 1: Get the setup kit

Clone or download this repo:

```bash
git clone <this-repo-url> ~/team-context-bank-kit
cd ~/team-context-bank-kit
```

Or if already cloned:

```bash
cd ~/team-context-bank-kit
```

### Step 2: Run setup

```bash
bash setup.sh
```

The script will:
1. Detect your installed agents (Cursor, Kiro, Claude, etc.)
2. Ask for your username, storage path, and sync mode
3. Create `~/.team-context-bank/config.json`
4. Install agent-specific assets
5. Set up auto-sync hooks (where applicable)

### Step 3: Connect to team repo (if team has GitHub)

If the team has already created a GitHub repo:

```bash
bash setup.sh
```

Choose **option 3: Connect existing GitHub repo** and paste the remote URL.

If you're setting up the GitHub repo:

```bash
bash setup.sh
```

Choose **option 2: Create GitHub repo** (requires `gh auth login`).

### Step 4: Verify

Check that your agent is configured:

```bash
# For Cursor
cat ~/.cursor/team-context-bank-config.json | grep storagePath

# For Kiro (from workspace)
cat .kiro/settings/team-context-bank.json | grep storagePath

# For Claude or others
cat ~/.team-context-bank/config.json | grep storagePath
```

Restart your agent. All should point to `~/.team-context-bank/storage`.

## After setup

- **Start a session** — Use your agent normally
- **At session end** — The agent logs decisions, chosen paths, discoveries, and sources that were used, including temporary calls a later entry can override. Say "this seems like the way to go" to force a write, or "let's brainstorm" to keep that stretch out of the bank.
- **Auto-sync** (if configured) — Changes push to GitHub without prompting
- **Read prior context** — Next session, agent will discover and summarize prior decisions

## Troubleshooting

**"Config not found"**
```bash
ls -la ~/.team-context-bank/config.json
```

**"My agent didn't install"**
Check that it's actually installed:
```bash
bash scripts/detect-agents.sh
```

**"Sync failed"**
Make sure `gh` is authenticated:
```bash
gh auth status
```

For local-only mode, sync skips silently — no error.

## Support

See [MULTI-AGENT.md](MULTI-AGENT.md) for full setup guide.
See [AGENT-SUPPORT.md](AGENT-SUPPORT.md) for agent compatibility.
