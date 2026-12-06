#!/usr/bin/env bash
# Install agent-specific skills, rules, and steering from prototype templates.
# Usage: bash install-agent-assets.sh [--force]

set -euo pipefail

FORCE="${1:-}"
PROTO="$(cd "$(dirname "$0")/.." && pwd)"

echo "╔════════════════════════════════════════════╗"
echo "║   Installing Agent-Specific Assets         ║"
echo "╚════════════════════════════════════════════╝"
echo

# --- Cursor Skills ---
if [[ -d "${HOME}/.cursor" ]]; then
  echo "Installing Cursor assets..."
  CURSOR_SKILLS="${HOME}/.cursor/skills/team-context-bank"
  mkdir -p "${CURSOR_SKILLS}"
  
  if [[ -d "${PROTO}/agents/cursor/skills/team-context-bank" ]]; then
    if [[ -d "${CURSOR_SKILLS}" ]] && [[ "${FORCE}" != "--force" ]]; then
      echo "  (skipped — ${CURSOR_SKILLS} exists)"
    else
      rm -rf "${CURSOR_SKILLS}"
      cp -R "${PROTO}/agents/cursor/skills/team-context-bank" "${CURSOR_SKILLS}"
      echo "  ✓ skills → ${CURSOR_SKILLS}"
    fi
  fi
  
  CURSOR_RULES="${HOME}/.cursor/rules/team-context-bank.mdc"
  mkdir -p "${HOME}/.cursor/rules"
  
  if [[ -f "${PROTO}/agents/cursor/rules/team-context-bank.mdc" ]]; then
    if [[ -f "${CURSOR_RULES}" ]] && [[ "${FORCE}" != "--force" ]]; then
      echo "  (skipped — ${CURSOR_RULES} exists)"
    else
      cp "${PROTO}/agents/cursor/rules/team-context-bank.mdc" "${CURSOR_RULES}"
      echo "  ✓ rules → ${CURSOR_RULES}"
    fi
  fi
else
  echo "⊘ Cursor not detected (skipping)"
fi

# --- Kiro Skills & Steering ---
if [[ -d "${HOME}/.kiro" ]] || command -v kiro &>/dev/null; then
  echo "Installing Kiro assets..."
  
  KIRO_SKILLS=".kiro/skills/team-context-bank"
  mkdir -p "${KIRO_SKILLS}"
  
  if [[ -d "${PROTO}/agents/kiro/skills/team-context-bank" ]]; then
    if [[ -d "${KIRO_SKILLS}" ]] && [[ "${FORCE}" != "--force" ]]; then
      echo "  (skipped — ${KIRO_SKILLS} exists in workspace)"
    else
      rm -rf "${KIRO_SKILLS}"
      cp -R "${PROTO}/agents/kiro/skills/team-context-bank" "${KIRO_SKILLS}"
      echo "  ✓ skills → ${KIRO_SKILLS}"
    fi
  fi
  
  KIRO_STEERING=".kiro/steering/team-context-bank.md"
  mkdir -p ".kiro/steering"
  
  if [[ -f "${PROTO}/agents/kiro/steering/team-context-bank.md" ]]; then
    if [[ -f "${KIRO_STEERING}" ]] && [[ "${FORCE}" != "--force" ]]; then
      echo "  (skipped — ${KIRO_STEERING} exists in workspace)"
    else
      cp "${PROTO}/agents/kiro/steering/team-context-bank.md" "${KIRO_STEERING}"
      echo "  ✓ steering → ${KIRO_STEERING}"
    fi
  fi
else
  echo "⊘ Kiro not detected (skipping)"
fi

# --- Claude Instructions ---
if [[ -d "${HOME}/.claude" ]] || [[ -d "${HOME}/Library/Application Support/Claude" ]]; then
  echo "Installing Claude assets..."
  CLAUDE_INSTRUCTIONS=".claude/team-context-bank.md"
  
  if [[ -f "${CLAUDE_INSTRUCTIONS}" ]] && [[ "${FORCE}" != "--force" ]]; then
    echo "  (skipped — ${CLAUDE_INSTRUCTIONS} exists)"
  else
    mkdir -p "$(dirname "${CLAUDE_INSTRUCTIONS}")"
    if [[ -f "${PROTO}/agents/claude/instructions/team-context-bank.md" ]]; then
      cp "${PROTO}/agents/claude/instructions/team-context-bank.md" "${CLAUDE_INSTRUCTIONS}"
      echo "  ✓ instructions → ${CLAUDE_INSTRUCTIONS}"
    fi
  fi
else
  echo "⊘ Claude not detected (skipping)"
fi

echo
echo "Asset installation complete."
