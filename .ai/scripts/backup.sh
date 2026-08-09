#!/usr/bin/env bash
# Backs up the private AI workspace to a separate PRIVATE git repo rooted at .ai/.
# Use this only for PUBLIC projects, where .ai/ must stay out of the public history.
# Config that lives outside .ai/ (.claude, CLAUDE.local.md, .mcp.json, the pre-push
# shim) is snapshotted into .ai/_config-snapshot/ so ONE private repo versions
# everything. Secrets are excluded via .ai/.gitignore.
#
#   .ai/scripts/backup.sh ["commit message"]
#
# One-time setup (public project):
#   git init .ai && git -C .ai remote add origin <your-private-repo-url>
# Restore on a fresh clone: see .ai/README.md → "Restore".
set -uo pipefail

ROOT=$(git rev-parse --show-toplevel)
AI="$ROOT/.ai"
SNAP="$AI/_config-snapshot"

[ -d "$AI/.git" ] || { echo "no .ai/.git — companion-repo not enabled; nothing to back up"; exit 0; }

# 1. Refresh the snapshot of config that lives outside .ai/.
rm -rf "$SNAP"
mkdir -p "$SNAP"
[ -d "$ROOT/.claude" ]             && cp -R "$ROOT/.claude"           "$SNAP/claude"
[ -f "$ROOT/CLAUDE.local.md" ]     && cp    "$ROOT/CLAUDE.local.md"   "$SNAP/CLAUDE.local.md"
[ -f "$ROOT/.mcp.json" ]           && cp    "$ROOT/.mcp.json"         "$SNAP/mcp.json"
[ -f "$ROOT/.git/hooks/pre-push" ] && cp    "$ROOT/.git/hooks/pre-push" "$SNAP/git-pre-push-hook"

# 2. Commit (only if something changed).
git -C "$AI" add -A
if ! git -C "$AI" diff --cached --quiet; then
  git -C "$AI" commit -q -m "${1:-backup: $(date '+%Y-%m-%d %H:%M')}"
fi

# 3. Always try to push — covers commits a previous run made but failed to push
#    (e.g. offline). Idempotent / no-op when already up to date.
if git -C "$AI" remote get-url origin >/dev/null 2>&1; then
  if git -C "$AI" push -q origin HEAD 2>/dev/null; then
    echo "backed up & pushed ✓"
  else
    echo "committed locally ✓ — push failed (offline?), will retry next backup"
  fi
else
  echo "committed locally ✓ (no remote configured)"
fi
