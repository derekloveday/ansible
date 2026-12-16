#!/usr/bin/env zsh

set -euo pipefail

SCRIPT_DIR="${${(%):-%x}:A:h}"
# SCRIPT_ROOT="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)"

usage() {
  echo "Usage: $0 <worktree-root> <remote-url> <default-branch>" >&2
  echo "Example: $0 ~/dev/work/PROJECT/REPO git@github.com:OWNER/REPO.git main" >&2
  exit 2
}

[[ $# -eq 3 ]] || usage
WORKTREE_ROOT="$1"
REMOTE_URL="$2"
DEFAULT_BRANCH="$3"

mkdir -p -- "$WORKTREE_ROOT"
ROOT="$(cd -- "$WORKTREE_ROOT" && pwd)"
BARE_DIR="$ROOT/.bare"

git check-ref-format --branch "$DEFAULT_BRANCH" >/dev/null || {
  echo "Error: invalid default branch name: $DEFAULT_BRANCH" >&2
  exit 1
}

if [[ -e "$BARE_DIR" ]]; then
  echo "Error: $BARE_DIR already exists; refusing to overwrite it." >&2
  exit 1
fi

git clone --bare "$REMOTE_URL" "$BARE_DIR"

# Set bare-repository fetches to create origin/<branch> remote-tracking refs.
git --git-dir="$BARE_DIR" config remote.origin.fetch \
  '+refs/heads/*:refs/remotes/origin/*'
git --git-dir="$BARE_DIR" fetch --prune origin

if ! git --git-dir="$BARE_DIR" show-ref --verify --quiet \
  "refs/remotes/origin/$DEFAULT_BRANCH"; then
  echo "Error: origin/$DEFAULT_BRANCH was not found." >&2
  exit 1
fi

git --git-dir="$BARE_DIR" config worktree.defaultBranch "$DEFAULT_BRANCH"

echo "Bare repository ready at: $BARE_DIR"
echo "New branches will be based on: origin/$DEFAULT_BRANCH"
