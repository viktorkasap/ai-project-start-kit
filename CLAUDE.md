# CLAUDE.md

Guidance for AI coding agents (Claude Code, and Codex via the `AGENTS.md`
symlink) working in this repository. These are **generic conventions** shipped by
ai-project-start-kit. Replace the "Project" sections below with real content once
you start building.

## Session start protocol (read first)

This project tracks ongoing work in a local `.ai/` folder so sessions are
resumable across context resets. At the start of any work session:

1. Read `.ai/STATE.md` — current focus, where the last session stopped, next step.
2. Read `.ai/PLAN.md` for the roadmap.
3. Open the active `.ai/tasks/NNN-*.md` named in STATE and work from its `Steps`.

While working, keep `.ai/` as the source of truth — not the chat:

- Tick checkboxes in the task file as steps land; record decisions that affect
  code in the task's `Notes` (or `.ai/log/YYYY-MM-DD.md`).
- **Before stopping (or when context runs low), update `.ai/STATE.md`** so a fresh
  session resumes seamlessly. Update often, in small increments.

See `.ai/README.md` for the convention and `.ai/tooling.md` for how hooks /
skills / subagents divide the work, plus the Definition of Done.

## Automated guards (hooks)

`.claude/settings.json` wires hooks (scripts in `.claude/hooks/`):

- **PostToolUse → `typecheck.sh`:** after any `.ts` edit, runs the project's
  typecheck. Errors are fed straight back — fix them before continuing.
- **Stop → `pre-finish-review.sh`:** if there are uncommitted source changes,
  nudges once to run the Definition of Done (typecheck, diff self-review, update
  STATE).
- **Stop → `auto-backup.sh`:** end-of-turn backup of the private `.ai/` repo
  (no-op unless you opted into the companion-repo model).
- **SessionStart → `toolkit-check.sh`:** at most weekly, refreshes toolkit
  marketplace caches and reminds you to offer an update.

Plus an optional git **pre-push** hook (`.claude/hooks/pre-push-review.sh`):
independent AI bug-review of the diff being pushed. Bypass: `git push --no-verify`.

## Commit hygiene

- Commit or push only when the user asks.
- Keep messages essence-only: WHAT changed and WHY. No development-process detail.
- End commit messages with a `Co-Authored-By:` line for the AI author.
- If this repo is **public**, never commit AI/dev artifacts (`.ai/`, `.claude/`,
  `CLAUDE.local.md`, `.mcp.json`, plans, specs). Verify `git status` before every
  commit — only real source + build/config files get staged.

## Branching workflow (default)

Integration-branch model (simplified git-flow), adjust per project:

- `main` — release branch, always stable. Receives merges from `develop`.
- `develop` — integration branch. Feature branches merge here and are tested.
- `feature/NNN-name` — one per task, branched from `develop`, merged back, deleted.

Never commit directly to `main`.

## Conventions

- Prefer the vetted skills (see `.ai/tooling.md`) over ad-hoc process. Two skill
  systems are installed but **one is primary (Matt Pocock)** — do not stack both
  full workflows; see `.ai/tooling.md` for the exact split.
- ADRs and glossaries (e.g. produced by `grill-with-docs`) go in **`.ai/adr/`**,
  never `docs/` — keeps decision docs out of a public repo's history.
- `tsconfig` is `strict` (if TypeScript).

---

## Project: what this is

<!-- Replace: one paragraph describing the project. -->

## Project: architecture

<!-- Replace: where the real logic lives, key modules, data flow, invariants. -->

## Project: commands

<!-- Replace: build / test / lint / run commands. -->
