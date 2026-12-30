# CLAUDE.md

개인용 Claude Code 플러그인 마켓플레이스 (`zzzinho`).

## 구조

- `.claude-plugin/marketplace.json` — 마켓플레이스 목록
- `plugins/<name>/.claude-plugin/plugin.json` — 플러그인 manifest
- `plugins/cockpit/` — 프롬프트 아래 3줄을 그리는 mod (`hooks/cockpit.tsx`). `statusLine` 설정은 쓰지 않는다. `scripts/resources.sh` 는 세션 프로세스의 CPU·메모리 숫자만 출력한다. `ps` 원문에는 환경변수의 비밀 값이 있으니 mod 나 로그로 내보내지 않는다.
- `plugins/agents/agents/*.md` — 서브에이전트. `agents:<name>` 으로 로드된다. `~/.claude/agents` 는 쓰지 않는다.
- `plugins/*/agents/*.md` — 모든 플러그인의 에이전트 정의는 frontmatter 에 `model` 을 `opus`·`sonnet`·`haiku` 중 하나로 명시한다. `inherit` 와 fable 은 쓰지 않는다. 그래야 `model` 을 넘기지 않는 호출이 부모 세션 모델(fable 일 수 있다)로 돌지 않는다. `scripts/test.sh` 가 검사하고 `dotagents:update` 의 `ship.sh` 가 push 전에 돌린다.
- `plugins/vault/` — vault 관련은 전부 여기. `skills/vault/SKILL.md` 는 `vault:vault` 스킬, `agents/vault-writer.md` 는 `vault:vault-writer` 에이전트. `~/.claude/skills` 에는 claude.ai 동기화 스킬(`synced/`)만 둔다.
- `plugins/dotagents/` — 다른 세션에서 이 저장소를 고치는 `dotagents:update` 스킬. `.claude/worktrees/` 에 worktree 를 만들어 고치고 `skills/update/scripts/ship.sh` 로 main 에 바로 push 한 뒤 이 체크아웃을 fast-forward 한다. 이 체크아웃이 main 이 아니면 push 한 변경이 반영되지 않는다.
- `plugins/zstack/` — pstack 을 한국어로 옮긴 스킬 묶음. 출처와 고친 내용은 `NOTICE.md`. 모델 기본값은 `models.json` 과 각 스킬의 Models 절을 함께 고친다. 서브에이전트에 fable 은 쓰지 않는다.

## 적용

이 저장소는 로컬 폴더 마켓플레이스(`claude plugin marketplace add ~/code/dotagents`)로 등록돼 있어 폴더를 직접 읽는다. 수정은 다음 세션이나 `/reload-plugins` 에서 반영된다. 새 플러그인은 `claude plugin install <name>@zzzinho`.

## 검증

```bash
claude plugin validate .
claude plugin validate plugins/<name>
sh scripts/test.sh
sh plugins/cockpit/scripts/test.sh
claude plugin test plugins/cockpit
```

README·아이콘 경고는 공식 디렉토리 제출용이라 무시한다.

## 방향성

- 지금은 Claude Code 만 지원한다.
- 나중에 Codex·Antigravity 도 이 저장소에서 관리할 수 있게 한다. 그래서 특정 도구에 묶이는 결정은 피한다.
- 다른 도구를 지원할 때는 그 도구의 네이티브 파일을 따로 둔다. Codex 가 `.claude-plugin/` 을 읽어주는 호환 경로에 기대지 않는다.

### 확장할 때 참고 (2026-10-24 실측, codex-cli 0.157.1 · agy 1.0.13)

- 공용: `skills/<name>/SKILL.md` 는 세 도구가 그대로 읽는다.
- Codex
  - 마켓플레이스: `.agents/plugins/marketplace.json` (`policy` 필수). 있으면 `.claude-plugin/marketplace.json` 보다 우선한다.
  - manifest: `.codex-plugin/plugin.json` (`"skills": "./skills/"`). 있으면 `.claude-plugin/plugin.json` 보다 우선한다. 루트 `plugin.json` 은 이 둘보다 밀린다.
  - 에이전트는 플러그인 구성 요소가 아니다. `~/.codex/agents/*.toml` (`name`, `description`, `developer_instructions`).
- Antigravity
  - 직접 만든 마켓플레이스 미지원. 플러그인 단위로 `agy plugin install <로컬 경로|GitHub URL>`.
  - manifest: 플러그인 루트 `plugin.json`. `skills/`, `agents/*.md`, `rules/`, `hooks.json`, `mcp_config.json`.
  - `agents/*.md` 의 `tools` 는 Antigravity 도구 이름이다. Claude 도구 이름(`Read`, `Edit` …)을 그대로 두면 subagent 가 멈출 수 있다고 문서에 경고돼 있다.
  - 워크스페이스의 `.agents/` 를 읽으므로 Codex 용 `.agents/plugins/` 와 경로가 겹친다.
- cockpit 은 Claude Code 의 mod API 에 묶여 있으므로 공유 대상이 아니다.
