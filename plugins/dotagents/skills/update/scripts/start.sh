#!/bin/sh
# 최신 origin/main 으로 detached worktree 를 만들고 그 경로를 출력한다.
# 사용: sh start.sh <slug>   (slug: 소문자·숫자·하이픈)
set -eu
repo=${DOTAGENTS_REPO:-$HOME/code/dotagents}
slug=${1:?usage: start.sh <slug>}
case $slug in *[!a-z0-9-]*) echo "slug 는 소문자·숫자·하이픈만: $slug" >&2; exit 2 ;; esac

wt="$repo/.claude/worktrees/update-$slug-$(date +%Y%m%d-%H%M%S)"
git -C "$repo" fetch -q origin main
git -C "$repo" worktree add -q --detach "$wt" origin/main
echo "$wt"
