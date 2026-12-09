---
name: how
description: "\"how does X work\", 무언가를 바꾸기 전의 코드 둘러보기, 위치·소유·계층 질문(\"where should this live\", \"which package owns this\", \"is this the right layer\")에 쓴다. 하위 시스템 아키텍처, 런타임 흐름, 온보딩용 멘탈 모델을 설명한다. 동기는 why 를 쓴다."
---

# How





"X 는 어떻게 동작하나?" 질문에 답하려고 코드베이스를 탐색한다.

범위가 애매하면 해석을 밝히고 탐색한다. 사용자가 방향을 바꿀 수 있다.

## 1. 설명

`subagent_type: "zstack:zzzinho-agent"` 와 `readonly: true` 로 `Agent` 서브에이전트 하나를 띄워 한 번에 탐색하고 설명하게 한다. 사용자의 질문과 이 브리프를 준다. kickoff 첫 줄과 zzzinho-mode `SKILL.md` 의 절대 경로는 `../zzzinho-mode/SKILL.md` 의 Non-negotiables "에이전트를 띄울 때" 항목대로 쓴다.

> 너는 시니어 엔지니어를 위한 아키텍처 설명을 쓴다. 코드베이스를 탐색하고, 이 영역을 모르는 시니어 엔지니어가 읽고 나서 탄탄한 멘탈 모델을 갖게 될 설명을 써라. 아키텍처를 충분히 이해해 자신 있게 그 안에서 일을 시작할 수 있어야 한다. 너는 코드베이스에 읽기 전용으로 접근한다.

## 2. 제시

서브에이전트의 출력을 제시한다. 명확성을 위해 또는 대화의 맥락을 반영해 가볍게 고치는 것은 괜찮다. 크게 다시 쓰지 않는다.
