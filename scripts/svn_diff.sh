#!/usr/bin/env bash
set -euo pipefail

if ! svn info >/dev/null 2>&1; then
  echo "Not an SVN working copy." >&2
  exit 2
fi

echo "== svn status =="
svn status "$@"

echo
echo "== svn diff --summarize =="
svn diff --summarize "$@" || true

echo
echo "== status summary =="
svn status "$@" | awk '
  BEGIN { added = modified = deleted = conflicted = unversioned = other = 0 }
  $1 == "A" { added++; next }
  $1 == "M" { modified++; next }
  $1 == "D" { deleted++; next }
  $1 == "C" { conflicted++; next }
  $1 == "?" { unversioned++; next }
  NF > 0 { other++; next }
  END {
    printf("A=%d M=%d D=%d C=%d ?=%d other=%d\n", added, modified, deleted, conflicted, unversioned, other)
  }
'

echo
echo "== svn diff =="
svn diff "$@"
