# Resume 저장소

일시 정지와 이어받기는 프로젝트 locator 하나를 공유한다. `skills/zzzinho-mode/scripts/` 아래의 `resume.mjs` 명령이 프로젝트의 Git 공통 디렉토리를 찾아 그 안의 `zstack/resume/` 디렉토리에 checkpoint 를 저장한다. `latest.json` 은 가장 최근의 완전한 checkpoint 를 가리키고, worktree, branch, 시각, 메모, 요청받은 산출물과 그 내용 해시를 기록한다.

Claude Code 는 이 명령과 위치를 쓴다. 런타임별 홈 디렉토리와 transcript 인코딩은 조회에 영향을 주지 않는다. 같은 저장소의 Git worktree 들은 locator 를 공유하고, Git 은 그 내용을 commit 에서 제외한다. 중단을 견디는 공통 디렉토리가 있는 로컬 Git checkout 이 필요하다. 저장소를 지우거나 다시 clone 하면 남지 않는다. 그 전에 완전한 checkpoint 를 오래 남는 저장소로 옮기고, 이어받는 세션에 그 locator 를 넘긴다.

## Checkpoint 쓰기

1. `node <scripts>/resume.mjs begin --project <worktree>` 를 실행해 새 checkpoint 디렉토리를 할당한다. 거기에 의도, 검증된 진행 상황, 현재 상태, 다음 단계를 담은 `resume.md` 를 쓴다.
2. 요청받은 산출물을 그 디렉토리에 저장하고 메모에서 링크한다. 프로젝트에 이미 있는 산출물은 그 위치가 예상되는 중단을 견디면 재사용한다. 경쟁하는 사본을 만들지 않는다. 지워질 worktree 라면 요청받은 자료를 공통 checkpoint 저장소에 둔다. 필요한 곳에서는 정확한 문구, 완전성, 순서를 확인한다.
3. `node <scripts>/resume.mjs publish --project <worktree> --note <resume.md> --artifact <file> ...` 로 게시한다. 메모의 로컬 링크는 기존 프로젝트 파일을 포함해 모두 산출물로 등록한다. 로컬 파일은 인라인 Markdown 링크로 걸고, 대상은 경로를 그대로 쓰거나 `<path>` 로 쓴다. 링크 글자에 대괄호를 넣지 않고 경로 뒤에 title 을 붙이지 않는다. 참조식 링크는 읽지 않는다. 경로는 메모 기준 상대 경로나 절대 경로이고 percent-decode 되므로, `%` 글자는 `%25` 로 쓴다. 공백이나 괄호가 든 경로는 꺾쇠괄호로 감싸거나 percent-encode 한다. 코드 span 과 fenced 코드 블록 안의 링크는 무시한다. 거부된 링크마다 이 규칙을 알려준다. 이 명령은 파일 소유권, 링크, 내용을 검증한 뒤 `latest.json` 을 원자적으로 교체한다. 게시가 실패하면 준비된 checkpoint 로 취급하지 않는다.
4. `node <scripts>/resume.mjs read --project <worktree>` 를 실행하고 메모와 산출물을 연다. 게시된 checkpoint 파일은 바꾸지 않는다. 나중에 다시 멈출 때는 새 checkpoint 디렉토리를 쓴다. 기존 프로젝트 산출물이 바뀌면 이어받기가 그 차이를 알려주고, 저장된 자료로 조용히 취급하지 않는다.

`begin` 은 동시에 쓰는 쪽들의 파일을 분리한다. 게시는 공유된 latest 포인터 하나를 원자적으로 교체하고, 마지막으로 완료된 게시가 이긴다. 여러 작업을 따로 이어받아야 하면 반환된 checkpoint 경로를 보관한다. 포인터는 locator 일 뿐 작업 스케줄러나 실행 잠금이 아니다.

## Checkpoint 읽기

세션 이어받기는 프로젝트 디렉토리만 넘겨 `node <scripts>/resume.mjs read --project <worktree>` 로 시작한다. 종료 코드 0 과 `kind: checkpoint` 는 저장된 메모와 등록된 산출물 전부를 준다. transcript 를 찾기 전에 이것부터 연다. 이 명령은 프로젝트 산출물 재사용을 포함해 해시와 링크를 다시 검증한다.

종료 코드 2 와 `kind: missing` 은 포인터가 없다는 뜻이므로 transcript, cloud URL, branch 로 대신 찾는다. 종료 코드 1 과 `kind: unavailable` 은 checkpoint 가 잘못됐거나, 읽을 수 없거나, 바뀌었거나, 불완전하다는 뜻이다. 그 구체적인 빈틈을 진단한다. checkpoint 를 조용히 무시하거나 자료가 저장된 적 없다고 말하지 않는다. 이 명령들 중 어느 것도 실행 중인 작업을 멈추게 하지 않는다.
