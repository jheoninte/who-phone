#!/usr/bin/env bash
# PARTS="call" records only that part again.
# Records the App Store preview scenes into /tmp/preview-raw. Needs Godot 4.8 on PATH, and xvfb-run on Linux without a screen.
set -euo pipefail
cd "$(dirname "$0")/.."
out=/tmp/preview-raw
[ -e override.cfg ] && { echo "override.cfg already exists, move it away first"; exit 1; }
trap 'rm -f override.cfg' EXIT
printf '[display]\nwindow/size/viewport_width=886\nwindow/size/viewport_height=1920\nwindow/size/window_width_override=886\nwindow/size/window_height_override=1920\n' > override.cfg
screen=()
[ "$(uname)" = Linux ] && screen=(xvfb-run -a -s "-screen 0 1000x2000x24")
jobs=()
for part in ${PARTS:-lock call question}; do
	rm -rf "${out:?}/$part"
	mkdir -p "$out/$part"
	LP_NUM_THREADS=${LP_NUM_THREADS:-2} "${screen[@]}" godot --path . --resolution 886x1920 --fixed-fps 30 --disable-vsync \
		--write-movie "$out/$part/f.png" res://tools/capture_preview.tscn -- --part="$part" > "$out/$part/log.txt" 2>&1 &
	jobs+=($!)
	sleep 1
done
bad=0
for job in "${jobs[@]}"; do wait "$job" || bad=1; done
grep -hE "FAIL|MARK|PREVIEW|ERROR" "$out"/*/log.txt || true
exit $bad
