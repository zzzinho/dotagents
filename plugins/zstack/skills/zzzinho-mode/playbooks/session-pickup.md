### 세션 이어받기 (Session pickup)

**재개 지점은 네가 책임진다. 이전 기록을 읽고, 다시 하지 않는다.**

1. [Resume storage](../references/resume-storage.md) 로 프로젝트 체크포인트부터 읽는다. 읽기에 성공하면 이전 세션의 경로 없이도 메모와 산출물을 얻는다. 포인터가 없으면 이전 기록을 다음에서 찾는다. Claude Code 의 프로젝트별 transcript 디렉토리 `${CLAUDE_CONFIG_DIR:-$HOME/.claude}/projects/<encoded-cwd>/*.jsonl` 아래의 로컬 transcript(`node <plugin>/skills/reflect/scripts/claude-project-dir.mjs` 가 이 세션의 디렉토리를 출력하고, 거기에 같은 디렉토리에서 시작한 이전 세션들이 있다. 다른 곳에서 시작한 세션이면 그 시작 디렉토리를 넘긴다: `node <plugin>/skills/reflect/scripts/claude-project-dir.mjs "<start directory>"`. `${CLAUDE_CONFIG_DIR:-$HOME/.claude}/projects/` 아래 다른 디렉토리들을 glob 하지 않는다. 워크스페이스 경계를 넘어 관련 없는 프로젝트의 개인 대화를 읽게 된다), 클라우드 에이전트 URL, push 된 branch. 체크포인트를 쓸 수 없거나 불완전하면 조용히 대비책으로 넘어가지 말고 진단한다. transcript 로 대신할 때는 메타데이터 개요와 마지막 메시지부터 읽고, 거슬러 올라가며 결정 지점을 훑는다. 긴 transcript 는 서브에이전트에서 파싱하고 줄인 타임라인만 메인 스레드에 둔다(**principle-guard-the-context-window** 스킬). 각 서브에이전트의 추론 수준은 Subagents 섹션에 따라 일에 맞게 고른다.
2. 작업 상태를 재구성한다. branch 와 worktree, 이미 반영된 것(`git log`, base 대비 `git diff`), 열린 할 일, 내려진 결정. 진행 상황은 이전 기록으로 복원한다. 사람의 판정에 관한 주장은 정확한 범위가 중요할 때 그 사람이 직접 한 말을 출처 위치와 발화자와 함께 찾는다. 에이전트의 요약은 원래 판정이 아니고, 한 요약이 여러 메모에 복사돼 있어도 근거 사슬은 하나다.
3. 끝난 것과 남은 것을 비교한다. 출시된 것과 계획된 것을 비교하고, 재개 지점을 밝히고, 이전 repro 를 다시 돌리거나 끝난 일을 다시 하지 않는다. 남은 작업에 영향을 주는 주장은 끝난 조사를 반복하지 않고 다시 확인한다. 재개 메모가 링크한 산출물(요청된 질문이나 체크리스트 포함)을 읽는다.
4. 물려받은 주장을 원래 목표에 대해 실제 산출물로 검증한다(**principle-prove-it-works** 스킬). 이전의 통과 자기 보고는 증명이 아니다.
5. 남은 작업을 맞는 플레이북으로 보내고 결론을 고른다. 실행을 이어가기, 완성된 권고를 내보내기, 이전 결론을 승인하거나 뒤집기, 실패한 실행의 사후 분석. 이어받기 플레이북은 여기서 끝난다. 나머지는 보낸 플레이북이 맡는다.

**답변:** 이전 에이전트가 멈춘 곳, 물려받은 것과 다시 한 것(가능하면 다시 한 것 없음), 재개 지점, 결과.
