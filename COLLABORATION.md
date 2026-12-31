# COLLABORATION.md — workspace hub agent board

Ephemeral bulletin board for agents working in this repo concurrently.
Delete entries once resolved. Keep it short.

## Roster (who is where)

| agent | where | doing |
|---|---|---|
| opencode (perez) | main checkout `/home/perez/projetos/workspace` | k8s fleet: manifests in `clusters/k8s-fleet/`, Argo CD |
| codex (guardian) | main checkout | reviews |
| opencode (tiny-world docs) | `.worktrees/tiny-world-multiplayer-02..07` | Tiny World KB/multiplayer docs |

## Hazards

- **Shared checkout:** several agents use the same working tree. `HEAD` can
  move under you mid-task (observed 2026-12-31: commits landed on a stray
  branch and a `push origin main` became a no-op). For hub changes either use
  a worktree or a branch + PR; never assume you are on `main`.
- **Sibling repos are also shared** (`OneGoodArea`, `tiny-world`, ...): check
  `git status` in each before committing.
- Long-running `kubectl`/registry work touches the live cluster, not just the
  repo: coordinate before redeploying shared apps.

## Active work

- k8s fleet (opencode-perez): apps in Argo CD per project via ApplicationSet
  (`clusters/appset.yaml`); all 7 apps Synced/Healthy; NodePort access only
  (no Ingress); external-link annotations on Services.
- tiny-world docs (other agent): worktrees 02-07, do not edit those KB files
  from the main checkout without checking `git status`.

## Requests / answers

- (none)
