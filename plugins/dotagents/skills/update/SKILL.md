---
name: update
description: 다른 작업 중에 dotagents(개인 플러그인 마켓플레이스, ~/code/dotagents)의 스킬·에이전트·훅·statusline 을 고치거나 더할 일이 생겼을 때 쓴다. 백그라운드 에이전트가 worktree 에서 고치고 검증해 main 에 바로 push 하고 라이브 체크아웃까지 맞춘다. /dotagents:update, "dotagents 에 반영해", "이 스킬 고쳐", "zstack 에 추가해", "에이전트 규칙 바꿔" 에 쓴다.
---

# dotagents 업데이트

지금 세션의 작업은 멈추지 않는다. 수정은 백그라운드 에이전트에 맡긴다.

1. 무엇을 왜 바꿀지 정한다. 근거는 이 세션에서 실제로 일어난 일이다: 틀린 동작, 반복된 교정, 없어서 불편했던 기능. 대상 파일을 알면 적고, 모르면 증상만 적는다.
2. `Agent` 도구로 띄운다. `subagent_type: "general-purpose"`, `model: "opus"`, `effort: "medium"`, `run_in_background: true`. 브리프:

   ```
   Read <이 스킬 폴더의 절대 경로>/procedure.md before anything else, and follow it.

   목표: <사용자가 바라는 결과 한 문장>
   요청: <바꿀 것. 대상 파일을 알면 경로>
   근거: <이 세션에서 일어난 일. 오류 문구, 사용자의 말, 반복된 교정을 원문 그대로>
   제약: <사용자가 말한 조건. 없으면 "없음">
   ```

   에이전트는 이 세션을 보지 못한다. 근거는 요약하지 말고 옮긴다.
3. 맡겼다고 사용자에게 한 줄로 알리고 원래 작업으로 돌아간다.
4. 완료 알림이 오면 commit 해시, 바뀐 것, `live:` 줄(라이브 체크아웃 동기화 결과)을 전한다. 지금 세션에는 `/reload-plugins` 를 해야 반영된다고 덧붙인다. 에이전트가 고치지 않고 질문을 남겼으면 사용자에게 묻고, 답을 넣은 브리프로 새 에이전트를 띄운다.

`Agent` 도구가 없으면 `procedure.md` 를 이 세션에서 직접 따른다.
