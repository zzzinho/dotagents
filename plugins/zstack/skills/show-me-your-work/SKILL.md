---
name: show-me-your-work
description: "오래 걸리거나 사람이 지켜보지 않는 작업에 검토할 수 있는 결정 기록을 남긴다. 결정마다 한 행(무엇을, 왜, 근거, 결과)인 TSV 로그다. 기본은 로컬에만 두고, 검토자가 결과를 믿는 데 기록이 필요하면 commit 한다. /show-me-your-work, 자율 실행이나 여러 단계 실행, 사람이 자리를 비운 뒤 검토할 작업에 쓴다."
---

# Show me your work

정본 로그를 하나만 둔다.

## 형식

TSV 파일 하나, 결정마다 한 행이다. 셀은 한 줄로 둔다. 근거는 설명이 아니라 가리키는 위치다.

새 로그는 `references/decision-log-template.tsv`(헤더 행)를 복사해 시작한다. 열은 다음과 같다.

- **ts.** ISO8601 시각.
- **phase.** 단계나 작업 갈래.
- **decision.** 고르거나 한 일, 한 줄.
- **why.** 쉬운 말로 쓴 이유. 원칙 때문이었다면 전문어 태그가 아니라 쉬운 말로 쓴다.
- **evidence.** 증명하는 링크나 경로: commit SHA, PR 번호, `file:line`, 산출물·trace·스크린샷 경로. 문단은 절대 쓰지 않는다.
- **result.** 결과나 완료 조건 상태: `tests green`, `reverted`, `pixel-diff 0`, `INCONCLUSIVE`, `open`.

예시다. 검토자가 한눈에 읽도록 쉬운 말로 썼다.

```
ts	phase	decision	why	evidence	result
2026-05-24T09:02:00Z	frame	counted the work first, about 100 components and roughly 75 hours	wanted to know the size before starting a long run	commit 3a9f1c2	found 5 things to sort out before starting
2026-05-24T09:40:00Z	harness	took screenshots of the old version before changing anything	so we can compare old against new and catch any visual change	scripts/snapshot.sh, baseline/	saved 120 reference screenshots
2026-05-24T11:15:00Z	widget	moved the widget styles over without changing how it looks	keep the change small and the result identical	commit 7c21e0a, pixel-diff 0	looks identical, tests pass
2026-05-24T12:30:00Z	widget	threw out a helper's work because its screenshots were blank	checked the real files instead of trusting its summary	worktree reset	reverted, tightened the instructions for next time
```

## 행 남기기

동료에게 한 일을 말하듯 쓴다. 쉬운 말, 구체적인 행동, AI 말투나 추상적인 전문어는 쓰지 않는다(**unslop** 스킬은 로그 글에도 적용된다).

도우미 `scripts/log.sh <logfile> <phase> <decision> <why> <evidence> <result>` 를 쓴다. `ts` 를 찍고, 처음 쓸 때 헤더를 쓰고, 섞여 든 탭·줄바꿈을 지우고, `=`, `+`, `-`, `@`, `"` 로 시작하는 셀 앞에 작은따옴표를 붙인다. 맨 `printf` 로 행을 덧붙여도 되지만, 셀이 생성되거나 사용자가 준 글에서 오면 같은 바이트를 조심한다.

도우미는 직접 부르거나 셸 함수로 부른다. `L="bash <path>/log.sh"; $L ...` 처럼 변수에 담은 명령 문자열은 zsh 에서 실패한다. zsh 는 따옴표 없는 변수를 단어로 나누지 않는다.

모든 행동이 아니라 결정 지점과 체크포인트를 남긴다: 고른 갈림길, 검증 결과와 함께 끝낸 단위, 계기와 함께 한 방향 전환이나 revert, 드러난 막힘, 고친 게이트. 루프 실행은 반복마다 한 행이다. 사소하거나 뻔한 것은 건너뛴다.

실행 하나는 에이전트 대화 하나이고, 그 뒤 턴과 그 요약까지 포함한다. 이어받기, 교체된 에이전트, 새 채팅은 새 실행을 시작한다. 이미 행이 있는 로그에 실행이 행을 더할 때, 그 첫 행은 phase 가 `start` 이고, 다른 실행의 `start` 행 뒤 첫 행도 그렇다. 그래서 이후 턴에 로그로 돌아온 실행은 먼저 로그의 마지막 행들을 읽어 그사이 다른 실행이 썼는지 본다. `start` 행은 그 앞에서 이 실행이 쓰지 않은 행들의 `ts` 범위를 적고, evidence 에는 에이전트 id 같은 이 실행의 이름을 적는다. phase `start` 는 다른 데 쓰지 않는다.

## 두는 곳

기본으로 로그는 commit 하지 않는 작업 산출물이다. 작업 디렉터리의 `decisions.tsv` 에 두거나, 여러 작업이 동시에 돌면 `.audit/<task-slug>.tsv` 에 두고, git 에서 뺀다.

검토자가 결과를 믿는 데 기록이 필요할 만큼 큰 작업일 때만 commit 한다.

## 규칙

- 덧붙이기만 한다. 잘못한 판단은 그것을 대신하는 새 행으로 바로잡는다. 기록은 절대 고치거나 지우지 않는다.
- 일회성 수작업보다 commit 된 스크립트가 만든 근거를 쓴다(**encode-lessons-in-structure** 원칙 스킬).
- 다음 단계나 재실행에 필요한 것(가드, 래퍼, 게이트 입력)은 세션 임시 공간이 아니라 commit 되거나 세션 밖에 있는 곳에 둔다. 실행이 스스로 정한 규칙을 어긴 일이 두 번째로 기록되면, 다음 행은 약속이 아니라 만들어 둔 가드여야 한다.

## 로그를 transcript 와 대조하기

실행이 끝나면 넘기기 전에 로그가 사실을 말했는지 확인한다. Claude Code 의 프로젝트별 transcript 디렉터리 `${CLAUDE_CONFIG_DIR:-$HOME/.claude}/projects/<encoded-cwd>/` 에서 이 실행의 transcript 를 읽는다. 경로는 `node <plugin>/skills/reflect/scripts/claude-project-dir.mjs` 가 출력한다. `${CLAUDE_CONFIG_DIR:-$HOME/.claude}/projects/` 전체를 glob 하지 않는다. 상관없는 개인 대화를 읽게 된다. 이 실행의 행들을 실제로 일어난 일과 하나씩 맞춰 본다. 각 구간은 이 실행의 `start` 행에서, 또는 이 실행이 로그를 만들었다면 첫 행에서 시작해 다른 실행의 다음 `start` 행에서 끝난다.

- 모든 행이 실제 결정이나 행동에 대응하는지 확인한다.
- 각 행의 근거가 열리고 행이 주장하는 것을 보여 주는지 확인한다.
- 작업을 좌우했지만 기록되지 않은 갈림길, 방향 전환, 버린 접근은 빠진 것이다. 추가한다.

이야기가 아니라 로그를 바로잡는다. 대조는 지어낸 행이라도 절대 고치거나 지우지 않는다. 행이 실제 결정도 실제 행동도 아니거나, 주장이나 근거가 틀렸으면, 실제로 일어난 일과 열리는 위치를 적은 행을 더해 그 행을 대신한다. 이 대조는 이 실행의 구간 밖 행은 보지 않는다. 이 실행의 작업에서 그중 하나가 틀렸다고 드러나면 다른 잘못된 판단처럼 새 행으로 대신한다.

## 다른 모델로 기록 검토하기

넘기기 전에 작업한 모델과 다른 계열의 모델로 서브에이전트를 `subagent_type: "zstack:zzzinho-agent"` 로 띄운다. kickoff 첫 줄과 zzzinho-mode `SKILL.md` 의 절대 경로는 `../zzzinho-mode/SKILL.md` 의 Non-negotiables "에이전트를 띄울 때" 항목대로 쓴다. 자기 검토로 대신할 수 없다. 서브에이전트는 감사 기록과 실행의 transcript 를 읽고 사용자가 주의할 점을 짚는다. 작업을 다시 하는 게 아니라 아쉽거나 위험한 것을 훑는다. 서브에이전트마다 일에 맞는 reasoning 수준을 **zzzinho-mode** 스킬의 Subagents 섹션대로 고른다.

- 근거가 약하거나 없는 결정.
- 건너뛰었거나 transcript 에 증거 없이 했다고만 한 검증 단계.
- 돌아보면 위험한 선택(성급함, 범위 늘리기, 증상 덮기).
- 대충 훑으면 사용자가 놓칠 빈틈.

기록을 만든 실행의 모든 응답은 "Attention" 섹션으로 끝난다. 첫 줄에 검토자 모델을 따로 쓰고(`reviewed by <model>`), 그다음 지적마다 특정 행이나 순간을 가리킨다. "No flags" 도 유효한 값이다. 모델 이름은 아니다.

넘기지 않고 한 번 마무리한 뒤에도 계속 가는 실행은 그 마무리마다 위의 대조와 이 검토를 돈다. 그 대조는 지난번 이후 쓴 행을 다룬다. `reviewed by` 줄에는 단위의 코드 리뷰어가 아니라 기록을 읽은 모델을 적는다.

## 기록 검토하기

위에서 아래로 읽고, 근거 위치를 따라가고, 군데군데 확인한다. GitHub 는 commit 된 TSV 를 표로 보여 준다. 터미널에서는 `column -s$'\t' -t decisions.tsv` 로 본다.

## 이 스킬 조합하기

다른 스킬은 감사 기록을 새로 만들지 말고 여기로 보낸다. 이름으로 가리키고 형식은 이 스킬에 맡긴다. 열을 다시 적지 않는다.
