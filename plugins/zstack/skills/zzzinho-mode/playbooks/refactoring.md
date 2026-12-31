### 리팩터링 (Refactoring)

드라이버 스킬은 [zzzinho-mode 의 Non-negotiables](../SKILL.md#non-negotiables) 로 정한다.

**계약은 네가 책임진다. 구조는 바뀐다. 동작은 바뀌지 않는다.** 동작을 더하는 Feature, 동작을 바로잡는 Bug fix 와 다르다.

정리하다가 빠진 기능이나 진짜 버그가 드러나면 떼어내고, 고정한 계약에 맞춰 구조 변경부터 출시한다. 재설계도 되지만 그렇다고 밝히고 Feature 로 보낸다. 크거나 여러 곳을 가로지르는 구조 작업은 **figure-it-out** 스킬 몫이다. 이 플레이북은 작거나 중간 크기 변경을 다룬다.

1. 동작 계약부터 고정한다. 영향받는 하위 시스템을 추적해 계약을 알아내고, 구조를 옮기기 전에 현재 동작을 잡는 characterization 테스트, 스냅샷, 동등성 하네스를 쓴다. 커버리지가 없는 영역이면 구조를 건드리기 전에 고정부터 쓴다. 타입 검사와 lint 는 고정이 아니다.
2. **principle-model-the-domain** 에 따라 코드에 빠진 구조에 이름을 붙인다. 형태가 이미 분명하고 국소적이면 지루한 코드는 그대로 둔다. 모양을 바꾸면 분기나 잘못된 상태가 지워져야 하고, 간접 계층이 늘어서는 안 된다.
3. 목표 형태에 이름을 붙인다. 오늘 만든다면 모듈 배치, 타입, 호출 그래프가 어때야 하는지 적는다(**principle-foundational-thinking**, **principle-redesign-from-first-principles**). 목표가 함수 경계를 넘으면 옮기기 전에 **architect** 스킬로 형태를 잡는다.
4. 더하기 전에 뺀다. 새 형태를 들이기 전에 죽은 코드를 지우고, 호출자가 하나인 래퍼를 접고, 중복 검증기를 빼고, 고아 참조를 없앤다(**principle-subtract-before-you-add**). 목표 형태에 닿는 가장 작은 변경을 출시한다(**principle-laziness-protocol**). "도움이 될지도 모르는" 추측성 정리는 되돌린다.
5. 동작을 보존하는 작은 단계로 옮기고, 매 단계 고정이 green 을 유지하게 한다. API 를 바꾸면 같은 차례에 모든 호출자를 옮기고 옛 API 를 지운다(**principle-migrate-callers-then-delete-legacy-apis**). 호환성 shim 도, 옛 경로와 새 경로의 병행도 없다. 이름 바꾸기는 모두 실제 파일에서 확인한다. 이름 바꾸기는 문자열, 문장, 역참조 속의 사용처를 조용히 놓친다. 구조를 옮기는 수정은 설정한 refactoring 모델(기본값은 zzzinho-mode 의 Models 섹션)을 쓰는 서브에이전트에 구체적인 범위(파일 경로, 옮기는 이름, 지켜야 할 동작)와 함께 위임한다. 각 서브에이전트의 추론 수준은 Subagents 섹션에 따라 일에 맞게 고른다.
6. "컴파일된다" 가 아니라 실제 산출물에서 동작이 그대로임을 증명한다(**principle-prove-it-works**). 큰 변경이면 동등성 검사를 돌린다. 옛 출력과 새 출력을 diff 하는 스크립트, 기록한 baseline 을 새 코드에 재생하기, 관련 드라이버 스킬로 맞는 surface 에서 smoke 실행.
7. 변경이 남길 가치가 있는지 확인한다. 성공 척도는 읽는 사람의 부담 감소다(**principle-minimize-reader-load**). diff 가 어디서도 읽는 부담을 줄이지 않으면 되돌린다.
8. 이 리팩터링 때문에 쓴 고정 테스트를 정리한다. 다른 테스트가 못 잡는 결함을 잡는 것만 기존 table 의 행으로 합치고 나머지는 지운다(**principle-table-driven-tests-as-documentation**). 리팩터링 전부터 있던 테스트는 대상이 아니다.
9. 작고 순서 있는 commit 들로 rebase 한다. 빼기 commit, 그다음 모양 바꾸기, 그다음 후속 정리. **sequence-verifiable-units** 원칙 스킬로 나눠 동작을 보존하는 조각마다 green 을 유지한 뒤 다음으로 간다. **Opening a PR** 를 실행한다.

**답변:** 바뀐 구조, 기준으로 삼은 고정, 동등성 증명, 읽는 부담의 변화, 출시한 것과 되돌린 것. 새 동작은 없다.
