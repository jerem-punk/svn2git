# svn2git

Minimal prototype for converting SVN history into Git.

The project does not try to analyze the business content of the imported repository. Its role is to orchestrate a simple sequence:

1. collect the full list of SVN revisions into `revisions.txt`
2. initialize an SVN working copy and a local Git repository
3. replay each SVN revision into Git by copying the tree
4. create one Git commit per SVN revision with the SVN commit message

## Useful Files

- `init.sh` initializes the process from an SVN repository URL
- `import_next_revision.sh` computes the next revision to import
- `import_svn_revision_to_git.sh` imports a given revision into Git

The `SVN/` and `GIT/` directories are locally generated working artifacts. They serve as the input and output of the conversion, but their content is not the project's source of truth.

## Workflow

Initialization:

```bash
./init.sh <svn-repo-url>
```

This command:

- queries `svn log`
- writes revisions to `revisions.txt`, from oldest to newest
- creates `GIT/` as an empty Git repository
- creates `SVN/` as a working copy at the first revision

Import a specific revision:

```bash
./import_svn_revision_to_git.sh r12345
```

This command:

- updates `SVN/` to the requested revision
- syncs `SVN/` into `GIT/` with `rsync`
- excludes `.svn` and `.git`
- stages changes in Git
- retrieves the SVN message for the revision
- creates a Git commit if the content changed

Import the next revision:

```bash
./import_next_revision.sh
```

The script reads the current revision from `SVN/`, finds the next one in `revisions.txt`, then delegates the import to `import_svn_revision_to_git.sh`.

## Dependencies

- `bash`
- `svn`
- `git`
- `rsync`
- `awk`
- `sed`
- `grep`
- `tac`

## Current Limitations

- linear tool: no branch or tag handling
- no global resume mechanism or full import loop
- SVN authors and dates are not fully rehydrated into Git commits
- Git commit message is based only on `rNNNN - <message>`
- strongly depends on the structure of local working directories in `SVN/` and `GIT/`

## Summary

This repository is mainly a shell testbed for validating an SVN-to-Git replay mechanism, not a complete migration tool.
