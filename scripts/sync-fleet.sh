#!/bin/bash
# sync-fleet - Sync agents, plugins, skills, MCP and projects across every
# machine in machines.txt.
#
# Usage:
#   sync-fleet.sh                    -> full sync (pulls clean repos, reports the rest)
#   sync-fleet.sh --check            -> report only, no installs/pulls/clones
#   sync-fleet.sh --install-agents   -> install missing agent CLIs first
#   sync-fleet.sh --non-interactive  -> same as default (no prompts by design)
#   sync-fleet.sh <machine...>       -> only these machines (match user@host substring)
#
# What it does per machine (in order):
#   1. workspace first: clone if missing, fast-forward pull if clean+behind.
#      Workspace carries the scripts/ sources, so it always goes first.
#   2. agents: with --install-agents, run workspace/scripts/install-agents.sh.
#   3. plugins: run workspace/scripts/sync-plugins.sh (Ponytail).
#   4. skills: run workspace/scripts/sync-skills.sh there
#      (local-win targets: copy skill dirs, never symlinks Windows can't resolve).
#   5. MCP: run workspace/scripts/sync-mcp-distribute.py there (add-only).
#   6. projects: clone missing (dev: all catalogue; deploy: listed only),
#      fast-forward pull clean+behind ones.
#
# Safety rules (same spirit as sync-repos.sh):
#   1. NEVER touches a repo with uncommitted changes - reports DIRTY, moves on.
#   2. Only `git pull --ff-only`. DIVERGED and AHEAD are reported, never pushed.
#   3. NEVER switches branches - acts on whatever is checked out.
#   4. Repos with no git origin are reported, never touched.
#   5. No prompts: clean fast-forwards proceed, everything else is reported
#      for you to decide (that is the point of this script).
#
# Portable paths: repo root is the parent of this script's dir.
# No absolute local paths anywhere else in this file.

set -u
export GIT_TERMINAL_PROMPT=0
SCRIPT_DIR="$(cd "$(dirname "$0")" && pwd)"
REPO_DIR="$(dirname "$SCRIPT_DIR")"
MACHINES_FILE="$REPO_DIR/machines.txt"
CATALOGUE_FILE="$REPO_DIR/catalogue.txt"

CHECK_ONLY=0
INSTALL_AGENTS=0
TARGETS=()
for arg in "$@"; do
  case "$arg" in
    --check) CHECK_ONLY=1 ;;
    --install-agents) INSTALL_AGENTS=1 ;;
    --non-interactive|--yes|-y) ;; # default behaviour already; accepted for parity
    -h|--help) sed -n '2,32p' "$0"; exit 0 ;;
    *) TARGETS+=("$arg") ;;
  esac
done

[ -f "$MACHINES_FILE" ] || { echo "Error: $MACHINES_FILE not found"; exit 1; }

# catalogue entries (owner/repo), comments/blank stripped
catalogue_repos() {
  [ -f "$CATALOGUE_FILE" ] || return 0
  while IFS= read -r line || [ -n "$line" ]; do
    line=$(printf '%s' "$line" | sed 's/#.*//; s/^[[:space:]]*//; s/[[:space:]]*$//')
    [ -z "$line" ] && continue
    printf '%s\n' "$line"
  done < "$CATALOGUE_FILE"
}
CATALOGUE=$(catalogue_repos)

# default branch per catalogue repo, probed once locally (hub has GitHub SSH).
# format: "repo:branch" lines. used for LAN-mirror refspecs and fresh clones.
DEFMAP=""
for _e in $CATALOGUE; do
  _r="${_e#*/}"
  _b=$(git ls-remote --symref "git@github.com:${_e}.git" HEAD 2>/dev/null | awk '/^ref:/{print $2}' | sed 's#^refs/heads/##' | head -1)
  [ -n "$_b" ] && DEFMAP="${DEFMAP}${_r}:${_b}
"
done

need_attention=()
note() { # note MACHINE REPO DETAIL -> final report list
  need_attention+=("$1 :: $2 :: $3")
}

# --- transport helpers -------------------------------------------------------
# rexec USERHOST CMD... -> run CMD on machine (ssh) or locally
rexec() {
  local uh="$1"; shift
  case "$uh" in
    # local transports run on this box (ssh would fail: no sshd on Windows side)
    perez@perez|marco@perez) bash -c "$*" ;;
    # NOTE: plain ssh (no -n): stdin-feeding callers use heredocs, and the
    # machines.txt loop below reads on fd 3 so ssh can never eat it.
    *) ssh -o BatchMode=yes -o ConnectTimeout=10 "$uh" "$@" ;;
  esac
}

reachable() {
  local uh="$1" transport="$2"
  case "$transport" in
    local) return 0 ;;
    local-win) [ -d "$3" ] && return 0 || return 1 ;;
    ssh) rexec "$uh" true </dev/null 2>/dev/null ;;
  esac
}

# remote home dir on a machine (for ~ expansion in roots)
remote_home() {
  local uh="$1" transport="$2"
  case "$transport" in
    local) printf '%s' "$HOME" ;;
    local-win) printf '%s' "$3" ;;
    ssh) rexec "$uh" 'printf %s "$HOME"' </dev/null 2>/dev/null ;;
  esac
}

# repo state on a machine: "DIRTY n" | "CLEAN behind ahead" | "NOGIT" | "NOORIGIN" | "MISSING"
# prints "<status> <branch> <dirty> <behind> <ahead>"
repo_state() {
  local uh="$1" dir="$2"
  rexec "$uh" "sh -s" <<EOF 2>/dev/null
d="$dir"
[ -d "\$d/.git" ] || { echo "MISSING - 0 0 0"; exit 0; }
branch=\$(git -C "\$d" rev-parse --abbrev-ref HEAD 2>/dev/null) || { echo "NOGIT - 0 0 0"; exit 0; }
git -C "\$d" fetch --prune >/dev/null 2>&1
dirty=\$(git -C "\$d" status --porcelain 2>/dev/null | wc -l)
if ! git -C "\$d" remote get-url origin >/dev/null 2>&1; then echo "NOORIGIN \$branch \$dirty 0 0"; exit 0; fi
behind=0; ahead=0
if git -C "\$d" rev-parse --abbrev-ref '@{u}' >/dev/null 2>&1; then
  behind=\$(git -C "\$d" rev-list --count HEAD..'@{u}' 2>/dev/null || echo 0)
  ahead=\$(git -C "\$d" rev-list --count '@{u}'..HEAD 2>/dev/null || echo 0)
fi
if [ "\$dirty" -gt 0 ]; then echo "DIRTY \$branch \$dirty \$behind \$ahead"; else echo "CLEAN \$branch \$dirty \$behind \$ahead"; fi
EOF
}

ff_pull() { # ff_pull USERHOST DIR -> 0 on success
  local uh="$1" dir="$2"
  if [ "$CHECK_ONLY" -eq 1 ]; then echo "    (would pull)"; return 0; fi
  local out rc
  out=$(rexec "$uh" git -C "$dir" pull --ff-only --quiet </dev/null 2>&1); rc=$?
  [ -n "$out" ] && printf '%s\n' "$out" | head -n 3
  return $rc
}

clone_repo() { # clone_repo USERHOST ROOT OWNER/REPO -> local dir name or "" on skip
  local uh="$1" root="$2" entry="$3"
  local reponame="${entry#*/}"
  local dest="$root/$reponame"
  if [ "$CHECK_ONLY" -eq 1 ]; then echo "    (would clone $entry -> $dest)"; printf '%s' "$dest"; return 0; fi
  _cb=$(printf '%s' "$DEFMAP" | sed -n "s|^${reponame}:\(.*\)$|\1|p" | head -1)
  local out rc
  out=$(rexec "$uh" git clone --quiet "git@github.com:$entry.git" "$dest" </dev/null 2>&1); rc=$?
  [ -n "$out" ] && printf '%s\n' "$out" | head -n 3
  if [ $rc -eq 0 ]; then
    if [ -n "$_cb" ]; then rexec "$uh" git -C "$dest" checkout -q "$_cb" </dev/null >/dev/null 2>&1 || true; fi
    printf '%s' "$dest"
  else
    echo "    CLONE FAILED: $entry (check deploy key on target)" >&2
    printf ''
    return 1
  fi
}

# local dir on a machine whose git origin matches OWNER/REPO (handles renamed dirs)
find_repo_dir() {
  local uh="$1" root="$2" entry="$3"
  rexec "$uh" "sh -s" <<EOF 2>/dev/null
for d in "$root"/*/; do
  [ -d "\$d/.git" ] || continue
  url=\$(git -C "\$d" config --get remote.origin.url 2>/dev/null) || continue
  url=\${url%.git}
  case "\$url" in *@github.com:*|*github.com/*) ;; *) continue ;; esac
  rn=\${url#*:}; rn=\${rn#*github.com/}
  if [ "\$rn" = "$entry" ]; then printf '%s' "\$d"; exit 0; fi
done
EOF
}

# --- per-repo sync (shared for workspace and projects) -----------------------
sync_repo_at() { # sync_repo_at USERHOST DIR LABEL -> updates counters
  local uh="$1" dir="$2" label="$3"
  local st branch dirty behind ahead
  read -r st branch dirty behind ahead <<<"$(repo_state "$uh" "$dir")"
  case "$st" in
    MISSING) echo "  [$label] MISSING ($dir)"; return 1 ;;
    NOGIT)   echo "  [$label] ERROR reading repo"; note "$uh" "$label" "unreadable"; return 1 ;;
    NOORIGIN) echo "  [$label] no origin remote - left alone (local-only?)"; note "$uh" "$label" "no origin remote"; return 1 ;;
  esac
  local flags=""
  [ "$dirty" -gt 0 ] && flags="$flags dirty($dirty)"
  [ "$behind" -gt 0 ] && flags="$flags behind($behind)"
  [ "$ahead" -gt 0 ] && flags="$flags ahead($ahead)"
  if [ "$dirty" -gt 0 ]; then
    echo "  [$label] DIRTY - you decide (left alone)$flags"
    note "$uh" "$label" "DIRTY$flags"
    return 1
  fi
  if [ "$behind" -gt 0 ] && [ "$ahead" -gt 0 ]; then
    echo "  [$label] DIVERGED (ahead $ahead, behind $behind) - you decide (left alone)"
    note "$uh" "$label" "DIVERGED ahead=$ahead behind=$behind"
    return 1
  fi
  if [ "$behind" -gt 0 ]; then
    if [ "$CHECK_ONLY" -eq 1 ]; then
      echo "  [$label] behind by $behind (would pull)$flags"
      return 0
    fi
    echo "  [$label] pulling ($behind commits)$flags"
    if ff_pull "$uh" "$dir"; then echo "  [$label] pulled"; else echo "  [$label] PULL FAILED"; note "$uh" "$label" "pull failed"; return 1; fi
    return 0
  fi
  if [ "$ahead" -gt 0 ]; then
    echo "  [$label] ahead by $ahead - NOT pushing (you decide)$flags"
    note "$uh" "$label" "AHEAD by $ahead (unpushed)"
    return 1
  fi
  echo "  [$label] up-to-date"
  return 0
}

# --- skills ------------------------------------------------------------------
sync_skills_remote() { # ssh machine: run its workspace copy of sync-skills.sh
  local uh="$1" ws="$2"
  echo "  [skills] syncing via workspace scripts..."
  if [ "$CHECK_ONLY" -eq 1 ]; then echo "    (would run $ws/scripts/sync-skills.sh)"; return 0; fi
  rexec "$uh" bash "$ws/scripts/sync-skills.sh" </dev/null 2>&1 | sed 's/^/    /' | head -n 15
}

sync_agents_remote() { # ssh machine: install/update agent CLIs
  local uh="$1" ws="$2"
  echo "  [agents] installing/updating via official installers..."
  if [ "$CHECK_ONLY" -eq 1 ]; then echo "    (would run $ws/scripts/install-agents.sh)"; return 0; fi
  rexec "$uh" bash "$ws/scripts/install-agents.sh" </dev/null 2>&1 | sed 's/^/    /' | head -n 30
}

sync_plugins_remote() { # ssh machine: install/refresh the Ponytail plugin
  local uh="$1" ws="$2"
  echo "  [plugins] syncing Ponytail..."
  if [ "$CHECK_ONLY" -eq 1 ]; then echo "    (would run $ws/scripts/sync-plugins.sh)"; return 0; fi
  rexec "$uh" bash "$ws/scripts/sync-plugins.sh" </dev/null 2>&1 | sed 's/^/    /' | head -n 20
}

sync_skills_win() { # local-win: copy (never symlink - Windows apps can't resolve WSL targets)
  local winroot="$1"
  local changed=0
  for agent in ".claude" ".codex"; do
    [ -d "$winroot/$agent" ] || continue
    mkdir -p "$winroot/$agent/skills"
    for skill in "$REPO_DIR"/skills/*/; do
      [ -d "$skill" ] || continue
      local name
      name=$(basename "$skill")
      [ "$name" = "synced" ] && continue
      [[ "$name" == .* ]] && continue
      if [ "$CHECK_ONLY" -eq 1 ]; then echo "    (would copy skill $name -> $agent/skills/)"; continue; fi
      if command -v rsync >/dev/null 2>&1; then
        rsync -a --exclude='.git' "$skill" "$winroot/$agent/skills/$name/" || echo "    copy FAILED: $name"
      else
        mkdir -p "$winroot/$agent/skills/$name" && cp -r "$skill." "$winroot/$agent/skills/$name/" || echo "    copy FAILED: $name"
      fi
      changed=$((changed+1))
    done
    if [ "$CHECK_ONLY" -eq 0 ]; then cp -f "$REPO_DIR/AGENTS.md" "$winroot/$agent/AGENTS.md" 2>/dev/null || true; fi
  done
  [ "$CHECK_ONLY" -eq 1 ] || echo "  [skills] copied $changed skill dirs (Windows copies, kept fresh by this script)"
}

sync_mcp_remote() {
  local uh="$1" ws="$2"
  if ! rexec "$uh" "ls ~/.claude.json ~/.config/opencode/opencode.jsonc ~/.codex/config.toml" </dev/null >/dev/null 2>&1; then
    echo "  [mcp] no agent configs on target - skipped (nothing to distribute into)"
    return 0
  fi
  echo "  [mcp] distributing (add-only)..."
  if [ "$CHECK_ONLY" -eq 1 ]; then echo "    (would run $ws/scripts/sync-mcp-distribute.py)"; return 0; fi
  rexec "$uh" python3 "$ws/scripts/sync-mcp-distribute.py" </dev/null 2>&1 | sed 's/^/    /' | head -n 15
}

sync_mcp_win() {
  local winroot="$1"
  echo "  [mcp] distributing into Windows profile (add-only)..."
  if [ "$CHECK_ONLY" -eq 1 ]; then echo "    (would run sync-mcp-distribute.py with HOME=$winroot)"; return 0; fi
  HOME="$winroot" python3 "$REPO_DIR/scripts/sync-mcp-distribute.py" 2>&1 | sed 's/^/    /' | head -n 15
}

# --- per-machine ---------------------------------------------------------------
sync_machine() {
  local uh="$1" role="$2" root="$3" transport="$4" repos="$5" via="$6"
  echo ""
  echo "=== $uh [$role] ==="

  if ! reachable "$uh" "$transport" "$root"; then
    echo "  UNREACHABLE - skipped (machine down or no key auth)"
    note "$uh" "-" "UNREACHABLE"
    return
  fi
  # resolve ~ in root via remote home
  local home
  home=$(remote_home "$uh" "$transport" "$root")
  root="${root/#\~/$home}"

  # 0. LAN redirect: pull github URLs through a peer when no GitHub key
  if [ -n "$via" ] && [ "$transport" = "ssh" ]; then
    local entries
    entries=$(printf '%s' "$CATALOGUE" | tr '\n' ' ')
    rexec "$uh" "sh -s" </dev/null <<LANEOF 2>/dev/null
for e in $entries; do repo=\${e#*/}; git config --global --get-all url."$via/\$repo".insteadOf 2>/dev/null | grep -qxF "git@github.com:\$e.git" || git config --global --add url."$via/\$repo".insteadOf "git@github.com:\$e.git" || echo "INSTEADOF FAILED: \$e";
done
LANEOF
  fi

  # 0b. LAN mirror: deploy boxes pull via $via. The via source's LOCAL
  # branches may be stale, so fetch the source's origin/<default> ref
  # directly (single refspec), and point the checked-out default branch
  # at that tracking ref (plain clone/checkout leaves it unresolvable).
  if [ -n "$via" ] && [ "$transport" = "ssh" ]; then
    _pairs=""
    while IFS= read -r _l <&4 || [ -n "$_l" ]; do
      _r="${_l%%:*}"; _b="${_l##*:}"
      [ -n "$_r" ] && [ -n "$_b" ] && _pairs="$_pairs $_r:$_b"
    done 4<<<"$DEFMAP"
    rexec "$uh" "sh -s" <<LANMIRROR 2>/dev/null
for _p in $_pairs; do
  _r=\${_p%%:*}; _b=\${_p##*:}
  for d in "$root"/*/; do
    [ -d "\$d/.git" ] || continue
    url=\$(git -C "\$d" config --get remote.origin.url 2>/dev/null) || continue
    case "\$url" in *github.com*) ;; *) continue ;; esac
    rn=\$(printf '%s' "\$url" | sed 's|.*github.com.||; s|\.git$||')
    [ "\$rn" = "\$_r" ] || [ "\$rn" = "m-rossini/\$_r" ] || [ "\$rn" = "OneGoodArea/\$_r" ] || continue
    want="+refs/remotes/origin/\$_b:refs/remotes/origin/\$_b"
    have=\$(git -C "\$d" config --get-all remote.origin.fetch 2>/dev/null | tr '\n' '|')
    if [ "\$have" != "\${want}|" ]; then
      git -C "\$d" config --unset-all remote.origin.fetch 2>/dev/null
      git -C "\$d" config --add remote.origin.fetch "\$want"
      echo "mirror-fetch: \$d tracks origin/\$_b via LAN"
    fi
    cur=\$(git -C "\$d" rev-parse --abbrev-ref HEAD 2>/dev/null)
    if [ "\$cur" = "\$_b" ] && ! git -C "\$d" rev-parse --verify '@{u}' >/dev/null 2>&1; then
      git -C "\$d" config branch."\$cur".remote origin
      git -C "\$d" config branch."\$cur".merge "refs/remotes/origin/\$_b"
      echo "mirror-upstream: \$d tracks origin/\$_b"
    fi
  done
LANMIRROR
  fi

  # 1. workspace first (carries skills/ + mcp/ sources)
  local ws="$root/workspace"
  local ws_state
  ws_state=$(repo_state "$uh" "$ws" | cut -d' ' -f1)
  if [ "$ws_state" = "MISSING" ]; then
    local ws_url
    ws_url=$(git -C "$REPO_DIR" remote get-url origin 2>/dev/null || echo "git@github.com:m-rossini/workspace.git")
    echo "  [workspace] missing - cloning from $ws_url"
    if [ "$CHECK_ONLY" -eq 1 ]; then echo "    (would clone)"; else
      ws_out=$(rexec "$uh" git clone --quiet "$ws_url" "$ws" </dev/null 2>&1); ws_rc=$?
      [ -n "$ws_out" ] && printf '%s\n' "$ws_out" | head -n 3
      if [ "$ws_rc" -eq 0 ]; then echo "  [workspace] cloned"; else echo "  [workspace] CLONE FAILED"; note "$uh" "workspace" "clone failed"; return; fi
    fi
  else
    sync_repo_at "$uh" "$ws" "workspace" || true
  fi

  # 2-5. agents, plugins, skills, mcp (workspace scripts are canonical)
  if [ "$transport" = "local-win" ]; then
    echo "  [agents/plugins] skipped (local-win target)"
    sync_skills_win "$root"
    sync_mcp_win "$root"
  else
    # remote workspace must exist now (cloned above or pre-existing)
    if [ "$(repo_state "$uh" "$ws" | cut -d' ' -f1)" != "MISSING" ]; then
      if [ "$INSTALL_AGENTS" -eq 1 ]; then
        sync_agents_remote "$uh" "$ws"
      fi
      sync_plugins_remote "$uh" "$ws"
      sync_skills_remote "$uh" "$ws"
      sync_mcp_remote "$uh" "$ws"
    else
      echo "  [agents/plugins/skills/mcp] skipped (no workspace)"
    fi
  fi

  # 4. projects (agent role: none). Always walk the catalogue; deploy
  # machines only touch workspace (done above) + their listed repos.
  if [ "$role" = "agent" ]; then
    echo "  [projects] agent role - repos not synced (skills+mcp only)"
    return
  fi
  while IFS= read -r entry <&4 || [ -n "$entry" ]; do
    [ -z "$entry" ] && continue
    local rname="${entry#*/}"
    [ "$rname" = "workspace" ] && continue
    if [ "$role" = "deploy" ]; then
      case ",$repos," in
        *",${rname},"*|*",${entry},"*) ;;
        *) continue ;;
      esac
    fi
    local dir
    dir=$(find_repo_dir "$uh" "$root" "$entry")
    if [ -z "$dir" ]; then
      echo "  [$rname] missing - cloning $entry"
      if [ "$CHECK_ONLY" -eq 0 ]; then
        clone_repo "$uh" "$root" "$entry" >/dev/null || note "$uh" "$rname" "clone failed"
      else
        echo "    (would clone $entry)"
      fi
      continue
    fi
    sync_repo_at "$uh" "$dir" "$rname" || true
  done 4<<<"$CATALOGUE"
  # deploy extras that are not in the catalogue (local-only repos): report state
  if [ "$role" = "deploy" ]; then
    IFS=',' read -ra extras <<<"$repos"
    for x in "${extras[@]}"; do
      x=$(printf '%s' "$x" | sed 's/^[[:space:]]*//; s/[[:space:]]*$//')
      [ -z "$x" ] && continue
      printf '%s' "$CATALOGUE" | grep -qxF "$x" && continue
      printf '%s' "$CATALOGUE" | grep -q "/$x\$" && continue
      # non-catalogue name: look for a dir of that name
      local st
      st=$(repo_state "$uh" "$root/$x" | cut -d' ' -f1-2)
      echo "  [$x] $st (local-only, not in catalogue - state reported only)"
      case "$st" in DIRTY*) note "$uh" "$x" "DIRTY (local-only)" ;; esac
    done
  fi
}

echo "Fleet sync from $REPO_DIR ..."
echo "(clean fast-forwards proceed; dirty/diverged/ahead/unreachable are reported for you to decide)"
[ "$CHECK_ONLY" -eq 1 ] && echo "CHECK MODE: no pulls, clones, copies or writes."

while IFS= read -r line <&3 || [ -n "$line" ]; do
  line=$(printf '%s' "$line" | sed 's/#.*//; s/^[[:space:]]*//; s/[[:space:]]*$//')
  [ -z "$line" ] && continue
  uh=$(printf '%s' "$line" | cut -d'|' -f1 | sed 's/^[[:space:]]*//; s/[[:space:]]*$//')
  role=$(printf '%s' "$line" | cut -d'|' -f2 | sed 's/^[[:space:]]*//; s/[[:space:]]*$//')
  root=$(printf '%s' "$line" | cut -d'|' -f3 | sed 's/^[[:space:]]*//; s/[[:space:]]*$//')
  transport=$(printf '%s' "$line" | cut -d'|' -f4 | sed 's/^[[:space:]]*//; s/[[:space:]]*$//')
  repos=$(printf '%s' "$line" | cut -d'|' -f5 | sed 's/^[[:space:]]*//; s/[[:space:]]*$//')
  via=$(printf '%s' "$line" | cut -d'|' -f6 | sed 's/^[[:space:]]*//; s/[[:space:]]*$//')
  if [ "${#TARGETS[@]}" -gt 0 ]; then
    skip=1
    for t in "${TARGETS[@]}"; do case "$uh" in *"$t"*) skip=0 ;; esac; done
    [ "$skip" -eq 1 ] && continue
  fi
  sync_machine "$uh" "$role" "$root" "$transport" "$repos" "$via"
done 3< "$MACHINES_FILE"

echo ""
echo "=== NEEDS YOUR DECISION (${#need_attention[@]}) ==="
if [ "${#need_attention[@]}" -eq 0 ]; then
  echo "nothing - fleet is clean."
else
  printf '  %s\n' "${need_attention[@]}"
fi
