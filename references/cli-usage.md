# CLI Usage

Use `scripts/svn_assistant.sh` as the first choice for routine work.

## Commands

- `check`
  - show `svn info`, working-copy classification, and `svn status`
- `update`
  - run guarded `svn update` and stop on conflicts
- `analyze`
  - show `svn status`, `svn diff --summarize`, and full `svn diff`
- `plan`
  - print a commit plan with path kind, module guess, type guess, changed files, and risks
- `commit-preview`
  - preview a guarded commit command without executing it
- `commit-run`
  - execute commit only when `SVN_EXPLICIT_CONFIRM=YES` is set
- `conflicts`
  - inspect or resolve SVN conflicts
- `log`
  - parse `svn log --xml` output into a short changelog summary

## Usage notes

- Prefer `plan` before every commit request.
- Prefer `commit-preview` before every `commit-run`.
- Treat `commit-run` as dangerous and require explicit user confirmation in agent workflows.
- On `trunk`, always summarize risk before asking for approval.

## Examples

```bash
scripts/svn_assistant.sh plan
scripts/svn_assistant.sh commit-preview --message "fix(common): 修复日期解析异常"
SVN_EXPLICIT_CONFIRM=YES scripts/svn_assistant.sh commit-run --message "fix(common): 修复日期解析异常"
scripts/svn_assistant.sh conflicts --mode auto
scripts/svn_assistant.sh log --limit 20
```
