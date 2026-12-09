---
name: setup-zstack
description: zstack 이 역할별로 쓸 모델을 설정한다. 쓸 수 있는 모델을 찾아 override 모델 시트를 쓴다. /setup-zstack, "configure zstack models", zstack 의 모델 선택 변경, SessionStart hook 켜고 끄기에 쓴다.
---

# Setup zstack

역할별 모델 override 시트를 쓴다. zstack 스킬은 저마다 기본 모델을 본문에 적어 둔다. override 시트는 그 기본값을 실제로 쓸 수 있는 모델에 맞춘다.

설정 디렉터리는 `$CLAUDE_CONFIG_DIR` 가 있으면 그것, 없으면 `~/.claude` 다. 이 스킬은 이를 `<config>` 라 부르고, 사용자 시트는 `<config>/zstack-models.md` 다. 프로젝트 시트 `.claude/zstack-models.md` 는 저장소 루트(`git rev-parse --show-toplevel`. 저장소 밖이면 Claude Code 를 시작한 디렉터리)에 두고 저장소와 함께 commit 하며, 그 프로젝트에서 사용자 시트를 대신한다. 세션 hook 은 프로젝트 시트가 있으면 언제나 읽는다. 모델 행은 6단계가 제목 아래에 쓰는 줄을 보고 프로젝트 시트를 따르므로, 손으로 쓴 프로젝트 시트에도 그 줄이 있어야 한다. Claude Code 에는 자동으로 적용되는 규칙 장치가 없어서 직접 포함시킨다. 사용자가 `<config>/CLAUDE.md` 에 다음 같은 줄을 넣는다.

```text
@<config>/zstack-models.md
```

`<config>` 는 실제 경로로 적는다. 그러면 모든 세션에서 이 파일이 컨텍스트로 로드된다. 프로젝트 시트는 저장소 루트의 `CLAUDE.md` 에 있는 `@.claude/zstack-models.md` 로 로드된다.

## 단계

### 1. 쓸 수 있는 모델 찾기

이 세션에서 `Agent` 도구의 `model` 파라미터가 받는 모델 이름을 나열한다. 믿을 수 있는 출처는 이것뿐이다. 아래 [Models](#models) 에 있는 계열 이름이 그것이고, 각각 그 계열의 현재 모델로 돈다. 전체 모델 ID 는 거부된다. fable 은 찾았더라도 선택지에서 뺀다. 서브에이전트는 fable 로 돌리지 않고, `check-sheet.sh` 도 fable 을 거부한다. 기본 패널도 거기 있다. 패널은 계열이 서로 다르게 골랐다. 사용자에게 확인을 받고, 더 쓰고 싶은 slug 가 있으면 붙여 달라고 한다. 쓸 수 있는지 확인하지 않은 실제 slug 는 절대 쓰지 않는다. 별칭 `inherit-parent` 와 `auto` 는 찾은 slug 가 아니어도 언제나 유효하다. 둘 다 `Agent` 호출에서 `model` 을 빼는 것으로 나타내고, 그러면 그 역할은 부모 세션의 모델이 아니라 에이전트 정의의 기본값 opus 로 돈다.

### 2. 현재 상태 읽기

먼저 사용자 시트(모든 프로젝트용)를 설정할지, 프로젝트 시트(어느 머신에서든 이 저장소용)를 설정할지 묻는다. 남은 단계는 고른 시트를 쓴다.

기본 역할-모델 대응은 아래 override 시트 쓰기 단계에 있는 형식이다. 시트가 이미 있으면 읽고 그 값을 현재 선택으로 삼는다. 없으면 그 기본값에서 시작한다. `how critics`, `architect runners`, `reflect tooling`, `why investigators` 처럼 그 형식에 없는 역할의 줄은 없어진 역할이다. 지운다. 예전 시트에는 `claude-` 로 시작하는 전체 모델 ID 가 있을 수 있는데, `Agent` 도구가 거부한다. 각각을 계열 이름, 곧 `claude-` 뒤의 단어로 바꾼다.

### 3. 대응시키고 확인받기

모든 역할을 현재 모델과 함께 보여 주고, 찾은 목록에 없는 실제 slug 는 선택이 필요하다고 표시한다. 2단계에서 지우거나 고친 줄도 모두 보여 준다. 그대로 받을지, 특정 역할을 바꿀지 묻고, 선택지로 찾은 모델과 `inherit-parent`, `auto` 를 준다. 자유 입력보다 `AskUserQuestion` 을 쓴다. 패널 역할(arena runners, interrogate reviewers, push-back critics)의 값은 목록이고, 별칭 항목까지 포함해 항목마다 서브에이전트가 하나씩 돈다. 그래서 목록 길이가 개수를 정한다. `arena cross-judge pool` 도 목록이지만 Arena 는 판정자를 하나만 돌린다. 부모와 다른 계열의 값만 목록 순서대로 시도하므로 선호 순으로 놓는다. `inherit-parent` 나 `auto` 값은 판정하지 않는다. `swarm workers` 는 경주나 비교가 갈래마다 다른 모델을 정하지 않는 한 모든 워커의 기본 모델이다.

다음으로 기본 reasoning effort, 곧 `default effort` 줄을 묻는다. 부모 세션의 effort 를 따르는 `session` 이거나 [Models](#models) 에 있는 수준 중 하나다. 거기 적힌 기본값에서 시작한다. 접미사가 없는 역할 값은 모두 이 수준으로 돈다. 그다음 다른 수준으로 돌릴 역할이 있는지 묻는다. 역할 값은 `<slug> @xhigh` 처럼 slug 뒤에 수준을 붙일 수 있고, 패널 항목은 `<slug> @xhigh, <slug> @max` 처럼 항목마다 따로 붙인다. 각 수준은 dispatch 의 effort 로 넘어가므로 세션을 바꾸지 않아도 선택이 유지된다. 기본 effort 면 접미사를 붙이지 않는다.

### 4. 세션 hook 이 작업을 라우팅할지 정하기

플러그인의 `SessionStart` hook 은 시작, 재개, clear, compact 때 zzzinho-mode 지침을 주입한다. hook 을 켜 둘지 묻는다. 기본은 켜짐이다. 답은 시트의 `session hook` 줄, 곧 `on` 이나 `off` 다. 시트나 줄이 없으면 hook 이 주입한다. 환경에 `ZSTACK_SESSION_HOOK=off` 가 있으면 시트와 상관없이 hook 이 꺼진다. Claude Code 클라우드 세션(`CLAUDE_CODE_REMOTE=true`)은 빈 홈에서 시작하므로 거기서 쓴 사용자 시트는 다음 세션에 닿지 않는다. 거기서 hook 을 끄려면 사용자에게 클라우드 환경 설정에 `ZSTACK_SESSION_HOOK=off` 를 넣거나 프로젝트 시트를 commit 하라고 알린다.

### 5. 검증

쓰는 실제 slug 는 모두 찾은 목록에 있어야 한다. `inherit-parent` 와 `auto` 는 언제나 통과한다. slug 는 `@<level>` 접미사를 뺀 채로 검증하고, 수준은 [Models](#models) 의 effort 수준과 대조한다. `default effort` 값은 그 수준 중 하나거나 `session` 이다. 고른 실제 slug 나 수준을 쓸 수 없으면 멈추고 다시 묻는다.

### 6. override 시트 쓰기

아래 형식으로 시트를 쓴다. 다시 돌려도 결과가 같도록 파일 전체를 덮어쓴다. 프로젝트 시트에는 제목 아래에 이 줄도 넣는다. 두 시트를 모두 로드한 세션이 어느 쪽을 따를지 알게 하려는 것이다: `This project's sheet. In this repository it replaces the user's zstack-models.md; ignore that sheet's lines.`

```markdown
# zstack model configuration

Per-role model overrides for zstack skills. Each zstack SKILL.md names its defaults in a Models section; the values here override those defaults. Delete a line to fall back to the skill default. A value of `inherit-parent` or `auto` omits `model` from the `Agent` call, so that role runs on the agent definition's default, opus, not on the parent session's model; `fable` is never valid; an alias entry in a panel list still counts toward that panel's fan-out. A model may carry a reasoning effort, as in `opus @xhigh` (levels: low, medium, high, xhigh, max); the role's subagent then runs at that level, each entry of a panel list on its own. `default effort` sets the level for a value without one; `session` starts from the parent session's effort. `session hook: off` stops the zstack routing hook from injecting the zzzinho-mode mandate; any other value, or no line, leaves it on. Setting `ZSTACK_SESSION_HOOK=off` in the environment also keeps the hook off.

feature, refactoring: sonnet
bug-fix: opus
perf-issue: opus
hillclimb: opus
judgment and prose: opus
strongest judgment: opus
arena runners: opus, sonnet, haiku
arena cross-judge pool: opus, sonnet, haiku
swarm workers: opus
interrogate reviewers: opus, sonnet, haiku
thermos reviewers: opus
no-comments reviewer: opus
push-back critics: opus, sonnet

default effort: session
session hook: on
```

### 7. 연결하기

`<config>/CLAUDE.md` 가 아직 `<config>/zstack-models.md` 를 포함하지 않으면 `@~/.claude/zstack-models.md` 처럼 시트의 실제 경로를 적은 `@` 줄을 덧붙여, 모델 행이 모든 세션에서 로드되게 한다. 프로젝트 시트라면 대신 저장소 루트의 `CLAUDE.md` 에 `@.claude/zstack-models.md` 가 없을 때 덧붙이고, 사용자에게 두 파일을 commit 하라고 알린다.

### 8. 확인

override 를 어디에 썼는지, 모델 행이 어떻게 로드되는지, 플러그인 hook 이 켜져 있는지 사용자에게 알린다. 환경에서 `ZSTACK_SESSION_HOOK` 가 `off` 면 시트보다 그것이 우선해 hook 이 꺼져 있다고 말한다. 이 스킬을 다시 돌리면 override 시트가 갱신된다.

### 9. 검증 스킬 제안 (선택)

프로젝트에 실제 앱을 돌려 증명할 방법(프로젝트의 `verify` 나 `verify-*` 스킬, 또는 기존 하네스)이 있는지 본다. 없으면 한 번만 제안한다: "에이전트가 사용자처럼 앱을 돌려 변경이 동작하는지 증명할 수 있게 프로젝트 로컬 검증 스킬을 만들까요? /create-verification-skill 로 만들 수 있습니다." 좋다고 하면 [`/create-verification-skill`](../create-verification-skill/SKILL.md) 을 호출한다. 싫다고 하면 더 권하지 않고 넘어간다.

### 10. 형식 검증 스킬 제안 (선택)

프로젝트에 이미 형식 검증 스킬(코드에 대해 model checker, 증명, 다른 검증기를 돌리는 프로젝트 스킬)이 있는지 본다. 없으면 한 번만 제안한다: "테스트가 닿는 경우만이 아니라 범위 안의 모든 경우에 코드의 핵심 속성이 성립함을 에이전트가 증명할 수 있게 형식 검증 스킬을 만들까요? /create-formal-verification-skill 로 만들 수 있습니다." 좋다고 하면 [`/create-formal-verification-skill`](../create-formal-verification-skill/SKILL.md) 을 호출한다. 싫다고 하면 더 권하지 않고 넘어간다.

## Models

`plugins/zstack/models.json` 에서 찍어 낸다 (생성기가 없으니 기본값을 바꿀 때는 `models.json` 과 각 스킬의 이 절을 함께 고친다).

- 쓸 수 있는 Claude 모델: `opus`, `sonnet`, `haiku`
- 기본 패널: `opus`, `sonnet`, `haiku`
- reasoning effort 수준: `low`, `medium`, `high`, `xhigh`, `max`
- 기본 reasoning effort: `session`
- 단일 역할 기본값: `opus`
