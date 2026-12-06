#!/usr/bin/env bash
# Detect available LLM agents on this system.
# Usage: bash detect-agents.sh [--json]

set -euo pipefail

JSON_OUTPUT="${1:-}"

# Track detection
cursor_found=0
kiro_found=0
claude_found=0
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

# --- Antigravity (placeholder) ---
# Check for Antigravity installation or config
if command -v antigravity &>/dev/null 2>&1; then
  antigravity_found=1
fi

if [[ "${JSON_OUTPUT}" == "--json" ]]; then
  python3 <<PY
import json
agents = {
    "cursor": ${cursor_found},
    "kiro": ${kiro_found},
    "claude": ${claude_found},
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
  [[ ${antigravity_found} -eq 1 ]] && echo "✓ Antigravity (CLI installed)"
  
  echo
  
  TOTAL=$((${cursor_found} + ${kiro_found} + ${claude_found} + ${antigravity_found}))
  if [[ ${TOTAL} -eq 0 ]]; then
    echo "⚠ No agents detected. Install Cursor or Kiro to get started."
  else
    echo "Setup will generate assets for detected agents."
  fi
fi
