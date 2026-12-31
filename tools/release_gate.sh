#!/bin/bash
# Run with Godot 4.8 stable. The playthrough runner needs a display or xvfb.
set -uo pipefail
cd "$(dirname "$0")/.." || exit 1
export GODOT=${GODOT:-godot}
export OUT=${OUT:-build/test/release-gate}
mkdir -p "$OUT" || exit 1
touch build/.gdignore
version=$("$GODOT" --version) || exit 1
case "$version" in
    4.8.stable*) ;;
    *) printf '[release_gate] Godot 4.8 stable required, got %s\n' "$version"; exit 1 ;;
esac
"$GODOT" --headless --editor --import --path . --quit > "$OUT/import.log" 2>&1 || exit 1
if grep -nE 'SCRIPT ERROR|Parse Error' "$OUT/import.log"; then exit 1; fi
status=0
"$GODOT" --headless --path . --quit-after 600 res://tools/release_gate_check.tscn > "$OUT/data.log" 2>&1 || status=1
cat "$OUT/data.log"
grep -q 'RELEASE DATA OK' "$OUT/data.log" && ! grep -qE 'SCRIPT ERROR|Parse Error' "$OUT/data.log" || status=1
printf '[6/6] Playback and layout regression\n'
# Keep the settings focus/scroll test in a single window.
tools/test/play.sh game_settings || status=1
# The three JP app pilots still run, but cannot stand in for end-to-end paths.
tools/test/all.sh story apps people faces lost room dorm taxi room_android room_android_jp \
    ui_locale_apps sound_accessibility analytics_progress taxi_crack series_finale \
    addressee_jp_playthrough lost_jp_playthrough room_jp_apps dorm_jp_apps taxi_jp_apps || status=1
for route in room_jp_playthrough dorm_jp_playthrough taxi_jp_playthrough; do
    if grep -q "^func $route(" tests/playthrough.gd; then
        tools/test/play.sh "$route" || status=1
    else
        printf 'FAIL tests/playthrough.gd [%s] Full JP playthrough missing\n' "$route"
        status=1
    fi
done
if [ "$status" -eq 0 ]; then printf 'RELEASE GATE OK\n'; else printf 'RELEASE GATE BLOCKED\n'; fi
exit "$status"
