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

# Parse config (nested git.* for universal config; top-level for legacy)
parse_config() {
  python3 -c '
import json, sys
d = json.load(open(sys.argv[1]))
git = d.get("git") or {}
storage = d.get("storagePath") or ""
remote = git.get("remote") if "remote" in git else d.get("remote")
sync = git.get("sync") if "sync" in git else d.get("sync")
print(storage)
print("" if remote in (None, "null") else remote)
print(sync or "")
' "$1"
}

CONFIG_VALUES="$(parse_config "${CONFIG_FILE}")"
STORAGE="$(printf '%s\n' "${CONFIG_VALUES}" | sed -n '1p')"
REMOTE="$(printf '%s\n' "${CONFIG_VALUES}" | sed -n '2p')"
SYNC_MODE="$(printf '%s\n' "${CONFIG_VALUES}" | sed -n '3p')"
: "${SYNC_MODE:=}"

# Validation
if [[ -z "${STORAGE}" ]]; then
  [[ "${QUIET}" != "--quiet" ]] && echo "✗ storagePath not in config" >&2
  exit 1
fi

if [[ -z "${REMOTE}" ]] || [[ "${REMOTE}" == "null" ]]; then
  # Local-only mode - no-op
  [[ "${QUIET}" != "--quiet" ]] && echo "⊘ Local-only mode (no remote configured)" >&2
  exit 0
fi

# --- Sync ---
if [[ ! -d "${STORAGE}/.git" ]]; then
  [[ "${QUIET}" != "--quiet" ]] && echo "✗ Not a git repo: ${STORAGE}" >&2
  exit 1
fi

cd "${STORAGE}"
BRANCH="$(git rev-parse --abbrev-ref HEAD 2>/dev/null || echo 'main')"

# Check for changes
if ! git diff-index --quiet HEAD 2>/dev/null; then
  git add -A
  TIMESTAMP="$(date +%Y-%m-%d_%H:%M:%S)"
  git commit -m "Team context bank sync - ${TIMESTAMP}" || true
  [[ "${QUIET}" != "--quiet" ]] && echo "✓ Committed changes"
fi

# Push
if command -v gh &>/dev/null; then
  gh auth setup-git --hostname github.com 2>/dev/null || true
  git push -u origin "${BRANCH}" 2>/dev/null || {
    [[ "${QUIET}" != "--quiet" ]] && echo "⚠ Push failed - check gh auth" >&2
  }
  [[ "${QUIET}" != "--quiet" ]] && echo "✓ Pushed to ${REMOTE}"
else
  [[ "${QUIET}" != "--quiet" ]] && echo "⚠ gh CLI not found - skipping push" >&2
fi

exit 0
