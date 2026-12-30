#!/bin/bash
# kube-apps - show the apps this hub deploys and where their pods run.
#
# Lists every app under clusters/k8s-fleet/apps/ with its access ports from
# ports.yaml, then prints the live pod layout of the cluster.
#
# Usage:
#   scripts/kube-apps.sh            -> apps + kubectl get pods -A -o wide
#   scripts/kube-apps.sh --apps     -> apps only
#   scripts/kube-apps.sh --pods     -> pods only
set -euo pipefail

ROOT="$(cd "$(dirname "$0")/.." && pwd)"
APPS="$ROOT/clusters/k8s-fleet/apps"

show_apps() {
  echo "== hub apps ($APPS) =="
  printf '  %-22s %s\n' "registry" "http://192.168.1.114:5000 (infrastructure)"
  if [ -d "$APPS" ]; then
    for d in "$APPS"/*/; do
      [ -d "$d" ] || continue
      printf '  %-22s %s\n' "$(basename "$d")" "$(ls "$d" | tr '\n' ' ')"
    done
  fi
  echo
  echo "== access ports (ports.yaml, k8s-fleet) =="
  awk '/^  k8s-fleet:/{f=1;next} f&&/^  [a-z]/{f=0} f&&/: /{gsub(/^ +/,""); print "  "$0}' "$ROOT/ports.yaml" 2>/dev/null || true
}

show_pods() {
  echo "== kubectl get pods -A -o wide =="
  kubectl get pods -A -o wide
}

case "${1:-}" in
  --apps) show_apps ;;
  --pods) show_pods ;;
  "")     show_apps; echo; show_pods ;;
  *)      sed -n '2,11p' "$0" >&2; exit 1 ;;
esac
