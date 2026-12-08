#!/bin/sh
# 웹 조사 전에 ~/vault/index.md 를 먼저 보게 한다.
# 세션에서 index 를 도구로 읽은 적이 없으면 첫 웹 조사 한 번만 막는다.
set -eu

VAULT_INDEX="${VAULT_DIR:-$HOME/vault}/index.md"
[ -f "$VAULT_INDEX" ] || exit 0
command -v jq >/dev/null 2>&1 || exit 0

input=$(cat)
field() { printf '%s' "$input" | jq -r "$1 // empty"; }

# 서브에이전트는 부모 세션이 vault 를 확인하고 띄운 것으로 본다.
[ -z "$(field .agent_id)" ] || exit 0

tool=$(field .tool_name)
if [ "$tool" = Agent ]; then
  [ "$(field .tool_input.subagent_type)" = web-fetch ] || exit 0
fi

session=$(field .session_id)
transcript=$(field .transcript_path)

# CLAUDE.md 본문에도 경로가 있으니 도구 호출 입력만 본다.
if [ -n "$transcript" ] && [ -f "$transcript" ] &&
  jq -e -R -n '[inputs | fromjson? | select(.type == "assistant") | .message.content[]?
      | select(.type == "tool_use") | .input | tostring
      | select(test("vault/index\\.md"))] | length > 0' "$transcript" >/dev/null 2>&1; then
  exit 0
fi

# 한 세션에 한 번만 막는다. 무시하고 다시 부르면 통과시켜 루프를 피한다.
marker="${TMPDIR:-/tmp}/vault-first-${session:-unknown}"
[ ! -e "$marker" ] || exit 0
: >"$marker"

jq -n --arg idx "$VAULT_INDEX" '{
  hookSpecificOutput: {
    hookEventName: "PreToolUse",
    permissionDecision: "deny",
    permissionDecisionReason: ("웹 조사 전에 vault 를 먼저 확인한다. " + $idx + " 에서 주제의 검색어를 grep 하고, 맞는 문서가 있으면 읽고 거기 없는 것만 조사한다. 확인한 뒤 다시 호출하면 된다.")
  }
}'
