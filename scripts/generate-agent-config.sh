#!/usr/bin/env bash
# Generate agent-specific configuration from universal config.
# Usage: bash generate-agent-config.sh [--force]

set -euo pipefail

FORCE="${1:-}"
PROTO="$(cd "$(dirname "$0")/.." && pwd)"
UNIVERSAL_CONFIG="${PROTO}/config.json"

if [[ ! -f "${UNIVERSAL_CONFIG}" ]]; then
  echo "✗ Universal config not found: ${UNIVERSAL_CONFIG}"
  exit 1
fi

# Parse universal config
parse_json() {
  python3 -c "
import json, sys
try:
    d = json.load(open('$1'))
    keys = '$2'.split('.')
    for k in keys:
        d = d[k]
    if isinstance(d, bool):
        print('true' if d else 'false')
    elif d is None:
        print('null')
    else:
        print(str(d))
except (KeyError, FileNotFoundError):
    print('')
"
}

STORAGE_PATH="$(parse_json "${UNIVERSAL_CONFIG}" "storagePath")"
USERNAME="$(parse_json "${UNIVERSAL_CONFIG}" "username")"
REMOTE="$(parse_json "${UNIVERSAL_CONFIG}" "git.remote")"
AUTO_SYNC="$(parse_json "${UNIVERSAL_CONFIG}" "git.autoSync")"

echo "╔════════════════════════════════════════════╗"
echo "║   Generating Agent-Specific Config         ║"
echo "╚════════════════════════════════════════════╝"
echo

# Helper to write JSON config
write_agent_config() {
  local path="$1"
  local storage="$2"
  local user="$3"
  local remote="$4"
  local auto_sync="$5"
  
  mkdir -p "$(dirname "$path")"
  python3 -c "
import json, os
remote_val = None
if '$remote' != 'null' and '$remote':
    remote_val = '$remote'
auto_sync_val = '$auto_sync' == 'true'
config = {
    'storagePath': '$storage',
    'username': '$user',
    'remote': remote_val,
    'sync': 'git',
    'autoSync': auto_sync_val,
    'github': {'owner': None, 'repo': 'team-context-bank'}
}
with open('$path', 'w') as f:
    json.dump(config, f, indent=2)
    f.write('\n')
print('  ✓ Generated:', '$path')
"
}

# --- Cursor Config ---
echo "Generating Cursor config..."
CURSOR_CONFIG="${HOME}/.cursor/team-context-bank-config.json"

if [[ -f "${CURSOR_CONFIG}" ]] && [[ "${FORCE}" != "--force" ]]; then
  echo "  (skipped — ${CURSOR_CONFIG} exists)"
else
  write_agent_config "${CURSOR_CONFIG}" "${STORAGE_PATH}" "${USERNAME}" "${REMOTE}" "${AUTO_SYNC}"
fi

# --- Kiro Config (workspace-specific) ---
echo "Generating Kiro config..."
KIRO_CONFIG=".kiro/settings/team-context-bank.json"

if [[ -f "${KIRO_CONFIG}" ]] && [[ "${FORCE}" != "--force" ]]; then
  echo "  (skipped — ${KIRO_CONFIG} exists in workspace)"
else
  write_agent_config "${KIRO_CONFIG}" "${STORAGE_PATH}" "${USERNAME}" "${REMOTE}" "${AUTO_SYNC}"
fi

# --- Claude Instructions (placeholder) ---
echo "Generating Claude instructions..."
CLAUDE_INSTRUCTIONS=".claude/team-context-bank.md"
mkdir -p "$(dirname "${CLAUDE_INSTRUCTIONS}")"

if [[ -f "${CLAUDE_INSTRUCTIONS}" ]] && [[ "${FORCE}" != "--force" ]]; then
  echo "  (skipped — ${CLAUDE_INSTRUCTIONS} exists)"
else
  cat > "${CLAUDE_INSTRUCTIONS}" <<'CLAUDE'
# Team Context Bank

Shared decision journal for this project. Read at session start, write at session end.

## Configuration

- Storage: via `~/.team-context-bank/config.json`
- Username: from config or git
- Sync: manual via `bash ~/.team-context-bank/scripts/gh-sync.sh`

## Session start

Infer domain/topic from request or files. Search `~/.team-context-bank/storage/<domain>/<topic>/` for prior decisions.

## Session end

Write decisions to `~/.team-context-bank/storage/<domain>/<topic>/YYYY-MM-DD-<username>-<slug>.{md,json}`

Then run: `bash ~/.team-context-bank/scripts/gh-sync.sh --quiet`

## Full docs

See `~/.team-context-bank/docs/` for templates and details.
CLAUDE
  echo "  ✓ Created → ${CLAUDE_INSTRUCTIONS}"
fi

echo
echo "Agent config generation complete."
echo "Next: bash ${PROTO}/scripts/install-agent-assets.sh"
