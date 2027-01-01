#!/usr/bin/env bash
# Report git repositories under a folder that have work needing attention.
# Read-only, except that --fetch updates remote-tracking branches.
#
# Usage: repo_status.sh [--all] [--fetch] [--depth N] [folder]
#   folder   defaults to $PROJECTS_ROOT, then the current directory
#   --all    also list repositories with nothing to do
#   --fetch  fetch from remotes first, so ahead/behind counts are current
#   --depth  how deep to look for repositories (default 5)

set -u

show_all=0
do_fetch=0
depth=5
root="${PROJECTS_ROOT:-.}"

while [ $# -gt 0 ]; do
  case "$1" in
    --all) show_all=1 ;;
    --fetch) do_fetch=1 ;;
    --depth)
      [ $# -ge 2 ] || { echo "--depth needs a number" >&2; exit 2; }
      depth="$2"; shift ;;
    -h|--help) sed -n '2,10p' "$0"; exit 0 ;;
    -*) echo "unknown option: $1" >&2; exit 2 ;;
    *) root="$1" ;;
  esac
  shift
done

[ -d "$root" ] || { echo "not a folder: $root" >&2; exit 2; }
root="${root%/}"

# Never stop to ask for a password while scanning.
export GIT_TERMINAL_PROMPT=0 GCM_INTERACTIVE=never

total=0
flagged=0

while IFS= read -r gitpath; do
  repo="${gitpath%/.git}"
  name="${repo#"$root"/}"
  total=$((total + 1))

  if ! changes=$(git -C "$repo" status --porcelain 2>/dev/null); then
    echo "$name  UNREADABLE (run 'git status' there to see why)"
    flagged=$((flagged + 1))
    continue
  fi

  notes=""
  remotes=$(git -C "$repo" remote)

  if [ "$do_fetch" -eq 1 ] && [ -n "$remotes" ]; then
    git -C "$repo" fetch --all --prune --quiet >/dev/null 2>&1 || notes="$notes fetch-failed"
  fi

  branch=$(git -C "$repo" symbolic-ref --quiet --short HEAD || echo "detached")

  [ -n "$changes" ] && notes="$notes uncommitted=$(printf '%s\n' "$changes" | wc -l | tr -d ' ')"

  if [ -z "$remotes" ]; then
    notes="$notes no-remote"
  else
    # Commits on any local branch that no remote has.
    unpushed=$(git -C "$repo" rev-list --count --branches --not --remotes 2>/dev/null || echo 0)
    [ "$unpushed" -gt 0 ] && notes="$notes unpushed=$unpushed"
    behind=$(git -C "$repo" rev-list --count 'HEAD..@{upstream}' 2>/dev/null || echo 0)
    [ "$behind" -gt 0 ] && notes="$notes behind=$behind"
  fi

  stashes=$(git -C "$repo" stash list | wc -l | tr -d ' ')
  [ "$stashes" -gt 0 ] && notes="$notes stashes=$stashes"

  # Local branches already contained in the default branch.
  default=$(git -C "$repo" symbolic-ref --quiet --short refs/remotes/origin/HEAD 2>/dev/null)
  if [ -z "$default" ]; then
    for candidate in main master; do
      if git -C "$repo" show-ref --verify --quiet "refs/heads/$candidate"; then
        default="$candidate"
        break
      fi
    done
  fi
  if [ -n "$default" ]; then
    merged=$(git -C "$repo" for-each-ref --merged "$default" --format='%(refname:short)' refs/heads 2>/dev/null \
      | grep -vxE "main|master|dev|develop|development" \
      | grep -vxF "$branch" \
      | paste -sd, -)
    [ -n "$merged" ] && notes="$notes merged-branches=$merged"
  fi

  if [ -n "$notes" ] || [ "$show_all" -eq 1 ]; then
    last=$(git -C "$repo" log -1 --all --format=%cs 2>/dev/null)
    echo "$name  [$branch] last=${last:-never}${notes:- clean}"
  fi
  [ -n "$notes" ] && flagged=$((flagged + 1))
done < <(find "$root" -maxdepth "$depth" \( -name node_modules -prune \) -o \( -name .git -print -prune \) 2>/dev/null | sort)

echo "---"
echo "$flagged of $total repositories need attention"
