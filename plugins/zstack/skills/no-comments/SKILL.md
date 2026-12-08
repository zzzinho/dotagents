---
name: no-comments
description: "comment-sicko 서브에이전트를 띄우고, 받아들인 지적을 고치고, 주장된 제약을 코드로 담는 방법을 제안한다."
---

# No comments

comment-sicko 를 띄운다. 받아들인 지적에 따라 행동한다.

comment-sicko 의 새로운 관점을 따른다.

## 범위

호출자가 준 파일이나 diff 를 쓴다. 없으면 base branch(기본 `main`) 대비 현재 diff 를 작업 트리까지 포함해 쓴다.

## 단계

1. `subagent_type: "zstack:comment-sicko"` 로 `Agent` 를 띄운다. 범위를 넘긴다. 각 서브에이전트의 reasoning 레벨은 **zzzinho-mode** 스킬의 서브에이전트 절대로 일에 맞게 고른다. 그 규칙을 다시 적지 않는다.

   `model` 은 `zstack-models.md` 의 `no-comments reviewer` 줄로 정하고, 시트나 그 줄이 없으면 [Models](#models) 의 기본값으로 정한다. 값이 `auto` 나 `inherit-parent` 면 `model` 을 비워 둔다. `Agent` 도구가 slug 를 거부하면 기본값을 쓰고 그렇다고 말한다. 기본값도 거부하면 오류 메시지에 나온 같은 계열의 가장 가까운 유효 slug 를 쓴다.
2. 보고와 diff 를 살핀다. 애플리케이션 코드 편집, 범위 이탈, 예외로 보호된 삭제, `MUST KILL` 사유를 잘못 적은 것, 의도적으로 남긴 코드를 잘못으로 취급하는 지적은 거부한다. 우리 코드의 의외성에 대한 형태 변경 지적은 계속 조치 대상이다. 그 주석은 복원하지 않는다. keep 은 우리가 바꿀 수 없는 것에 관한 것이라는 증거가 있을 때만 살아남는다. 범위 안에서 놓친 lint 와 TypeScript 억제를 점검한다. 정확성이나 안전성 억제는 조치 대상 `MUST KILL` 로 남긴다. 삭제 복원은 정확한 예외와 범위 안의 증거가 있을 때만 한다. 근거가 얇은 `IMPORTANT` 나 `do not remove` 의 kill·keep 을 받아들이기 전에 그 심볼을 추적하거나 그것에 `/why` 를 돌린다. kill 이 애매하면 복원하지 않는다. keep 이 반박되거나 여전히 애매하면 지운다. 거부한 보고 하나는 실패 내용을 적어 되돌리고 다시 돌린다. 두 번째도 거부하면 열린 문제로 보고하고, 실행 전체가 아니라 그 보고의 거부된 지적에 대해 `/no-comments` 를 실패 처리한다.

   의존성, 플랫폼, 벤더, 프로토콜의 규칙을 밝히고 어디서 확인할지 적은 `HOLD` 는 애매한 keep 이 아니다. 그대로 두고 열린 문제로 보고한다. 그 밖의 `HOLD` 는 애매한 keep 이다. 그런 규칙을 적은 주석의 kill 은, 보고가 그 규칙을 반박하거나 다른 대상에 적용됨을 보여 주는 문서 페이지나 소스 파일을 인용하지 않는 한 거부한다. 애매한 kill 이라 원래는 지운 채로 둘 경우에도 그 주석은 `HOLD` 로 복원한다. 두 번째 거부 뒤에는 거부된 지적을 되돌리고, 받아들인 지적 전부로 3~6단계를 마친다.
3. 사소한 지적은 죽은 경로를 지우거나, 파라미터를 빼거나, 실제 API 를 써서 바로 고친다. 형태를 정해야 하는 수정이 있으면 받아들인 지적 전체와 주변 코드에 대해 `/architect` 를 한 번 돌린다. 스케치에서 멈춘다. architect 는 형태를 정하고, 4단계가 구현한다.
4. 범위 안에서 가장 작은 근본 원인 수정을 구현한다. 이름이 붙은 우회책은 모두 지운다. 근본 원인이 범위 밖이면 범위 안의 가장 작은 수정을 넣고 나머지는 열린 문제로 보고한다. **principle-fix-root-causes** 와 **principle-redesign-from-first-principles** 스킬은 의도만 안내한다. 어느 쪽도 울타리를 넓히거나 그 밖의 사례를 고칠 권한을 주지 않는다. 증상 가드를 덧대지 않는다.
5. 제약 주석은 `do not remove`, `do not change wording`, `talk to X before changing` 같은 말을 한다. 우리가 바꿀 수 없는 것에 관한 keep 은 남긴다. 범위 안에서 가장 싼 타입, 런타임, 테스트, CI lint 를 제안한다. 대화형이면 승인을 기다린다. 무인 실행과 eval 은 호출자의 사전 승인이 필요하다. 승인되면 코드로 담은 뒤 주석을 지운다. 아니면 지우고, 제약을 열린 문제로 보고하고, 범위 밖 작업을 스케치한다.
6. 삭제 수, 복원한 주석, `HOLD` 주석, 재실행, architect 스케치, 수정, 코드화 제안, 코드화한 것, 강제되지 않는 제약, 그 밖의 열린 작업을 보고한다.

## Models

역할 기본값. `plugins/zstack/models.json` 에서 찍어 낸다 (생성기가 없으니 기본값을 바꿀 때는 `models.json` 과 각 스킬의 이 절을 함께 고친다). `zstack-models.md` 덮어쓰기 시트에 맞는 역할 줄이 있으면 런타임에 각 값을 덮어쓴다. `/setup-zstack` 이 그 시트를 쓰고 경로를 알려 준다.

- no-comments reviewer: `opus`

## Reasoning effort

덮어쓰기 시트의 역할 값은 모델 뒤에 reasoning effort 를 붙일 수 있다. 예: `opus @xhigh`. Claude Code 의 레벨은 `low`, `medium`, `high`, `xhigh`, `max` 다. 어떤 것이 적용되는지는 모델에 따라 다르다. `@` 가 없는 값은 시트의 `default effort` 줄(레벨이나 `session`)을 따르고, 그런 줄이 없으면 `session` 이다. Claude Code 에서 `session` 은 effort 를 정하지 않는다. 모델을 읽기 전에 접미사를 뗀다. `inherit-parent` 나 `auto` 는 어떤 레벨에서도 `model` 을 빼고, 모델 이름은 `model` 로 넘긴다. 레벨은 dispatch 의 effort 필드로 넘기고, 원래 쓸 `subagent_type` 은 그대로 둔다. Claude Code `Agent` 호출에서는 `effort` 다.
