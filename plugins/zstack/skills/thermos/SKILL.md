---
name: thermos
description: "thermo-nuclear 리뷰 서브에이전트 둘을 병렬로 띄운 뒤 지적을 종합한다. thermos, double thermo review, 또는 버그·보안과 코드 품질을 함께 보는 branch 감사에 쓴다."
---

# Thermos





두 thermo 리뷰를 비동기 백그라운드 서브에이전트로 병렬 실행한 뒤 결과를 종합한다.

## 작업 흐름

1. 사용자 요청, PR, 현재 branch, 관련 변경 파일에서 리뷰 범위를 정한다.
2. 리뷰어가 추측 없이 변경을 평가할 수 있도록 diff 와 필요한 파일·맥락 발췌를 모은다.
3. 같은 메시지에서 `run_in_background: true` 로 두 서브에이전트를 띄운다:
   - `subagent_type: "zstack:thermo-nuclear-review-subagent"`: 버그, 깨짐, 보안, devex 회귀, feature flag 누출, 그 밖의 branch 감사 위험.
   - `subagent_type: "zstack:thermo-nuclear-code-quality-review-subagent"`: 유지보수성, 구조, 파일 크기 증가, 스파게티, 추상화, 코드베이스 건강 위험.

   두 서브에이전트의 `model` 은 `zstack-models.md` 의 `thermos reviewers` 줄로 정하고, 시트나 그 줄이 없으면 [Models](#models) 의 기본값으로 정한다. 값이 `auto` 나 `inherit-parent` 면 `model` 을 비워 둔다. `Agent` 도구가 slug 를 거부하면 기본값을 쓰고 그렇게 말한다. 기본값도 거부하면 오류 메시지에서 같은 계열의 가장 가까운 유효 slug 를 쓴다. 각 서브에이전트의 추론 수준은 **zzzinho-mode** 스킬의 Subagents 섹션에 따라 일에 맞게 고른다.
4. 두 서브에이전트에 같은 범위의 diff·파일 맥락을 넘기고, 파일 참조와 근거가 붙은 우선순위별 지적을 돌려 달라고 한다.
5. 둘 다 끝나면 지적을 먼저 두고 리뷰어 간 중복을 없애 결과를 종합한다. 겹치는 지적에 더 무게를 두고, 의견이 갈리면 직접 판단하고, 요약은 짧게 한다.

개별 백그라운드 요약이 이미 사용자에게 보인다면 통째로 다시 말하지 않는다. 통합 판정, 가장 신호가 강한 지적, 남은 불확실성을 드러낸다.

## Models

역할 기본값은 `plugins/zstack/models.json` 에서 찍어낸 것이다 (생성기가 없으니 기본값을 바꿀 때는 `models.json` 과 각 스킬의 이 절을 함께 고친다). `zstack-models.md` 덮어쓰기 시트에 맞는 역할 줄이 있으면 실행 시 그것이 각 기본값을 덮어쓴다. `/setup-zstack` 이 그 시트를 쓰고 경로를 알려 준다.

- thermos reviewers: `opus`

## Reasoning effort

덮어쓰기 시트의 역할 값은 `opus @xhigh` 처럼 모델 뒤에 reasoning effort 를 붙일 수 있다. Claude Code 의 수준: `low`, `medium`, `high`, `xhigh`, `max`. 어떤 수준이 적용되는지는 모델에 달렸다. `@` 가 없는 값은 시트의 `default effort` 줄(수준 하나 또는 `session`)을 따르고, 시트에 그 줄이 없으면 `session` 이다. Claude Code 에서 `session` 은 effort 를 정하지 않는다. 모델을 읽기 전에 접미사를 떼어낸다: `inherit-parent` 나 `auto` 는 어느 수준에서든 `model` 을 생략하고, 모델 이름은 `model` 로 넘긴다. 수준은 Claude Code `Agent` 호출의 `effort` 필드로 넘기고, 원래 쓸 `subagent_type` 은 그대로 둔다.
