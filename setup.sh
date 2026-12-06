#!/usr/bin/env bash
# Interactive multi-agent setup for Team Context Bank.
# Detects available agents, creates universal config, generates agent-specific assets.

set -euo pipefail

PROTO="$(cd "$(dirname "$0")" && pwd)"
INSTALL_PATH="${HOME}/.team-context-bank"

echo
echo "╔══════════════════════════════════════════╗"
echo "║ Team Context Bank — Multi-Agent Setup    ║"
echo "╚══════════════════════════════════════════╝"
echo

# --- Detect agents ---
echo "Detecting available agents..."
AGENTS="$(bash "${PROTO}/scripts/detect-agents.sh" --json)"
CURSOR_AVAILABLE="$(echo "${AGENTS}" | python3 -c "import json, sys; print(json.load(sys.stdin)['cursor'])")"
KIRO_AVAILABLE="$(echo "${AGENTS}" | python3 -c "import json, sys; print(json.load(sys.stdin)['kiro'])")"
CLAUDE_AVAILABLE="$(echo "${AGENTS}" | python3 -c "import json, sys; print(json.load(sys.stdin)['claude'])")"

bash "${PROTO}/scripts/detect-agents.sh"
echo

# --- Resolve username ---
SUGGESTED="$(git config --global user.email 2>/dev/null | sed 's/@.*//' | tr '[:upper:]' '[:lower:]' | tr -cd 'a-z0-9-' || echo "you")"
read -r -p "Contributor username for entries [${SUGGESTED}]: " INPUT_USER
USERNAME="${INPUT_USER:-${SUGGESTED}}"

# --- Storage path ---
DEFAULT_STORAGE="${INSTALL_PATH}/storage"
read -r -p "Memory storage path [${DEFAULT_STORAGE}]: " INPUT_STORAGE
STORAGE_PATH="${INPUT_STORAGE:-${DEFAULT_STORAGE}}"
mkdir -p "${STORAGE_PATH}"

# --- Sync mode ---
echo
echo "Remote sync:"
echo "  1) Local only (evaluate locally first)"
echo "  2) Create GitHub repo (requires gh auth)"
echo "  3) Connect existing GitHub repo"
read -r -p "Choice [1]: " SYNC_CHOICE
SYNC_CHOICE="${SYNC_CHOICE:-1}"

REMOTE=""
GH_OWNER=""
GH_REPO="team-context-bank"

case "${SYNC_CHOICE}" in
  2)
    if ! command -v gh &>/dev/null || ! gh auth status -h github.com &>/dev/null 2>&1; then
      echo "gh not authenticated. Run: gh auth login"
      SYNC_CHOICE=1
    else
      GH_OWNER="$(gh api user -q .login)"
      read -r -p "GitHub owner/org [${GH_OWNER}]: " INPUT_OWNER
      GH_OWNER="${INPUT_OWNER:-${GH_OWNER}}"
      read -r -p "Repo name [team-context-bank]: " INPUT_REPO
      GH_REPO="${INPUT_REPO:-team-context-bank}"
      REMOTE="git@github.com:${GH_OWNER}/${GH_REPO}.git"
    fi
    ;;
  3)
    read -r -p "Git remote URL: " REMOTE
    if [[ "${REMOTE}" =~ github.com[:/]([^/]+)/([^/.]+) ]]; then
      GH_OWNER="${BASH_REMATCH[1]}"
      GH_REPO="${BASH_REMATCH[2]%.git}"
    fi
    ;;
esac

# --- Create universal config ---
echo
echo "Creating universal config..."
mkdir -p "${INSTALL_PATH}"
CONFIG_FILE="${INSTALL_PATH}/config.json"

python3 <<PY
import json, os
config = {
    "version": 1,
    "storagePath": "${STORAGE_PATH}",
    "username": "${USERNAME}",
    "agents": {
        "cursor": {
            "enabled": ${CURSOR_AVAILABLE},
            "configPath": "~/.cursor/team-context-bank-config.json",
            "paths": {
                "skills": "~/.cursor/skills/team-context-bank",
                "rules": "~/.cursor/rules/team-context-bank.mdc"
            }
        },
        "kiro": {
            "enabled": ${KIRO_AVAILABLE},
            "configPath": ".kiro/settings/team-context-bank.json",
            "paths": {
                "skills": ".kiro/skills/team-context-bank",
                "steering": ".kiro/steering/team-context-bank.md"
            }
        },
        "claude": {
            "enabled": ${CLAUDE_AVAILABLE},
            "paths": {
                "instructions": ".claude/team-context-bank.md"
            }
        }
    },
    "git": {
        "remote": "${REMOTE}" if "${REMOTE}" else None,
        "sync": "gh",
        "autoSync": True
    },
    "github": {
        "owner": "${GH_OWNER}" if "${GH_OWNER}" else None,
        "repo": "${GH_REPO}"
    }
}
with open("${CONFIG_FILE}", "w") as f:
    json.dump(config, f, indent=2)
    f.write("\n")
print(f"✓ Universal config → {len(config)} keys")
PY

# --- Generate agent-specific configs ---
echo "Generating agent-specific configs..."
bash "${PROTO}/scripts/generate-agent-config.sh" --force

# --- Install agent assets ---
echo "Installing agent assets..."
bash "${PROTO}/scripts/install-agent-assets.sh" --force

# --- Init git in storage ---
if [[ ! -d "${STORAGE_PATH}/.git" ]]; then
  git -C "${STORAGE_PATH}" init -b main 2>/dev/null || git -C "${STORAGE_PATH}" init
  git -C "${STORAGE_PATH}" config user.email "${USERNAME}@team-context-bank" 2>/dev/null || true
  echo "✓ git init in ${STORAGE_PATH}"
fi

# --- Copy prototype into install path ---
echo "Installing prototype files..."
mkdir -p "${INSTALL_PATH}/scripts" "${INSTALL_PATH}/docs"
cp -R "${PROTO}/scripts/"* "${INSTALL_PATH}/scripts/" 2>/dev/null || true
cp -R "${PROTO}/docs/"* "${INSTALL_PATH}/docs/" 2>/dev/null || true

# --- Cursor stop hook for auto-sync ---
if [[ ${CURSOR_AVAILABLE} -eq 1 ]]; then
  echo "Setting up Cursor auto-sync hook..."
  HOOKS_JSON="${HOME}/.cursor/hooks.json"
  mkdir -p "${HOME}/.cursor/hooks"
  
  python3 <<PY
import json, os
hooks_file = os.path.expanduser("${HOOKS_JSON}")
hook_cmd = "bash ${INSTALL_PATH}/scripts/gh-sync.sh --quiet"
data = {"version": 1, "hooks": {}}
if os.path.isfile(hooks_file):
    try:
        data = json.load(open(hooks_file))
    except json.JSONDecodeError:
        pass
data.setdefault("version", 1)
data.setdefault("hooks", {})
stop_hooks = data["hooks"].setdefault("stop", [])
# Avoid duplicates
stop_hooks = [h for h in stop_hooks if "team-context-bank" not in h.get("command", "")]
stop_hooks.append({"command": hook_cmd})
data["hooks"]["stop"] = stop_hooks
with open(hooks_file, "w") as f:
    json.dump(data, f, indent=2)
    f.write("\n")
PY
  echo "  ✓ stop hook configured"
fi

# --- Kiro hook setup (workspace) ---
if [[ ${KIRO_AVAILABLE} -eq 1 ]] && [[ -d ".kiro" ]]; then
  echo "Setting up Kiro hook..."
  mkdir -p ".kiro/hooks"
  cat > ".kiro/hooks/team-context-bank-sync.sh" <<'HOOK'
#!/usr/bin/env bash
bash ~/.team-context-bank/scripts/gh-sync.sh --quiet
HOOK
  chmod +x ".kiro/hooks/team-context-bank-sync.sh"
  echo "  ✓ Created .kiro/hooks/team-context-bank-sync.sh"
fi

echo
echo "╔══════════════════════════════════════════╗"
echo "║   Setup Complete                         ║"
echo "╚══════════════════════════════════════════╝"
echo
echo "Config:  ${CONFIG_FILE}"
echo "Storage: ${STORAGE_PATH}"
if [[ -z "${REMOTE}" ]]; then
  echo "Remote:  None (local-only)"
else
  echo "Remote:  ${REMOTE}"
fi
echo
echo "Agent config paths:"
[[ ${CURSOR_AVAILABLE} -eq 1 ]] && echo "  Cursor:  ~/.cursor/team-context-bank-config.json"
[[ ${KIRO_AVAILABLE} -eq 1 ]] && echo "  Kiro:    .kiro/settings/team-context-bank.json"
[[ ${CLAUDE_AVAILABLE} -eq 1 ]] && echo "  Claude:  .claude/team-context-bank.md"
echo
echo "Next: Share PROPOSAL.md with your team, then:"
echo "  - Cursor/Kiro: Restart to load skills"
echo "  - All agents read config from: ${CONFIG_FILE}"
echo
