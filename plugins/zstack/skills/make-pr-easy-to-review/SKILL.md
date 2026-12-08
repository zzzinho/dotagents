---
name: make-pr-easy-to-review
description: 코드 동작은 바꾸지 않고, 지저분한 history 를 정리하고, PR 설명을 다듬고, 리뷰어 안내를 더해 PR 을 리뷰받을 준비를 한다. "make this easy to review", "tidy this PR", "clean up commits", "annotate the diff" 에 쓴다.
---

# PR 을 리뷰하기 쉽게 만들기

리뷰어가 의도, 중요한 파일, 위험을 빨리 파악할 수 있게 PR 을 준비한다. 기본 목표는 동작을 바꾸지 않고 리뷰하기 쉽게 만드는 것이다.

## 작업 흐름

1. 사용자가 준 URL 이나 현재 branch 로 대상 PR 을 정한다.
2. commit, diff 크기, 바뀐 경로, 생성된 파일, PR 설명을 살핀다.
3. 리뷰를 어렵게 하는 문제를 찾는다. 지저분한 commit, 낡은 설명, 관련 없는 변경, 기계적 변경과 로직 변경의 혼재, 빠진 테스트, 리뷰어가 어디서 시작할지 불분명한 것.
4. history 를 다시 쓰거나 force-push 하기 전에 계획을 제안한다.
5. 안전한 개선을 적용하고, tree 나 diff 가 의도한 코드와 여전히 같은지 검증한다.

## History 정리

사용자가 요청했거나 계획에 동의했을 때만 history 를 다시 쓴다. 다시 쓰기 전에:

```bash
gh pr view <PR> --json title,headRefName,baseRefName,state,commits
git fetch origin <headRefName> <baseRefName>
ORIGINAL_TREE=$(git rev-parse origin/<headRefName>^{tree})
```

좋은 commit 묶음은 보통 의존 순서를 따른다.

1. 스키마/저장소 또는 생성된 API 정의.
2. 핵심 로직.
3. 연결과 통합.
4. UI 나 표면 동작.
5. 테스트.

다시 쓴 뒤에는 내용이 같은지 검증한다.

```bash
echo "Original tree: $ORIGINAL_TREE"
echo "Current tree:  $(git rev-parse HEAD^{tree})"
git diff origin/<headRefName> --stat
```

tree 가 의도치 않게 바뀌었으면 push 하지 않는다.

## 리뷰어 안내

코드 동작을 그대로 둬야 할 때는 PR 설명과 리뷰 노트를 우선한다.

- 실제 diff 와 맞는 TL;DR 을 넣는다.
- 핵심 파일과 생성되거나 기계적인 파일을 나눈다.
- 위험한 동작 변경, 마이그레이션 순서, 배포 계획, 테스트 커버리지를 짚는다.
- 의도를 설명하는 이슈 트래커, 대시보드, 설계 문서를 링크한다.

## 지킬 것

- 의미 있는 동작 변경을 "정리" 안에 숨기지 않는다.
- 사용자가 명시적으로 요청하지 않으면 hook 을 우회하지 않는다.
- PR 이 너무 커서 노트로는 리뷰하기 쉽게 만들 수 없으면, 문제를 덮어 다듬지 말고 쪼개기를 권한다.
