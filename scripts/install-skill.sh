#!/usr/bin/env bash
set -euo pipefail

SOURCE_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
SKILL_NAME="$(basename "${SOURCE_DIR}")"

CODEX_DIR="${HOME}/.codex/skills/${SKILL_NAME}"
OPENCODE_DIR="${HOME}/.config/opencode/skills/${SKILL_NAME}"
CLAUDE_DIR="${HOME}/.claude/skills/${SKILL_NAME}"

show_help() {
  cat <<EOF
Install ${SKILL_NAME} into personal skill directories.

Usage:
  install-skill.sh [codex] [opencode] [claude]

If no target is passed, installs to all targets:
  ${CODEX_DIR}
  ${OPENCODE_DIR}
  ${CLAUDE_DIR}
EOF
}

copy_skill() {
  local target_root="$1"
  mkdir -p "${target_root}"
  rm -rf "${target_root}"
  mkdir -p "$(dirname "${target_root}")"
  cp -R "${SOURCE_DIR}" "${target_root}"
  find "${target_root}" -type d -name '__pycache__' -prune -exec rm -rf {} +
  find "${target_root}" -type f -name '*.pyc' -delete
}

main() {
  local targets=("$@")
  if [[ ${#targets[@]} -eq 0 ]]; then
    targets=("codex" "opencode" "claude")
  fi

  for target in "${targets[@]}"; do
    case "${target}" in
      codex)
        copy_skill "${CODEX_DIR}"
        echo "Installed to ${CODEX_DIR}"
        ;;
      opencode)
        copy_skill "${OPENCODE_DIR}"
        echo "Installed to ${OPENCODE_DIR}"
        ;;
      claude)
        copy_skill "${CLAUDE_DIR}"
        echo "Installed to ${CLAUDE_DIR}"
        ;;
      help|-h|--help)
        show_help
        return 0
        ;;
      *)
        echo "Unknown install target: ${target}" >&2
        return 2
        ;;
    esac
  done
}

main "$@"
