#!/usr/bin/env bash
# Stop hook: one-time reminder to review before finishing, when source files changed.
# Soft by design — it nudges exactly once, then lets the session stop.
set -euo pipefail

payload="$(cat)"

# Loop guard: if this Stop was already re-triggered by our own block, let it stop.
active=$(printf '%s' "$payload" | python3 -c 'import sys,json; print(json.load(sys.stdin).get("stop_hook_active", False))' 2>/dev/null || echo False)
if [ "$active" = "True" ]; then exit 0; fi

cd "${CLAUDE_PROJECT_DIR:-.}" 2>/dev/null || true
git rev-parse --is-inside-work-tree >/dev/null 2>&1 || exit 0

# Only nudge if there are uncommitted source changes (adjust the globs per stack).
changed=$(git status --porcelain -- '*.ts' '*.tsx' 2>/dev/null || true)
[ -z "$changed" ] && exit 0

cat >&2 <<'EOF'
Pre-finish review (uncommitted source changes detected). Do the Definition of Done now:
  1. Typecheck is green.
  2. Tests added/updated and green (if the project has tests).
  3. Bug-hunt the diff against .ai/review-checklist.md and fix what it finds.
     Prefer FRESH-context review for non-trivial changes (a reviewer subagent or
     /code-review), not a same-context "looks fine".
  4. Run /security-review if the change touches auth, secrets, network, or storage.
Then update .ai/STATE.md and finish.
EOF
exit 2
