# .ai/ — AI workspace

Holds plan / tasks / state / logs so an AI session can pick up where the last one
left off. In a **private** project this is committed with the code. In a
**public** project, keep it out of public history (see "Companion repo" below).

## Layout

- `STATE.md` — current snapshot: what's in progress, where things stand, next step. Read first, update last.
- `PLAN.md` — the roadmap / decisions above day-to-day tasks.
- `tasks/` — one file per task (`NNN-short-name.md`). Status lives in the header.
- `adr/` — architecture decision records + glossary (e.g. from `grill-with-docs`). Kept here, never in `docs/`.
- `log/` — append-only session logs (`YYYY-MM-DD.md`).
- `scratch/` — throwaway notes. Nothing here is durable.
- `tooling.md` — how hooks / skills / subagents divide the work + Definition of Done + toolkit sources.
- `review-checklist.md` — Bugbot-style, project-specific bug classes fed to the reviewer.
- `toolkit.json` — machine-readable manifest of marketplaces / plugins / MCP servers.
- `scripts/` — `toolkit.sh` (manage the toolkit), `backup.sh` / `restore-config.sh` (companion repo).

## Convention for AI sessions

1. On start: read `STATE.md`, then `PLAN.md`, then the active `in_progress` task.
2. While working: log notable steps/decisions in today's `log/` file.
3. On stop: update `STATE.md` so the next session has an accurate snapshot.

## Companion repo (public projects only)

For a public project, `.ai/` should not enter public history. Make it its **own
private git repo** so the AI workflow keeps history + offsite backup separately:

```bash
git init .ai
git -C .ai remote add origin <your-private-repo-url>
.ai/scripts/backup.sh "initial"
```

`backup.sh` also snapshots config living outside `.ai/` (`.claude/`,
`CLAUDE.local.md`, `.mcp.json`, the pre-push shim) into `.ai/_config-snapshot/`,
so one private repo holds everything. Secrets are excluded via `.ai/.gitignore`.

**Restore on a fresh machine** (after cloning the public repo):
1. `git clone <your-private-repo-url> .ai`
2. `.ai/scripts/restore-config.sh`
3. Recreate any secret/credential files (never backed up).

The `auto-backup.sh` Stop hook runs `backup.sh` automatically, but only when
`.ai/.git` exists — so private projects are unaffected.
