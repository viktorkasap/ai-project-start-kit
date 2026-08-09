#!/usr/bin/env bash
# Pre-push hook: Bugbot-style INDEPENDENT AI review of the diff being pushed.
# Fresh-eyes pass over only the changed lines, using this project's bug checklist.
#
# Advisory: surfaces likely bugs and asks before pushing. It does NOT auto-fix.
# Bypass:  git push --no-verify    |    SKIP_AI_REVIEW=1 git push
# Swap reviewer: REVIEW_CMD="claude -p" git push
#
# Install the shim on a fresh clone:
#   printf '#!/usr/bin/env bash\nexec bash "$(git rev-parse --show-toplevel)/.claude/hooks/pre-push-review.sh" "$@"\n' \
#     > .git/hooks/pre-push && chmod +x .git/hooks/pre-push
set -uo pipefail

[ "${SKIP_AI_REVIEW:-0}" = "1" ] && exit 0

# Default reviewer: codex (a DIFFERENT model from the author = genuine fresh eyes),
# read-only, reading the prompt from stdin. Swap with e.g. REVIEW_CMD="claude -p".
REVIEW_CMD="${REVIEW_CMD:-codex exec -s read-only -}"
CLEAN_TOKEN="REVIEW_VERDICT_CLEAN"
# Source-file globs to review (adjust per stack).
GLOBS=('*.ts' '*.tsx')

ROOT=$(git rev-parse --show-toplevel) || exit 0
cd "$ROOT" || exit 0

# Determine the commit range being pushed (git feeds refs on stdin).
zero="0000000000000000000000000000000000000000"
range=""
while read -r local_ref local_oid remote_ref remote_oid; do
  [ -z "${local_oid:-}" ] && continue
  [ "$local_oid" = "$zero" ] && continue   # branch deletion
  if [ -z "${remote_oid:-}" ] || [ "$remote_oid" = "$zero" ]; then
    # New branch on remote — diff against the integration branch it forked from.
    base=$(git merge-base develop "$local_oid" 2>/dev/null \
        || git merge-base main "$local_oid" 2>/dev/null || true)
    [ -n "$base" ] && range="$base..$local_oid"
  else
    range="$remote_oid..$local_oid"
  fi
done

[ -z "$range" ] && exit 0

files=$(git diff --name-only "$range" -- "${GLOBS[@]}" 2>/dev/null || true)
[ -z "$files" ] && exit 0

cmd_bin=${REVIEW_CMD%% *}
if ! command -v "$cmd_bin" >/dev/null 2>&1; then
  echo "pre-push: '$cmd_bin' not found — skipping AI review (SKIP_AI_REVIEW=1 to silence)" >&2
  exit 0
fi

diff=$(git diff "$range" -- "${GLOBS[@]}")
checklist=""
[ -f .ai/review-checklist.md ] && checklist=$(cat .ai/review-checklist.md)

prompt="You are a bug-hunting code reviewer with FRESH eyes (you did NOT write this code).
Review ONLY the git diff below for concrete, likely BUGS — not style, not architecture.
Lean on the project's known bug classes. For each finding give: file:line, the bug, why it
triggers, and a one-line fix. Be terse.
If and only if you find no real bug, make your VERY LAST output line exactly: $CLEAN_TOKEN
(with nothing after it). If you do find bugs, list them and do NOT print that token anywhere.

=== PROJECT BUG CLASSES ===
$checklist

=== DIFF ($range) ===
$diff"

# `timeout` is GNU-only; on macOS it ships as `gtimeout` (coreutils) or not at all.
# Falling back to no timeout is fine — missing it must NOT silently skip the review.
TIMEOUT=""
if command -v timeout >/dev/null 2>&1; then TIMEOUT="timeout 240"
elif command -v gtimeout >/dev/null 2>&1; then TIMEOUT="gtimeout 240"; fi

n=$(printf '%s\n' "$files" | grep -c . || true)
echo "pre-push: AI bug review on $n changed file(s) via '$cmd_bin' (Ctrl-C to skip)…" >&2
review=$(printf '%s' "$prompt" | $TIMEOUT $REVIEW_CMD 2>/dev/null || true)

if [ -z "$review" ]; then
  # No output = couldn't review (CLI error/auth). Do NOT claim "clean" — allow but warn.
  echo "pre-push: reviewer produced no output — review skipped (not a clean verdict). Bypass: --no-verify" >&2
  exit 0
fi

# Check only the tail for the clean token: the reviewer's verdict is its final line(s).
# This avoids matching the token where it appears in the echoed prompt.
tail_lines=$(printf '%s\n' "$review" | grep -v '^[[:space:]]*$' | tail -n 6)
if printf '%s\n' "$tail_lines" | grep -q "$CLEAN_TOKEN"; then
  echo "pre-push: AI review clean ✓" >&2
  exit 0
fi

{
  echo "------------------------------------------------------------"
  echo "pre-push: AI review flagged potential issues:"
  echo "------------------------------------------------------------"
  printf '%s\n' "$review"
  echo "------------------------------------------------------------"
} >&2

# Advisory confirm when a real terminal is reachable; otherwise allow (e.g. CI).
if { exec 3</dev/tty; } 2>/dev/null; then
  read -r -u 3 -p "Push anyway? [y/N] " ans || ans=""
  exec 3<&-
  case "$ans" in
    y|Y|yes|YES) exit 0 ;;
    *) echo "Push aborted. Fix issues, or bypass with: git push --no-verify" >&2; exit 1 ;;
  esac
fi
echo "pre-push: no interactive terminal — allowing push; review findings above." >&2
exit 0
