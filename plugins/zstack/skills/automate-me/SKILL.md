---
name: automate-me
description: "\"automate me\", \"create/update/refresh my -mode skill\", \"turn/capture my preferences or working style into a skill\", 또는 에이전트가 사용자의 작업 방식을 따르길 원할 때 쓴다. plugin-dev:skill-development 와 unslop 으로 개인 -mode 스킬을 초안 잡거나 고치며, 필요하면 최근 transcript 에서 새 근거를 가져온다."
---

# Automate me






사용자의 작업 관습을 에이전트가 따를 스킬로 바꾸는 안내형 흐름이다. 결과물은 그 사용자에게 맞춘 `-mode` 스킬 하나다(예: `jay-mode`, `priya-mode`).

이 스킬은 다른 셋을 조율한다. 인라인 채굴 단계(1단계 참고), **plugin-dev:skill-development** 스킬(작성), **unslop** 스킬(문장 규율). 순서를 정할 뿐 대신하지 않는다.

## 흐름

### 0. 기존 스킬 확인

사용자의 handle 에 맞는 `.claude/skills/**/*-mode/SKILL.md` 와 `${CLAUDE_CONFIG_DIR:-$HOME/.claude}/skills/*-mode/SKILL.md` 를 재귀로 찾는다. mode 스킬은 최상위뿐 아니라 개인 카테고리 디렉터리(`.claude/skills/<handle>/`)에도 있을 수 있다. 하나라도 있으면 `AskUserQuestion` 으로 의도를 확인한다(이미 "update my skill" 같은 말을 했으면 생략).

- 기존 스킬 갱신(반복 실행의 기본값)
- 새로 시작(드물다. 하기 전에 이유를 묻는다)

갱신 모드에서는 나머지 흐름이 바뀐다.
- 1단계는 스킬이 마지막으로 수정된 뒤의 기록만 채굴한다(`git log -1 --format=%cI <path>`).
- 2단계는 처음부터 무엇을 담을지가 아니라 무엇이 바뀌었거나 빠졌는지 묻는다.
- 4단계는 기존 파일을 제자리에서 고친다. 사용자가 반박하지 않은 섹션은 보존한다. 새 근거가 있는 섹션은 고친다. 정말로 새 규칙일 때만 새 섹션을 더한다.

### 1. 기록 채굴

병렬로 띄우기 전에 현재 워크스페이스의 transcript 위치를 찾는다. Claude Code 는 `${CLAUDE_CONFIG_DIR:-$HOME/.claude}/projects/<encoded-cwd>/*.jsonl` 에 저장한다. `<encoded-cwd>` 를 손으로 만들지 말고 `node <plugin>/skills/reflect/scripts/claude-project-dir.mjs` 를 실행해 이 세션의 디렉터리를 출력한다. 그 경로만 쓴다. `${CLAUDE_CONFIG_DIR:-$HOME/.claude}/projects/` 전체를 glob 하지 않는다. 워크스페이스 경계를 넘어 관련 없는 프로젝트의 비공개 채팅을 읽게 된다.

그 범위 안에서 최근 에이전트 대화를 훑어 반복되는 패턴을 찾는다. 기록을 나눠 여러 서브에이전트를 `subagent_type: "zstack:zzzinho-agent"` 로 병렬로 띄운다(예: 최근 2-4주를 3조각으로 나눠 각 조각에 재료가 충분하게). kickoff 첫 줄과 zzzinho-mode `SKILL.md` 의 절대 경로는 `../zzzinho-mode/SKILL.md` 의 Non-negotiables "에이전트를 띄울 때" 항목대로 쓴다. 서브에이전트마다 **zzzinho-mode** 스킬의 Subagents 섹션에 따라 작업에 맞는 reasoning 수준을 고른다. 조각별 채굴 서브에이전트는 부모가 준 워크스페이스 범위 경로에서 transcript 를 읽고, 아래 신호를 찾아, 본 패턴을 근거 위치와 함께 짧은 구조화 목록으로 돌려준다. 기본으로 찾을 신호:

- 응답 선호(길이, 어조, 형식, "더 쉽게 말해" 같은 교정)
- 위임 습관(서브에이전트, 모델, 특화 워크플로, 병렬성)
- 검증 태도("끝"의 뜻, 단위 테스트 대 실제 재현, 리뷰어)
- 코드와 문장 규율(스타일, 인용하는 원칙, lint/format 도구)
- 과정 관습(worktree, commit, PR, 리뷰/merge 도구)
- 메타 선호(작업 중 스킬 고치기, 새 스킬 제안)

신호를 올리기 전에 조각 사이에서 교차 확인한다. 2개 이상 조각에서 본 패턴은 신뢰도가 높다. 하나뿐인 신호는 약하고 대개 버린다.

### 2. 사용자에게 직접 묻기

채굴은 아직 드러나지 않은 의도를 놓친다. 사용자가 처음부터 타이핑하게 하지 말고 `AskUserQuestion` 도구(구조화된 객관식)를 쓴다.

형태: 질문 한두 개에 각각 선택지 4-6개, 카테고리 질문에는 `allow_multiple: true`. 넓게 시작하고("어떤 영역이 가장 중요한가?"), 고른 영역에 대해 구체적인 선택지로 이어 묻는다. 구조화된 질문 뒤에 자유 응답 질문 하나로 선택지가 놓친 것을 잡는다.

질문 20개를 쏟아붓지 않는다.

### 3. 발견 묶기

모은 신호를 섹션으로 묶는다. 흔한 섹션(해당하는 것만 쓴다):

- **Response style**: 길이, 어조, 형식.
- **Autonomy**: 묻지 않고 어디까지 하는지, MCP 도구 사용.
- **Understand first**: 변경 범위를 잡거나 조사할 때 쓰는 스킬.
- **Subagents**: 기본값, 병렬성, 작업별 모델, 특화 워크플로.
- **Prose / code discipline**: 원칙, lint 도구, 스타일 가이드.
- **Review and verify**: 재현 태도, 검증 스킬, 실제 테스트 도구.
- **Process**: git worktree, commit, PR, 리뷰/merge 도구.
- **Skills**: 스킬 작성 습관, 스킬부터 고치기, 새 스킬 제안.

**zzzinho-mode** 스킬이 형태를 보여준다. 세밀함의 정도를 보려고 읽는다. 내용은 베끼지 않는다. 사용자의 규칙은 zzzinho-mode 의 규칙과 같지 않다.

### 4. 스킬 초안

**plugin-dev:skill-development** 스킬로 스킬을 작성한다. 위치:

- 경로: 기존 mode 스킬의 카테고리는 보존한다. 새 mode 라면 저장소에 그 handle 의 개인 카테고리가 자리 잡혀 있을 때 `.claude/skills/<handle>/<handle>-mode/SKILL.md` 를 쓴다. 아니면 기본으로 프로젝트의 `.claude/skills/<handle>-mode/SKILL.md` 를 쓴다(사용자가 개인 스킬을 원하면 `${CLAUDE_CONFIG_DIR:-$HOME/.claude}/skills/<handle>-mode/`).
- Handle: 사용자의 이름이나 사용자가 고른 식별자.
- Frontmatter `description`: "write code" 나 "review PR" 같은 일반 키워드가 아니라 사용자 이름 + `/<handle>-mode` + "그 사람 스타일로 작업" 에 걸리게 한다.
- Frontmatter 형식: `plugin-dev:skill-development` 의 YAML 규칙을 따른다. `description` 은 YAML 스칼라 하나로 둔다. 문장부호나 줄바꿈 때문에 필요하면 따옴표로 감싸거나 `description: >-` 와 들여 쓴 이어지는 줄을 쓴다.
- Frontmatter `disable-model-invocation: true` 가 기본이다. 사용자가 명시적으로 매 턴 mode 가 적용되길 원할 때만 뺀다.

### 5. 문장 다듬기

모든 줄에 **unslop** 스킬과 `plugin-dev:skill-development` 의 작성 지침을 적용한다.

초안을 사용자에게 보여주고 피드백을 받는다. 여러 번 반복할 것을 예상한다. 가차 없이 자른다. mode 스킬은 매뉴얼이 아니다.

### 6. 반영

main 에서 딴 worktree 에서 작업한다. commit 하고 PR 을 연다. main 에 바로 push 하지 않는다.

## 가드레일

- **대화 하나에 과적합하지 않는다.** 한 번 말하고 다른 때 뒤집은 선호는 잡음이다. 규칙으로 만들기 전에 여러 사례를 요구한다.
- **영리하게 굴지 않는다.** 다른 스킬 내용을 되풀이하거나, 비유를 지어내거나, 에이전트 독자에게 "시적인" 문장을 쓰는 것은 이득 없는 비용이다. 실무적으로 쓴다.
- **인라인하지 말고 참조한다.** 사용자가 기대는 다른 스킬은 발췌를 붙이지 말고 경로 참조로 둔다. 다른 곳에서 관리하는 원칙 문서도 마찬가지다.
- **섹션은 최소로.** 그 영역에 사용자만의 구체적이고 기본값이 아닌 규칙이 있을 때만 섹션을 더한다. "명확하게 소통한다" 는 섹션이 아니다. "짧은 문단. 선택지를 비교할 때는 표. 항목이 정말 나란할 때만 글머리표." 는 섹션이다.
- **관습 이름은 일반적으로.** 명령문에서는 작성자 이름이 아니라 "the user" 나 "the human" 을 쓴다.
- **대칭을 억지로 맞추지 않는다.** 적어 둘 과정 규칙이 없는 사용자라면 Process 섹션을 통째로 건너뛴다.

## 평가

`-mode` 스킬은 주관적인 결과물이다. `plugin-dev:skill-development` 식의 테스트/반복 벤치마크 루프는 여기서 쓸모가 없다. 사용자와 느낌을 확인한다. 그 사람처럼 읽히는가? 빠진 게 있는가? 그다음 낸다.

description 최적화 루프는 실제로 스킬의 트리거 정확도가 문제로 드러났을 때만 돌린다.

## 쓰지 않을 때

- 사용자가 작업 관습이 아니라 특정 작업용 스킬을 원한다: `plugin-dev:skill-development` 만 쓰고 채굴은 필요 없다.
- 사용자가 좁은 워크플로 하나를 담고 싶다(예: "commit 메시지 쓰는 방식"). 그건 mode 스킬이 아니라 일반 스킬이다.
