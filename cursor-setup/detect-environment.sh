#!/usr/bin/env bash
# Detect local Cursor, git, gh, Claude, and existing memory paths.
# Usage: detect-environment.sh [--json]

set -euo pipefail

json_mode=false
[[ "${1:-}" == "--json" ]] && json_mode=true

CURSOR="${HOME}/.cursor"
CONTEXT_DIARY="${CURSOR}/context-diary"
TEAM_CONTEXT_BANK="${CURSOR}/team-context-bank"
CONFIG="${CURSOR}/team-context-bank-config.json"

count_files() {
  local dir="$1" pat="${2:-*}"
  if [[ -d "$dir" ]]; then
    find "$dir" -maxdepth 1 -name "$pat" 2>/dev/null | wc -l | tr -d ' '
  else
    echo 0
  fi
}

rules_count=$(count_files "${CURSOR}/rules" "*.mdc")
skills_count=0
if [[ -d "${CURSOR}/skills" ]]; then
  skills_count=$(find "${CURSOR}/skills" -mindepth 1 -maxdepth 1 -type d 2>/dev/null | wc -l | tr -d ' ')
fi
diary_md=$(count_files "${CONTEXT_DIARY}" "*.md")
has_team_context_bank_rule=false
[[ -f "${CURSOR}/rules/team-context-bank.mdc" ]] && has_team_context_bank_rule=true
has_config=false
[[ -f "${CONFIG}" ]] && has_config=true

git_name="$(git config --global user.name 2>/dev/null || true)"
git_email="$(git config --global user.email 2>/dev/null || true)"
git_username=""
if [[ -n "${git_email}" && "${git_email}" == *"@"* ]]; then
  git_username="$(echo "${git_email%%@*}" | tr '[:upper:]' '[:lower:]' | tr -cd 'a-z0-9-' | sed 's/--*/-/g')"
fi

gh_ok=false
gh_user=""
if command -v gh &>/dev/null; then
  if gh auth status -h github.com &>/dev/null 2>&1; then
    gh_ok=true
    gh_user="$(gh api user -q .login 2>/dev/null || true)"
  fi
fi

claude_json="[]"
claude_list=()
for p in \
  "${HOME}/.claude" \
  "${HOME}/Library/Application Support/Claude" \
  "${HOME}/Library/Application Support/Claude/claude_desktop_config.json"; do
  if [[ -e "$p" ]]; then
    claude_list+=("$p")
  fi
done
if [[ ${#claude_list[@]} -gt 0 ]] && command -v python3 &>/dev/null; then
  claude_json="$(printf '%s\n' "${claude_list[@]}" | python3 -c 'import json,sys; print(json.dumps([l.strip() for l in sys.stdin if l.strip()]))')"
fi

storage_path="${TEAM_CONTEXT_BANK}"
if [[ -f "${CONFIG}" ]] && command -v python3 &>/dev/null; then
  storage_path="$(python3 -c "import json; print(json.load(open('${CONFIG}')).get('storagePath','${TEAM_CONTEXT_BANK}'))" 2>/dev/null || echo "${TEAM_CONTEXT_BANK}")"
fi

is_git_repo=false
[[ -d "${storage_path}/.git" ]] && is_git_repo=true

if $json_mode; then
  python3 - <<PY
import json
print(json.dumps({
  "cursor": {
    "path": "${CURSOR}",
    "rulesCount": int("${rules_count}"),
    "skillsCount": int("${skills_count}"),
    "contextDiaryEntries": int("${diary_md}"),
    "hasTeamContextBankRule": ${has_team_context_bank_rule},
    "hasConfig": ${has_config}
  },
  "git": {"name": "${git_name}", "email": "${git_email}", "suggestedUsername": "${git_username}"},
  "gh": {"authenticated": ${gh_ok}, "login": "${gh_user}"},
  "claude": {"paths": ${claude_json}},
  "memory": {"storagePath": "${storage_path}", "isGitRepo": ${is_git_repo}}
}, indent=2))
PY
  exit 0
fi

echo "Environment detection"
echo "====================="
echo
echo "Cursor"
echo "  path:              ${CURSOR}"
echo "  rules (.mdc):      ${rules_count}"
echo "  skills:            ${skills_count}"
echo "  context-diary:     ${diary_md} markdown entries"
echo "  team-context-bank rule:  ${has_team_context_bank_rule}"
echo "  config file:       ${has_config}"
echo
echo "Git"
echo "  user.name:         ${git_name:-<not set>}"
echo "  user.email:        ${git_email:-<not set>}"
echo "  suggested username: ${git_username:-<set git user.email>}"
echo
echo "GitHub CLI (gh)"
if $gh_ok; then
  echo "  status:            authenticated as ${gh_user}"
else
  echo "  status:            not authenticated (run: gh auth login)"
fi
echo
echo "Claude (optional)"
if [[ ${#claude_list[@]} -gt 0 ]]; then
  for p in "${claude_list[@]}"; do echo "  found:             ${p}"; done
else
  echo "  found:             none"
fi
echo
echo "Team context bank storage"
echo "  path:              ${storage_path}"
echo "  git repo:          ${is_git_repo}"
