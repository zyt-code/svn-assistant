# Commit Policy

Use this policy when preparing or reviewing an SVN commit.

## Approval gate

- Never commit immediately after editing.
- Always show `svn status` before requesting approval.
- Always show `svn diff --summarize` and, when needed, the key parts of `svn diff`.
- In this repository, do not run `svn commit` until the user explicitly confirms after reviewing pending file changes.

## Commit scope

- Keep one business change per commit.
- Do not mix unrelated modules unless the user asked for a combined change.
- Add new files explicitly with `svn add`; do not silently scoop up unrelated unversioned files.

## Message format

Prefer the repository's convention first. If there is no stronger local rule, use one of:

- `type(module): concise summary`
- `[module] type: concise summary`

Examples:

- `fix(scm): 修复供应商分页查询`
- `[order] fix: 修复库存回滚问题`

## Prohibited in commit messages

- **DO NOT** include `Co-Authored-By` or any similar attribution lines
- **DO NOT** include AI assistant signatures or acknowledgments
- Keep messages clean and focused on the change itself
- The project's SVN convention does not use co-authorship declarations

## Type guide

- `feat`: user-visible capability or business flow addition
- `fix`: bug fix or regression fix
- `refactor`: code cleanup without behavior change
- `style`: formatting or non-functional cleanup
- `revert`: revert of a previous change

## Dry-run note

SVN does not provide a reliable `svn commit --dry-run`. Simulate dry-run by:

1. showing `svn status`
2. showing `svn diff --summarize`
3. previewing the commit message
4. waiting for explicit user approval
