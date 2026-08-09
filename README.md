# ai-project-start-kit

A generic, project-agnostic starting kit for working with AI coding agents
(Claude Code + Codex). Drop it into any new project to get a resumable AI
workspace, automated guards, and a curated skills/MCP toolkit — with **zero**
project-specific content to strip out.

> Also known as: *ai-workspace-scaffold*. Nothing in here mentions any specific
> project, stack detail, or domain — uniquify per project after you clone.

## What you get

| Piece | Purpose |
|---|---|
| `.ai/` | Resumable AI workspace — `STATE.md`, `PLAN.md`, `tasks/`, logs. Survives context resets. |
| `.claude/hooks/` | Automated guards: typecheck-on-edit, pre-finish review nudge, auto-backup, pre-push AI review. |
| `.claude/settings.json` | Wires the hooks (incl. a throttled weekly toolkit update-check). |
| `CLAUDE.md` | Generic team conventions (committed). Read by both Claude Code and Codex (via the `AGENTS.md` symlink). |
| `CLAUDE.local.md.template` | Your private, gitignored per-dev prefs / secrets pointers. |
| `.ai/toolkit.json` | Machine-readable manifest of marketplaces, plugins, and MCP servers. |
| `.ai/scripts/toolkit.sh` | Installs / updates / checks the toolkit from `toolkit.json`. |
| `.mcp.json.template` | MCP servers (chrome-devtools by default). |

## Quick start (in a fresh project)

```bash
# 1. Get the files (pick one)
gh repo create my-project --template viktorkasap/ai-project-start-kit
#   or: npx degit viktorkasap/ai-project-start-kit my-project

cd my-project

# 2. Wire agent instructions for both Claude Code and Codex
ln -s CLAUDE.md AGENTS.md            # already committed in the template

# 3. Copy the private + MCP templates into place
cp CLAUDE.local.md.template CLAUDE.local.md
cp .mcp.json.template .mcp.json

# 4. Install the AI toolkit (marketplaces + plugins + MCP note)
.ai/scripts/toolkit.sh install          # core only
.ai/scripts/toolkit.sh install --optional   # + optional plugins

# 5. Install the pre-push AI-review git hook (optional)
printf '#!/usr/bin/env bash\nexec bash "$(git rev-parse --show-toplevel)/.claude/hooks/pre-push-review.sh" "$@"\n' \
  > .git/hooks/pre-push && chmod +x .git/hooks/pre-push
```

Then fill in the project-specific slots: `CLAUDE.md` (architecture), `.ai/PLAN.md`
(vision), `.ai/review-checklist.md` (your project's bug classes), and the
`TYPECHECK_CMD` in `.claude/hooks/typecheck.sh` if you're not on the default `tsc`.

## The `.ai/` companion-repo decision (public projects)

`.ai/` holds AI working notes, not shippable code.

- **Private project** → just commit `.ai/` into the main repo. Done.
- **Public project** → keep `.ai/` out of the public history. Make it its **own
  private git repo** rooted at `.ai/`, and back it up with
  `.ai/scripts/backup.sh` (snapshots `.claude/`, `CLAUDE.local.md`, `.mcp.json`,
  and the pre-push shim into `.ai/_config-snapshot/`). Restore on a fresh machine
  with `.ai/scripts/restore-config.sh`. See `.ai/README.md` for details.

The kit does **not** initialize `.ai/.git` for you — that's a per-project choice.

## Updating the toolkit

- `SessionStart` hook refreshes marketplace caches at most once a week and nudges
  the agent to offer an update.
- On demand: `.ai/scripts/toolkit.sh check` (refresh) / `toolkit.sh update` (apply).

## License

MIT — see `LICENSE`. Copy it into anything freely.
