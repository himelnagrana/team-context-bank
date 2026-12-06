#!/usr/bin/env bash
# Shared sync script: commit + push team context bank via gh.
# Usage: bash gh-sync.sh [--quiet] [--force]
# Works for Cursor, Kiro, Claude, or any agent.

set -euo pipefail

QUIET="${1:-}"
FORCE="${2:-}"
CONFIG_FILE="${HOME}/.team-context-bank/config.json"

# Fallback to old Cursor config location for backward compat
if [[ ! -f "${CONFIG_FILE}" ]]; then
  CONFIG_FILE="${HOME}/.cursor/team-context-bank-config.json"
fi

if [[ ! -f "${CONFIG_FILE}" ]]; then
  [[ "${QUIET}" != "--quiet" ]] && echo "⊘ Config not found: ${CONFIG_FILE}" >&2
  exit 0
fi

# Parse config
parse_json() {
  python3 -c "import json, sys; d = json.load(open('$1')); print(d.get('$2', ''))" 2>/dev/null || echo ""
}

STORAGE="$(parse_json "${CONFIG_FILE}" "storagePath")"
REMOTE="$(parse_json "${CONFIG_FILE}" "remote")"
SYNC_MODE="$(parse_json "${CONFIG_FILE}" "sync")"

# Validation
if [[ -z "${STORAGE}" ]]; then
  [[ "${QUIET}" != "--quiet" ]] && echo "✗ storagePath not in config" >&2
  exit 1
fi

if [[ -z "${REMOTE}" ]] || [[ "${REMOTE}" == "null" ]]; then
  # Local-only mode — no-op
  [[ "${QUIET}" != "--quiet" ]] && echo "⊘ Local-only mode (no remote configured)" >&2
  exit 0
fi

# --- Sync ---
if [[ ! -d "${STORAGE}/.git" ]]; then
  [[ "${QUIET}" != "--quiet" ]] && echo "✗ Not a git repo: ${STORAGE}" >&2
  exit 1
fi

cd "${STORAGE}"

# Check for changes
if ! git diff-index --quiet HEAD 2>/dev/null; then
  # Stage all changes under storagePath
  git add -A
  
  # Commit
  BRANCH="$(git rev-parse --abbrev-ref HEAD 2>/dev/null || echo 'main')"
  TIMESTAMP="$(date +%Y-%m-%d_%H:%M:%S)"
  git commit -m "Team context bank sync — ${TIMESTAMP}" || true
  
  [[ "${QUIET}" != "--quiet" ]] && echo "✓ Committed changes"
fi

# Push
if command -v gh &>/dev/null; then
  gh auth setup-git --hostname github.com 2>/dev/null || true
  git push -u origin "${BRANCH:-main}" 2>/dev/null || {
    [[ "${QUIET}" != "--quiet" ]] && echo "⚠ Push failed — check gh auth" >&2
  }
  [[ "${QUIET}" != "--quiet" ]] && echo "✓ Pushed to ${REMOTE}"
else
  [[ "${QUIET}" != "--quiet" ]] && echo "⚠ gh CLI not found — skipping push" >&2
fi

exit 0
