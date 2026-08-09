#!/usr/bin/env bash
# Restores config files from the private backup snapshot back to their real
# locations. Run once after cloning the private .ai/ repo on a fresh machine.
set -uo pipefail
ROOT=$(git rev-parse --show-toplevel)
SNAP="$ROOT/.ai/_config-snapshot"
[ -d "$SNAP" ] || { echo "no snapshot at $SNAP"; exit 1; }

[ -d "$SNAP/claude" ]            && { rm -rf "$ROOT/.claude"; cp -R "$SNAP/claude" "$ROOT/.claude"; echo "restored .claude/"; }
[ -f "$SNAP/CLAUDE.local.md" ]   && { cp "$SNAP/CLAUDE.local.md" "$ROOT/CLAUDE.local.md"; echo "restored CLAUDE.local.md"; }
[ -f "$SNAP/mcp.json" ]          && { cp "$SNAP/mcp.json" "$ROOT/.mcp.json"; echo "restored .mcp.json"; }
[ -f "$SNAP/git-pre-push-hook" ] && { cp "$SNAP/git-pre-push-hook" "$ROOT/.git/hooks/pre-push"; chmod +x "$ROOT/.git/hooks/pre-push"; echo "restored pre-push hook"; }

echo "Done. NOTE: any secret/credential files are NOT in the backup — recreate them manually if needed."
