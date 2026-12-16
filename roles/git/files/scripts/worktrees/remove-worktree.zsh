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

[[ -d "$WT" ]] || die "Worktree directory not found: $WT"

CURRENT_BRANCH="$(
  git -C "$WT" symbolic-ref --quiet --short HEAD
)" || die "The directory is not on a branch: $WT"

[[ "$CURRENT_BRANCH" == "$BRANCH" ]] ||
  die "Expected $BRANCH at $WT, but found $CURRENT_BRANCH"

git --git-dir="$BARE_DIR" worktree remove "$WT"

echo "Removed worktree: $WT"
echo "Branch retained: $BRANCH"
