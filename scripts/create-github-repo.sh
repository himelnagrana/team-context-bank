#!/usr/bin/env bash
# Create GitHub repo via gh API and wire config. Interactive / idempotent.
# Usage: create-github-repo.sh [owner/repo-name]

set -euo pipefail

CONFIG="${HOME}/.team-context-bank/config.json"
# Fallback to legacy Cursor-only config
if [[ ! -f "${CONFIG}" ]]; then
  CONFIG="${HOME}/.cursor/team-context-bank-config.json"
fi

if [[ ! -f "${CONFIG}" ]]; then
  echo "Run setup.sh first."
  exit 1
fi

if ! command -v gh &>/dev/null; then
  echo "Install GitHub CLI: https://cli.github.com/"
  exit 1
fi

if ! gh auth status -h github.com &>/dev/null 2>&1; then
  echo "Authenticate first: gh auth login"
  exit 1
fi

STORAGE="$(python3 -c "import json; print(json.load(open('${CONFIG}')).get('storagePath',''))" 2>/dev/null || true)"
if [[ -z "${STORAGE}" ]] || [[ ! -d "${STORAGE}" ]]; then
  echo "storagePath missing or not a directory in ${CONFIG}"
  exit 1
fi

DEFAULT_OWNER="$(gh api user -q .login)"
read -r -p "GitHub owner/org [${DEFAULT_OWNER}]: " INPUT_OWNER
OWNER="${INPUT_OWNER:-${DEFAULT_OWNER}}"

read -r -p "Repo name [team-context-bank]: " INPUT_REPO
REPO="${INPUT_REPO:-team-context-bank}"

FULL="${OWNER}/${REPO}"
if [[ -n "${1:-}" ]]; then
  FULL="$1"
  OWNER="${FULL%%/*}"
  REPO="${FULL#*/}"
fi

cd "${STORAGE}"

if gh api "repos/${FULL}" &>/dev/null 2>&1; then
  echo "Repo already exists: https://github.com/${FULL}"
else
  echo "Creating private repo ${FULL} via gh API..."
  gh api -X POST user/repos \
    -f name="${REPO}" \
    -f private=true \
    -f description="Shared team decision journal" \
    --jq '.html_url' 2>/dev/null || \
  gh api -X POST "orgs/${OWNER}/repos" \
    -f name="${REPO}" \
    -f private=true \
    -f description="Shared team decision journal" \
    --jq '.html_url' 2>/dev/null || {
      echo "Could not create repo. Try: gh repo create ${FULL} --private"
      exit 1
    }
fi

REMOTE="git@github.com:${FULL}.git"
if ! git remote get-url origin &>/dev/null; then
  git remote add origin "${REMOTE}"
else
  git remote set-url origin "${REMOTE}"
fi

python3 - <<PY
import json, os
p = os.path.expanduser("${CONFIG}")
c = json.load(open(p))
git = c.setdefault("git", {})
git["remote"] = "${REMOTE}"
git["sync"] = git.get("sync") or "gh"
git["autoSync"] = True
# Keep top-level keys for any legacy readers
c["remote"] = "${REMOTE}"
c["autoSync"] = True
c.setdefault("github", {})
c["github"]["owner"] = "${OWNER}"
c["github"]["repo"] = "${REPO}"
with open(p, "w") as f:
    json.dump(c, f, indent=2)
    f.write("\n")
print("Updated", p)
PY

gh auth setup-git -h github.com
git push -u origin "$(git branch --show-current 2>/dev/null || echo main)" || {
  echo "Push failed - repo exists; run: cd ${STORAGE} && git push -u origin main"
  exit 1
}

echo "Ready: https://github.com/${FULL}"
