---
name: worktree-selection
description: Use when deciding between a worktree or a branch for isolated development — covers worktree location, the decision process, and the mandatory confirmation protocol
---

# Git Worktree Selection Guide

To keep work isolated and prevent context-switching friction, evaluate change scope and parallelism.

## Worktree Location

Worktrees go in `.worktrees/<scope>-<short-description>` under the repo root (e.g. `.worktrees/AR-644-verify-email-proxy`). Ensure `.worktrees` is in `.gitignore`.

## Decision Process

- Mostly suggest worktrees, unless it is a really small change (around 10 lines in no more than 3 files total) — then ask whether they want a worktree or a plain branch.
- Check `git branch --show-current` BEFORE editing any file. If it reports the default branch, stop and set up isolation first — small changes still get a dedicated branch; the default branch is never an option.
- Worktrees MUST be internal to the project (under its root), never scattered elsewhere.

## Mandatory Protocol

**Always ask the user for confirmation before creating a worktree or branch. Never edit files while on the default branch:**

> *"This change involves [large scope / parallel task]. Would you like me to set up a Git worktree at `.worktrees/<scope>-<desc>` or use a standard branch?"*
