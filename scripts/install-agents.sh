#!/bin/bash
# install-agents - Install or update the AI agent CLIs with the official installers.
#
# Agents: Claude Code, Codex, OpenCode (v2).
# Everything is installed for the current user, from the vendor's own script:
#   Claude    curl -fsSL https://claude.ai/install.sh | bash
#   Codex     curl -fsSL https://chatgpt.com/codex/install.sh | sh
#   OpenCode  curl -fsSL https://opencode.ai/v2/install | bash
#
# Usage:
#   install-agents.sh                 install missing agents
#   install-agents.sh --check         report what is installed, change nothing
#   install-agents.sh --upgrade       re-run the installer for every agent
#   install-agents.sh --agent codex   only that agent (repeatable, comma list ok)
#
# Existing installs are left alone unless --upgrade is given, so the script is
# safe to run from sync-fleet. The installers put the binaries under $HOME
# (.local/bin for Claude and Codex, .opencode/bin for OpenCode) and update the
# shell profile themselves; this script also looks there directly so it works
# from a non-interactive SSH session.

set -u
set -o pipefail

CHECK_ONLY=0
UPGRADE=0
AGENTS=()
FAIL=0

usage() {
  sed -n '2,22p' "$0" | sed 's/^# \{0,1\}//'
}

add_agents() {
  local list="$1" item
  local -a parts
  IFS=',' read -ra parts <<<"$list"
  for item in "${parts[@]}"; do
    case "$item" in
      claude|codex|opencode) AGENTS+=("$item") ;;
      *) echo "Unknown agent: $item (expected claude, codex or opencode)" >&2; exit 2 ;;
    esac
  done
}

while [ $# -gt 0 ]; do
  case "$1" in
    --check) CHECK_ONLY=1 ;;
    --upgrade) UPGRADE=1 ;;
    --agent) shift; [ $# -gt 0 ] || { echo "--agent needs a value" >&2; exit 2; }; add_agents "$1" ;;
    --agent=*) add_agents "${1#*=}" ;;
    -h|--help) usage; exit 0 ;;
    *) echo "Unknown option: $1" >&2; usage >&2; exit 2 ;;
  esac
  shift
done

if [ ${#AGENTS[@]} -eq 0 ]; then
  AGENTS=(claude codex opencode)
fi

if [ "$(id -u)" -eq 0 ]; then
  echo "Warning: running as root; the installers will write into root's home."
fi

find_agent_bin() {
  local name="$1" path
  local -a candidates
  case "$name" in
    claude)
      candidates=("$HOME/.local/bin/claude" "$HOME/.claude/local/claude" "/usr/local/bin/claude")
      ;;
    codex)
      candidates=("$HOME/.local/bin/codex" "$HOME/.npm-global/bin/codex" "$HOME/.codex/bin/codex" "/usr/local/bin/codex")
      ;;
    opencode)
      candidates=("$HOME/.opencode/bin/opencode" "$HOME/.npm-global/bin/opencode" "/usr/local/bin/opencode")
      ;;
  esac
  for path in "${candidates[@]}"; do
    [ -x "$path" ] && { printf '%s' "$path"; return 0; }
  done
  command -v "$name" 2>/dev/null | head -n 1
}

agent_version() {
  "$1" --version 2>/dev/null | head -n 1
}

install_agent() {
  local name="$1"
  case "$name" in
    claude)
      curl -fsSL https://claude.ai/install.sh | bash
      ;;
    codex)
      curl -fsSL https://chatgpt.com/codex/install.sh | CODEX_NON_INTERACTIVE=1 sh
      ;;
    opencode)
      curl -fsSL https://opencode.ai/v2/install | bash
      ;;
  esac
}

for agent in "${AGENTS[@]}"; do
  bin=$(find_agent_bin "$agent")

  if [ -n "$bin" ] && [ "$UPGRADE" -eq 0 ]; then
    if [ "$CHECK_ONLY" -eq 1 ]; then
      echo "$agent: ok ($(agent_version "$bin"))"
    else
      echo "$agent: already installed ($(agent_version "$bin"))"
    fi
    continue
  fi

  if [ "$CHECK_ONLY" -eq 1 ]; then
    echo "$agent: missing"
    continue
  fi

  if ! command -v curl >/dev/null 2>&1; then
    echo "$agent: cannot install (curl not found)" >&2
    FAIL=1
    continue
  fi

  if [ -n "$bin" ]; then
    echo "$agent: upgrading ($(agent_version "$bin"))"
  else
    echo "$agent: installing"
  fi

  if ! install_agent "$agent"; then
    echo "$agent: installer failed" >&2
    FAIL=1
    continue
  fi

  bin=$(find_agent_bin "$agent")
  if [ -z "$bin" ]; then
    echo "$agent: installer finished but no binary found under \$HOME or PATH" >&2
    FAIL=1
    continue
  fi

  echo "$agent: installed ($(agent_version "$bin") at $bin)"
done

exit "$FAIL"
