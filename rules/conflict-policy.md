# Conflict Policy

Use this policy when `svn status` reports `C`.

## Defaults

- Stop normal execution.
- Inspect every conflicted file and its `.mine` / `.rOLD` / `.rNEW` artifacts.
- Show the user the affected files before making any resolution choice.

## Modes

### `safe`

- Read-only inspection.
- Report conflicted files, likely causes, and the next manual steps.
- Default mode for high-risk paths or binary files.

### `auto`

- Only for text files already edited by a human or another tool.
- Accept `working` only when conflict markers are gone and the file content has been checked.
- Re-run `svn status` after each resolve.

### `aggressive`

- Dangerous mode.
- Requires an explicit `--accept` strategy such as `mine-full` or `theirs-full`.
- Only use when the user understands overwrite risk.

## Hard stops

- Do not auto-resolve binary conflicts.
- Do not delete `.mine` or `.r*` files manually before `svn resolve`.
- Do not commit with unresolved conflicts.
