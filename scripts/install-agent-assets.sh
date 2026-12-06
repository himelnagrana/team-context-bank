#!/usr/bin/env bash
# Install agent-specific skills, rules, steering, and instructions.
# Usage: bash install-agent-assets.sh [--force]

set -euo pipefail

FORCE="${1:-}"
PROTO="$(cd "$(dirname "$0")/.." && pwd)"

echo "╔════════════════════════════════════════════╗"
echo "║   Installing Agent-Specific Assets         ║"
echo "╚════════════════════════════════════════════╝"
echo

install_agent_asset() {
  local agent="$1"
  local asset_type="$2"
  local src="$3"
  local dst="$4"
  
  if [[ -f "${src}" ]] || [[ -d "${src}" ]]; then
    mkdir -p "$(dirname "${dst}")"
    if [[ -e "${dst}" ]] && [[ "${FORCE}" != "--force" ]]; then
      echo "  (skipped — ${dst} exists)"
    else
      rm -rf "${dst}"
      cp -R "${src}" "${dst}"
      echo "  ✓ ${asset_type} → ${dst}"
    fi
  fi
}

# --- Cursor ---
if [[ -d "${HOME}/.cursor" ]]; then
  echo "Installing Cursor assets..."
  install_agent_asset "cursor" "skills" \
    "${PROTO}/agents/cursor/skills/team-context-bank" \
    "${HOME}/.cursor/skills/team-context-bank"
  install_agent_asset "cursor" "rules" \
    "${PROTO}/agents/cursor/rules/team-context-bank.mdc" \
    "${HOME}/.cursor/rules/team-context-bank.mdc"
else
  echo "⊘ Cursor not detected"
fi

# --- Kiro ---
if [[ -d "${HOME}/.kiro" ]] || command -v kiro &>/dev/null 2>/dev/null; then
  echo "Installing Kiro assets..."
  install_agent_asset "kiro" "skills" \
    "${PROTO}/agents/kiro/skills/team-context-bank" \
    ".kiro/skills/team-context-bank"
  install_agent_asset "kiro" "steering" \
    "${PROTO}/agents/kiro/steering/team-context-bank.md" \
    ".kiro/steering/team-context-bank.md"
else
  echo "⊘ Kiro not detected"
fi

# --- Claude ---
if [[ -d "${HOME}/.claude" ]] || [[ -d "${HOME}/Library/Application Support/Claude" ]]; then
  echo "Installing Claude assets..."
  install_agent_asset "claude" "instructions" \
    "${PROTO}/agents/claude/instructions/team-context-bank.md" \
    ".claude/team-context-bank.md"
else
  echo "⊘ Claude not detected"
fi

# --- Windsurf ---
if [[ -d "${HOME}/.windsurf" ]] || [[ -d "${HOME}/.devin" ]]; then
  echo "Installing Windsurf assets..."
  install_agent_asset "windsurf" "rules" \
    "${PROTO}/agents/windsurf/rules/team-context-bank.md" \
    ".devin/rules/team-context-bank.md"
else
  echo "⊘ Windsurf not detected"
fi

# --- Cline ---
if [[ -d "${HOME}/.cline" ]] || [[ -d "${HOME}/.clinerules" ]]; then
  echo "Installing Cline assets..."
  install_agent_asset "cline" "rules" \
    "${PROTO}/agents/cline/rules/team-context-bank.md" \
    ".clinerules/team-context-bank.md"
else
  echo "⊘ Cline not detected"
fi

# --- Roo ---
if [[ -d "${HOME}/.roo" ]] || command -v roo &>/dev/null 2>/dev/null; then
  echo "Installing Roo assets..."
  install_agent_asset "roo" "rules" \
    "${PROTO}/agents/roo/rules/team-context-bank.md" \
    ".roo/rules/team-context-bank.md"
else
  echo "⊘ Roo not detected"
fi

# --- Continue ---
if [[ -d "${HOME}/.continue" ]] || command -v continue &>/dev/null 2>/dev/null; then
  echo "Installing Continue assets..."
  install_agent_asset "continue" "rules" \
    "${PROTO}/agents/continue/rules/team-context-bank.md" \
    ".continue/rules/team-context-bank.md"
else
  echo "⊘ Continue not detected"
fi

# --- Copilot ---
if command -v copilot &>/dev/null 2>&1 || [[ -f "${HOME}/.config/copilot-cli/cli_state" ]]; then
  echo "Installing Copilot assets..."
  install_agent_asset "copilot" "instructions" \
    "${PROTO}/agents/copilot/instructions/team-context-bank.md" \
    ".copilot/team-context-bank.md"
else
  echo "⊘ Copilot not detected"
fi

# --- Antigravity ---
if command -v antigravity &>/dev/null 2>&1 || [[ -d "${HOME}/.antigravity" ]]; then
  echo "Installing Antigravity assets..."
  install_agent_asset "antigravity" "instructions" \
    "${PROTO}/agents/antigravity/instructions/team-context-bank.md" \
    ".antigravity/team-context-bank.md"
else
  echo "⊘ Antigravity not detected"
fi

echo
echo "Asset installation complete."
