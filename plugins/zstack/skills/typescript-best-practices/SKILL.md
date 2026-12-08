---
name: typescript-best-practices
description: TypeScript 모범 사례. .ts 나 .tsx 파일을 읽거나 고칠 때 쓴다.
paths: ["**/*.ts", "**/*.tsx"]
---

# TypeScript 모범 사례





먼저 **type-system-discipline** 원칙 스킬을 적용한다.

| 규칙 | 요약 |
|------|---------|
| Discriminated union | 변형은 `kind` 리터럴 판별자로 모델링해 불가능한 상태를 표현할 수 없게 한다. optional 필드 묶음은 쓰지 않는다. |
| Branded type | 원시 타입에 `& { readonly __brand: "X" }` 브랜드를 붙여 서로 섞이지 않게 한다. 경계에서 한 번만 검증한다. 브랜드는 실제로 검증하는 type guard(`input is AgentId`)에서 나와야 하고, `as` 에서 나오면 안 된다. |
| 구성적 모델링 | 잘못된 값을 만들 수 없는 모양으로 짠다. 비어 있지 않음은 `[T, ...T[]]`, 짝수 길이는 `[T, T][]`, 범위는 `start` 와 `duration`. 런타임 guard 가 아니고, refinement type 을 바라는 것도 아니다. |
| 가장 단순한 total 타입 | 모든 연산이 total 인 동안은 `T[]` 를 유지한다. 느슨한 타입 때문에 `!`, cast, "절대 안 일어남" throw 가 필요해지는 곳에서만 `NonEmpty<T>` 로 강화한다. |
| `any` 대신 `unknown` | 외부 데이터는 `unknown` 이다. |
| guard 보다 schema 먼저 | 속성을 하나씩 검사하는 type guard 를 손으로 쓰기 전에, 저장소의 런타임 schema 라이브러리를 쓰고 `z.infer` 처럼 schema 에서 타입을 추론한다. |
| `as` cast 금지 | 모든 `as` 는 언젠가 터질 런타임 크래시다. 검증한 뒤에만 cast 한다. |
| 좁히기 우선순위 | 판별자 switch > `in` 연산자 > `typeof`/`instanceof` > 사용자 정의 type guard > `as`. |
| Type guard | 주장을 실제로 검증해야 한다. 거짓말하는 guard 는 `as` 보다 나쁘다. 안전하다고 말하는 이름 뒤에 버그가 숨기 때문이다. 이름은 `isX` 나 `hasX` 로 짓는다. |
| 완전성 검사 | default 분기에 `const _exhaustive: never = x;` 를 넣어 새 변형이 추가되면 컴파일러가 오류를 내게 한다. |
| `as` 대신 `satisfies` | 리터럴 타입을 넓히지 않고 값을 검증한다. |
| 경계 검증 | 데이터가 들어오는 곳에서 이름 붙은 도메인 타입으로 파싱한다. `Record<string, unknown>` (어떻게 쓰든) 은 그 파싱에서 끝난다. 안쪽에서는 타입을 믿는다. **boundary-discipline** 원칙 스킬을 본다. |
| schema 에서 파생한 타입 | 새 interface 를 선언하기 전에 `Pick`/`Omit`/`Parameters`/`ReturnType`/`Awaited`/`typeof` 를 먼저 쓴다. |
| 객체 인자 | 위치 인자 대신 객체를 넘겨 인자 순서가 스스로 드러나게 한다. hot path(프레임마다 렌더, tokenizer, parser)에서는 하지 않는다. |
| 실제 테스트 | 돌릴 수 있는 것은 mock 하지 않는다. 누수·disposable 검사가 붙은 프레임워크의 실제 테스트 도구를 쓰고, UI 는 실행 중인 빌드에서 검증한다. 로컬에서 돌릴 수 없는 것만 mock 한다. |
| 구조화된 텔레메트리 | id 만으로 디버깅할 수 있을 만큼 맥락을 담은 구조화된 logger 진단을 쓴다. 배포 코드에 `console.log` 를 두지 않는다. |

예시: `references/patterns.md`.
