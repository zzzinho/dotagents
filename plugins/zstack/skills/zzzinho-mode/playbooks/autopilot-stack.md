### Autopilot-stack

Autopilot-full 플레이북을 실행하되 merge 하지 않는다.

1. **5단계 대신 검증된 상태에서 멈춘다.** 각 PR 이 현재 head 에서 검증되고 green 이면 멈추고 PR 을 사용자에게 넘긴다. 넘긴 뒤에는 사용자의 허락 없이 아무도 push 하지 않는다. 모든 loop tick 프롬프트가 이 파일을 지목하므로 매 tick 이 merge 금지 규칙을 본다.
2. **PR 이 다른 PR 위에 쌓일 때만 stack 으로 만든다.** 3단계의 유일한 예외다. `playbooks/opening-a-pr.md` 에 따라 trunk 대신 다른 PR 의 branch 를 base 로 둔다. 2단계의 trunk 로의 rebase 대신, 각 PR 은 부모 PR 의 branch 로 rebase 하고 stack 의 뿌리는 trunk 로 rebase 한다. 아래 PR 에 새 head 가 생기면 그 위 PR 들을 다시 쌓고, 다시 쌓아도 `git patch-id` 가 바뀌지 않은 PR 은 판정을 유지한다. 다시 쌓기 전에 [Merge and restack safety](../references/merge-safety.md) 를 따른다. 영향받는 체인과 그 remote head 를 기록하고, 그 체인의 auto-merge 요청과 queue 등록을 취소하고, 취소를 확인하고, `--force-with-lease=refs/heads/<branch>:<captured-remote-head>` 로 push 한다. 각 판정의 head SHA, base SHA, base branch, patch-id 를 기록하고, 판정이 새 base 에 맞지 않을 수 있는 PR 은 다시 검증에 보낸다.

**답변:** 사용자가 클릭할 merge 준비 목록 대신, 각 PR 과 그 판정을 나열한다.
