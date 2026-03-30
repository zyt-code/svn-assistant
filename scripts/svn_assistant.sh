#!/usr/bin/env bash
set -euo pipefail

BASE_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
SCRIPTS_DIR="${BASE_DIR}/scripts"

show_help() {
  cat <<'EOF'
svn-assistant: guarded SVN helper for daily CLI workflows

Usage:
  svn_assistant.sh <command> [options]

Commands:
  help
  check
  update [svn-update-args...]
  analyze [svn-diff-args...]
  plan
  commit-preview --message "type(module): summary"
  commit-preview --file commit-message.txt
  commit-run --message "type(module): summary"
  conflicts [--mode safe|auto|aggressive] [--accept STRATEGY]
  log [--limit N] [--xml FILE]

Examples:
  svn_assistant.sh check
  svn_assistant.sh update
  svn_assistant.sh analyze
  svn_assistant.sh plan
  svn_assistant.sh commit-preview --message "fix(scm): 修复供应商分页查询"
  SVN_EXPLICIT_CONFIRM=YES svn_assistant.sh commit-run --message "fix(scm): 修复供应商分页查询"
  svn_assistant.sh conflicts --mode safe
  svn_assistant.sh log --limit 10
EOF
}

require_svn_wc() {
  if ! svn info >/dev/null 2>&1; then
    echo "Not an SVN working copy." >&2
    exit 2
  fi
}

svn_url() {
  svn info 2>/dev/null | awk -F': ' '$1 == "URL" { print $2; exit }'
}

path_kind() {
  local url
  url="$(svn_url)"
  case "${url}" in
    */trunk|*/trunk/*)
      echo "trunk"
      ;;
    */branches/*)
      echo "branch"
      ;;
    */tags/*)
      echo "tag"
      ;;
    *)
      echo "unknown"
      ;;
  esac
}

status_lines() {
  svn status | awk 'NF > 0'
}

infer_module() {
  local first_path
  first_path="$(status_lines | awk '{print $NF}' | head -n 1)"
  if [[ -z "${first_path}" ]]; then
    echo "unknown"
    return
  fi
  case "${first_path}" in
    */*)
      echo "${first_path%%/*}"
      ;;
    *)
      echo "root"
      ;;
  esac
}

infer_type() {
  local status
  status="$(status_lines || true)"
  if [[ -z "${status}" ]]; then
    echo "chore"
    return
  fi
  if printf '%s\n' "${status}" | awk '$1 == "A" { found = 1 } END { exit(found ? 0 : 1) }'; then
    echo "feat"
    return
  fi
  if printf '%s\n' "${status}" | awk '$1 == "D" { found = 1 } END { exit(found ? 0 : 1) }'; then
    echo "refactor"
    return
  fi
  echo "fix"
}

print_check() {
  require_svn_wc
  local url kind
  url="$(svn_url)"
  kind="$(path_kind)"

  echo "== svn info =="
  svn info | sed -n '1,12p'
  echo
  echo "== classification =="
  echo "URL: ${url}"
  echo "Path kind: ${kind}"
  echo
  echo "== svn status =="
  svn status
}

print_plan() {
  require_svn_wc
  local kind module type
  local changed
  kind="$(path_kind)"
  module="$(infer_module)"
  type="$(infer_type)"
  changed="$(status_lines || true)"

  echo "## Commit Plan"
  echo
  echo "- Path kind: ${kind}"
  echo "- Module guess: ${module}"
  echo "- Type guess: ${type}"
  echo "- Changed files:"
  if [[ -z "${changed}" ]]; then
    echo "  - none"
  else
    printf '%s\n' "${changed}" | awk '{printf("  - %s %s\n", $1, $NF)}'
  fi
  echo "- Risks:"
  case "${kind}" in
    trunk)
      echo "  - Direct trunk change. Strong review required."
      ;;
    tag)
      echo "  - Tags should be treated as read-only."
      ;;
    *)
      echo "  - Check for shared modules, schema changes, and build files."
      ;;
  esac
  echo "- Suggested commit message:"
  echo "  - ${type}(${module}): <summary>"
}

run_log() {
  local limit=20
  local xml_file=""

  while [[ $# -gt 0 ]]; do
    case "$1" in
      --limit)
        limit="${2:-}"
        shift 2
        ;;
      --xml)
        xml_file="${2:-}"
        shift 2
        ;;
      *)
        echo "Unknown log argument: $1" >&2
        exit 2
        ;;
    esac
  done

  if [[ -n "${xml_file}" ]]; then
    python3 "${SCRIPTS_DIR}/svn_log_parse.py" --input "${xml_file}" --limit "${limit}"
    return
  fi

  require_svn_wc
  svn log --xml -l "${limit}" | python3 "${SCRIPTS_DIR}/svn_log_parse.py" --limit "${limit}"
}

main() {
  local cmd="${1:-help}"
  if [[ $# -gt 0 ]]; then
    shift
  fi

  case "${cmd}" in
    help|-h|--help)
      show_help
      ;;
    check)
      print_check
      ;;
    update)
      "${SCRIPTS_DIR}/svn_update.sh" "$@"
      ;;
    analyze)
      "${SCRIPTS_DIR}/svn_diff.sh" "$@"
      ;;
    plan)
      print_plan
      ;;
    commit-preview)
      "${SCRIPTS_DIR}/svn_commit.sh" "$@"
      ;;
    commit-run)
      "${SCRIPTS_DIR}/svn_commit.sh" "$@" --execute
      ;;
    conflicts)
      "${SCRIPTS_DIR}/svn_conflict_resolve.sh" "$@"
      ;;
    log)
      run_log "$@"
      ;;
    *)
      echo "Unknown command: ${cmd}" >&2
      show_help >&2
      exit 2
      ;;
  esac
}

main "$@"
