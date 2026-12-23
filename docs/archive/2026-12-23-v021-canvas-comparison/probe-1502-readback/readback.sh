#!/bin/bash
# PR #1502 readback. Usage: readback.sh <name> <apk> "<player args>" <dwell s per scene> <scenes>
# One launch of the installed player with the given arguments; PAGE_DOWN between
# scenes. Refuses to read unless the installed APK's sha256 is the given APK's.
# Writes <name>.log (all [showcase]/[dashscene] lines, epoch stamps) beside this file.
set -uo pipefail
export ANDROID_SERIAL=11181FDD4002MY
NAME=$1; APK=$2; ARGS=$3; DWELL=$4; SCENES=$5; P=com.driftsys.dashscene.showcase
H=$(cd "$(dirname "$0")" && pwd)
dev=$(adb shell sha256sum "$(adb shell pm path $P | sed 's/^package://' | tr -d '\r')" | cut -d' ' -f1)
loc=$(shasum -a 256 "$APK" | cut -d' ' -f1)
[ "$dev" = "$loc" ] || { echo "HASH MISMATCH device $dev local $loc"; exit 1; }
adb shell input keyevent KEYCODE_WAKEUP; adb shell wm dismiss-keyguard
adb shell settings put system accelerometer_rotation 0
# DISPLAY_SETUP=rotate (default): physical size, user_rotation 1.
# DISPLAY_SETUP=wmsize: what unity-frame-cost.sh does, wm size 2340x1080, user_rotation 0.
if [ "${DISPLAY_SETUP:-rotate}" = wmsize ]; then
  adb shell wm size 2340x1080; adb shell settings put system user_rotation 0
else
  adb shell wm size reset; adb shell settings put system user_rotation 1
fi
ACT=$(adb shell cmd package resolve-activity --brief $P | tr -d '\r' | tail -1)
adb shell am force-stop $P; adb logcat -c
adb shell am start -n "$ACT" -e unity "'$ARGS'" > /dev/null
sleep "$DWELL"
for _ in $(seq 2 "$SCENES"); do adb shell input keyevent 93; sleep "$DWELL"; done
{ echo "# $(date '+%F %T') apk sha256 $dev (device == local); args: $ARGS"
  adb logcat -v epoch -d | tr -d '\r' | grep -aE '\[showcase\]|\[dashscene\]|FATAL|AndroidRuntime'; } > "$H/$NAME.log"
adb shell am force-stop $P
cat "$H/$NAME.log"
