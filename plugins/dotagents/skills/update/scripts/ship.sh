#!/bin/sh
# worktree 의 commit 을 검증해 origin/main 에 push 하고, 라이브 체크아웃을 fast-forward 한 뒤 worktree 를 지운다.
# 사용: sh ship.sh <worktree>
set -eu
wt=${1:?usage: ship.sh <worktree>}
cd "$wt"
repo=$(dirname "$(git rev-parse --path-format=absolute --git-common-dir)")

die() { echo "ship: $*" >&2; exit 1; }

[ -z "$(git status --porcelain)" ] || die "commit 하지 않은 변경이 있다. commit 하고 다시 실행한다."

validate() {
  claude plugin validate . >/dev/null 2>&1 || { claude plugin validate .; die "marketplace 검증 실패"; }
  if [ -f scripts/test.sh ]; then
    sh scripts/test.sh || die "scripts/test.sh 실패"
  fi
  for p in $(git diff --name-only origin/main...HEAD | sed -n 's#^plugins/\([^/]*\)/.*#\1#p' | sort -u); do
    [ -d "plugins/$p" ] || continue
    claude plugin validate "plugins/$p" >/dev/null 2>&1 || { claude plugin validate "plugins/$p"; die "plugins/$p 검증 실패"; }
    if [ -f "plugins/$p/scripts/test.sh" ]; then
      sh "plugins/$p/scripts/test.sh" >/dev/null || die "plugins/$p/scripts/test.sh 실패"
    fi
  done
}

pushed=
for attempt in 1 2 3; do
  git fetch -q origin main
  if ! git merge-base --is-ancestor origin/main HEAD; then
    git rebase -q origin/main || { git rebase --abort; die "origin/main 과 충돌한다. 이 worktree 에서 'git rebase origin/main' 으로 풀고 다시 실행한다."; }
  fi
  [ "$(git rev-list --count origin/main..HEAD)" -gt 0 ] || die "origin/main 보다 앞선 commit 이 없다."
  validate
  if git push -q origin HEAD:main; then pushed=1; break; fi
  echo "ship: push 거부됨, 다시 시도 ($attempt/3)" >&2
done
[ -n "$pushed" ] || die "push 3번 실패"

sha=$(git rev-parse --short HEAD)
echo "pushed: $(git log -1 --format='%h %s')"

cd "$repo"
branch=$(git symbolic-ref -q --short HEAD || echo detached)
if [ "$branch" != main ]; then
  echo "live: 건너뜀. $repo 가 '$branch' 에 있어서 반영되지 않았다. main 으로 돌아가 'git pull --ff-only' 하면 반영된다."
elif git merge -q --ff-only origin/main 2>/dev/null; then
  echo "live: $repo 를 $sha 로 맞췄다."
else
  echo "live: 실패. $repo 의 main 이 fast-forward 되지 않는다(로컬 commit 이나 겹치는 미commit 변경). 'git -C $repo status' 로 확인한다."
fi

git worktree remove "$wt"
echo "worktree: 지웠다."
