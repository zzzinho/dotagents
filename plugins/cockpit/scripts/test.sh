#!/bin/sh
# statusline-command.sh 출력 검사. 실행: sh plugins/cockpit/scripts/test.sh
dir=$(dirname "$0")
fail=0

# $1: 설명, $2: 입력 JSON, $3: 기대 줄 수, $4: 3번째 줄에 있어야 할 문자열 (없으면 생략)
check() {
  out=$(printf '%s' "$2" | sh "$dir/statusline-command.sh" | sed 's/\x1b\[[0-9;]*m//g')
  lines=$(printf '%s\n' "$out" | wc -l | tr -d ' ')
  line3=$(printf '%s\n' "$out" | sed -n '3p')
  if [ "$lines" != "$3" ] || { [ -n "$4" ] && ! printf '%s' "$line3" | grep -qF "$4"; }; then
    echo "FAIL: $1 (lines=$lines, line3=$line3)"; fail=1
  fi
}

base='"model":{"display_name":"Opus"},"cwd":"/tmp","rate_limits":{"five_hour":{"used_percentage":10}}'

check "warm + miss" "{$base,\"prompt_cache\":{\"caching_observed\":true,\"warm\":true,\"ttl\":\"1h\",\"expires_at\":1738429200,\"hit_ratio\":0.91,\"misses\":2,\"last_miss_cause\":{\"causes\":[\"tools_changed\"]}}}" 3 "Cache warm 1h"
check "miss cause" "{$base,\"prompt_cache\":{\"caching_observed\":true,\"warm\":true,\"hit_ratio\":0.91,\"misses\":2,\"last_miss_cause\":{\"causes\":[\"tools_changed\"]}}}" 3 "Miss 2 (tools_changed)"
check "cold, hit 0" "{$base,\"prompt_cache\":{\"caching_observed\":true,\"warm\":false,\"expires_at\":null,\"hit_ratio\":0,\"misses\":0}}" 3 "Cache cold  Hit 0%"
check "off" "{$base,\"prompt_cache\":{\"caching_observed\":false,\"warm\":false,\"hit_ratio\":null,\"misses\":0}}" 3 "Cache off"
check "no prompt_cache" "{$base}" 3 "Proc"
out=$(printf '%s' '{"model":{"display_name":"Opus"},"effort":{"level":"high"}}' | sh "$dir/statusline-command.sh" | sed 's/\x1b\[[0-9;]*m//g')
printf '%s' "$out" | grep -qF "Opus high" || { echo "FAIL: effort ($out)"; fail=1; }

# 리소스 항목. 표에서 ROOT 는 statusline 의 부모 pid, SELF 는 statusline 자신의 pid 로 바뀐다.
export as_self='export SELF=$$; exec "$0" "$1"'
as_claude='export ROOT=$$; "$0" -c "$as_self" "$0" "$1"; exit'

# $1: 설명, $2: ps 표 (pid ppid %cpu rss_kb command, 비면 ps 실패), $3: 기대하는 3번째 줄
check_resources() {
  for shell in sh bash; do
    line3=$(printf '%s' "{$base,\"session_id\":\"s1\",\"prompt_cache\":{\"warm\":false}}" |
      PATH="$dir/testdata/bin:$PATH" PS_TABLE="$2" sh -c "$as_claude" "$shell" "$dir/statusline-command.sh" |
      sed 's/\x1b\[[0-9;]*m//g' | sed -n '3p')
    [ "$line3" = "$3" ] || { echo "FAIL: $1 ($shell, line3=$line3)"; fail=1; }
  done
}

check_resources "자손만 합산, statusline 자신과 남의 프로세스는 제외" "9000003 9000002 100.0 1048576
9000002 ROOT 30.0 524288
ROOT 1 20.0 524288
SELF ROOT 400.0 4194304
9000004 SELF 400.0 4194304
9000005 1 400.0 4194304" "🧊 Cache cold  💻 Proc 1.5c 2.0G"
check_resources "떨어져 나간 작업은 세션 ID 로 찾아 자식까지 합산, 다른 세션 것은 제외" "ROOT 1 0.0 0 claude
9000001 1 100.0 1048576 node server.js CLAUDE_CODE_SESSION_ID=s1
9000002 9000001 50.0 0 sleep 9
9000003 1 400.0 0 node server.js CLAUDE_CODE_SESSION_ID=s2" "🧊 Cache cold  💻 Proc 1.5c 1.0G"
check_resources "세션이 띄운 데몬 아래의 다른 세션은 제외" "ROOT 1 10.0 0 claude
9000001 ROOT 400.0 0 /x/bin/claude daemon run
9000002 9000001 400.0 0 claude" "🧊 Cache cold  💻 Proc 0.1c 0.0G"
check_resources "세션에서 연 GUI 앱은 제외, 직접 띄운 앱은 합산" "ROOT 1 0.0 0 claude
9000001 1 400.0 0 /Applications/Visual Studio Code.app/Contents/MacOS/Code CLAUDE_CODE_SESSION_ID=s1
9000002 9000001 400.0 0 gopls CLAUDE_CODE_SESSION_ID=s1
9000003 ROOT 120.0 0 /Applications/Google Chrome.app/Contents/MacOS/Google Chrome --headless" "🧊 Cache cold  💻 Proc 1.2c 0.0G"
check_resources "작은 값도 표시" "ROOT 1 0.0 1024" "🧊 Cache cold  💻 Proc 0.0c 0.0G"
check_resources "4코어 이상이면 불" "ROOT 1 400.0 1024" "🧊 Cache cold  🔥 Proc 4.0c 0.0G"
check_resources "ps 실패면 항목 없음" "" "🧊 Cache cold"

[ $fail -eq 0 ] && echo ok
exit $fail
