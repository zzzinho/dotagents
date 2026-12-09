---
name: interrogate
description: "\"interrogate\", \"adversarial review\", \"multi-model review\", \"challenge this\", \"stress test this code\", \"find blind spots\", \"tear this apart\" 에 쓴다. 적대자들이 변경이나 설계를 깨뜨리려 하고, 실행으로 증명된 지적만 남는다."
---

# Interrogate





적대자들이 변경이나 설계를 깨뜨리려 한다. 지적은 실행으로 증명될 때만 남는다. 지적을 보고한다. 수정은 적용하지 않는다.

## 틀 잡기

범위는 사용자가 지정한 것이다. 지정이 없으면 base branch 와의 merge base 부터 working tree 까지의 branch diff 다. 사용자 메시지, commit, PR 설명에서 의도를 **in-your-own-words** 스킬로 말한다. 의도가 불분명하면 사용자에게 묻는다.

## 병렬로 띄우기

적대자는 [Models](#models) 의 `interrogate reviewers` 줄(모델 시트가 있으면 그 줄)에 적힌 모델마다 하나씩, 한 메시지에서 `subagent_type: "zstack:zzzinho-agent"`, `run_in_background: true` 로 띄운다. kickoff 첫 줄과 zzzinho-mode `SKILL.md` 의 절대 경로는 `../zzzinho-mode/SKILL.md` 의 Non-negotiables "에이전트를 띄울 때" 항목대로 쓴다. 각 적대자에게 자기 worktree 를 주고, 범위의 commit 안 된 변경을 그 worktree 에 복사한다. 적대자는 금붕어다. 새로 띄우고, 범위와 의도와 아래 브리프만 준다. 코끼리(이 세션)의 판단은 주지 않는다.

> 이 변경을 깨뜨려라. 각 지적은 실제 코드에 대한 실행으로 증명한다. 실패하는 테스트, 재현 스크립트, 잘못된 동작을 보여주는 명령 출력 같은 것이다. 설계나 계획이면 프로토타입을 돌리거나 현재 트리를 찔러본다. 재현물은 자기 worktree 에 둔다. 각 지적은 제목, 정확한 명령, 그 명령이 출력한 내용, 의도가 요구하는 출력으로 보고한다. 실행하지 않은 것은 빼라. 스타일, 이름, 구조, 앞으로의 변경이 있어야 문제가 되는 위험이 여기에 든다. 지적이 없는 것도 유효한 결과다.

## 검증

arena Phase F 에 따라 각 지적의 명령을 다시 실행해 검증한다. 출력이 실패를 보여주고 그 실패가 의도를 깨뜨리면 지적을 남긴다. 나머지는 버린다. 근본 원인이 같은 지적은 합친다.

arena Phase C, D, E 는 건너뛴다. 적대자마다 다른 실패를 찾으므로, 판정은 적대자 하나의 목록이 아니라 검증된 지적을 모두 남긴다.

## 출력

- **Intent**: 다시 말한 의도.
- **Findings**: 검증된 지적마다 명령, 출력, 의도를 어떻게 깨뜨리는지, 찾아낸 적대자. 남은 게 없으면 "no verified findings" 라고 쓴다.
- **Dropped**: 적대자마다 버린 지적 수와 이유.

## Models

역할 기본값. `plugins/zstack/models.json` 에서 찍어낸 것이다 (생성기가 없으니 기본값을 바꿀 때는 `models.json` 과 각 스킬의 이 절을 함께 고친다). `zstack-models.md` 덮어쓰기 시트에 같은 역할 줄이 있으면 실행 시 각각을 덮어쓴다. `/setup-zstack` 이 그 시트를 쓰고 경로를 알려준다.

- interrogate reviewers: `opus`, `sonnet`, `haiku`

## Reasoning effort

덮어쓰기 시트의 역할 값은 `opus @xhigh` 처럼 모델 뒤에 reasoning effort 를 붙일 수 있다. Claude Code 의 수준: `low`, `medium`, `high`, `xhigh`, `max`. 어느 수준이 적용되는지는 모델에 따라 다르다. `@` 가 없는 값은 시트의 `default effort` 줄(수준 하나나 `session`)을 따르고, 그런 줄이 없으면 `session` 이다. Claude Code 에서 `session` 은 effort 를 설정하지 않는다. 모델을 읽기 전에 접미사를 떼어낸다. `inherit-parent` 나 `auto` 는 어느 수준에서도 `model` 을 생략하고, 모델 이름은 `model` 로 넘긴다. 수준은 dispatch 의 effort 필드로 넘기고, 원래 쓸 `subagent_type` 은 그대로 둔다. Claude Code `Agent` 호출에서는 `effort` 다.
