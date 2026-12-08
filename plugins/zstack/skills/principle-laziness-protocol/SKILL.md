---
name: principle-laziness-protocol
description: "리팩터링할 때, diff 크기를 평가할 때, 추상화·계층·신호 전달 경로를 더하고 싶어질 때 적용한다. 삭제 쪽, 그리고 문제를 푸는 가장 작은 변경 쪽으로 기운다."
user-invocable: false
---

# 게으름 프로토콜

- **결정을 한곳에 모은다.** 같은 선택을 여러 곳에서 반복하지 않는다. 하나의 기준점 뒤에 두고 결과를 단순한 flag 로 넘긴다.
- **diff 를 최소화한다.** 문제를 푸는 가장 작은 변경을 한다. 줄 수가 적은 것이 "우아한" boilerplate 보다 낫다.
