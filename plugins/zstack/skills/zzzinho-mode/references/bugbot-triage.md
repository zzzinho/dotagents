# Bugbot 분류

Babysit 플레이북(`../playbooks/babysit.md`)이 Bugbot 이나 리뷰 자동화 댓글을 다룰 때 이 문서를 쓴다. 목표는 Bugbot 을 기본으로 무시하는 것이 아니다. 모든 댓글을 반드시 고쳐야 할 코드 변경으로 취급하지 않는 것이다.

## 판단 채점 기준

행동하기 전에 Bugbot 스레드마다 분류한다.

- `fix`: 댓글이 정확성, 보안, 개인정보, 데이터 손실, 인증, 결제, migration, 멱등성, 경쟁 조건, 배포된 동작 문제로 그럴듯한 것을 짚는다. 그 코드를 소유한 가장 아래 PR 에서 고치고, commit SHA 로 답한 뒤 스레드를 resolve 한다.
- `dismiss`: 댓글이 문서화된 위험 낮은 소음 패턴에 맞고, 현재 코드와 맥락이 코드 변경이 필요 없음을 증명한다. 짧은 이유로 답하고 스레드를 resolve 한다.
- `ask`: 댓글이 새롭거나, 심각도가 높거나, 보안·개인정보·데이터 관련이거나, 애매하다. 추측하지 말고 사용자에게 묻는다.

애매하면 묻는다. 소음성 코드 품질 댓글을 건너뛰는 비용은 작다. 진짜 데이터나 보안 버그를 건너뛰는 비용은 크다.

## 학습한 패턴 형식

앞으로 패턴은 이 모양으로 추가한다.

```markdown
### <short pattern name>

- Confidence: candidate | recurring | strong
- Skip when: <conditions that must be true>
- Do not skip when: <risk boundaries>
- Example signal: <phrases or code context that identify the pattern>
- Source: <PR/comment URL or short historical note>
```

예시가 한두 개면 `candidate` 를 쓴다. 실제 dismiss 가 여러 번 있으면 `recurring` 을 쓴다. `strong` 은 패턴이 좁고, 반복해서 검증됐고, 위험이 낮을 때만 쓴다.

## 반복되는 건너뛰기 후보

### 의도한 UI 나 디자인 시스템의 시각 변경

- Confidence: candidate
- Skip when: PR 설명, 스크린샷, 디자인 리뷰, 주변 코드가 시각 변경을 명시하고, Bugbot 댓글은 공유 시각 기본값이 바뀌었다는 말만 되풀이한다.
- Do not skip when: 댓글이 접근성, 포커스 표시, 키보드 탐색, 색 대비, 또는 PR 이 의도하지 않은 컴포넌트 API 계약을 짚는다.
- Example signal: 포커스 외곽선, 버튼 크기, 간격, 공유 컴포넌트 시각 기본값에 대한 댓글에 주인이 "intentional" 이나 "intended" 로 답한 경우.

### Bugbot 이 보지 못하는 upstack 이나 stack 내부 사용

- Confidence: candidate
- Skip when: Bugbot 이 export, 컴포넌트, helper, 파일을 사용되지 않는다고 지적하지만, 현재 forge 의 PR 목록과 diff, 상위 stack diff, PR 맥락이 stack 의 이후 PR 에서 쓰인다는 것을 보여준다.
- Do not skip when: 현재 PR 이 stack 에 속하지 않거나, 그 심볼이 공개 API 이거나, upstack 사용을 검증할 수 없다.
- Example signal: "Exported component is never used" 에 사람이 "used upstack" 같은 답을 단 경우.

### 병렬 구현 중의 일시적 중복

- Confidence: candidate
- Skip when: 지워지거나, 대체되거나, 검증 중인 옛 경로와 나란히 새 경로를 두려고 PR 이 일부러 적은 양의 코드를 중복한다.
- Do not skip when: 중복된 코드가 보안, 결제, 데이터 접근, API 동작을 바꾸거나, 오래 쓰일 공유 추상화가 분명히 위험을 줄인다.
- Example signal: "Significant duplication" 이나 "duplicated validation logic" 에 주인이 옛 경로는 지워진다거나 중복 로직은 일부러 지역에 둔 것이라고 설명한 경우.

### 기존 프레임워크나 컴포넌트 불변식이 경고를 이미 다룬다

- Confidence: candidate
- Skip when: 그 우려가 현재 diff 나 주변 코드에 보이는 공유 컴포넌트, 프레임워크 계약, 타입 불변식, 단일 진실 공급원으로 이미 보장된다.
- Do not skip when: 불변식이 가정될 뿐 강제되지 않거나, 타이밍에 기대거나, 값이 갈라질 수 있는 async·상태 경계를 넘는다.
- Example signal: 공유 popover 가 viewport 경계를 강제하는데 내부 popover 에 max-height 가 없다는 댓글, 또는 지역에서 검사한 값과 넘긴 값의 출처가 같은데 nullable 을 지적하는 댓글.

### 주인이 선언한 후속 작업이나 미룬 정리

- Confidence: candidate
- Skip when: PR 주인이 알려진 후속 작업이라고 명시하고, 현재 PR 이 동작을 더 나쁘게 만들지 않으며, 댓글이 고위험 영역에 관한 것이 아니다.
- Do not skip when: 에이전트가 주인의 입력 없이 움직이거나, 문제가 중간·높은 심각도의 제품 동작이거나, 미루면 새 회귀가 merge 된다.
- Example signal: "I'll worry about that later" 나 "we'll delete this eventually".

### 스스로 철회했거나 명시적으로 오탐인 규칙 댓글

- Confidence: recurring
- Skip when: 댓글 본문이나 이후 Bugbot 답글이 지적이 철회됐거나, 규칙을 지키고 있거나, 오탐이라고 명시하고, 에이전트가 해당 규칙을 로컬에서 검증할 수 있다.
- Do not skip when: 근거가 고위험 문제에 사람이 설명 없이 "false positive" 라고 한 것뿐이다.
- Example signal: 파일 이름 규칙 댓글의 본문이 그 파일은 이미 규칙을 지킨다고 말하는 경우.

## 기본으로 묻는다

이전 PR 에서 비슷한 것을 dismiss 했더라도 다음 범주는 자동으로 건너뛰지 않는다.

- 보안, 개인정보, 인증, 결제, 데이터 보존, 학습 데이터, 권한 경계 지적.
- 심각도 높은 지적.
- migration, schema, 멱등성, 동시성, 시스템 간 동작 지적.
- 제안된 수정이 작고, 제품 의도를 바꾸지 않으면서 위험을 분명히 줄이는 댓글.

과거 데이터를 보면 사람이 보안·데이터 흐름 댓글을 dismiss 하기도 했다. 그것은 팀 전체의 건너뛰기 규칙이 아니라 주인의 판단으로 취급한다.

## 최근 babysit 에서 얻은 후보 학습

babysit 중이나 뒤에, 팀에 쓸모 있어 보이지만 아직 무르익지 않은 후보 학습을 여기에 덧붙인다. 여러 PR 이 패턴을 확인하면 반복되는 후보는 위 섹션으로 올리는 편이 좋다.

### 브라우저 기본 동작을 손으로 다시 구현한 코드

- Confidence: candidate
- Skip when: 사실상 없다. diff 가 브라우저 기본 동작을 손으로 만든 대체물로 바꿀 때(기본 sticky → JS 로 위치를 잡는 복제본, 기본 스크롤 대상 지정 → 전달된 wheel/touch 이벤트, 그리기 순서 가림 → mask/clip-path), 그 코드에 대한 Bugbot 의 로직 버그 지적은 꾸준히 타당했다.
- Do not skip when: 지적이 그런 코드의 이벤트 전달 빈틈(wheel deltaMode, 터치 팬, 가장자리 scroll-chaining, 탭 오차 허용), mask/clip hit-testing 불일치, observer 와 React 상태 사이 타이밍 경쟁에 관한 것이다. 기본은 fix 다.
- Example signal: "masks do not affect hit-testing", "overlay blocks wheel scroll", "ignores deltaMode", "runs in the IntersectionObserver callback before React applies state".
- Source: sticky 가림 PR 하나. Bugbot 패스 여섯 번, 지적 약 열여덟 개, 전부 dismiss 하지 않고 고쳤다.

### 계약 테스트 어긋남 주장은 싸게 검증된다. 테스트부터 돌린다

- Confidence: candidate
- Skip when: 검증 자체는 절대 건너뛰지 않는다. 명령 하나면 된다. PR 이
  프로토콜이나 문서 문장을 고정하는 계약 테스트(SKILL.md 에 대한 정규식,
  문서 문구 snapshot)를 담고 있고, Bugbot 이 "테스트가 더는 문서와 맞지
  않는다"(또는 그 반대)고 주장하면, 분류하기 전에 PR tip 에서 그 테스트를
  돌린다. 빨간 결과는 주장을 실제로 확인하고, 초록 결과는 dismiss 답글에
  쓸 구체적인 반증이 된다.
- Do not skip when: 해당 없음. 이것은 dismiss 패턴이 아니라 검증 지름길이다.
  반복 패스에서 dismiss 쪽으로 기우는 휴리스틱은 여기서 빗나간다는 점에 주의한다.
  문장을 고정하는 테스트는 바로 이전 수정 라운드가 문장을 고치기 때문에 어긋난다.
- Example signal: 이전 수정 commit 들이 고정된 단락의 문구를 바꾼 PR 에서
  "Contract test omits the pre-fix wait" 라는 지적. tip 에서 돌린 테스트가
  정확히 인용된 assertion 에서 실패했다.
- Source: Bugbot 패스가 여덟 번 있었던 문장 고정 PR 하나. 이전 패스를 모두
  고치고 resolve 했는데도 7번째 패스의 주장은 진짜였다.

### 같은 PR 에서 이미 나중에 고친 오래된 보안 리뷰 지적

- Confidence: candidate
- Skip when: 에이전트 보안 리뷰(또는 비슷한 것)가 authz·검증 호출이 빠졌다고 주장하지만, 현재 PR tip 에 바로 그 게이트(테스트 포함)가 분명히 들어 있다. 보통 리뷰가 돈 뒤의 강화 commit 에서 추가된 경우다.
- Do not skip when: 인용된 helper 가 논의 중인 주체에게는 아무것도 하지 않거나, 검사가 지켜야 할 부수 효과 뒤에 실행되거나, 주장된 주체에 대한 커버리지가 없다.
- Example signal: tip 에서 바로 그 guard 가 부수 효과 전에 이미 호출되는데 HIGH "missing authorization check" 지적이 나온 경우.
- Source: 강화 commit 이 리뷰 실행보다 나중이었던 webhook endpoint PR 하나.

### 일부러 좁힌 에러 조건을 넓히면 진짜 에러가 가려진다

- Confidence: candidate
- Skip when: 지적이 좁은 에러 조건(특정 `errno`, 에러 코드, 상태 클래스)을
  모든 것을 잡는 조건으로 넓히라고 하는데, 그 좁음이 실제 구분을 담고 있다.
  대표적인 모양은 `ENOENT` 로 걸러진 의존성 fallback 이다. "바이너리가 설치되지
  않았다"는 "명령이 실행됐고 실패했다"와 다른 상황이다. 0 이 아닌 종료 코드마다
  다시 시도하면 정당한 실패(찾을 수 없음, 인증 만료, 네트워크)를 fallback 으로
  다시 실행하고 fallback 의 에러를 보고해 진짜 에러를 숨긴다.
- Do not skip when: 좁은 조건이 같은 범주의 경우(`EACCES` 같은 다른 "바이너리
  사용 불가" errno, 다른 전송 계층 실패)를 놓치거나, 처리되지 않은 경로가
  데이터를 잃거나 부분 상태를 남기거나, 재시도가 멱등이면서 원래 에러도
  여전히 드러난다.
- Example signal: "only retries when X fails with ENOENT … never tries the
  fallback even when a working Y exists" 가, 실패한 작업이 아니라 빠진
  의존성을 위해 fallback 이 있는 코드를 가리킨다.
- Source: fallback 이 실패한 명령이 아니라 빠진 바이너리를 위해 있었던
  CLI 이름 변경 PR 하나.
