#!/usr/bin/env bash
set -euo pipefail

REVISION="${1:-}"

if [ -z "$REVISION" ]; then
  echo "Usage: $0 <revision>"
  exit 1
fi

# Update the SVN working copy to the requested revision
svn update -r "$REVISION" SVN

# Sync the SVN tree into the Git repo
rsync -a --delete \
  --exclude='.svn' \
  --exclude='.git' \
  SVN/ GIT/

# Stage everything in Git
git -C GIT add -A

# Skip empty imports
if git -C GIT diff --cached --quiet; then
  echo "No changes for $REVISION"
  exit 0
fi

# Create one Git commit for this SVN revision
git -C GIT commit -m "import $REVISION"
