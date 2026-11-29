#!/usr/bin/env bash

# every instruction is idempotent so this script can be rerun multiple times

set -euo pipefail

SCRIPT_DIR="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)"

# install symlinks
mkdir -p ~/.agents/skills ~/.pi/agent/prompts
stow -vv -d "$SCRIPT_DIR" skills -t ~/.agents/skills
stow -vv -d "$SCRIPT_DIR" prompts -t ~/.pi/agent/prompts

# register skills directory in Antigravity's global skills manifest
ANTIGRAVITY_SKILLS_MANIFEST="${HOME}/.gemini/config/skills.json"
mkdir -p "$(dirname -- "$ANTIGRAVITY_SKILLS_MANIFEST")"
python3 - "$ANTIGRAVITY_SKILLS_MANIFEST" "$HOME/.agents/skills" <<'PY'
import json
import os
import sys
import tempfile

manifest_path = sys.argv[1]
skills_dir = os.path.normpath(sys.argv[2])
skills_real = os.path.realpath(skills_dir)

if os.path.exists(manifest_path):
    with open(manifest_path, "r", encoding="utf-8") as f:
        raw = f.read()
    data = json.loads(raw) if raw.strip() else {}
else:
    data = {}

if not isinstance(data, dict):
    sys.exit(f"Expected a JSON object in {manifest_path}")

entries = data.setdefault("entries", [])
if not isinstance(entries, list):
    sys.exit(f"Expected 'entries' to be a JSON array in {manifest_path}")

def same_path(path):
    if not isinstance(path, str):
        return False
    expanded = os.path.expanduser(path)
    if not os.path.isabs(expanded):
        # Antigravity resolves personal-manifest paths from its config directory.
        expanded = os.path.join(os.path.dirname(manifest_path), expanded)
    return (
        os.path.normpath(expanded) == skills_dir
        or os.path.realpath(expanded) == skills_real
    )


if any(
    isinstance(entry, dict) and same_path(entry.get("path"))
    for entry in entries
):
    print(f"Already registered {skills_dir} in {manifest_path}")
    sys.exit(0)

entries.append({"path": skills_dir})

manifest_dir = os.path.dirname(manifest_path)
fd, tmp_path = tempfile.mkstemp(prefix=".skills.json.", dir=manifest_dir)
try:
    with os.fdopen(fd, "w", encoding="utf-8") as f:
        json.dump(data, f, indent=2)
        f.write("\n")
    if os.path.exists(manifest_path):
        os.chmod(tmp_path, os.stat(manifest_path).st_mode)
    else:
        os.chmod(tmp_path, 0o644)
    os.replace(tmp_path, manifest_path)
except Exception:
    if os.path.exists(tmp_path):
        os.unlink(tmp_path)
    raise

print(f"Registered {skills_dir} in {manifest_path}")
PY
