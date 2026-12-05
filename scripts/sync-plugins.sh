#!/bin/bash
# sync-plugins - Install the Ponytail plugin into Claude Code, Codex and OpenCode.
#
# The plugin is installed from upstream (MIT, DietrichGebert/ponytail), not
# copied into this repo. Re-running the script is idempotent: an agent that
# already has it is left alone.
#
# Usage:
#   sync-plugins.sh                 install where missing
#   sync-plugins.sh --check         report status, change nothing
#   sync-plugins.sh --agent codex   only that agent (repeatable, comma list ok)
#
# Manual follow-ups the script cannot do:
#   Codex    run `codex`, open /hooks and trust the two ponytail hooks
#   OpenCode restart OpenCode so the server plugin loads

set -u
set -o pipefail

CLAUDE_SOURCE="https://github.com/DietrichGebert/ponytail.git"
CODEX_SOURCE="https://github.com/DietrichGebert/ponytail.git"
OPENCODE_PACKAGE="@dietrichgebert/ponytail"
PLUGIN_ID="ponytail@ponytail"

CHECK_ONLY=0
AGENTS=()
FAIL=0
TOUCHED_CODEX=0
TOUCHED_OPENCODE=0

export PATH="$HOME/.local/bin:$HOME/.npm-global/bin:$HOME/.opencode/bin:/usr/local/bin:$PATH"

usage() {
  sed -n '2,20p' "$0" | sed 's/^# \{0,1\}//'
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

find_bin() {
  command -v "$1" 2>/dev/null | head -n 1
}

has_jq() {
  command -v jq >/dev/null 2>&1
}

claude_installed() {
  if has_jq; then
    "$1" plugin list --json 2>/dev/null | jq -e --arg id "$PLUGIN_ID" 'any(.[]; .id == $id)' >/dev/null 2>&1
  else
    "$1" plugin list 2>/dev/null | grep -q "$PLUGIN_ID"
  fi
}

codex_installed() {
  if has_jq; then
    "$1" plugin list --json 2>/dev/null | jq -e --arg id "$PLUGIN_ID" 'any(.installed[]?; .pluginId == $id)' >/dev/null 2>&1
  else
    "$1" plugin list 2>/dev/null | grep -q "$PLUGIN_ID"
  fi
}

opencode_installed() {
  "$1" plugin list 2>/dev/null | grep -qi "ponytail"
}

opencode_configured() {
  local config
  for config in "$HOME/.config/opencode/opencode.json" "$HOME/.config/opencode/opencode.jsonc"; do
    [ -f "$config" ] && grep -q "@dietrichgebert/ponytail" "$config" && return 0
  done
  return 1
}

sync_claude() {
  local claude
  claude=$(find_bin claude)
  if [ -z "$claude" ]; then
    echo "claude: skipped (CLI not installed)"
    return 0
  fi

  if claude_installed "$claude"; then
    echo "claude: ok ($PLUGIN_ID)"
    return 0
  fi
  if [ "$CHECK_ONLY" -eq 1 ]; then
    echo "claude: missing"
    return 0
  fi

  echo "claude: installing $PLUGIN_ID"
  if ! "$claude" plugin marketplace list 2>/dev/null | grep -qi "ponytail"; then
    if ! "$claude" plugin marketplace add "$CLAUDE_SOURCE"; then
      echo "claude: marketplace add failed" >&2
      FAIL=1
      return 0
    fi
  fi
  if ! "$claude" plugin install "$PLUGIN_ID" -y; then
    echo "claude: plugin install failed" >&2
    FAIL=1
    return 0
  fi
  if ! claude_installed "$claude"; then
    echo "claude: install finished but plugin is not listed" >&2
    FAIL=1
    return 0
  fi
  echo "claude: installed"
}

sync_codex() {
  local codex
  codex=$(find_bin codex)
  if [ -z "$codex" ]; then
    echo "codex: skipped (CLI not installed)"
    return 0
  fi

  if codex_installed "$codex"; then
    echo "codex: ok ($PLUGIN_ID)"
    return 0
  fi
  if [ "$CHECK_ONLY" -eq 1 ]; then
    echo "codex: missing"
    return 0
  fi

  echo "codex: installing $PLUGIN_ID"
  if ! "$codex" plugin marketplace list 2>/dev/null | grep -qi "ponytail"; then
    if ! "$codex" plugin marketplace add "$CODEX_SOURCE"; then
      echo "codex: marketplace add failed" >&2
      FAIL=1
      return 0
    fi
  fi
  if ! "$codex" plugin add "$PLUGIN_ID" --json; then
    echo "codex: plugin add failed" >&2
    FAIL=1
    return 0
  fi
  if ! codex_installed "$codex"; then
    echo "codex: install finished but plugin is not listed" >&2
    FAIL=1
    return 0
  fi
  TOUCHED_CODEX=1
  echo "codex: installed"
}

sync_opencode() {
  local opencode config
  opencode=$(find_bin opencode)
  if [ -z "$opencode" ]; then
    echo "opencode: skipped (CLI not installed)"
    return 0
  fi

  if opencode_installed "$opencode"; then
    echo "opencode: ok (ponytail)"
    return 0
  fi
  if opencode_configured; then
    echo "opencode: configured (restart OpenCode to load it)"
    return 0
  fi
  if [ "$CHECK_ONLY" -eq 1 ]; then
    echo "opencode: missing"
    return 0
  fi

  for config in "$HOME/.config/opencode/opencode.json" "$HOME/.config/opencode/opencode.jsonc"; do
    if [ -f "$config" ]; then
      cp -p "$config" "$config.bak.$(date +%s)"
    fi
  done

  echo "opencode: installing $OPENCODE_PACKAGE"
  if ! "$opencode" plugin add "$OPENCODE_PACKAGE"; then
    echo "opencode: plugin add failed" >&2
    FAIL=1
    return 0
  fi
  if ! opencode_installed "$opencode" && ! opencode_configured; then
    echo "opencode: install finished but plugin is not listed or configured" >&2
    FAIL=1
    return 0
  fi
  TOUCHED_OPENCODE=1
  echo "opencode: installed"
}

for agent in "${AGENTS[@]}"; do
  case "$agent" in
    claude) sync_claude ;;
    codex) sync_codex ;;
    opencode) sync_opencode ;;
  esac
done

if [ "$CHECK_ONLY" -eq 0 ] && { [ "$TOUCHED_CODEX" -eq 1 ] || [ "$TOUCHED_OPENCODE" -eq 1 ]; }; then
  echo
  echo "Next:"
  [ "$TOUCHED_CODEX" -eq 1 ] && echo "  codex: run it, open /hooks and trust the two ponytail hooks."
  [ "$TOUCHED_OPENCODE" -eq 1 ] && echo "  opencode: restart it so the plugin loads."
fi

exit "$FAIL"
