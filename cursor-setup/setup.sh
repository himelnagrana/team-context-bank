#!/usr/bin/env bash
# Interactive Team Context Bank setup — detects local Cursor/git/gh, installs assets, optional GitHub.
# Usage: bash cursor-setup/setup.sh

set -euo pipefail

ROOT="$(cd "$(dirname "$0")/.." && pwd)"
SETUP="$(cd "$(dirname "$0")" && pwd)"
CURSOR="${HOME}/.cursor"
CONFIG="${CURSOR}/team-context-bank-config.json"

echo
echo "╔══════════════════════════════════════════╗"
echo "║   Team Context Bank — Interactive Setup  ║"
echo "╚══════════════════════════════════════════╝"
echo

bash "${SETUP}/detect-environment.sh"
echo

# --- Resolve username ---
SUGGESTED="$(git config --global user.email 2>/dev/null | sed 's/@.*//' | tr '[:upper:]' '[:lower:]' | tr -cd 'a-z0-9-' || true)"
if [[ -f "${CONFIG}" ]] && command -v python3 &>/dev/null; then
  EXISTING_USER="$(python3 -c "import json; print(json.load(open('${CONFIG}')).get('username',''))" 2>/dev/null || true)"
  [[ -n "${EXISTING_USER}" ]] && SUGGESTED="${EXISTING_USER}"
fi
read -r -p "Contributor username for entry filenames [${SUGGESTED:-you}]: " INPUT_USER
USERNAME="${INPUT_USER:-${SUGGESTED:-you}}"

# --- Storage path ---
DEFAULT_STORAGE="${ROOT}"
read -r -p "Local memory storage path [${DEFAULT_STORAGE}]: " INPUT_STORAGE
STORAGE_PATH="${INPUT_STORAGE:-${DEFAULT_STORAGE}}"
mkdir -p "${STORAGE_PATH}"

# --- Sync mode ---
echo
echo "Remote sync mode:"
echo "  1) Local only — evaluate / present proposal (no GitHub yet)"
echo "  2) Create GitHub repo now (requires gh auth)"
echo "  3) Connect existing GitHub repo"
read -r -p "Choice [1]: " SYNC_CHOICE
SYNC_CHOICE="${SYNC_CHOICE:-1}"

REMOTE=""
GH_OWNER=""
GH_REPO="team-context-bank"
AUTO_SYNC=true

case "${SYNC_CHOICE}" in
  2)
    if ! command -v gh &>/dev/null || ! gh auth status -h github.com &>/dev/null 2>&1; then
      echo "gh not authenticated. Run: gh auth login"
      echo "Continuing in local-only mode."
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
    read -r -p "Git remote URL (git@github.com:ORG/team-context-bank.git): " REMOTE
    if [[ "${REMOTE}" =~ github.com[:/]([^/]+)/([^/.]+) ]]; then
      GH_OWNER="${BASH_REMATCH[1]}"
      GH_REPO="${BASH_REMATCH[2]%.git}"
    fi
    ;;
esac

# --- Install Cursor assets ---
echo
echo "Installing Cursor rules and skills..."
mkdir -p "${CURSOR}/rules" "${CURSOR}/skills"
cp "${SETUP}/rules/"*.mdc "${CURSOR}/rules/"
for skill in "${SETUP}/skills/"*/; do
  name="$(basename "${skill}")"
  rm -rf "${CURSOR}/skills/${name}"
  cp -R "${skill}" "${CURSOR}/skills/${name}"
done
echo "✓ rules and skills"

# --- Write config ---
python3 - <<PY
import json, os
p = os.path.expanduser("${CONFIG}")
c = {}
if os.path.isfile(p):
    c = json.load(open(p))
c.update({
    "storagePath": "${STORAGE_PATH}",
    "username": "${USERNAME}",
    "remote": "${REMOTE}" or None,
    "sync": "git",
    "autoSync": ${AUTO_SYNC},
    "github": {"owner": "${GH_OWNER}" or None, "repo": "${GH_REPO}"}
})
with open(p, "w") as f:
    json.dump(c, f, indent=2)
    f.write("\n")
print("✓ config →", p)
PY

# --- Init git in storage if needed ---
if [[ ! -d "${STORAGE_PATH}/.git" ]]; then
  git -C "${STORAGE_PATH}" init -b main 2>/dev/null || git -C "${STORAGE_PATH}" init
  echo "✓ git init in ${STORAGE_PATH}"
fi

# --- Copy scripts into storage if different root ---
if [[ "${STORAGE_PATH}" != "${ROOT}" ]]; then
  mkdir -p "${STORAGE_PATH}/scripts" "${STORAGE_PATH}/cursor-setup"
  cp -R "${ROOT}/scripts/"* "${STORAGE_PATH}/scripts/" 2>/dev/null || true
  cp -R "${SETUP}/"* "${STORAGE_PATH}/cursor-setup/" 2>/dev/null || true
fi

# --- Session-end hook for auto sync ---
HOOKS_JSON="${CURSOR}/hooks.json"
HOOK_SCRIPT="${ROOT}/scripts/session-end-sync.sh"
mkdir -p "${CURSOR}/hooks"

cat > "${HOOK_SCRIPT}" <<'HOOK'
#!/usr/bin/env bash
# Cursor stop hook — auto-push team context bank after agent session.
cat >/dev/null
exec bash "${HOME}/.cursor/team-context-bank/scripts/gh-sync.sh" --quiet
HOOK

# Merge into hooks.json (preserve other hooks)
python3 - <<PY
import json, os
p = os.path.expanduser("${HOOKS_JSON}")
hook = {"command": "bash ${HOOK_SCRIPT}"}
data = {"version": 1, "hooks": {}}
if os.path.isfile(p):
    try:
        data = json.load(open(p))
        data.setdefault("version", 1)
        data.setdefault("hooks", {})
    except json.JSONDecodeError:
        pass
stop = data["hooks"].setdefault("stop", [])
# Avoid duplicate team-context-bank hook
stop = [h for h in stop if "session-end-sync" not in h.get("command", "")]
stop.append(hook)
data["hooks"]["stop"] = stop
with open(p, "w") as f:
    json.dump(data, f, indent=2)
    f.write("\n")
print("✓ stop hook →", p)
PY

# --- Create GitHub repo if mode 2 ---
if [[ "${SYNC_CHOICE}" == "2" && -n "${GH_OWNER}" ]]; then
  echo
  bash "${ROOT}/scripts/create-github-repo.sh" "${GH_OWNER}/${GH_REPO}" || \
    echo "⚠ Repo create/push skipped — run: bash ${ROOT}/scripts/create-github-repo.sh"
fi

# --- Migrate hint from context-diary ---
DIARY_COUNT="$(find "${CURSOR}/context-diary" -maxdepth 1 -name '*.md' 2>/dev/null | wc -l | tr -d ' ')"
if [[ "${DIARY_COUNT}" -gt 0 ]]; then
  echo
  echo "ℹ Found ${DIARY_COUNT} personal context-diary entries at ~/.cursor/context-diary"
  echo "  They remain as fallback. Promote to team context bank when ready (see context-diary skill)."
fi

echo
echo "Setup complete."
echo "  Config:  ${CONFIG}"
echo "  Storage: ${STORAGE_PATH}"
if [[ -z "${REMOTE}" ]]; then
  echo "  Remote:  none (local only — share PROPOSAL.md with team first)"
else
  echo "  Remote:  ${REMOTE}"
  echo "  Auto-sync: enabled via stop hook + gh-sync.sh"
fi
echo
echo "Present the idea: ${STORAGE_PATH}/PROPOSAL.md"
echo "Restart Cursor or open a new agent chat to load rules."
