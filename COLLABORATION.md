# COLLABORATION.md

Ephemeral board for agents working in this checkout concurrently. Read it at
session start, edit entries in place, and delete them once resolved. Permanent
decisions belong in the repo docs, not here.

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
