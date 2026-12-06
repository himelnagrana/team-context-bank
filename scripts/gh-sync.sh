#!/usr/bin/env bash
# Auto-commit and push team context bank changes via gh-authenticated git.
# Called by session-end hook and by agents after writing entries.
# Usage: gh-sync.sh [--quiet]

set -euo pipefail

QUIET=false
[[ "${1:-}" == "--quiet" ]] && QUIET=true

log() { $QUIET || echo "$*"; }

CONFIG="${HOME}/.cursor/team-context-bank-config.json"
if [[ ! -f "${CONFIG}" ]]; then
  log "gh-sync: no config"
  exit 0
fi

if ! command -v python3 &>/dev/null; then
  log "gh-sync: python3 required"
  exit 1
fi

SCRIPT_DIR="$(cd "$(dirname "$0")" && pwd)"
eval "$(python3 "${SCRIPT_DIR}/load_config.py")"

if [[ "${AUTO_SYNC}" != "true" ]]; then
  log "gh-sync: autoSync disabled"
  exit 0
fi

if [[ -z "${STORAGE}" || ! -d "${STORAGE}" ]]; then
  log "gh-sync: storage path missing"
  exit 0
fi

cd "${STORAGE}"

if [[ ! -d .git ]]; then
  log "gh-sync: not a git repo (local-only mode)"
  exit 0
fi

# Resolve remote from config or github.owner/repo
if [[ -z "${REMOTE}" && -n "${GH_OWNER}" ]]; then
  REMOTE="git@github.com:${GH_OWNER}/${GH_REPO}.git"
  if ! git remote get-url origin &>/dev/null; then
    git remote add origin "${REMOTE}"
  else
    git remote set-url origin "${REMOTE}"
  fi
fi

if [[ -z "${REMOTE}" ]]; then
  log "gh-sync: no remote configured (local-only)"
  exit 0
fi

if ! command -v gh &>/dev/null; then
  log "gh-sync: gh CLI not installed"
  exit 1
fi

if ! gh auth status -h github.com &>/dev/null 2>&1; then
  log "gh-sync: gh not authenticated"
  exit 1
fi

# Ensure gh provides git credentials
gh auth setup-git -h github.com &>/dev/null || true

if [[ -n "${GH_OWNER}" ]]; then
  if ! gh api "repos/${GH_OWNER}/${GH_REPO}" &>/dev/null 2>&1; then
    log "gh-sync: remote repo ${GH_OWNER}/${GH_REPO} does not exist yet"
    exit 0
  fi
fi

git add -A
if git diff --cached --quiet; then
  log "gh-sync: nothing to commit"
  exit 0
fi

MSG="memory: auto-sync by ${USERNAME:-unknown} ($(date +%Y-%m-%d))"
git commit -m "${MSG}"

BRANCH="$(git branch --show-current 2>/dev/null || echo main)"
git pull --rebase origin "${BRANCH}" 2>/dev/null || true
git push -u origin "${BRANCH}"
log "gh-sync: pushed to ${REMOTE}"
