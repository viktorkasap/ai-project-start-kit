#!/usr/bin/env bash
# PostToolUse hook: typecheck the project after edits to source files.
# Catches type errors, bad imports, and hallucinated APIs immediately.
# Exit 2 feeds the errors back to the agent so it fixes them before moving on.
#
# Default is TypeScript (`tsc --noEmit`). Change TYPECHECK_CMD + the file glob
# below for another stack, or set TYPECHECK_CMD="" to disable this hook.
set -euo pipefail

# The typecheck command to run. Empty = hook disabled (exits 0).
TYPECHECK_CMD="${TYPECHECK_CMD:-node_modules/.bin/tsc --noEmit -p tsconfig.json}"
[ -z "$TYPECHECK_CMD" ] && exit 0

payload="$(cat)"
file=$(printf '%s' "$payload" | python3 -c 'import sys,json; print(json.load(sys.stdin).get("tool_input",{}).get("file_path",""))' 2>/dev/null || true)

# Only react to source edits (adjust the glob for your stack).
case "$file" in
  *.ts|*.tsx) ;;
  *) exit 0 ;;
esac

cd "${CLAUDE_PROJECT_DIR:-.}" 2>/dev/null || true

# Gracefully skip if the toolchain isn't installed yet.
bin=${TYPECHECK_CMD%% *}
if [ ! -x "$bin" ] && ! command -v "$bin" >/dev/null 2>&1; then
  echo "typecheck: '$bin' not available (install deps) — skipped" >&2
  exit 0
fi

if ! out=$(eval "$TYPECHECK_CMD" 2>&1); then
  {
    echo "Typecheck failed after editing $file:"
    echo "$out"
    echo
    echo "Fix these before continuing. (If mid multi-file change, finish the related edits first — transient errors are expected.)"
  } >&2
  exit 2
fi

exit 0
