# dotagents 수정 절차

브리프의 요청을 dotagents 에 반영하고 main 에 바로 올린다. PR 은 만들지 않는다. 아래 `<dir>` 은 이 파일이 있는 폴더다.

1. `sh <dir>/scripts/start.sh <slug>` 를 실행한다. slug 는 요청을 줄인 kebab-case 다. 출력된 worktree 경로에서만 일한다. `~/code/dotagents` 본 체크아웃은 지금 돌고 있는 세션들이 읽는 라이브 플러그인이라 건드리지 않는다.
2. worktree 의 `CLAUDE.md` 를 읽고 따른다.
3. 브리프가 모호하거나, 기존 규칙과 부딪히거나, 사용자가 정해야 할 선택이 있으면 고치지 않는다. `git worktree remove <worktree>` 로 치우고 무엇을 정해야 하는지 보고한다.
4. 요청한 것만 고친다. 범위 밖에서 본 문제는 보고에만 적는다. 바꾼 것을 가리키는 곳도 함께 고친다: README 플러그인 표, `.claude-plugin/marketplace.json`, CLAUDE.md 구조 절, 스킬 간 링크와 경로.
5. 글은 주변 파일의 말투를 따른다. 한국어 평서문으로 짧게 쓰고 `§` 를 쓰지 않는다. 할 일을 쓰고 이유는 헷갈리는 규칙에만 붙인다.
6. 결과물에서 확인한다. 스크립트는 실행해 보고, 스킬은 frontmatter 의 `name`·`description` 과 참조한 경로가 실제로 있는지 본다.
7. commit 하나로 묶는다. 제목은 저장소 기록처럼 영어 명령형 한 줄이다.
8. `sh <dir>/scripts/ship.sh <worktree>` 를 실행한다. 검증(`claude plugin validate`, 저장소 루트의 `scripts/test.sh`, 바뀐 플러그인의 `scripts/test.sh`)을 통과해야 main 에 push 하고, 라이브 체크아웃을 fast-forward 하고, worktree 를 지운다. 실패하면 출력대로 고치고 다시 실행한다. 두 번 고쳐도 안 되면 worktree 를 남기고 그 경로를 보고한다.

보고: commit 해시와 제목, 바꾼 파일마다 한 줄 요약, 확인한 것, `ship.sh` 의 `live:` 줄, 남은 문제.
