---
name: checkpoint
description: Save, list, rename, or close local agent session checkpoints when the user invokes checkpoint.
---

# Session checkpoint

Use the workspace hub's `checkpoint` executable. Resolve the hub from this skill's real path: the skill is in `skills/checkpoint` under the hub. Run the command from the hub so its local checkpoint file is used.

- `save` or `take`: run `./checkpoint take`.
- `list`: run `./checkpoint list` and show the entries.
- `rename <name>`: run `./checkpoint rename` with the name as one argument.
- `close`: run `./checkpoint close`.
- No argument: list the supported operations.

Rename and close apply only to the current session. Never substitute a different session ID or guess one. Report errors and unavailable session identification plainly. Do not delete sessions or their histories.
