#!/bin/sh
# resources.sh 출력 검사. 실행: sh plugins/cockpit/scripts/test.sh
# 표에서 ROOT 는 resources.sh 의 부모 pid, SELF 는 resources.sh 자신의 pid 로 바뀐다.
dir=$(dirname "$0")
fail=0
export as_self='export SELF=$$; exec "$0" "$1" s1'
as_claude='export ROOT=$$; echo "$ROOT"; "$0" -c "$as_self" "$0" "$1"; exit'

# $1: 설명, $2: ps 표 (pid ppid %cpu rss_kb command, 비면 ps 실패), $3: 기대 출력 "<코어> <GB>" (뒤에 ROOT 가 붙는다)
check() {
  for shell in sh bash; do
    out=$(PATH="$dir/testdata/bin:$PATH" PS_TABLE="$2" sh -c "$as_claude" "$shell" "$dir/resources.sh")
    root=${out%%[!0-9]*}
    want="$root${3:+
$3 $root}"
    [ "$out" = "$want" ] || { echo "FAIL: $1 ($shell, out=$out)"; fail=1; }
  done
}

check "자손만 합산, 스크립트 자신과 남의 프로세스는 제외" "9000003 9000002 100.0 1048576
9000002 ROOT 30.0 524288
ROOT 1 20.0 524288
SELF ROOT 400.0 4194304
9000004 SELF 400.0 4194304
9000005 1 400.0 4194304" "1.50 2.00"
check "떨어져 나간 작업은 세션 ID 로 찾아 자식까지 합산, 다른 세션 것은 제외" "ROOT 1 0.0 0 claude
9000001 1 100.0 1048576 node server.js CLAUDE_CODE_SESSION_ID=s1
9000002 9000001 50.0 0 sleep 9
9000003 1 400.0 0 node server.js CLAUDE_CODE_SESSION_ID=s2" "1.50 1.00"
check "세션이 띄운 데몬 아래의 다른 세션은 제외" "ROOT 1 10.0 0 claude
9000001 ROOT 400.0 0 /x/bin/claude daemon run
9000002 9000001 400.0 0 claude" "0.10 0.00"
check "세션에서 연 GUI 앱은 제외, 직접 띄운 앱은 합산" "ROOT 1 0.0 0 claude
9000001 1 400.0 0 /Applications/Visual Studio Code.app/Contents/MacOS/Code CLAUDE_CODE_SESSION_ID=s1
9000002 9000001 400.0 0 gopls CLAUDE_CODE_SESSION_ID=s1
9000003 ROOT 120.0 0 /Applications/Google Chrome.app/Contents/MacOS/Google Chrome --headless" "1.20 0.00"
check "작은 값도 출력" "ROOT 1 0.0 1024" "0.00 0.00"
check "ps 실패면 출력 없음" "" ""

[ $fail -eq 0 ] && echo ok
exit $fail
