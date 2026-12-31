#!/bin/bash
# 플레이 시험 한 경로를 돌린다. 사용: tools/test/play.sh <경로> [화면을 저장할 폴더]
# 환경 변수: GODOT(실행 파일), T(제한 시간, 초), X(그대로 넘길 인자. 예: X=--stop)
cd "$(dirname "$0")/../.." || exit 1
GODOT=${GODOT:-godot}
OUT=${OUT:-build/test}; mkdir -p "$OUT"; touch build/.gdignore
SHOTS=""; [ -n "$2" ] && { mkdir -p "$2"; SHOTS="--shots=$2"; }
ONLY=""; [ "$1" != story ] && ONLY="--only=$1"
FAST=1; FIXED="--fixed-fps 60"
# 앱 전환 경로만 실제 시간으로 돌린다. 빠르게 돌리면 손짓이 어긋난다.
[ "$1" = switcher ] && { FAST=1.6; FIXED=""; }
RUN=""; [ "$(uname)" = Linux ] && command -v xvfb-run >/dev/null && RUN="xvfb-run -a -s '-screen 0 1280x1024x24'"
LIMIT=""; command -v timeout >/dev/null && LIMIT="timeout ${T:-300}"
eval $LIMIT $RUN "\"$GODOT\"" --path . $FIXED --resolution 480x960 res://tests/playthrough.tscn -- --quick --fast=$FAST $ONLY $SHOTS $X > "$OUT/$1.log" 2>&1
run_status=$?
grep -E "FAIL|SCRIPT ERROR|Parse|got|PLAYTHROUGH|at: .*gd" "$OUT/$1.log" | head -25 | sed "s/^/[$1] /"
if [ "$run_status" -ne 0 ]; then exit "$run_status"; fi
grep -q "PLAYTHROUGH OK" "$OUT/$1.log" && ! grep -qE "^ *FAIL|SCRIPT ERROR|Parse Error" "$OUT/$1.log"
