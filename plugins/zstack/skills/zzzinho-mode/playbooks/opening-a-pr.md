### PR 열기 (Opening a PR)

다른 모든 플레이북의 끝에서 호출한다.

trunk 에서 딴 git worktree 에서 작업하고, 관련 없는 작업은 들이지 않는다. 작고 반영 가능한 commit 들로 rebase 한다. commit 전에 diff 에 `/deslop` 을 돌린다. worktree 에서 commit, merge, 배포하기 전에 살아 있는 에이전트를 나열하고 그 worktree 를 쥐고 있는 것을 모두 멈춘다. 네가 띄우지 않은 손자 에이전트도 포함한다. 각각 멈췄는지 확인한 뒤 `git status` 를 돌려 내보낼 트리를 읽는다.

제목: `type(scope): subject`. 변경을 담은 실제 심볼이 있으면 그 이름을 쓴다. 본문: 40줄 미만의 1분 브리핑으로, 다음 `##` 제목을 이 순서로 두고 빈 것은 뺀다: `## Why`, `## What changed`, `## Scope`, `## Tradeoffs` (리뷰어가 물어볼 법한 버린 대안만), `## Blast Radius`, `## Verification`. 근거 로그, 실행 이력, 긴 표는 파일이나 PR 댓글에 두고 본문에서 링크한다.

후속 작업은 base branch 로 stack 을 쌓는다. PR 은 항상 리뷰 준비 상태로 연다. draft 로 열지 않는다. 실행 중인 PR 도구로 `draft: false` 를 주어 연다. 그런 도구가 없으면 `--draft` 없이 `gh pr create` 를 쓰고, Origin CLI 가 저장소를 찾으면 `origin pr create --status open` 을 쓴다. PR 을 연다고 babysit 이 시작되지는 않는다.
