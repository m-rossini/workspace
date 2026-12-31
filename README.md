# workspace — hub for all projects

`workspace` is the **main project**. It does not hold product code. It holds the
shared config every other repo relies on, plus the scripts that keep all sibling
repos (every directory with a `.git` folder at the same level as this repo) on
the latest version. No absolute local paths are used anywhere — everything
resolves from the repo location, so the tree works wherever it is cloned.

> Agents: read [AGENTS.md](AGENTS.md) as well as this file. It holds the hub
> rules, the user-command → script-action map, the MCP list (MCP takes
> precedence over skills), and the skill triggers.

## What lives here

| Path | Role |
|---|---|
| `kb/` | Each project has its own knowledge base and ontology in the hub. See the [Tiny World knowledge base](kb/tiny-world/README.md) and [Tiny World ontology](kb/tiny-world/ontology.md). |
| `make/canonical-targets.md` | Canonical Make targets and conventions (split-by-functionality includes, default `help`, sectioned coloured help). |
| `skills/` | Source of truth for agent skills (`agent-coordination`, `git`, `container-test`, `concise-writing`, …). `skills/synced/` is a generated cache, git-ignored. |
| `mcp/servers.json` | Source of truth for MCP server definitions. |
| `scripts/install-agents.sh` | Installs/updates Claude Code, Codex, and OpenCode with the vendors' official installers. |
| `scripts/sync-plugins.sh` | Installs the Ponytail plugin into Claude / Codex / OpenCode (upstream, idempotent). |
| `scripts/sync-skills.sh` | Links skills into Claude / Codex / OpenCode. |
| `scripts/sync-mcp-collect.py` | Pulls MCP definitions from all agent configs into `mcp/servers.json`. |
| `scripts/sync-mcp-distribute.py` | Adds missing MCP servers to all agent configs (add-only, never overwrites). |
| `scripts/sync-mcp-remove.py <name>` | Removes an MCP server from `servers.json` + all agent configs. |
| `scripts/scan-new-projects.sh [--check] [name]` | Finds sibling dirs that are not repos yet and asks to add them (init + commit, optional GitHub push). `.sync-ignore` lists dirs to never suggest. |
| `scripts/sync-repos.sh` | Fetches + fast-forward-pulls every sibling git repo. This is the "always on latest" mechanism. |
| `scripts/sync-fleet.sh` | Runs workspace, agents, plugins, skills, MCP, and repo sync across every machine in `machines.txt`. |
| `catalogue.txt` | Minimum catalogue of hub projects by remote `owner/repo`. `sync-repos.sh` warns about entries not cloned locally. |
| `ai-sync` | Interactive driver (and `--non-interactive` full-sync) over all of the above. |
| `scripts/statusline.sh` | Claude Code status line (dir, branch/worktree, model, date/time, tokens, cost). Linked from `~/.claude/statusline.sh`. |
| `AGENTS.md` / `CLAUDE.md` | Agent entry points: `AGENTS.md` is the single instructions file for Codex, OpenCode and Claude Code; `CLAUDE.md` imports AGENTS.md + README.md for Claude Code. |

## Workflows

```bash
# Agent CLIs + Ponytail plugin on this machine
./scripts/install-agents.sh --check   # report what is installed
./scripts/install-agents.sh           # install missing (official installers)
./scripts/sync-plugins.sh --check     # report plugin status
./scripts/sync-plugins.sh             # install/refresh Ponytail

# Whole fleet (agents, plugins, skills, MCP, repos)
./scripts/sync-fleet.sh --check
./scripts/sync-fleet.sh --install-agents

# Before starting work anywhere: bring everything to latest
./scripts/sync-repos.sh --check   # preview: behind / ahead / dirty per repo
./scripts/sync-repos.sh           # interactive: asks before each pull/push

# Unattended (e.g. from ai-sync): safe pulls only, pushes skipped, no prompts
./scripts/sync-repos.sh --non-interactive
./scripts/sync-repos.sh --yes     # answer yes to safe pulls, still ask before pushes

# Single repo
./scripts/sync-repos.sh bns
```

After a plugin install: trust Ponytail's two hooks in Codex via `/hooks`, and
restart OpenCode. On a newly installed agent CLI, sign in once normally.

### Safety rules (`sync-repos.sh`)

1. Never touches repos with uncommitted changes — reports and skips them.
2. Only `git pull --ff-only` — never creates merge commits.
3. Never switches branches — acts on whatever is checked out.
4. Pushes only on an explicit yes (default answer is No; never in
   `--non-interactive` mode). Ahead-only repos are reported, not published.
5. Never resets, rebases, or rewrites history. Diverged repos are reported
   with a log command for manual resolution.
6. No prompts when stdin is not a terminal or `--non-interactive` is given —
   safe pulls proceed, everything else is skipped and counted.

## Sibling repos covered

Discovered dynamically: every directory at the same level as this repo with a
`.git` folder (plus a minimum set in `catalogue.txt` — `sync-repos.sh` warns
about catalogue entries that are not cloned locally). Current set (Nov 2026): `OneGoodArea`, `bns`, `document_repo`,
`dotfiles`, `international_futebol_data`, `international_results`, `mroffice`,
`photo_pipeline`, `spotdata`, `sysdyn`, `toejam_and_earl`, plus `workspace` itself.
Tracked in `catalogue.txt` (minimum set, warned if not cloned): `health_fitness`,
`the_book`, `video_pipeline`, `wifi`, `funk-of-the-floating-islands`, `genealogy`, `oracle-oci`.
Non-git folders (`balance`, `config`, `data`, `tv`, …) are skipped.

Remotes should use SSH (`git@github.com:…`) so `fetch` works non-interactively;
`photo_pipeline` was previously `https://` and has been switched to SSH.

## Git conventions (see `skills/git/SKILL.md`)

- Default branch (`main`/`master`) is never edited directly.
- Work on feature branches, commit there, open PRs with `gh`.
- Confirm before push / PR merge / destructive steps.

## Codex CLI status line

The experimental custom status line reuses the shared formatter in
`scripts/statusline.sh`. Register its local provider from the hub root
with Codex CLI 0.172.0 or newer, Python 3.9+, Bash, Git, jq, and awk installed.

```bash
codex mcp add workspace-statusline -- python3 -u "$PWD/scripts/codex-statusline.py"
```

Add `tui_extensions_statusline = true` under `[features]` and
`status_line_provider = { server = "workspace-statusline", tool = "statusline" }`
under `[tui]` in your user Codex config. Restart Codex to load the provider.

The footer shows the directory, Git branch and worktree, date and time, model,
context, tokens, cache, tracked line changes against HEAD, and available cost
and usage limits. Codex's provider snapshot has no session start timestamp.

## Session checkpoints

Run `./checkpoint take` to collect locally discoverable Codex, Claude Code, and
OpenCode sessions into the private, git-ignored `.checkpoint/sessions.json`.
For each identified project and agent, it keeps only the most recently active
session. Sessions with an unknown project stay separate. The `WORKS ON` column
lists the sibling repos a session's tool calls named by path, most used first,
so a session launched from the hub still shows where it worked. Older conversations
remain in the agents' own histories while those histories are retained.
Run `./checkpoint list` to display saved IDs, names, directories, timestamps,
and states. Use the agent's resume command with the ID to recover a session.
The directory is the agent's launch directory; the target repo can be unknown
when the agent was started in the hub.

From within a supported agent session, `./checkpoint rename "name"` changes
its checkpoint name and `./checkpoint close` marks it closed. Neither command
terminates a session. Run `take` first; it preserves names and closed states.
A newly discovered session has an unknown state: history alone cannot tell
whether it ended normally or was interrupted. The checkpoint is not a backup
of transcripts or uncommitted changes.

Current-session detection uses `CODEX_THREAD_ID` for Codex, Claude's process
session record (or `CLAUDE_SESSION_ID`), and `OPENCODE_SESSION_ID` for
OpenCode when supplied by its environment. If the agent does not expose its
session ID, rename and close report an error rather than affect another session.
