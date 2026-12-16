#!/usr/bin/env zsh

WORKTREE_ROOT="$1"
ROOT="$(cd -- "$WORKTREE_ROOT" && pwd)"
BARE_DIR="$ROOT/.bare"

die() {
  echo "Error: $*" >&2
  exit 1
}

map_branch_to_path() {
  local branch="$1"
  local category suffix

  git check-ref-format --branch "$branch" >/dev/null ||
    die "Invalid branch name: $branch"

  case "$branch" in
    feature/*|features/*|feature-*|features-*)
      category="features"
      suffix="${branch#*/}"
      ;;
    bugfix/*|bugfixes/*|fix/*|bugfix-*|bugfixes-*|fix-*)
      category="bugfixes"
      suffix="${branch#*/}"
      ;;
    release/*|releases/*|release-*|releases-*)
      category="releases"
      suffix="${branch#*/}"
      ;;
    main|master)
      WORKTREE_PATH="$ROOT/main"
      return
      ;;
    *)
      die "Unsupported branch prefix: $branch"
      ;;
  esac

  [[ -n "$suffix" ]] || die "Branch name needs a name after its prefix"
  WORKTREE_PATH="$ROOT/$category/$suffix"
}
