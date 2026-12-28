---
name: zzzinho-help
description: zstack 설정, /zzzinho-mode 사용, 작업에 맞는 스킬·플레이북·원칙 고르기를 안내한다. /zzzinho-help 뒤에 질문을 붙여 쓴다.
---

# Zzzinho help

zstack 에 대한 사용자의 질문에 답하고, 그대로 보낼 수 있는 프롬프트를 건네고, 답의 근거가 된 파일을 링크한다. 도움말 질문이면 작업을 시작하지 않는다. 사용자는 방법을 물었고 zstack 실행은 토큰을 실제로 쓰니, 프롬프트는 사용자가 보내게 한다.

"zstack 으로 이 버그 고쳐줘" 처럼 작업을 요청하는 메시지는 도움말 질문이 아니다. [`zzzinho-mode`](../zzzinho-mode/SKILL.md) 를 읽고 그 아래에서 작업한다.

이 파일은 질문을 그 답을 가진 설치된 스킬, 플레이북, 플랫폼 매핑에 연결한다. 답하기 전에 해당 원본을 읽는다. 원본의 지시가 이 지도와 상위 가이드보다 우선한다. 상위 가이드는 Cursor 를 기준으로 쓰여 이 포팅판과 다를 수 있다. 로컬 링크는 설치된 플러그인 안을 가리키므로, 사용자에게는 파일의 공개 사본을 준다: `https://github.com/michael-denyer/pstack-claude/blob/main/plugins/pstack/` 뒤에 플러그인 루트 기준 경로를 붙인다.

## 무엇이 필요한지 파악한다

메시지와 대화에서 필요를 추론한다. "PR 리뷰는 어떤 스킬로 해?" 처럼 상황을 짚으면 바로 해당 절로 간다. 그래도 필요가 불분명하면 아래 선택지로 객관식 질문 하나를 하고, 고른 절만 답한다.

- 설정하기
- `/zzzinho-mode` 로 작업 시작하기
- 상황에 맞는 스킬 고르기
- 잘못된 실행 고치기
- zstack 을 내 것으로 만들기

답을 바꾸는 상태를 확인하고, 실제로 바뀔 때만 언급한다.

- 모델이나 라우팅 질문이면 설치 방식을 확인하고, `/setup-zstack` 에서 모델 시트 위치와 로드 방식을 읽는다. 기본값과 덮어쓰기 중 무엇이 적용되는지 말하기 전에 그 설정을 확인한다.
- 프로젝트에 `verify` 나 `verify-*` 스킬 같은 앱 하네스가 없으면 에이전트가 앱을 스크립트로 조작할 방법이 없다. 변경이 동작함을 증명하는 질문이면 `/create-verification-skill` 을 언급한다.
- 프로젝트에 형식 검증 스킬이 없으면 테스트가 닿는 곳 너머의 속성은 검사되지 않는다. race, 불변식 등 테스트로 잘 안 걸리는 경우를 묻는다면 `/create-formal-verification-skill` 을 언급한다. 스킬이 있는데 그것이 다루는 코드가 마지막으로 동기화했다고 기록한 commit 이후 바뀌었고, 질문이 그 코드에 닿는다면 `/maintain-formal-verification-skill` 을 언급한다.

모델 시트가 없고 그게 중요하면, 지금 역할마다 모델과 기본 effort 를 고를지 묻는다. 사용자가 처음이거나, 질문이 설정이나 비용에 관한 것이거나, 답이 어떤 모델이 도는지에 달려 있으면 중요하다. 한 채팅에 한 번만 묻는다. 필요도 불분명하면 두 질문을 함께 한다. 두 선택지를 준다.

- 지금: 입력할 `/setup-zstack` 을 주고 질문에도 답한다.
- 나중에: 질문에 답하고, `/setup-zstack` 을 실행하기 전까지 모든 역할이 기본 모델을 쓴다는 한 줄을 덧붙인다.

## 설정하기

1. 사용자가 네이티브 플러그인 설치를 원하는지 스킬만 설치하기를 원하는지 확인한다. [README](https://github.com/michael-denyer/pstack-claude/blob/main/README.md#install) 나 [공용 설치 레퍼런스](https://github.com/michael-denyer/pstack-claude/blob/main/docs/reference.md#shared-skills-installation) 의 해당 절을 읽고 맞는 설치 명령을 준다.
2. 모델 선택, effort, 시트 로드, 자동 라우팅을 설명하기 전에 [`/setup-zstack`](../setup-zstack/SKILL.md) 을 읽는다. 번들된 라우팅 hook 은 시트의 영구 설정 `session hook: off` 로 끈다. 시트가 유지되지 않는 Claude Code 클라우드 세션에서는 대신 클라우드 환경에 `ZSTACK_SESSION_HOOK=off` 를 설정한다. 모델 시트 다음에, 프로젝트에 이미 없다면 검증 스킬과 형식 검증 스킬 생성을 각각 한 번씩 제안한다.
3. [`references/prompting.md`](references/prompting.md) 에 따라 목표와 통과·실패가 갈리는 검사를 담은 첫 작업 프롬프트를 제안한다. 호출 문법은 [slash command 레퍼런스](https://github.com/michael-denyer/pstack-claude/blob/main/docs/reference.md#slash-commands) 를 따른다.

비용이 걱정이면 토큰이 어디에 쓰이고 어떻게 줄이는지 말한다. zstack 은 서브에이전트와 리뷰 패널에 토큰을 더 쓴다. `/setup-zstack` 을 다시 실행해 effort 를 낮추거나 더 싼 모델을 고른다. `auto` 나 `inherit-parent` 로 둔 역할은 채팅의 모델이 아니라 에이전트 정의의 기본값 opus 로 돈다. 비용을 줄이려면 그 역할에 `sonnet` 이나 `haiku` 를 적는다. 패널 목록이 짧을수록 항목마다 하나씩 도는 서브에이전트가 줄어든다. `/zzzinho-mode` 는 엄밀함이 필요한 작업에만 쓴다.

## `/zzzinho-mode` 로 작업 시작하기

`/zzzinho-mode` 는 작업에 맞는 플레이북을 골라 그 단계를 todo 목록에 옮기고, 단계에서 필요할 때 다른 스킬을 실행한다. 좋은 프롬프트는 목표와 완료 판단 방법을 말한다. 스킬을 나열하지 않는다. 손으로 쓴 순서는 플레이북이 지킬 단계를 빠뜨리거나 뒤섞기 쉽다. 프롬프트 문구를 돕기 전에 [`references/prompting.md`](references/prompting.md) 를 읽는다.

이후 작업이 자동으로 라우팅되는지는 [설정하기](#설정하기) 아래 설정 자료로 판단한다. 약속하기 전에 이 설치에서 라우팅이 켜져 있는지 확인한다. 자동 라우팅이 없으면 새 작업마다 `zzzinho-mode` 를 호출한다. 채팅 중간에 "new task" 라고 하면 모드가 새 플레이북을 고른다. 서브에이전트 기본값은 [zzzinho-mode 의 Subagents 절](../zzzinho-mode/SKILL.md#subagents) 을 읽는다.

## 스킬 고르기

기본 답은 `/zzzinho-mode` 다. 단계에서 필요하면 나머지 대부분을 실행한다. 사용자가 플레이북보다 무언가를 더 원하거나 덜 원할 때 스킬을 직접 짚어준다. 추천하기 전에 그 스킬을 읽고, 예시 프롬프트 하나를 준다.

| 사용자가 원하는 것 | 스킬 |
|---|---|
| 사소하지 않은 작업을 엄밀하게 하기 | [`/zzzinho-mode`](../zzzinho-mode/SKILL.md) |
| 시작 전에 에이전트가 목표와 문제를 이해했는지 확인하기 | [`/in-your-own-words`](../in-your-own-words/SKILL.md) |
| 보내기 전에 프롬프트를 더 크게가 아니라 더 깊게 다시 쓰기: 최고 전문가가 더할 것, 그들의 원재료와 방법, 외부 검사. 프롬프트를 돌려주고 작업은 하지 않는다 | [`/sharpen`](../sharpen/SKILL.md) |
| 만드는 것에 대한 전문 용어를 배우기. 이웃 분야에서 빌린 말도 포함하고 인용한 출처를 모두 확인한다. 그 말로 설명을 다시 쓴다 | [`/reframe`](../reframe/SKILL.md) |
| 지금 코드가 어떻게 동작하는지, 새 코드를 어디에 둘지 알기 | [`/how`](../how/SKILL.md) |
| 코드가 왜 이런 모양인지, 숫자가 어디서 왔는지 알기 | [`/why`](../why/SKILL.md) |
| 변경이나 하위 시스템을 쉬운 말로 이해하기 | [`/teach`](../teach/SKILL.md) |
| 한 주제에 대한 자신의 최근 작업 따라잡기 | [`/recall`](../recall/SKILL.md) |
| 마지막 메시지 이후 이 채팅에서 바뀐 것을 쉬운 말과 작은 그림으로 따라잡기. 사용자를 기다리는 항목을 모두 나열하고 답만 보고 결정할 수 있게 한다 | [`/ketchup`](../ketchup/SKILL.md) |
| `/ketchup` 처럼 따라잡되 자막 달린 짧은 슬라이드 영상으로, 기다리는 결정은 그 아래 글로 | [`/ketchup-video`](../ketchup-video/SKILL.md) |
| 작은 diff 가 그 밖에서 무엇을 깨뜨릴 수 있는지 알기 | [`/blast-radius`](../blast-radius/SKILL.md) |
| 함수 경계를 넘는 코드 전에 타입과 모듈 모양 정하기 | [`/architect`](../architect/SKILL.md) |
| 한 브리프로 여러 번 시도해 가장 좋은 것으로 합치기 | [`/arena`](../arena/SKILL.md) |
| 조각마다 병렬 검사를 돌리거나 워커끼리 경주시키기 | [`/swarm`](../swarm/SKILL.md) |
| 여러 모델이 diff 를 리뷰하고 깨뜨려 보게 하기 | [`/interrogate`](../interrogate/SKILL.md) |
| 내 주장·계획·결정을 opus 와 sonnet 이 따로 비평하고 종합해 듣기 | [`/push-back`](../push-back/SKILL.md) |
| 싼 로컬 테스트가 있을 때 테스트 먼저 버그 고치기 | [`/tdd`](../tdd/SKILL.md) |
| `.ts` 나 `.tsx` 작업에 TypeScript 규칙 적용하기 | [`/typescript-best-practices`](../typescript-best-practices/SKILL.md) |
| 주석을 쓰지 않은 리뷰어로 리뷰 전에 주석 걷어내기 | [`/no-comments`](../no-comments/SKILL.md) |
| 글에서 AI 티 걷어내기 | [`/unslop`](../unslop/SKILL.md) |
| 문서, RFC, README, PR 설명, commit 메시지를 기준에 맞게 쓰기 | [`/technical-writing`](../technical-writing/SKILL.md) |
| 마지막 답을 쉬운 말로 다시 듣기 | [`/bro`](../bro/SKILL.md) |
| 에이전트에게 앱을 스크립트로 조작하고 동작을 증명할 방법 주기 | [`/create-verification-skill`](../create-verification-skill/SKILL.md) |
| 검증 스킬과 기능 지도를 앱에 다시 맞추기 | [`/maintain-verification-skill`](../maintain-verification-skill/SKILL.md) |
| 테스트로 잘 안 닿는 race, 불변식 등의 속성을 형식 검증하기 | [`/create-formal-verification-skill`](../create-formal-verification-skill/SKILL.md) |
| 다루는 코드가 바뀐 뒤 형식 검증을 다시 맞추고, 실패가 drift 인지 버그인지 알기 | [`/maintain-formal-verification-skill`](../maintain-formal-verification-skill/SKILL.md) |
| TLA+ 모델이나 Lean 4 증명을 Mermaid 차트로 보고, 각 규칙 위반이나 증명 안 된 틈까지의 최단 경로 보기 | [`/statechart`](../statechart/SKILL.md) |
| 성능 수치를 보고하거나 그에 따라 행동하기 전에 검증하기 | [`/benchmark-checklist`](../benchmark-checklist/SKILL.md) |
| 크거나 여러 곳에 걸친 변경, 또는 자리를 비웠다 돌아와 리뷰할 변경 실행하기 | [`/figure-it-out`](../figure-it-out/SKILL.md) |
| 실행 중 결정 로그를 남기고 나중에 리뷰하기 | [`/show-me-your-work`](../show-me-your-work/SKILL.md) |
| 역할마다 모델과 기본 effort 고르기 | [`/setup-zstack`](../setup-zstack/SKILL.md) |
| 자신의 작업 습관을 개인 모드 스킬로 만들기 | [`/automate-me`](../automate-me/SKILL.md) |
| 끝난 작업에서 배운 것을 스킬 수정으로 옮기기 | [`/reflect`](../reflect/SKILL.md) |
| 이 저장소에서 에이전트가 같은 실수를 반복하지 않게 하기 | [`/correct`](../correct/SKILL.md) |
| 에이전트용 글을 감사해 강제할 수 있는 규칙은 코드와 검사로 바꾸고 나머지는 블라인드 ablation 으로 쳐내기 | [`/no-prose`](../no-prose/SKILL.md) |
| 새 웹 UI 를 maru 에 카드로 둘지 정하고 입점시키기 | [`/maru-listing`](../maru-listing/SKILL.md) |
| zstack 안에서 길 찾기 | `/zzzinho-help` |

이 디렉터리 옆의 스킬 디렉터리가 표에 없으면 frontmatter 를 읽고 description 에 따라 안내한다. `principle-*` 디렉터리는 아래 원칙에서 다룬다.

헷갈리는 경우:

- `/how` 는 코드가 무엇을 하는지 설명한다. `/why` 는 이유를 설명한다. `/teach` 는 둘 중 하나나 둘 다를 실행하고 결과를 쉽게 설명한다.
- `/arena` 는 모든 워커에게 같은 브리프를 주고 가장 좋은 부분을 합친다. `/swarm` 은 작업을 조각이나 경주로 나누고 보고서 하나를 돌려준다.
- `/interrogate` 는 diff 를 리뷰하고 실행으로 증명된 지적만 남긴다. `/push-back` 은 코드가 아니라 사용자가 한 말을 비평한다. `/blast-radius` 는 diff 밖의 파손을 찾고 변경을 안전하게 만드는 사실 하나를 증명한다.
- `/recall` 은 최근 채팅들에 걸친 맥락을 다시 세운다. `/ketchup` 은 사용자의 마지막 메시지 이후 이 채팅만 다룬다. 특정 채팅이나 branch 하나를 이어받는 것은 Session pickup 플레이북이다.
- `/figure-it-out` 은 엄밀한 실행 하나를 설계한다. Autonomous run 플레이북은 작업 하나를 종료 조건까지 몰고 간다.
- `/correct` 는 반복되는 에이전트 실수에서 출발해 수정을 코드로 박는다. `/no-prose` 는 기존 문서, 규칙, 스킬을 위에서부터 감사하고 블라인드 ablation 을 통과하지 못한 글을 지운다.

zstack 에 없는 것:

- Cursor 드라이버 스킬은 포팅되지 않았다. zzzinho-mode 의 Non-negotiables 에 있는 드라이버 정책이 Claude Code 대응물인 `run` 스킬과 프로젝트 `verify` 스킬을 짚어준다.
- `/loop` 는 Claude Code 번들 스킬이고, **plugin-dev:skill-development** 스킬이 Claude Code 의 스킬 작성 안내다.
- zstack 에는 orchestrate 스킬이 없다. slash 메뉴에 orchestrate 명령이 보이면 다른 플러그인이 제공한 것이다.

## 플레이북과 원칙

플레이북은 스킬이 아니라 `/zzzinho-mode` 안의 단계 목록이라 slash command 가 없다. `/zzzinho-mode` 안에서는 작업을 설명하면 하나가 골라지고, 아래 문구는 직접 하나를 지정한다.

- "babysit this pr" 나 "check on pr 123" 은 Babysit 을 실행한다. PR 을 merge 가능한 상태까지 몰고 거기서 멈춘다. 사용자가 merge, land, ship 을 요청하지 않으면 merge 하지 않는다.
- "land the stack" 은 Shipping 을 실행한다.
- "take over this branch" 는 Session pickup 을 실행한다.
- "pause safely" 는 Pause safely 를 실행한다.
- "full autopilot on this queue" 는 [Autopilot-full](../zzzinho-mode/playbooks/autopilot-full.md) 을, "stack them, don't ship" 은 [Autopilot-stack](../zzzinho-mode/playbooks/autopilot-stack.md) 을 실행한다. 무엇이 무인으로 도는지 설명하기 전에 고른 플레이북의 merge 규칙을 읽는다.
- "run the eval playbook" 은 Eval 을 실행한다.

`/zzzinho-mode` 없이 "babysit this pr" 같은 문구를 쓰면 zstack 의 독립 스킬 [`/babysit`](../babysit/SKILL.md) 이 대신 시작될 수 있다. [Playbooks 절](../zzzinho-mode/SKILL.md#playbooks) 에 모든 플레이북과 적용 시점이 있다. 이 포팅판의 PR 작업 흐름은 [Babysit](../zzzinho-mode/playbooks/babysit.md) 이나 [Shipping](../zzzinho-mode/playbooks/shipping.md) 을 읽는다.

zstack 에는 계획 스킬이 없다. Claude Code 의 plan mode 를 함께 쓴다. 여러 단계나 쌓인 PR 에 걸친 작업이면 `/zzzinho-mode` 에 계획을 요청하면 [Multi-phase plan 플레이북](../zzzinho-mode/playbooks/multi-phase-plan.md) 이 실행된다. 이 플레이북은 계획을 쓰고 구현하지 않는다. 설계 질문은 Prototype 플레이북이나 `/architect` 가 먼저 코드로 결론 낸다.

원칙은 규칙 하나짜리 스킬로, `/zzzinho-mode` 가 읽고 답에서 인용한다. 사용자가 직접 호출하는 일은 드물다. 대신 "apply prove it works. show me the real output." 처럼 이름으로 방향을 잡는다. Claude Code 에서 `principle-*` 스킬은 slash 메뉴에서 숨겨져 있고 `/zzzinho-mode` 가 경로로 읽는다. [Principles 색인](../zzzinho-mode/SKILL.md#principles) 에 목록이 있다.

## 잘못된 실행 고치기

| 증상 | 해결 |
|---|---|
| 몇 턴 뒤 모드가 적용되지 않는다 | 설정하기 아래 자료로 라우팅 설정을 확인한다. 자동 라우팅이 없으면 작업마다 `zzzinho-mode` 를 호출한다. |
| 질문이 지난 작업의 다음 단계로 처리됐다 | "new task" 라고 하거나, 이번 턴에는 모드가 필요 없다고 말한다. |
| 새 모델 선택이 효과가 없다 | `/setup-zstack` 을 읽고 시트 위치와 로드 방식을 확인한다. |
| 실행 비용이 예상보다 크다 | 설정하기 아래 비용 문단을 본다. |
| 스킬이 저절로 로드되지 않았다 | description 과 스킬 로드 방식을 읽는다. 필요하면 직접 호출한다. `/zzzinho-mode` 가 모든 스킬을 실행하지는 않는다. |
| 병렬 에이전트가 서로 덮어썼다 | 에이전트마다 자기 worktree 를 준다. |
| 밤샘 실행이 움직였지만 끝낸 게 없다 | [Autonomous run](../zzzinho-mode/playbooks/autonomous-run.md) 과 런타임의 깨우기 방식을 읽는다. 큐라면 위에서 고른 Autopilot 플레이북을 읽는다. 통과·실패가 갈리는 검사를 준다. |
| 초록 빌드만 보고 성공이라고 한다 | 실제 명령, 흐름, 저장된 값, 프로파일을 요구한다. prove-it-works 원칙이다. |

실행이 엇나가면 [`references/prompting.md`](references/prompting.md) 에 한 줄 방향 잡기가, [`references/recipes.md`](references/recipes.md) 에 고쳐 쓸 프롬프트가 있다.

## zstack 을 내 것으로 만들기

- [`/automate-me`](../automate-me/SKILL.md) 는 사용자의 기록에서 개인 모드 스킬 초안을 만들어 `/zzzinho-mode` 와 함께 쓰게 한다.
- 세션 뒤 [`/reflect`](../reflect/SKILL.md) 는 배운 것을 사용자가 승인하는 스킬 수정으로 바꾼다.
- `/zzzinho-mode write a skill for <workflow>` 는 작성 플레이북을 실행한다. eval 플레이북은 스킬 변경을 블라인드로 시험한다.
- 잘못 동작하는 스킬은 문제가 난 기능 작업 안이 아니라 별도 PR 에서 고친다.

## 답하기

답을 먼저 말한다. 예시 프롬프트는 코드 블록 하나까지만 준다. 맞는 게 있으면 [`references/recipes.md`](references/recipes.md) 에서 고쳐 쓰고, 그 파일 링크를 붙인다. 사용자가 전체 지도를 요청하지 않았다면 짧게 쓴다.
