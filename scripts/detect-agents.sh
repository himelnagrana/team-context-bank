#!/usr/bin/env bash
# Detect available LLM agents on this system.
# Usage: bash detect-agents.sh [--json]

set -euo pipefail

JSON_OUTPUT="${1:-}"

# Track detection
cursor_found=0
kiro_found=0
claude_found=0
windsurf_found=0
cline_found=0
roo_found=0
continue_found=0
copilot_found=0
antigravity_found=0

# --- Cursor ---
if [[ -d "${HOME}/.cursor" ]]; then
  cursor_found=1
fi

# --- Kiro ---
if [[ -d "${HOME}/.kiro" ]] || command -v kiro &>/dev/null; then
  kiro_found=1
fi

# --- Claude ---
if [[ -d "${HOME}/.claude" ]] || [[ -d "${HOME}/Library/Application Support/Claude" ]]; then
  claude_found=1
fi

# --- Windsurf (Codeium's Windsurf) ---
if [[ -d "${HOME}/.windsurf" ]] || [[ -d "${HOME}/.devin" ]]; then
  windsurf_found=1
fi

# --- Cline ---
if [[ -d "${HOME}/.cline" ]] || [[ -d "${HOME}/.clinerules" ]]; then
  cline_found=1
fi

# --- Roo (Codeium) ---
if [[ -d "${HOME}/.roo" ]] || command -v roo &>/dev/null 2>&1; then
  roo_found=1
fi

# --- Continue ---
if [[ -d "${HOME}/.continue" ]] || command -v continue &>/dev/null 2>&1; then
  continue_found=1
fi

# --- Copilot (GitHub Copilot CLI) ---
if command -v copilot &>/dev/null 2>&1 || [[ -f "${HOME}/.config/copilot-cli/cli_state" ]]; then
  copilot_found=1
fi

# --- Antigravity ---
if command -v antigravity &>/dev/null 2>&1 || [[ -d "${HOME}/.antigravity" ]]; then
  antigravity_found=1
fi

if [[ "${JSON_OUTPUT}" == "--json" ]]; then
  python3 <<PY
import json
agents = {
    "cursor": ${cursor_found},
    "kiro": ${kiro_found},
    "claude": ${claude_found},
    "windsurf": ${windsurf_found},
    "cline": ${cline_found},
    "roo": ${roo_found},
    "continue": ${continue_found},
    "copilot": ${copilot_found},
    "antigravity": ${antigravity_found}
}
print(json.dumps(agents, indent=2))
PY
else
  echo "╔════════════════════════════════╗"
  echo "║   Available LLM Agents         ║"
  echo "╚════════════════════════════════╝"
  echo
  
  [[ ${cursor_found} -eq 1 ]] && echo "✓ Cursor      (${HOME}/.cursor)"
  [[ ${kiro_found} -eq 1 ]] && echo "✓ Kiro        (${HOME}/.kiro or CLI)"
  [[ ${claude_found} -eq 1 ]] && echo "✓ Claude      (~/.claude or ~/Library/...)"
  [[ ${windsurf_found} -eq 1 ]] && echo "✓ Windsurf    (~/.windsurf or ~/.devin)"
  [[ ${cline_found} -eq 1 ]] && echo "✓ Cline       (~/.cline or ~/.clinerules)"
  [[ ${roo_found} -eq 1 ]] && echo "✓ Roo         (~/.roo or CLI)"
  [[ ${continue_found} -eq 1 ]] && echo "✓ Continue    (~/.continue or CLI)"
  [[ ${copilot_found} -eq 1 ]] && echo "✓ Copilot     (GitHub CLI)"
  [[ ${antigravity_found} -eq 1 ]] && echo "✓ Antigravity (CLI or ~/.antigravity)"
  
  echo
  
  TOTAL=$((${cursor_found} + ${kiro_found} + ${claude_found} + ${windsurf_found} + ${cline_found} + ${roo_found} + ${continue_found} + ${copilot_found} + ${antigravity_found}))
  if [[ ${TOTAL} -eq 0 ]]; then
    echo "⚠ No agents detected. Install an editor/agent to get started."
  else
    echo "Setup will generate assets for detected agents."
  fi
fi
