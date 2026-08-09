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

## Skills cheat-sheet

The toolkit installs two plugins full of skills. The big one is
[`mattpocock/skills`](https://github.com/mattpocock/skills) — a single plugin with
~35 skills (invoke with `/<name>`). `superpowers` adds the process discipline
(brainstorming, TDD, systematic-debugging). This section is here so you can glance
back and remember what's available and in what order to use it.

### The main workflow chain

Fuzzy idea → shipped code, one skill handing off to the next:

```
grill-with-docs → to-spec → to-tickets → implement → code-review
     (or grilling / brainstorming to explore first)
```

- **grill-with-docs / grilling** — interview to sharpen the plan (grill-with-docs also writes ADRs + glossary).
- **to-spec** — synthesize the conversation into a spec on the issue tracker.
- **to-tickets** — break the spec into small tracer-bullet tickets with blocking edges.
- **implement** — build a ticket/spec.
- **code-review** — review the branch on two axes (standards + spec) in parallel sub-agents.

> One-time per repo before using tracker-based skills (`to-spec`, `to-tickets`,
> `triage`, `wayfinder`): run `/setup-matt-pocock-skills`. The grill / prototype /
> tdd skills work immediately with no setup.
>
> Not sure which to use? `/ask-matt` is a router that picks the skill for your situation.

### Skills by purpose

**Planning & thinking**
| Skill | Use it to |
|---|---|
| `brainstorming` *(superpowers)* | Explore intent/requirements before any creative work. |
| `grilling` / `grill-me` | Relentless interview to stress-test a plan/decision. |
| `grill-with-docs` | Same, but also writes ADRs + a glossary as you go. |
| `domain-modeling` | Pin down domain terminology / ubiquitous language; record decisions. |
| `wayfinder` | Plan work too big for one session as a map of decision tickets. |
| `prototype` | Throwaway prototype to sanity-check a model / UI feel. |
| `to-questionnaire` | Turn a decision you can't answer into a questionnaire for someone else. |

**Spec → ship**
| Skill | Use it to |
|---|---|
| `to-spec` | Turn the conversation into a spec on the tracker. |
| `to-tickets` | Break a plan/spec into small connected tickets. |
| `implement` | Build a piece of work from a spec/tickets. |
| `code-review` | Review a branch/PR (standards + spec axes). |
| `triage` | Move issues/PRs through a triage state machine. |

**Code quality & debugging**
| Skill | Use it to |
|---|---|
| `tdd` *(+ superpowers TDD)* | Build features/fixes test-first (red-green-refactor). |
| `diagnosing-bugs` / `systematic-debugging` | Work a hard bug or perf regression methodically. |
| `codebase-design` | Design a module's interface (deep-module vocabulary). |
| `improve-codebase-architecture` | Scan for deepening opportunities → HTML report → grill. |
| `research` | Investigate against primary sources, capture findings as markdown. |
| `resolving-merge-conflicts` | Resolve an in-progress merge/rebase. |

**Setup & guardrails (run once)**
| Skill | Use it to |
|---|---|
| `setup-matt-pocock-skills` | Configure a repo for the tracker-based engineering skills. |
| `git-guardrails-claude-code` | Block dangerous git commands via hooks. |
| `setup-pre-commit` | Husky + lint-staged + typecheck/test pre-commit hooks. |
| `setup-ts-deep-modules` | Wire dependency-cruiser so packages are deep modules. |
| `wizard` | Generate a bash wizard for steps only a human can do. |

**Meta / productivity**
| Skill | Use it to |
|---|---|
| `ask-matt` | Router — ask which skill/flow fits your situation. |
| `handoff` / `claude-handoff` | Compact the conversation for another agent to pick up. |
| `writing-for-agents` | Write/edit skills, `AGENTS.md`, `CLAUDE.md`. |
| `teach` | Have the agent teach you a concept/skill. |
| `wait-what` | "That last message didn't land — re-pitch it." |

Full source + descriptions: <https://github.com/mattpocock/skills>. The list here
is a snapshot — run `/ask-matt` or browse the plugin for the current set.

## License

MIT — see `LICENSE`. Copy it into anything freely.
