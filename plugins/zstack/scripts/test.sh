#!/bin/sh
# zstack 이 서브에이전트를 general-purpose 로 띄우지 않는지 검사. 실행: sh plugins/zstack/scripts/test.sh
# 전용 에이전트가 아니면 모두 zstack:zzzinho-agent 로 띄운다 (skills/zzzinho-mode/SKILL.md 의 Subagents 절).
cd "$(dirname "$0")/.." || exit 1

# 허용하는 언급: zzzinho-agent 설명의 "general-purpose 로 대신하면 … 어긋난다".
bad=$(grep -rn 'general-purpose' skills agents | grep -vF '`general-purpose` 로 대신하면')

if [ -n "$bad" ]; then
  printf '%s\n' "$bad" | cut -d: -f1,2 | sed 's/^/FAIL: general-purpose 대신 zstack:zzzinho-agent 를 쓴다: /'
  exit 1
fi
echo ok
