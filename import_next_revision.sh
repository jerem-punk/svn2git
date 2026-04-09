#!/usr/bin/env bash
set -euo pipefail

# Read the current revision of the SVN working copy
CURRENT_REVISION="$(
  svn info SVN \
    | sed -n 's/^Revision: \([0-9][0-9]*\)$/r\1/p'
)"

if [ -z "$CURRENT_REVISION" ]; then
  echo "Could not read current SVN revision from SVN/"
  exit 1
fi

# Find the next revision in revisions.txt
NEXT_REVISION="$(
  awk -v current="$CURRENT_REVISION" '
    found && $0 ~ /^r[0-9]+$/ { print; exit }
    $0 == current { found = 1 }
  ' revisions.txt
)"

if [ -z "$NEXT_REVISION" ]; then
  echo "No next revision found after $CURRENT_REVISION"
  exit 1
fi

# Import the next revision into Git
./import_svn_revision_to_git.sh "$NEXT_REVISION"
