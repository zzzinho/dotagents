### 기능 (Feature)

**설계는 네가 책임진다. 계획하고, 리뷰하고, 검증한다.** 구현은 위임한다. 주도권은 쥐고 있는다.

1. 영향받는 하위 시스템을 추적한다.
2. 형태는 `architect` 로 잡는다.
3. throughput checkpoint 를 할 일 항목 네 개로 쓴다. 정말 해당하지 않는 차원(파일 하나, 병렬 없음)도 항목을 빼지 말고 `n/a: <reason>` 으로 남긴다:
   - **막는 첫 단계.** 병렬로 띄우기 전에 도는 게이트. 안 되면 계획이 무너질 사실(외부 자료를 쓸 수 있는지, 약관, 접근 권한)은 시안과 구현보다 먼저 확인한다.
   - **독립 작업 흐름.** 겹치지 않는 파일, 서비스, 계층은 병렬화한다. 공유 쓰기는 직렬화한다.
   - **공유 가변 상태.** 기본은 대상을 나누는 것이다(**separate-before-serializing-shared-state** 원칙 스킬). 진짜 불변식이 있을 때만 직렬화한다.
   - **가장 작은 안전한 분해.** 워커 하나가 최선이면 이유를 댄다.
4. 코드 작성은 설정한 feature 모델(기본값은 zzzinho-mode 의 Models 섹션)을 쓰는 서브에이전트에 구체적인 범위와 함께 위임한다. 범위는 파일 경로, 이름 붙인 데이터 형태와 **principle-model-the-domain** 에 따른 그 조직 구조(흩어진 boolean 대신 상태 기계, 분기 대신 테이블·레지스트리, 반복되는 형태 가정 대신 타입 모델)를 위임받은 쪽이 로직을 쓰기 전에 정해두고, 성공 기준을 담는다. 각 서브에이전트의 추론 수준은 Subagents 섹션에 따라 일에 맞게 고른다. 구현에 유효한 형태가 여럿이면(에러 처리, 추상화 계층, 테스트 구조) **arena** 스킬로 위임해 러너들이 대안을 드러내고 교차 판정이 선택을 지키게 한다. 필수다. 이유를 대고 건너뛰는 탈출구는 없고, Laziness Protocol 도 이를 무시하지 못한다(얻는 것은 줄인 줄 수가 아니라 리뷰 분리다). 서브에이전트를 띄울 수 없는 서브에이전트는 같은 리뷰 분리를 지키며 diff 를 직접 맡아 이를 충족한다. 중첩 에이전트를 기다리는 "대기 중" 답변은 없다. **파일을 쓰는 위임 대상마다 자기 worktree 를 준다**(`isolation: "worktree"` 로 띄우거나 전용 branch 를 준다). 위임 대상이 아직 쥐고 있는 worktree 에서 파일을 쓰거나 테스트를 돌리지 않는다. Claude Code 에서 `isolation: "worktree"` 는 `worktree.baseRef` 설정이 `"head"` 가 아니면 remote 기본 branch 에서 딴다. 위임 대상이 기본 branch 에 없는 commit 위에서 작업해야 하면 그것을 commit 하고, `git worktree add <path> -b <delegate-branch> HEAD` 로 worktree 를 만들고, 브리프에 그 base commit 을 적는다. 브리프 문장으로 파일을 막는 것은 잠금이 아니다(**principle-separate-before-serializing-shared-state**). 수술하듯 고치고, upstream 에서 온 파일은 원본에 다시 맞춘다. 공유 primitive 개선은 모든 사용처로 옮기고 각각 검증한다. commit 은 자주 한다.
5. 맞는 surface 에서 검증한다. "Inconclusive" 나 다른 surface 는 통과가 아니다. 표시한다.
6. 작고 순서 있는 commit 들로 rebase 한다. 후속 작업은 stack 으로 쌓는다.
   **sequence-verifiable-units** 원칙 스킬로 작은 단위마다 만들고, 검증하고, commit 한 뒤 다음으로 간다.
7. 설계에 이견이 있으면 출시 전에 `interrogate` 한다.
8. **Opening a PR** 를 실행한다.

코드가 엮인 작업(기능 하나, migration 하나)은 checkpoint 를 품은 주인 하나에게 간다. 그 주인은 막는 단계가 끝난 뒤 내부에서 병렬로 띄운다. 부모 수준의 병렬화는 독립 산출물을 내는 조각(서로 상관없는 요청, 감사, 하위 시스템을 가로지르는 조사, 경쟁 실험)을 위한 것이다. 단계 경계마다 checkpoint 를 다시 쓴다. 중단을 이어 붙이지 말고 새 주인을 띄운다.

**답변:** 만든 것, 고른 것과 이유, throughput checkpoint, 열린 결정. 설계 대안은 표로.
