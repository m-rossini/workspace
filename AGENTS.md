# AGENTS.md — workspace (hub)

> This is the single agent-instructions file for the hub. Codex and
> OpenCode read it natively; Claude Code loads it through [CLAUDE.md](CLAUDE.md).
> Read [README.md](README.md) as well as this file: README holds the workflows
> and the repo layout; this file holds the hub rules, the command map, the MCP
> list, and the skill triggers. You need both.

## Ground rules (all agents)

- This repo is the **hub**: shared agent config and sync tooling. Product code
  lives in the sibling directories (each one with its own `.git`).
- **Never edit or commit directly on `main`.** Branch first (`feat/…`, `fix/…`,
  `docs/…`), and confirm before push, PR merge, or any destructive step.
- **No absolute local paths** in committed files. Derive the repo root from the
  file's own location (`scripts/…` resolves from `$(dirname "$0")`).
- Canonical sources: `skills/` (not `skills/synced/`, which is a generated
  cache) and `mcp/servers.json`. Agent-machine configs are *targets*.
- Prefer MCP servers over skills for live data or actions; skills cover workflow.
- Before working in any sibling repo, check it is current:
  `./scripts/sync-repos.sh --check`, then `./scripts/sync-repos.sh` if needed.
- **Golden rule — where to find work:** GitHub issues are the place to look for
  activities to be done in a project; otherwise Jira. If neither GitHub issues
  nor Jira exists for a project, I am not tracking issues for that project yet
  — do not invent work; ask before starting anything.

## Before working on any project

For every project task, check the project's documentation, knowledge base and
ontology before planning, answering questions or making changes.

1. Read the project README and the relevant documents in the project's own
   `docs/` and the hub's `docs/<project>/`.
2. Read the project's hub knowledge base at `kb/<project>/README.md`, follow
   the pages relevant to the task and read `kb/<project>/ontology.md`.
3. Use the project's terms and agreed rules. If a source is missing, continue
   with the available material. Flag any gaps or conflicts that affect the task.

## Sources of truth

- Each project has its own knowledge base (KB) and ontology in this workspace hub.
  Keep them in `kb/<project>/README.md` and `kb/<project>/ontology.md`.
  Name the project in both titles.
- Skills: `skills/` in this repo (canonical). `skills/synced/` is a generated
  cache — never edit it, never treat it as source.
- MCP servers: `mcp/servers.json` in this repo (canonical).
- Container data policy: [docs/container-data.md](docs/container-data.md) —
  persistent app data is bind-mounted under `~/container-data-bound/<project>/`;
  only observability stores may use volumes, with explicit `<tool>-<project>` names.
- Container registry: [docs/container-registry.md](docs/container-registry.md) —
  custom images are pushed to `192.168.1.114:5000/<project>/<name>`; public images
  (Docker Hub / GHCR) are pulled directly by k3s nodes.
- Kubernetes deploys: [docs/kubernetes.md](docs/kubernetes.md) — manifests in
  `clusters/k8s-fleet/apps/<project>/`, node placement rules, registry trust.
- Agent CLIs and the Ponytail plugin are per-machine *targets*, installed by
  `scripts/install-agents.sh` and `scripts/sync-plugins.sh`.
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
| "clean images" | `cd ../containers && ./clean-images [pattern] [--yes] [--dry-run]` (default `oga-test-ar-*`; `--yes` skips confirmation, `--dry-run` lists only) |
| "audit container data" | `./scripts/container-data.sh audit` (sizes, named vs anonymous volumes, df/du gap) |
| "reclaim docker space" | `./scripts/container-data.sh prune-images` then `./scripts/container-data.sh prune-volumes` (anonymous volumes only; named kept — see [docs/container-data.md](docs/container-data.md)) |
| "install agents" / "update agents" | `./scripts/install-agents.sh [--check] [--upgrade]` (official installers) |
| "sync plugins" / "install ponytail" | `./scripts/sync-plugins.sh [--check]` (Claude, Codex, OpenCode) |
| "full sync" | `./ai-sync --non-interactive` (agents + skills + plugins + MCP distribute + repos; never collects) |
| "sync skill(s) [`<name>`]" | `./scripts/sync-skills.sh [<name>]` |
| "sync MCP" / "distribute MCP [`<name>`]" | `./scripts/sync-mcp-distribute.py [<name>]` (one-way hub `mcp/servers.json` → agents, add-only) |
| "collect MCP" | `./scripts/sync-mcp-collect.py` (REVERSE agents → hub, direct ask only, never part of sync) |
| "remove MCP `<name>`" | `./scripts/sync-mcp-remove.py <name>` (servers.json + all agent configs) |
| "sync fleet" | `./scripts/sync-fleet.sh [--check] [--install-agents]` (all machines in `machines.txt`) |
| "deploy app `<name>`" | `kubectl apply -f clusters/k8s-fleet/apps/<name>/` (manifests live in this hub; see [docs/kubernetes.md](docs/kubernetes.md)) |
| "check kube" | `kubectl get nodes,pods -A -o wide` |
| "show my apps" / "kube apps" | `./scripts/kube-apps.sh` (apps under `clusters/k8s-fleet` + access ports + `kubectl get pods -A -o wide`) |
| "push images" / "push registry" | `make push` in any sibling project (tags `192.168.1.114:5000/<project>/...`, pushes) — see [docs/container-registry.md](docs/container-registry.md) |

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

## Ponytail — default coding mode

Every fleet machine installs the [Ponytail](https://github.com/DietrichGebert/ponytail)
plugin for Claude Code, Codex, and OpenCode. It injects the lazy-senior-dev
ruleset every turn and makes agents build the smallest complete change.

- Level: `full` by default. Switch with `/ponytail lite|full|ultra|off` where
  the host exposes the command; say "stop ponytail" / "normal mode" to turn it
  off for the session.
- Deliberate shortcuts get a `shortcut: <limit>, <when to upgrade>` comment so
  they are visible later.
- Never cut: validation at trust boundaries, error handling, security,
  accessibility, tests the change needs, or anything the user asked for.
- If the plugin is not active yet (Codex hooks not trusted, Node missing), apply
  the compact rules manually: reuse existing code first; prefer the standard
  library, platform features, and installed dependencies; no unrequested
  abstraction, option, dependency, or boilerplate; smallest working diff; one
  test for non-trivial logic; finish the callers and tests the change breaks.

Install or check it with `./scripts/install-agents.sh` and
`./scripts/sync-plugins.sh`; across the fleet use
`./scripts/sync-fleet.sh --install-agents`.

## Keep-everything-on-latest

- Before starting work in any sibling repo, run `./scripts/sync-repos.sh --check`
  (preview) then `./scripts/sync-repos.sh` (fetch + `pull --ff-only` on clean repos).
- The script never touches dirty repos, never switches branches, never merges
  non-fast-forward, never resets, and never pushes without an explicit yes.
  Dirty/diverged repos are reported for manual handling.
- `./ai-sync` (interactive) or `./ai-sync --non-interactive` runs the full hub
  sync: agents + skills + plugins + MCP distribute + repos.

## Skill trigger guide

You have access to local skills (symlinked from this repo). Use this guide to
determine when to trigger them contextually:

## 1. Multi-Agent Synchronization (`agent-coordination`)
- **Path:** `skills/agent-coordination/`
- **When to trigger:** Whenever more than one AI CLI agent (Claude, Codex, Gemini, …) may work in the same repository, OR when you find a `COLLABORATION.md` already present at the project root left by another agent.
- **Behavior:** Check for `COLLABORATION.md` at the project root at the start of every session. If it exists, read it and **engage with any open, current items addressed to you or affecting your work**. Skip entries whose dates have passed or whose work is already done — do not engage with them; prune them instead. If it does not exist and you are working alone, do nothing. Use it as an ephemeral scratchpad, prune resolved entries, and record permanent architectural decisions in Jira if available.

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

## Status line (Claude Code + OpenCode)

- Source of truth for Claude Code: `scripts/statusline.sh` (committed).
- Claude Code runs it via `~/.claude/statusline.sh`, a symlink to that file,
  and `statusLine` in `~/.claude/settings.json`.
- OpenCode runs `@rashidrazak/opencode-status-line` (v1.2.0) via `plugins` in
  `~/.config/opencode/cli.json`, alongside the local `plugins/hostname` plugin.
  Config file (optional): `~/.config/opencode/opencode-status-line.json`.
- It shows: directory, git branch, dirty/ahead/behind markers, linked-worktree
  name, model, date and time, context bar, input/output tokens, cost, session
  time, line diff, and 5h/7d rate limits when available.
- To change it: edit `scripts/statusline.sh`, then test with sample JSON:
  `echo '{"model":{"display_name":"X"}}' | NO_COLOR=1 bash scripts/statusline.sh`.
  Keep it dependency-light (bash, `jq`, `git`, `awk`) and never fail on missing fields.

## Working style

- Make the smallest change that answers the request; state the reading you took
  when a request is ambiguous.
- Verify with the repo's own scripts where they exist (`--check` modes first).
- Report results plainly: what ran, what passed, what was skipped.

## Multi-agent coordination

- When more than one agent session may work in this repo, use the
  `agent-coordination` skill and the shared [COLLABORATION.md](COLLABORATION.md)
  board: read it at session start, edit entries in place, prune them when done.
- Never commit on a branch another session is using, and never switch branches
  under it; check the board and `git status` first.
