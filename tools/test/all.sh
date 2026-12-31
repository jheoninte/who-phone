#!/bin/bash
# 모든 플레이 경로를 네 개씩 함께 돌린다. 10분 안팎. "FAIL"과 "SCRIPT ERROR"가 없으면 통과.
cd "$(dirname "$0")/../.." || exit 1
LIST=${*:-story letter map unlocking pinch promo apps living music news people details edges tour endings album sender saves rewind shelf series_finale paywall store ads list_ads faces guide lost lost_endings lost_silence lost_replies lost_calls lost_records lost_devices after records pressure trust addressee_records room room_endings room_apps room_ads dorm dorm_records dorm_nights dorm_mornings dorm_fallback dorm_apps taxi taxi_lights taxi_night_endings taxi_morning_endings}
printf '%s\n' $LIST | xargs -P4 -I{} tools/test/play.sh {}
status=$?
if [ -z "$1" ]; then tools/test/play.sh switcher || status=1; fi
exit "$status"
