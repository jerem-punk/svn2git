#!/usr/bin/env bash
set -euo pipefail

REVISION="${1:-}"

if [ -z "$REVISION" ]; then
  echo "Usage: $0 <revision>"
  exit 1
fi

# Update SVN working copy
svn update -r "$REVISION" SVN

# Sync into Git repo
rsync -a --delete \
  --exclude='.svn' \
  --exclude='.git' \
  SVN/ GIT/

# Stage changes
git -C GIT add -A

# Skip if nothing changed
if git -C GIT diff --cached --quiet; then
  echo "No changes for $REVISION"
  exit 0
fi

# Get SVN log entry as XML
XML="$(svn log --xml -r "$REVISION" SVN)"

# Parse the XML log with fxp and extract the message and author with jq.
MESSAGE="$(printf '%s\n' "$XML" \
  | fxp x2j \
  | jq -r '.log.logentry.msg // ""'
)"

AUTHOR_NAME="$(printf '%s\n' "$XML" \
  | fxp x2j \
  | jq -r '.log.logentry.author // ""'
)"

# Fallback if empty
if [ -z "$MESSAGE" ]; then
  MESSAGE="(no message)"
fi

if [ -z "$AUTHOR_NAME" ]; then
  AUTHOR_NAME="svn"
fi

AUTHOR_EMAIL="${AUTHOR_NAME// /_}@svn.local"

# Commit in Git
git -C GIT commit \
  --author "$AUTHOR_NAME <$AUTHOR_EMAIL>" \
  -m "$REVISION - $MESSAGE"
