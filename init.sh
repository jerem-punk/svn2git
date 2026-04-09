#!/usr/bin/env bash
set -euo pipefail

SVN_REPO_URL="${1:-}"

if [ -z "$SVN_REPO_URL" ]; then
  echo "Usage: $0 <svn-repo-url>"
  exit 1
fi

# Get the full revision list, oldest first, and save it in revisions.txt
svn log -q "$SVN_REPO_URL" \
  | grep '^r' \
  | sed -E 's/^(r[0-9]+).*/\1/' \
  | tac \
  > revisions.txt

# Read the oldest revision (first line of revisions.txt)
FIRST_REVISION="$(head -n 1 revisions.txt)"

if [ -z "$FIRST_REVISION" ]; then
  echo "Could not determine the first revision"
  exit 1
fi

# Create the Git repository
mkdir -p GIT
git -C GIT init

# Checkout the oldest SVN revision into SVN
svn checkout -r "$FIRST_REVISION" "$SVN_REPO_URL" SVN

