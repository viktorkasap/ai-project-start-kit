#!/usr/bin/env bash
# SessionStart hook: throttled toolkit update check.
# At most once per THROTTLE_DAYS, refresh marketplace caches and print a short
# note so the agent can offer to update. Never blocks; silent between checks.
set -uo pipefail

THROTTLE_DAYS="${TOOLKIT_CHECK_DAYS:-7}"
ROOT=$(git rev-parse --show-toplevel 2>/dev/null) || exit 0
[ -f "$ROOT/.ai/toolkit.json" ] || exit 0
command -v claude >/dev/null 2>&1 || exit 0

stamp="$ROOT/.ai/scratch/.toolkit-check-stamp"
now=$(date +%s)
if [ -f "$stamp" ]; then
  last=$(cat "$stamp" 2>/dev/null || echo 0)
  age_days=$(( (now - last) / 86400 ))
  [ "$age_days" -lt "$THROTTLE_DAYS" ] && exit 0
fi

# Record the attempt up front so a hang/failure doesn't retry every session.
mkdir -p "$ROOT/.ai/scratch"
echo "$now" > "$stamp"

TIMEOUT=""
if command -v timeout >/dev/null 2>&1; then TIMEOUT="timeout 60"
elif command -v gtimeout >/dev/null 2>&1; then TIMEOUT="gtimeout 60"; fi

$TIMEOUT claude plugin marketplace update >/dev/null 2>&1 || true

echo "Toolkit weekly check: marketplace caches refreshed. If the user is around, offer to run \`.ai/scripts/toolkit.sh update\` to apply any new plugin versions. (Manifest: .ai/toolkit.json)"
exit 0
