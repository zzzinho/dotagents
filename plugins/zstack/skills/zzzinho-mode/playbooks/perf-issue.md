### 성능 문제 (Perf issue)

**측정의 서사는 네가 책임진다. 계획하고, 리뷰하고, 수치를 검증한다.** 모든 수정을 측정에 묶는다. 측정 대신 소스를 읽지 않는다.

1. 맞는 드라이버 스킬로 baseline trace 를 잡는다. baseline 과 이후 모든 수치를 **benchmark-checklist** 스킬로 점검한다(**principle-explain-the-number**).
2. 코드를 추적해 가설의 근거를 잡는다. 먼저 돌려보지 않고 성능 한계를 주장하지 않는다.
   성능 만트라를 싼 것부터 차례로 시도한다:
   1. 하지 마라. 결과를 아무도 쓰지 않는 일은 싸게 만들지 말고 그만둔다.
   2. 하되, 다시 하지 마라.
   3. 덜 해라.
   4. 나중에 해라.
   5. 안 볼 때 해라.
   6. 동시에 해라.
   7. 더 싸게 해라.

   앞선 만트라로 목표에 닿으면 멈춘다.
3. trace 로 수정을 계획한다. 함수 경계를 넘으면 먼저 `architect` 한다. 구현은 설정한 perf-issue 모델(기본값은 zzzinho-mode 의 Models 섹션)을 쓰는 서브에이전트에 위임한다. 각 서브에이전트의 추론 수준은 Subagents 섹션에 따라 일에 맞게 고른다. diff 를 리뷰한다. 수정 후 trace 를 잡는다.
   **sequence-verifiable-units** 원칙 스킬을 적용해, 시도마다 검증한 뒤 다음을 시도한다.
4. 산출물을 파싱해 비교한다(JSON 을 sqlite 로, diff). 통과 여부는 **principle-prove-it-works** 로 가린다.
5. PR 에 측정을 인용한다.
6. **Opening a PR** 를 실행한다.

일회성 수정이 아니라 지표를 꾸준히 개선하는 일이면 Hillclimb 플레이북(`playbooks/hillclimb.md`)을 쓴다.

**답변:** baseline 수치, 수정 후 수치, 차이, 산출물 경로.
