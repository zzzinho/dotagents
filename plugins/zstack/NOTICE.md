# NOTICE

이 플러그인은 [michael-denyer/pstack-claude](https://github.com/michael-denyer/pstack-claude) 의 `plugins/pstack/` 을 가져와 한국어로 옮기고 고친 것이다. 원본은 Lauren Tan(poteto) 의 [pstack](https://github.com/cursor/plugins/tree/main/pstack) 이다. 라이선스는 MIT 이고 원문은 `LICENSE` 에 있다.

## 고친 내용

- 이름: pstack → zstack, poteto-mode → zzzinho-mode, poteto-help → zzzinho-help, poteto-agent → zzzinho-agent, setup-pstack → setup-zstack, `pstack-models.md` → `zstack-models.md`, `PSTACK_*` 환경 변수 → `ZSTACK_*`.
- 모델: 서브에이전트에 fable 을 쓰지 않는다. `strongest` 등급은 opus, `panel` 은 opus·sonnet·haiku 다. zstack 에이전트 넷의 기본 모델을 `model: opus` 로 정했다. 그래서 `inherit-parent`·`auto` 는 부모 모델이 아니라 opus 로 돈다.
- Claude Code 전용으로 줄였다. 다른 런타임(Codex, Copilot, Muse, Antigravity, Vibe, Pi, OMP, Grok, Kimi, MiniMax, OpenCode 등)용 파일·hook·매핑 문서와 안내를 지웠다. Pi 용 `lib/` 도 지웠다.
- 문서는 한국어로 옮겼다. `skills/statechart/scripts/test/**/report.md` 는 테스트 기대값이라 영어 그대로 둔다.
- 과한 테스트 방지: test-behavior-not-implementation 에 보호 코드를 실제로 없애 보는 확인을, thermo-nuclear-code-quality-review 와 `worker.md` 에 겹치는 테스트 지적을 더했다. Refactoring 플레이북에는 리팩터링 때문에 쓴 고정 테스트를 끝에 정리하는 단계를 더했다.
- 원칙과 플레이북 구분: 규칙을 원칙, 플레이북, 참고 자료 가운데 어디에 둘지 정하는 기준을 Authoring a skill 플레이북에 적었다. 여러 플레이북에 되풀이되던 "도움이 될지도 모르는" 변경 규칙은 laziness-protocol 로, "Inconclusive" 규칙은 prove-it-works 로 모았다. Bug fix 는 fix-root-causes 를, Perf issue 는 explain-the-number 를 가리킨다.
- PR 제목·본문 규칙은 Opening a PR 플레이북에만 둔다. `worker.md` 는 그 파일을 가리킨다.

## 사용자가 다듬은 스킬

architect, deslop, swarm, arena, blast-radius, correct, why, tdd, benchmark-checklist 는 원본이 아니라 사용자가 다듬은 판을 옮겼다.

- 다른 도구용 안내, `pstack-models.md` 의존, `unslop`·`how`·playbook 참조를 걷어냈다.
- architect 에 타입·경계·도메인 모델링 원칙을 두 문장으로 넣었다.
- swarm·arena 에 코끼리-금붕어 역할 구분을 넣었다 (근거: google/elephant-goldfish-model). 금붕어(워커·후보·판정자)는 `model: "opus"`, `effort: "medium"` 으로 띄운다. 결론 숨기기는 판단 역할 금붕어에만 적용한다. arena 판정자를 다른 계열 모델로 두던 규칙은 지웠다. swarm 은 사용자가 부르지 않아도 필요할 때 스스로 쓰도록 쓰는 때와 쓰지 않는 때를 description 에 적었다.

## 서브에이전트 타입

- 원본(fe58aa5 기준)은 swarm·arena·interrogate·how 의 서브에이전트를 `general-purpose` 로 띄우고, poteto-mode 는 "Routed workflow skills (`interrogate`, `swarm`) set their own `subagent_type`. Respect it." 라고 한다.
- zstack 은 스킬과 플레이북이 띄우는 서브에이전트를 모두 `zstack:zzzinho-agent` 로 띄운다. 전용 에이전트(`zstack:comment-sicko`, thermo-nuclear 리뷰 서브에이전트 둘)를 이름으로 지정한 곳만 예외다. 각 호출 지점의 kickoff 는 zzzinho-mode 의 Non-negotiables "에이전트를 띄울 때" 항목을 따른다. `scripts/test.sh` 가 `general-purpose` 로 띄우는 문장이 다시 생기는 것을 막는다.

## 코끼리와 금붕어

- 원본 pstack 은 Feature·Bug fix 에서만 구현을 위임하라고 하고, Investigation·Refactoring·Prototype·Authoring a skill 은 메인 세션이 직접 하게 돼 있었다.
- zstack 은 zzzinho-mode 에 Roles 절을 두어 메인 세션을 코끼리로 두고, 작은 작업이 아니면 전부 금붕어(`zstack:zzzinho-agent`)에게 맡긴다.

## 새로 더한 스킬

- push-back: 원본에 없다. 사용자가 한 말을 opus 와 sonnet 비평가가 따로 비평하고 종합한다. 모델 역할 `push-back critics` 를 `models.json`, `setup-zstack/scripts/sheet.awk`, setup-zstack 시트 예시에 함께 더했다.
- maru-listing: 원본에 없다. 홈랩 서비스의 웹 UI 가 새로 생기거나 노출되면 maru 입점 여부를 사용자에게 묻게 한다. SessionStart hook 문구와 zzzinho-mode 의 `worker.md` 가 이 스킬을 가리킨다.

## 새로 더한 원칙

- single-responsibility-open-closed: 원본에 없다. 코드를 쓰거나 고칠 때 항상 SRP 와 OCP 를 만족하게 하는 사용자 규칙이다. zzzinho-mode Principles 의 Architecture 묶음에 넣었다.
- table-driven-tests-as-documentation: 원본에 없다. 테스트는 test table 로 쓰고, 틀릴 수 있는 동작만 대상으로 삼아 성공과 실패를 갖추고, 설명서처럼 읽히게 하고, 중복되거나 느리거나 준비 코드가 과한 테스트 없이 가볍게 유지하는 사용자 규칙이다. zzzinho-mode Principles 의 Verification 묶음에 넣었다. `agents` 플러그인의 go-expert·swift-expert 에 있던 테스트 작성 규칙을 이리로 합쳤고, 두 에이전트는 frontmatter 의 `skills` 로 이 원칙과 test-behavior-not-implementation 을 읽는다.

## 새로 더한 플레이북

- infra: 원본에 없다. `agents` 플러그인의 infra·ops 에이전트 규칙(레이어 판별, 의존성 순서, GitOps 원칙, 작업 컨벤션, 보고 양식)을 zzzinho-mode 플레이북으로 옮겼다. 사용자가 인프라 작업 중 내린 지시를 더했다. 레이어 판별, 의존성 순서, 파일 컨벤션은 `zzzinho-mode/references/infra.md` 에 있고 플레이북의 단계가 가리킨다.
