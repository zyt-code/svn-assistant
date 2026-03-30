---
name: svn-assistant
description: Personal SVN and Subversion assistant for daily CLI work. Auto-use this skill when the task mentions SVN, Subversion, `svn status`, `svn info`, `svn update`, `svn diff`, `svn log`, `svn add`, `svn revert`, `svn resolve`, `svn commit`, working copy state, trunk, branches, tags, merge conflicts, commit planning, changelog generation, or guarded centralized-version-control workflows.
---

# SVN Assistant

Use this skill when the user asks for SVN operations, SVN automation, or a reusable SVN workflow.

This skill treats SVN as a high-risk centralized workflow. It is not a blind command runner. It is a guarded process with explicit checkpoints.

## Trigger cues

Prefer loading this skill automatically when the user mentions any of these terms or intents:

- `svn`
- `subversion`
- `working copy`
- `trunk`
- `branches`
- `tags`
- `svn status`
- `svn update`
- `svn diff`
- `svn log`
- `svn add`
- `svn revert`
- `svn resolve`
- `svn commit`
- conflict resolution
- commit message generation for SVN
- centralized version control workflow

If the request is clearly about SVN, use this skill even when the user does not explicitly mention `$svn-assistant`.

## Preferred entrypoint

For day-to-day work, use [`scripts/svn_assistant.sh`](./scripts/svn_assistant.sh) first and treat the other scripts as helpers behind it.

Always run `--help` before using a subcommand you have not used in this session.

Common entrypoints:

```bash
scripts/svn_assistant.sh check
scripts/svn_assistant.sh update
scripts/svn_assistant.sh analyze
scripts/svn_assistant.sh plan
scripts/svn_assistant.sh commit-preview --message "fix(scm): 修复供应商分页查询"
scripts/svn_assistant.sh conflicts --mode safe
scripts/svn_assistant.sh log --limit 10
```

## Default stance

- Assume the working copy may be on `trunk` unless proven otherwise.
- Prefer analysis and planning over direct writes.
- Never run `svn commit` until the user has explicitly approved the pending changes.
- Before any commit, always show `svn status` and `svn diff` or `svn diff --summarize`.
- Always run `svn update` before a commit attempt unless the user explicitly asks not to.
- Stop on conflicts. Do not hide `.mine` or `.r*` artifacts from the user.

## Workflow

Follow this pipeline:

1. `CHECK`
   - Run `svn info` to verify this is a working copy.
   - Run `svn status` to inspect local changes and unresolved conflicts.
   - Identify whether the path is under `trunk`, `branches`, or `tags`.
2. `UPDATE`
   - Run [`scripts/svn_update.sh`](./scripts/svn_update.sh) or `svn update`.
   - If conflicts appear, stop and switch to conflict handling.
3. `ANALYZE`
   - Run [`scripts/svn_assistant.sh`](./scripts/svn_assistant.sh) `analyze` or [`scripts/svn_diff.sh`](./scripts/svn_diff.sh) to summarize `A/M/D/C/?`.
   - Flag risky paths such as payments, shared libraries, schema files, and build files.
4. `PLAN`
   - Produce a short commit plan:
     - changed files
     - intended commit scope
     - risks
     - required review or tests
   - Propose a commit message using [`templates/commit-msg.tpl`](./templates/commit-msg.tpl).
5. `EXECUTE`
   - `svn add` is allowed after explaining why each new file is needed.
   - `svn commit` is forbidden until the user explicitly confirms.
   - Use [`scripts/svn_assistant.sh`](./scripts/svn_assistant.sh) `commit-preview` or [`scripts/svn_commit.sh`](./scripts/svn_commit.sh) for the final guard.
6. `REVIEW`
   - Summarize the diff, tests run, unresolved risks, and the resulting revision if a commit happened.

## Conflict handling

If `svn status` shows `C`, load [`rules/conflict-policy.md`](./rules/conflict-policy.md) and use [`scripts/svn_conflict_resolve.sh`](./scripts/svn_conflict_resolve.sh).

- `safe`: inspect only, no writes
- `auto`: only mark a file resolved when conflict markers are already gone from the working file
- `aggressive`: requires an explicit `--accept` strategy and should be treated as dangerous

Do not claim an automatic merge succeeded unless you verified the file content and `svn status`.

## Commit policy

Load [`rules/commit-policy.md`](./rules/commit-policy.md) when preparing a commit. Key rules:

- Prefer `type(module): summary` or `[module] type: summary`, depending on repository convention.
- Do not mix unrelated modules in one commit unless the user asked for it.
- On repositories with `trunk/branches/tags`, treat `trunk` commits as high risk.
- SVN has no reliable `commit --dry-run`; emulate dry-run by showing plan, status, and diff summary before asking for approval.
- **DO NOT** include `Co-Authored-By` or AI assistant signatures in commit messages.

## Branch and path policy

Load [`rules/branch-strategy.md`](./rules/branch-strategy.md) when the current path matters.

- `trunk`: highest caution
- `branches/*`: normal development path
- `tags/*`: read-only unless the user gives a very strong reason

## Bundled resources

- [`scripts/svn_assistant.sh`](./scripts/svn_assistant.sh): personal CLI entrypoint for daily SVN work
- [`scripts/svn_update.sh`](./scripts/svn_update.sh): guarded update wrapper
- [`scripts/svn_diff.sh`](./scripts/svn_diff.sh): status and diff summary helper
- [`scripts/svn_commit.sh`](./scripts/svn_commit.sh): final commit gate
- [`scripts/svn_conflict_resolve.sh`](./scripts/svn_conflict_resolve.sh): conflict inspection and guarded resolve helper
- [`scripts/svn_log_parse.py`](./scripts/svn_log_parse.py): convert `svn log --xml` into a lightweight changelog summary
- [`scripts/install-skill.sh`](./scripts/install-skill.sh): install this skill into Codex, OpenCode, and Claude skill directories
- [`rules/commit-policy.md`](./rules/commit-policy.md): commit message and approval policy
- [`rules/branch-strategy.md`](./rules/branch-strategy.md): `trunk/branches/tags` handling
- [`rules/conflict-policy.md`](./rules/conflict-policy.md): safe conflict resolution rules
- [`references/cli-usage.md`](./references/cli-usage.md): CLI subcommand guide and examples
- [`templates/commit-msg.tpl`](./templates/commit-msg.tpl): commit message template
- [`templates/changelog.tpl`](./templates/changelog.tpl): changelog template

## Output contract

When this skill is used, structure the response as:

### Plan

- What will be checked or changed

### Commands

- Commands already run
- Commands proposed next

### Risks

- Branch/path risk
- Conflict risk
- Review or test gaps
