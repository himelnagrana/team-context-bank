#!/usr/bin/env python3
"""Print shell-safe exports from Team Context Bank config."""
import json
import os
import shlex
import sys

candidates = [
    os.path.expanduser("~/.team-context-bank/config.json"),
    os.path.expanduser("~/.cursor/team-context-bank-config.json"),
]

path = next((p for p in candidates if os.path.isfile(p)), None)
if path is None:
    sys.exit(1)

c = json.load(open(path))
git = c.get("git") or {}
github = c.get("github") or {}
owner = github.get("owner") or ""
repo = github.get("repo") or "team-context-bank"

# Prefer nested git.* (universal config); fall back to top-level (legacy Cursor config)
remote = git.get("remote") if "remote" in git else c.get("remote")
auto_raw = git.get("autoSync") if "autoSync" in git else c.get("autoSync", True)
auto = "true" if auto_raw else "false"

pairs = {
    "STORAGE": c.get("storagePath", ""),
    "USERNAME": c.get("username", ""),
    "REMOTE": remote or "",
    "AUTO_SYNC": auto,
    "GH_OWNER": owner or "",
    "GH_REPO": repo,
}
for k, v in pairs.items():
    print(f"{k}={shlex.quote(str(v))}")
