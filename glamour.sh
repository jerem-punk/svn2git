#!/usr/bin/env bash
set -euo pipefail

CURRENT_REVISION="$({
  svn info SVN \
    | sed -n 's/^Revision: \([0-9][0-9]*\)$/r\1/p'
})"

if [ -z "$CURRENT_REVISION" ]; then
  echo "Could not read current SVN revision from SVN/"
  exit 1
fi

NEXT_REVISION="$({
  awk -v current="$CURRENT_REVISION" '
    found && $0 ~ /^r[0-9]+$/ { print; exit }
    $0 == current { found = 1 }
  ' revisions.txt
})"

if [ -z "$NEXT_REVISION" ]; then
  echo "No next revision found after $CURRENT_REVISION"
  exit 1
fi

REVISION_INDEX="$(awk -v target="$NEXT_REVISION" '$0 == target { print NR; exit }' revisions.txt)"
REVISION_TOTAL="$(wc -l < revisions.txt | tr -d ' ')"

gum spin --title="Updating to revision $NEXT_REVISION [$REVISION_INDEX/$REVISION_TOTAL]" -- ./import_svn_revision_to_git.sh "$NEXT_REVISION"

LAST_AUTHOR="$(git -C GIT log -1 --pretty=format:%an)"
LAST_DATE="$(git -C GIT log -1 --pretty=format:%aI)"
LAST_MESSAGE="$(git -C GIT log -1 --pretty=format:%s)"

printf '%s %s %s\n' \
  "$(gum style --foreground 12 "$LAST_AUTHOR")" \
  "$(gum style --foreground 10 "$LAST_DATE")" \
  "$(gum style --foreground 8 "$LAST_MESSAGE")"
