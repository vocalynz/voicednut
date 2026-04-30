#!/usr/bin/env bash
set -euo pipefail

REPO_ROOT="${1:-.}"
REMOTE="${2:-origin}"

if ! git -C "$REPO_ROOT" rev-parse --is-inside-work-tree >/dev/null 2>&1; then
  echo "ERROR: $REPO_ROOT is not a git repository."
  exit 1
fi

BRANCH="${3:-$(git -C "$REPO_ROOT" branch --show-current)}"
if [[ -z "$BRANCH" ]]; then
  echo "ERROR: could not determine current branch. Provide branch as third argument."
  exit 1
fi

if ! git -C "$REPO_ROOT" remote get-url "$REMOTE" >/dev/null 2>&1; then
  echo "ERROR: remote '$REMOTE' does not exist in $REPO_ROOT."
  exit 1
fi

echo "Repository: $REPO_ROOT"
echo "Branch: $BRANCH"
echo "Remote: $REMOTE"
echo "Current status:"
git -C "$REPO_ROOT" status --short --branch

echo "Staging all changes in: $REPO_ROOT"
git -C "$REPO_ROOT" add -A

echo "Staged summary:"
git -C "$REPO_ROOT" diff --cached --stat --compact-summary || true

if git -C "$REPO_ROOT" diff --cached --quiet; then
  echo "No staged changes after git add -A. Skipping commit."
else
  echo "Creating commit with message: updated"
  git -C "$REPO_ROOT" commit -m "updated"
fi

echo "Pushing $BRANCH to $REMOTE"
git -C "$REPO_ROOT" push "$REMOTE" "$BRANCH"

echo "Done."
