#!/usr/bin/env bash
set -euo pipefail

show_usage() {
  cat <<'EOF'
Usage:
  svn_commit.sh -m "type(module): summary" [--execute]
  svn_commit.sh -F commit-message.txt [--execute]

Behavior:
  - Always prints svn status and svn diff --summarize first
  - Refuses to commit if conflicts exist
  - Defaults to plan-only mode
  - Requires SVN_EXPLICIT_CONFIRM=YES together with --execute
EOF
}

message=""
message_file=""
execute="false"

while [[ $# -gt 0 ]]; do
  case "$1" in
    -m|--message)
      message="${2:-}"
      shift 2
      ;;
    -F|--file)
      message_file="${2:-}"
      shift 2
      ;;
    --execute)
      execute="true"
      shift
      ;;
    -h|--help)
      show_usage
      exit 0
      ;;
    *)
      echo "Unknown argument: $1" >&2
      show_usage >&2
      exit 2
      ;;
  esac
done

if ! svn info >/dev/null 2>&1; then
  echo "Not an SVN working copy." >&2
  exit 2
fi

if [[ -z "${message}" && -z "${message_file}" ]]; then
  echo "Commit message is required." >&2
  exit 2
fi

status_output="$(svn status)"

if [[ -z "${status_output}" ]]; then
  echo "Working copy is clean. Nothing to commit."
  exit 0
fi

if printf '%s\n' "${status_output}" | awk '$1 == "C" { found = 1 } END { exit(found ? 0 : 1) }'; then
  echo "Refusing to commit with unresolved conflicts." >&2
  printf '%s\n' "${status_output}"
  exit 3
fi

echo "== svn status =="
printf '%s\n' "${status_output}"

echo
echo "== svn diff --summarize =="
svn diff --summarize

echo
echo "== commit message preview =="
if [[ -n "${message_file}" ]]; then
  cat "${message_file}"
else
  printf '%s\n' "${message}"
fi

echo
echo "SVN has no true commit dry-run. This script defaults to plan-only mode."

if [[ "${execute}" != "true" ]]; then
  echo "Planned command:"
  if [[ -n "${message_file}" ]]; then
    echo "  svn commit -F ${message_file}"
  else
    echo "  svn commit -m \"${message}\""
  fi
  exit 0
fi

if [[ "${SVN_EXPLICIT_CONFIRM:-}" != "YES" ]]; then
  echo "Set SVN_EXPLICIT_CONFIRM=YES to execute the commit." >&2
  exit 4
fi

if [[ -n "${message_file}" ]]; then
  svn commit -F "${message_file}"
else
  svn commit -m "${message}"
fi
