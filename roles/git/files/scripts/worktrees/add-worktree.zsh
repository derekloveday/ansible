#!/usr/bin/env zsh
set -euo pipefail

SCRIPT_DIR="${${(%):-%x}:A:h}"
# SCRIPT_DIR="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)"

# shellcheck source=worktree-common.sh
source "$SCRIPT_DIR/worktree-common.zsh"

[[ $# -eq 2 ]] || {
  echo "Usage: $0 <worktree-root> <branch-name>" >&2
  exit 2
}

BRANCH="$2"
[[ -d "$BARE_DIR" ]] || die "Bare repository not found: $BARE_DIR"

map_branch_to_path "$BRANCH"
WT="$WORKTREE_PATH"

if [[ -e "$WT" || -L "$WT" ]]; then
  die "Worktree path already exists: $WT"
fi

mkdir -p "$(dirname -- "$WT")"


# Refresh origin's branch information before deciding whether the branch exists.
git --git-dir="$BARE_DIR" fetch --prune origin

LOCAL_REF="refs/heads/$BRANCH"
REMOTE_REF="refs/remotes/origin/$BRANCH"

if git --git-dir="$BARE_DIR" show-ref --verify --quiet "$LOCAL_REF"; then
  # Use the existing local branch.
  git --git-dir="$BARE_DIR" worktree add "$WT" "$BRANCH"

  # Set an upstream if this branch does not have one already.
  if ! git -C "$WT" rev-parse --abbrev-ref --symbolic-full-name \
    '@{upstream}' >/dev/null 2>&1; then
    if git --git-dir="$BARE_DIR" show-ref --verify --quiet "$REMOTE_REF"; then
      git -C "$WT" branch --set-upstream-to="origin/$BRANCH" "$BRANCH"
    else
      # Publish the local-only branch and set its upstream.
      git -C "$WT" push --set-upstream origin "$BRANCH"
    fi
  fi

elif git --git-dir="$BARE_DIR" show-ref --verify --quiet "$REMOTE_REF"; then
  # Create a local tracking branch from the existing remote branch.
  git --git-dir="$BARE_DIR" worktree add \
    --track -b "$BRANCH" "$WT" "origin/$BRANCH"

else
  # Create a new branch from the configured default branch.
  BASE_BRANCH="$(
    git --git-dir="$BARE_DIR" config --get worktree.defaultBranch
  )" || die "Default branch is not configured. Run init-worktrees.sh first."

  BASE_REF="refs/remotes/origin/$BASE_BRANCH"
  git --git-dir="$BARE_DIR" show-ref --verify --quiet "$BASE_REF" ||
    die "Base branch origin/$BASE_BRANCH was not found; fetch or check the configured default branch."

  git --git-dir="$BARE_DIR" worktree add \
    -b "$BRANCH" "$WT" "origin/$BASE_BRANCH"

  # Publish it and configure its upstream for push/pull.
  git -C "$WT" push --set-upstream origin "$BRANCH"
fi

echo "Worktree ready: $WT"
echo "Branch: $BRANCH"

