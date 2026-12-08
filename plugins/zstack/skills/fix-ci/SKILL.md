---
name: fix-ci
description: 실패하는 PR 검사를 찾고, 로그나 외부 검사 링크를 살펴보고, 초점을 좁힌 수정을 적용한다
---

# Fix CI

## 트리거

branch 나 PR 의 CI 가 실패하고 있어 검사를 초록으로 만드는 빠르고 반복적인 경로가 필요하다.

## 작업 흐름

1. 활성 PR 을 찾고 `gh pr checks --json name,bucket,state,workflow,link` 를 살펴본다.
2. 실패한 job 을 살펴보고 처음 나오는 손댈 수 있는 오류를 뽑는다. 가능하면 GitHub Actions 로그를 쓰고, 아니면 검사 링크로 실패하는 명령이나 서비스를 찾는다.
3. 가장 작고 안전한 수정을 적용한다.
4. push 하고, PR 검사 묶음을 다시 확인하고, 초록이 될 때까지 반복한다.

## 가드레일

- 손댈 수 있는 실패를 한 번에 하나씩 고친다.
- 넓은 리팩터보다 작고 위험이 낮은 변경을 먼저 한다.
- 전체 PR CI 상태의 진실 원천은 `gh pr checks` 로 둔다.
- Claude Code 클라우드 세션에서처럼 `gh pr checks` 가 GraphQL 거부로 실패하면, [Claude Code 클라우드 세션에서 PR 읽기](../zzzinho-mode/references/cloud-session-pr-reads.md)의 REST 명령으로 PR head 의 check run 과 commit status 를 읽고, 그 경우에는 둘을 함께 진실 원천으로 본다.

## 출력

- 주요 실패 job 과 근본 오류
- 반복 순서대로 적용한 수정
- 현재 CI 상태와 다음 행동
