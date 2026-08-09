# Tooling decisions

How automated guards, skills, and subagents divide the work. Keep this lean.
Fill the project-specific slots as the project takes shape.

## Three layers — don't mix them

| Layer | Mechanism | Catches | Automatic? |
|---|---|---|---|
| Mechanical | typecheck via PostToolUse hook | types, imports, hallucinated APIs | yes |
| Logic (AI self-review) | `/code-review` skill, or a reviewer subagent | bugs, regressions, edge cases | no — must be invoked |
| Security | `/security-review` skill | auth, secrets, network, storage | no — when relevant |

The typecheck hook does **not** review logic. AI self-review = running
`/code-review` on the diff before finishing a task. The Stop hook only *reminds*;
the actual review is an action.

### Bugbot-style self-review (logic layer detail)
Effective logic review (a) looks at the **diff**, not the whole system, (b) uses
**fresh eyes** — a pass that didn't write the code, (c) hunts concrete defects,
not style. Replicate it:
- Non-trivial changes → review with **fresh context**: spawn a reviewer subagent
  on the diff, or run `/code-review` — not a same-context "looks fine".
- Always feed `.ai/review-checklist.md` (this project's bug classes) to the reviewer.

## Skills — methodology (from the toolkit)

Use these; don't reinvent process:
- **brainstorming** — before any creative/feature work.
- **test-driven-development** — no production code without a failing test first.
- **systematic-debugging** — before proposing a fix for any bug.
- **grilling / grill-with-docs** — stress-test a plan/design before building.
- **/code-review** — self-review of the diff before finishing a task.
- **/security-review** — when a change touches auth / secrets / network / storage.

## Toolkit sources (managed via `.ai/toolkit.json`)

Install: `.ai/scripts/toolkit.sh install [--optional]` · Update: `toolkit.sh update`
· Check: `toolkit.sh check`. A weekly `SessionStart` hook refreshes caches and
nudges for updates.

| Plugin / MCP | Marketplace / package | Author | Purpose |
|---|---|---|---|
| superpowers | anthropics/claude-plugins-official | obra / Anthropic | brainstorming, TDD, debugging, plans, review |
| mattpocock-skills | mattpocock/skills | Matt Pocock | grilling, grill-with-docs, domain-modeling, to-spec/tickets |
| caveman *(optional)* | JuliusBrussee/caveman | JuliusBrussee | token-compressed comms |
| chrome-devtools | chrome-devtools-mcp | Google | drive Chrome: UI smoke, console/network logs |
| firefox-devtools *(optional)* | @mozilla/firefox-devtools-mcp | Mozilla | drive Firefox for testing |

## Subagents — default is NOT to use them

Hooks + `/code-review` cover the routine loop. Subagents start cold (cost), so
reserve them for: heavy changes needing deep isolated review, large searches
(`Explore`), or planning a gnarly change (`Plan`). The routine task loop needs zero.

## Definition of Done (every task)
1. Typecheck green (auto via hook).
2. Tests added/updated and green (if the project has tests).
3. Bug-hunt review on the diff using `.ai/review-checklist.md` — fresh-context for
   non-trivial changes, else `/code-review`. Findings fixed.
4. `/security-review` if auth / secrets / network / storage touched.
5. Project-specific verification (build, lint, manual/E2E) per the task's plan.
6. `.ai/STATE.md` updated.
