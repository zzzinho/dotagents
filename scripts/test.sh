#!/bin/sh
# 에이전트 정의가 model 을 opus·sonnet·haiku 중 하나로 명시하는지 검사. 실행: sh scripts/test.sh
# model 이 없거나 inherit 면 모델을 넘기지 않는 호출이 부모 모델(fable 일 수 있다)로 돈다.
cd "$(dirname "$0")/.." || exit 1
fail=0
for f in plugins/*/agents/*.md; do
  [ -f "$f" ] || continue
  model=$(awk 'NR == 1 { if ($0 != "---") exit; next } /^---$/ { exit } /^model:/ { sub(/^model:[ \t]*/, ""); sub(/[ \t]+$/, ""); print; exit }' "$f")
  case $model in
    opus|sonnet|haiku) ;;
    *) echo "FAIL: $f: model 을 opus·sonnet·haiku 중 하나로 적는다 (지금: '${model}')"; fail=1 ;;
  esac
done
[ "$fail" = 0 ] || exit 1
echo ok
