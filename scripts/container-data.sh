#!/bin/bash
# container-data - audit and reclaim Docker/Podman disk usage, per
# docs/container-data.md (the policy file this tool enforces).
#
# Only commands that were run and verified on the WSL host (Dec 2026):
# audit and prune reclaimed ~99 GB (68 images/cache + 31 anonymous volumes).
#
# Usage:
#   container-data.sh audit            -> sizes: images/containers/volumes/cache,
#                                         named vs anonymous volumes, df vs du gap
#   container-data.sh volumes          -> list named volumes (grep-able audit)
#   container-data.sh prune-images      -> docker system prune -a -f
#                                         (unused images, build cache, stopped
#                                          containers; NO volumes touched)
#   container-data.sh prune-volumes     -> docker volume prune -f
#                                         (anonymous volumes ONLY; named are
#                                          kept — Docker >= 23 default)
#
# Runtime: uses docker if present, else podman. prune-volumes is Docker-only
# (podman has no anonymous-only prune; it does not create anonymous volumes
# by default either).
set -euo pipefail

RT="docker"
command -v docker >/dev/null 2>&1 || RT="podman"

case "${1:-audit}" in
  audit)
    echo "== $RT system df =="
    "$RT" system df 2>/dev/null || true
    echo
    echo "== volumes =="
    total=$("$RT" volume ls -q | wc -l)
    anon=$("$RT" volume ls -q | grep -cE '^[0-9a-f]{64}$' || true)
    echo "total: $total  anonymous: $anon  named: $((total - anon))"
    echo
    echo "== disk (df vs du root gap = deleted-open or root-only files) =="
    df -h / | tail -1
    if command -v sudo >/dev/null 2>&1 && sudo -n true 2>/dev/null; then
      sudo du -xh --max-depth=1 / 2>/dev/null | sort -rh | head -5
    else
      echo "(run 'sudo du -xh --max-depth=1 / | sort -rh | head' for root-only dirs)"
    fi
    ;;
  volumes)
    "$RT" volume ls -q | grep -vE '^[0-9a-f]{64}$' || echo "(no named volumes)"
    ;;
  prune-images)
    exec "$RT" system prune -a -f
    ;;
  prune-volumes)
    [ "$RT" = "docker" ] || { echo "prune-volumes is Docker-only" >&2; exit 1; }
    exec "$RT" volume prune -f
    ;;
  *)
    sed -n '2,16p' "$0" >&2
    exit 1
    ;;
esac
