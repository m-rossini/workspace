# CLAUDE.md — workspace (hub)

Claude Code loads this file automatically. The hub rules live in
[AGENTS.md](AGENTS.md), the single instructions file shared with Codex and
OpenCode.

@AGENTS.md
@README.md

## Claude-specific notes

- The status line is configured in `~/.claude/settings.json` (`statusLine`) and
  runs `~/.claude/statusline.sh`, which symlinks to `scripts/statusline.sh`.
  Edit `scripts/statusline.sh` in this repo; the `$HOME` path is only a link.
- Use `/clear` or `/compact` when the context-window bar in the status line
  turns red (80%+) on long sessions.
