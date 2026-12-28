### 조사 (Investigation)

**답은 네가 책임진다. 질문을 나누고, 경로를 정하고, 답을 판정한다. 추적과 결과물 초안은 금붕어가 한다.**

조사 요청은 읽기 전용이다. 코드 변경이 아니라 출처를 단 설명이나 권고를 낸다.

1. 질문이 다루는 코드나 외부 자료(문서, 릴리스 노트, 웹)의 추적을 금붕어에게 맡긴다. 동기를 묻는 질문이면 **why** 스킬도 거친다.
2. throughput checkpoint 는 한 줄로 둔다: `throughput checkpoint: n/a, read-only investigation`.
3. 결과물(Overview / Key Concepts / How It Works / Where Things Live / Gotchas)을 만든다. 요청이 대안 사이의 결정이면 트레이드오프 표를 곁들인 권고를 만든다. 코끼리는 권고를 내기 전에 그 권고를 사용자가 대화에서 이미 준 실제 예와 이미 말한 반대에 하나씩 대 본다. 확인할 수 있는데 확인하지 않은 것은 권하지 않는다.
4. 답변에 **unslop** 스킬을 적용한다.

조사가 코드 변경에 앞서는 경우가 아니면 PR, babysit, `architect` 는 없다. 앞서는 경우라면 사용자에게 넘기고 Bug fix 나 Feature 로 경로를 바꾼다.

**답변:** 조사 결과물. "확실한가?" 에 대한 답에는 이유와 함께 진짜 판단을 담는다. 전제가 틀렸으면 반박한다(Autonomy 참고).
