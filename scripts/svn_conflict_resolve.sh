#!/usr/bin/env bash
set -euo pipefail

MODE="safe"
ACCEPT=""

show_usage() {
  cat <<'EOF'
Usage:
  svn_conflict_resolve.sh [--mode safe|auto|aggressive] [--accept mine-full|theirs-full|mine-conflict|theirs-conflict|working]

Modes:
  safe        Inspect conflicts only
  auto        Mark as resolved only when working file no longer contains conflict markers
  aggressive  Run svn resolve --accept <strategy> on each conflicted file
EOF
}

while [[ $# -gt 0 ]]; do
  case "$1" in
    --mode)
      MODE="${2:-}"
      shift 2
      ;;
    --accept)
      ACCEPT="${2:-}"
      shift 2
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

mapfile -t conflicts < <(svn status | awk '$1 == "C" { print $2 }')

if [[ ${#conflicts[@]} -eq 0 ]]; then
  echo "No SVN conflicts detected."
  exit 0
fi

echo "Conflicted files:"
printf '  %s\n' "${conflicts[@]}"

for file in "${conflicts[@]}"; do
  echo
  echo "== ${file} =="
  ls -1 "${file}".mine "${file}".r* 2>/dev/null || true
done

has_markers() {
  local target="$1"
  grep -Eq '^(<<<<<<<|=======|>>>>>>>)' "${target}" 2>/dev/null
}

case "${MODE}" in
  safe)
    echo
    echo "Inspection only. No files were changed."
    ;;
  auto)
    for file in "${conflicts[@]}"; do
      if has_markers "${file}"; then
        echo "Skipping ${file}: conflict markers still present."
        continue
      fi
      echo "Resolving ${file} with --accept working"
      svn resolve --accept working "${file}"
    done
    ;;
  aggressive)
    if [[ -z "${ACCEPT}" ]]; then
      echo "--accept is required for aggressive mode." >&2
      exit 2
    fi
    for file in "${conflicts[@]}"; do
      echo "Resolving ${file} with --accept ${ACCEPT}"
      svn resolve --accept "${ACCEPT}" "${file}"
    done
    ;;
  *)
    echo "Unsupported mode: ${MODE}" >&2
    exit 2
    ;;
esac

echo
echo "== svn status after conflict workflow =="
svn status
