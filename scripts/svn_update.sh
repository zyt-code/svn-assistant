#!/usr/bin/env bash
set -euo pipefail

if ! svn info >/dev/null 2>&1; then
  echo "Not an SVN working copy." >&2
  exit 2
fi

echo "== svn info =="
svn info | sed -n '1,12p'

echo
echo "== local status before update =="
svn status

echo
echo "== running svn update =="
svn update "$@"

echo
echo "== local status after update =="
svn status

conflicts="$(svn status | awk '$1 == "C" { print $2 }')"
if [[ -n "${conflicts}" ]]; then
  echo
  echo "Conflicts detected:"
  printf '%s\n' "${conflicts}"
  exit 3
fi
