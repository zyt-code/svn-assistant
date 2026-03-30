# Branch Strategy

SVN usually exposes branch intent through directory layout rather than local branch state.

## Path classification

- `*/trunk/*` or root checkout of `trunk`
  - Treat as production-adjacent.
  - Require extra review before commit.
- `*/branches/<name>/*`
  - Standard development path.
  - Normal workflow still applies: update, analyze, review, confirm.
- `*/tags/<name>/*`
  - Treat as read-only.
  - Do not edit or commit unless the user gives an explicit exception.

## Review expectations

- `trunk`: strongest review gate
- `branches`: normal review gate
- `tags`: block by default

## Multi-module repositories

- Flag shared modules, schemas, and build files as high impact even outside `trunk`.
- If the checkout root hides the path intent, use `svn info` URL output to infer whether it is a `trunk`, `branches`, or `tags` path.
