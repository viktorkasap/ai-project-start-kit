#!/usr/bin/env bash
# Stop hook: auto-back up the private .ai/ repo at end of each turn.
# No-op unless you opted into the companion-repo model (.ai/ is its own git repo
# with a backup script). Batched, idempotent, and NEVER blocks session stop —
# failures (e.g. offline) just retry next turn.
ROOT=$(git rev-parse --show-toplevel 2>/dev/null) || exit 0
[ -x "$ROOT/.ai/scripts/backup.sh" ] || exit 0
[ -d "$ROOT/.ai/.git" ] || exit 0   # only when .ai/ is its own repo
"$ROOT/.ai/scripts/backup.sh" "auto-backup: $(date '+%Y-%m-%d %H:%M')" >/dev/null 2>&1 || true
exit 0
