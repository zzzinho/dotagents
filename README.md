# dotagents

개인용 Claude Code 플러그인 마켓플레이스 (`zzzinho`).

| 플러그인 | 내용 |
|---|---|
| `agents` | 서브에이전트 (Go, Swift, 디자인 doc, Dockerfile, k8s infra/ops) |
| `vault` | `~/vault` 에 검증한 지식을 저장하는 스킬·에이전트 |
| `zstack` | pstack(Lauren Tan)을 한국어로 옮긴 작업 스킬·에이전트 묶음 (`zzzinho-mode` 라우팅, 설계·병렬 실행·검증·리뷰) |
| `dotagents` | 다른 세션에서 이 저장소 수정을 맡기는 `/dotagents:update` 스킬. worktree 에서 고치고 검증해 main 에 바로 push 한다 (`~/code/dotagents` 체크아웃 필요) |
| `cockpit` | 3줄 statusline 스크립트: 세션·컨텍스트·git / rate limit·비용·세션 CPU·메모리 / 프롬프트 캐시 (`jq` 필요) |

## 설치

```bash
claude plugin marketplace add zzzinho/dotagents
claude plugin install agents@zzzinho
claude plugin install vault@zzzinho
```

실행 중인 세션에는 `/reload-plugins` 로 반영한다.

cockpit 은 플러그인으로 설치되지 않는다. `~/.claude/settings.json` 에 직접 추가한다.

```json
"statusLine": {
  "type": "command",
  "command": "bash ~/.claude/plugins/marketplaces/zzzinho/plugins/cockpit/scripts/statusline-command.sh"
}
```

## 업데이트

```bash
claude plugin marketplace update zzzinho
claude plugin update agents@zzzinho
claude plugin update vault@zzzinho
```

## 제거

```bash
claude plugin uninstall agents@zzzinho
claude plugin uninstall vault@zzzinho
claude plugin marketplace remove zzzinho
```

cockpit 을 썼다면 `~/.claude/settings.json` 의 `statusLine` 도 지운다.
