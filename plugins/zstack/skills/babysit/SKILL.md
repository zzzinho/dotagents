---
name: babysit
description: 열린 PR 을 지켜본다. 실패한 CI 를 고치고, 간단한 리뷰 코멘트를 처리하고, merge 가능한 상태까지 끌고 간다. Cursor 에 내장된 /babysit 의 Claude Code 판이다. PR 을 연 뒤 사용자가 다시 지시하지 않아도 에이전트가 PR 을 돌봐 주기를 원할 때 쓴다.
---

# PR 돌보기




Cursor 에 내장된 `/babysit` 의 Claude Code 판이다. 구현은 `gh` CLI 를 도는 루프에, 간격 조절용 Claude Code `loop` 스킬을 더한 것이다.

zzzinho-mode 안에서는 **Babysit** 플레이북([`../zzzinho-mode/playbooks/babysit.md`](../zzzinho-mode/playbooks/babysit.md))이 이 스킬보다 우선한다. 모드 선언, merge 경계, 스택 안전성, `watch-pr` 감시자를 그 플레이북이 맡는다. 이 스킬은 zzzinho-mode 실행 밖에서 PR 하나를 다루는 독립 `/babysit` 진입점으로 남는다.

## 언제 쓰나

- 열린 PR 이 있고 사용자가 그것을 green 으로 유지하기를 명시적으로 원하며, 이미 zzzinho-mode 실행 안에 있지 않을 때(그 경우는 플레이북이 맡는다).
- 사용자가 `/babysit` 을 직접 호출할 때.
- PR 을 연 서브에이전트는 돌보지 않는다. 부모에게 돌아가 부모가 정하게 한다.

## 단계

1. **PR 상태 가져오기.**

   ```bash
   gh pr view <number> --json number,title,state,mergeable,reviewDecision,statusCheckRollup,mergeStateStatus,comments,reviews
   ```

   Claude Code 클라우드 세션처럼 `gh pr view` 가 GraphQL 거부로 실패하면, 설치된 플러그인 아래 `skills/zzzinho-mode/scripts/watch-pr/watch-pr` 감시자를 `--owner <owner> --repo <repo> --pr <number> --status-only` 로 실행해 상태를 얻는다. 그 환경에서는 감시자가 REST 로 PR 을 읽는다. JSON 의 행에서 충돌은 `facts.mergeable` 이 `CONFLICTING` 인 것이고, 실패한 check 는 `ci.failed` 에, 해결되지 않은 리뷰 스레드는 `threads` 에 있다. 코멘트, 리뷰, CI 로그는 [Claude Code 클라우드 세션에서 PR 읽기](../zzzinho-mode/references/cloud-session-pr-reads.md) 의 REST 명령으로 읽는다.

2. **우선순위대로 분류.**
   - merge 충돌(`mergeStateStatus == DIRTY`): **fix-merge-conflicts** 스킬을 실행한다. force-push 는 branch 가 내 것이고 공유되지 않았을 때만 한다.
   - 실패한 check(`statusCheckRollup` 항목 중 `conclusion: FAILURE`): **fix-ci** 스킬을 실행한다. 실패의 근본 원인을 찾고, 밑바닥 코드나 테스트를 고치고, commit 하고, push 한다.
   - 리뷰 코멘트: **get-pr-comments** 스킬로 요약을 받은 뒤, 실제로 동의하는 피드백만 반영한다. 답이 기계적으로 하나뿐인 코멘트(이름 바꾸기, guard clause, 포맷 지적)는 고치고 commit 메시지에 코멘트를 인용한다. 판단이 필요하거나 무엇을 요구하는지 모르겠으면 추측하지 않는다. 그대로 두고 내가 했을 방식을 답글로 단다.
   - 리뷰 봇 코멘트(Bugbot 등 자동화): 행동하기 전에 [`bugbot-triage.md`](../zzzinho-mode/references/bugbot-triage.md) 에 따라 fix/dismiss/ask 로 분류한다. 보안, 데이터, 심각도 높은 지적은 기본으로 ask 한다.

3. **루프.** 재확인 간격은 Claude Code `loop` 스킬로 조절한다. 무엇을 지켜보는지에 따라 간격을 고른다.
   - 진행 중인 CI: `gh pr checks --watch` 로 기다린다(check 가 끝날 때까지 막히므로 따로 루프 간격이 필요 없다). 클라우드 세션에서는 `gh pr checks` 도 같은 식으로 실패하므로, 감시자의 `ci.kind` 가 `ci-pending` 이나 `ci-unreported` 인 동안 몇 분마다 `--status-only` 읽기를 다시 돌린다. `--status-only` 한 번으로는 head 에 check 가 없다는 것을 확인할 수 없어서, CI 가 없는 저장소에서도 `ci-unreported` 를 보고한다. 1분 넘게 간격을 둔 읽기에서 같은 `facts.headRefOid` 에 대해 `ci.kind` 가 계속 `ci-unreported` 이고 `facts.mergeable` 이 `CONFLICTING` 이 아니면, [Claude Code 클라우드 세션에서 PR 읽기](../zzzinho-mode/references/cloud-session-pr-reads.md) 의 REST 명령으로 head 의 check run 과 commit status 를 읽는다. 둘 다 비어 있으면 PR 에 CI 가 없는 것이므로 check 를 통과로 본다. 감시자의 기본 모드는 여기서 대신 쓸 수 없다. merge 충돌, 열린 리뷰 스레드, changes-requested 리뷰, base 보다 뒤처진 branch 에서 check 를 기다리지 않고 끝나기 때문이다.
   - 리뷰어 대기: 20–30분 heartbeat.
   - 한가하지만 새 코멘트를 잡고 싶을 때: 1시간마다.

4. **언제 멈추나.**
   - 빌드가 green 이고, 모든 코멘트가 해결됐고, branch 가 깔끔히 merge 된다 → 준비됐다고 한다.
   - 고침 → push → 재확인을 세 바퀴 돌았는데 아직 완전히 green 이 아니다 → 멈추고, 아직 깨진 것을 요약하고, 제어권을 돌려준다.
   - 다음 수정이 설계 선택을 강요한다 → 멈추고 `AskUserQuestion` 으로 사용자에게 묻는다.

5. **보고.** 적용한 수정, 처리한 코멘트, 미룬 코멘트(이유 포함), 현재 PR 상태를 요약한다. 각 commit 은 SHA 로 인용한다.

## 절대 규칙

- 다른 사람이 pull 했을 수 있는 branch 의 history 를 다시 쓰지 않는다. rebase 나 force-push 가 필요해 보이면 먼저 사용자에게 확인받는다.
- 통과시키려고 테스트의 기댓값을 건드리지 않는다. 동작이 정말 바뀌었고 assertion 이 옛 동작에 묶여 있을 때만 assertion 을 바꾼다.
- hook 을 건너뛰지 않는다(`--no-verify`).
- 실패한 check 를 필수 아님으로 표시해 우회하지 않는다.
- `gh pr ready` 는 모든 check 가 green 이고 해결되지 않은 리뷰 코멘트가 없을 때만 한다. 클라우드 세션에서는 `gh pr ready` 도 같은 식으로 실패하므로, 같은 조건에서 세션 프록시의 경로인 `gh api --method POST "repos/<owner>/<repo>/pulls/<number>/ccr/ready_for_review"` 로 PR 을 ready 로 표시한다.

## 관련 항목

- PR 을 연다고 돌보기가 시작되지 않는다. zzzinho-mode 안에서는 Babysit 플레이북이 요청을 맡고, 요청받았을 때만 시작한다.
- diff 에 이견이 있으면 열기 전에 `interrogate` 를 쓴다. 열린 뒤에는 babysit 이 넘겨받는다.
- 여기서 쓰는 글(PR 코멘트, commit 메시지, 상태 보고)에는 `unslop` 을 쓴다.

## 출처

이것은 Cursor 의 `/babysit` 을 옮긴 것이 아니라 Claude Code 판으로 따로 만든 것이다. Cursor 의 구현은 비공개다. 이 스킬은 독립적으로 쓰였고 글과 구조도 자체적이다. 작업 흐름은 Cursor 의 공개된 `/babysit` 동작을 참고했다. 다른 PR 도구와 겹치는 부분은 실행하는 `gh` CLI 명령뿐이고, 이는 복사한 글이 아니라 기능상의 호출이다.
