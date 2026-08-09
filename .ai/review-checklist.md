# Bug-hunt checklist (this project)

Bugbot-style review: diff-focused, **fresh eyes**, hunting concrete defects — not
style, not architecture. Feed this list to the reviewer (`/code-review` or a
reviewer subagent) so it knows *this* project's failure modes. Run it on the diff
with the mindset "where does this break?", not "does this look fine?".

## How to run it (to get Bugbot-like independence)
- For non-trivial changes, review with **fresh context**: spawn a reviewer subagent
  on the diff, or run `/code-review` scoped to the diff — not a same-context "looks good".
- Ask for: defect + why it triggers + suggested fix. Ignore style nits.

## Generic bug classes (keep, refine per project)

### Async / concurrency
- No missing `await`, especially on writes.
- No unguarded read-modify-write on shared state (races).

### Data-loss guards
- Never delete based on a possibly-incomplete fetch — verify the fetch succeeded
  before treating "missing" as "deleted".
- Destructive operations gated behind explicit intent.

### Error handling / batch robustness
- Per-item `try/catch` so one failure doesn't abort a whole batch; failures surfaced.
- External calls have retry/backoff and sane timeouts.

### Idempotency (re-run safety)
- Running the same operation twice creates zero duplicates. Look up before create.

### Input / boundary
- Untrusted input validated; recursion depth-capped; pagination handled.

## Project-specific bug classes
<!-- Replace this section with THIS project's real failure modes — the highest-value
     part of the checklist. e.g. loop-prevention invariants, platform quirks,
     domain rules that must hold. -->
