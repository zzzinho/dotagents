# dotagents

개인용 Claude Code 플러그인 마켓플레이스 (`zzzinho`).

| 플러그인 | 내용 |
|---|---|
| `agents` | 서브에이전트 (Go, Swift, 디자인 doc, Dockerfile, k8s infra/ops) |
| `vault` | `~/vault` 에 검증한 지식을 저장하는 스킬·에이전트 |
| `zstack` | pstack(Lauren Tan)을 한국어로 옮긴 작업 스킬·에이전트 묶음 (`zzzinho-mode` 라우팅, 설계·병렬 실행·검증·리뷰) |
| `dotagents` | 다른 세션에서 이 저장소 수정을 맡기는 `/dotagents:update` 스킬. worktree 에서 고치고 검증해 main 에 바로 push 한다 (`~/code/dotagents` 체크아웃 필요) |
| `cockpit` | 프롬프트 아래 3줄을 그리는 mod: 세션·컨텍스트·git / rate limit·비용 / 프롬프트 캐시·세션 CPU·메모리 |

## 설치

```bash
claude plugin marketplace add zzzinho/dotagents
claude plugin install agents@zzzinho
claude plugin install vault@zzzinho
claude plugin install cockpit@zzzinho
```

실행 중인 세션에는 `/reload-plugins` 로 반영한다.

cockpit 은 설정 파일을 고치지 않아도 터미널 세션의 프롬프트 아래에 그려진다(Claude Code 2.1.358 기준). 프로세스 집계와 git 상태는 30초마다, 그리고 턴이 끝날 때 갱신한다. `Hit` 는 cockpit 이 로드된 뒤의 요청만 집계한다.

cockpit 1.x 를 `statusLine` 설정으로 쓰고 있었다면 `~/.claude/settings.json` 에서 `statusline-command.sh` 를 실행하는 `statusLine` 항목을 지운다. 그 스크립트는 2.0.0 에서 없어졌다.

## 업데이트

```bash
claude plugin marketplace update zzzinho
claude plugin update agents@zzzinho
claude plugin update vault@zzzinho
claude plugin update cockpit@zzzinho
```

## 제거

```bash
claude plugin uninstall agents@zzzinho
claude plugin uninstall vault@zzzinho
claude plugin uninstall cockpit@zzzinho
claude plugin marketplace remove zzzinho
```
