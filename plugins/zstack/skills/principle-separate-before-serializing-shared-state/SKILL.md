---
name: principle-separate-before-serializing-shared-state
description: "동시 실행 주체가 같은 파일, branch, 키, 상태 객체에 쓸 수 있을 때 적용한다. 공유부터 없앤다. 쓰는 주체가 하나라는 것이 진짜 불변식일 때만 구조적으로 직렬화한다."
user-invocable: false
---

# Separate Before Serializing Shared State

동시 실행 주체가 같은 파일, branch, 키, 객체에 쓸 수 있으면, 먼저 공유 객체 하나가 정말 필요한지 아니면 서로 독립된 사실을 내놓는 것인지 묻는다. 기본은 주체마다 자기 파일, 키, branch, 상태 디렉터리를 주고, 상태를 읽는 곳에서만 합치는 것이다. 워커 둘이 한 `state.json` 에 각자 자기 필드를 쓰는 것도 여전히 공유 변경이다.

공유 쓰기 대상 하나가 진짜 불변식일 때만 접근을 구조적으로 직렬화한다(lockfile, 단일 writer, 순차 단계, compare-and-swap). 지시문은 동시성 제어가 아니며, "lock 이 필요하다" 는 먼저 의심해 볼 냄새다.
