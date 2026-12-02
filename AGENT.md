# workspace — hub instructions

> **Read [README.md](README.md) as well as this file.** README holds the
> workflows and the repo layout; this file holds the hub rules, the command
> map, the MCP list, and the skill triggers. You need both.

This repo (`workspace`) is the **main project / hub** for the projects
sitting next to it — every directory with a `.git` folder at the same level
as this repo. Product code lives in the siblings; shared agent config and
sync tooling live here. Never use absolute local paths: derive the repo root
from this file's location and treat siblings as "the directories next to
this repo", so the tree works wherever it is cloned.

## Sources of truth

- Skills: `skills/` in this repo (canonical). `skills/synced/` is a generated
  cache — never edit it, never treat it as source.
- MCP servers: `mcp/servers.json` in this repo (canonical).
- Agent machines (`~/.claude/skills/`, `~/.codex/skills/`, `~/.config/opencode/…`)
  are *targets*, synced from here via `scripts/sync-skills.sh` and
  `scripts/sync-mcp-distribute.py` (add-only, never overwrites existing entries).

## Command map — what the user says → what you run

All scripts resolve paths from their own location; run them from this repo.

| User says | You run |
|---|---|
| "check repos" / "repo status" | `./scripts/sync-repos.sh --check` (fetch only, no pulls) |
| "sync repos" / "update repos" | `./scripts/sync-repos.sh` (asks before each pull/push) |
| "sync repos non-interactive" | `./scripts/sync-repos.sh --non-interactive` (safe pulls only, pushes skipped) |
| "sync repo `<name>`" | `./scripts/sync-repos.sh <name>` |
| "scan new projects" | `./scripts/scan-new-projects.sh [--check]` (find untracked sibling dirs, ask to add; `.sync-ignore` remembers no) |
| "full sync" | `./ai-sync --non-interactive` (skills + MCP distribute (one-way hub → agents) + repos; never collects) |
| "sync skill(s) [`<name>`]" | `./scripts/sync-skills.sh [<name>]` |
| "sync MCP" / "distribute MCP [`<name>`]" | `./scripts/sync-mcp-distribute.py [<name>]` (one-way hub `mcp/servers.json` → agents, add-only) |
| "collect MCP" | `./scripts/sync-mcp-collect.py` (REVERSE agents → hub, direct ask only, never part of sync) |
| "remove MCP `<name>`" | `./scripts/sync-mcp-remove.py <name>` (servers.json + all agent configs) |

## MCP servers — use these first

**MCP takes precedence over skills.** When an MCP server offers a tool for
the task, use it instead of any skill's hand-rolled approach. Skills cover
conduct and workflow; MCP covers live data and actions.

Available servers (`mcp/servers.json` is canonical):

| Server | Use for |
|---|---|
| `github` | Repos, issues, PRs, commits, files |
| `atlassian` | Jira issues and comments |
| `neon` | Postgres database |
| `vercel` | Deployments and hosting |
| `render` | Hosting and services |
| `posthog` | Product analytics |
| `futebol-api` | International football data |
| `playwright` | Browser automation |

## Keep-everything-on-latest

- Before starting work in any sibling repo, run `./scripts/sync-repos.sh --check`
  (preview) then `./scripts/sync-repos.sh` (fetch + `pull --ff-only` on clean repos).
- The script never touches dirty repos, never switches branches, never merges
  non-fast-forward, never resets, and never pushes without an explicit yes.
  Dirty/diverged repos are reported for manual handling.
- `./ai-sync` (interactive) or `./ai-sync --non-interactive` runs the full hub
  sync: skills + MCP collect + MCP distribute + repos.

## Skill trigger guide

You have access to local skills (symlinked from this repo). Use this guide to
determine when to trigger them contextually:

## 1. Multi-Agent Synchronization (`agent-coordination`)
- **Path:** `skills/agent-coordination/`
- **When to trigger:** Use when working in a repository where multiple AI CLI agents (Claude, Codex, Gemini, etc.) are working concurrently in separate Git worktrees.
- **Behavior:** Check for `COLLABORATION.md` at the project root, use it as an ephemeral scratchpad, prune resolved entries, and record permanent architectural decisions in Jira if available. Ignore if working alone.

## 2. Concise Writing (`concise-writing`)
- **Path:** `skills/concise-writing/`
- **When to trigger:** Use when the user requests direct, punchy, low-fluff answers, status reports, or summaries without conversational filler.

## 3. Container Testing (`container-test`)
- **Path:** `skills/container-test/`
- **When to trigger:** Use when setting up, running, or debugging containerized environments (Docker/Podman) or executing test suites.

## 4. Git Workflows (`git`)
- **Path:** `skills/git/`
- **When to trigger:** Use when managing complex git operations, branch strategies, worktrees, or resolving merge states.
- **Hub rule:** per that skill, never edit/commit directly to a default branch; confirm before push, PR merge, or destructive steps. This applies to `workspace` and every sibling.

## 5. Engineering Conduct (`engineering`)
- **Path:** `skills/engineering/`
- **When to trigger:** Use at the start of any implementation task — before writing code — for interaction rules (ask plan-vs-implement, never invent requirements), tooling priority (SKILLs → MCPs → native → custom), and safety/honesty rules.
