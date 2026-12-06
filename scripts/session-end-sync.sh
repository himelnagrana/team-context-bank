#!/usr/bin/env bash
# Cursor stop hook — auto-push team context bank after agent session (no user prompt).
cat >/dev/null
exec bash "${HOME}/.cursor/team-context-bank/scripts/gh-sync.sh" --quiet
