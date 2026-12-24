#!/bin/bash
# Wave 11: one screenshot per arm, no timing readings. Usage: shots.sh <main|const> <apk>
set -uo pipefail
export ANDROID_SERIAL=11181FDD4002MY PATH=$PATH:<android-sdk>/platform-tools
P=com.driftsys.dashscene.showcase; O=$(cd "$(dirname "$0")" && pwd)/shots-$1; mkdir -p $O
adb shell am force-stop $P; adb install -r $2 >/dev/null
[ "$(adb shell "sha256sum \$(pm path $P | sed s/^package://)" | cut -d' ' -f1)" = "$(shasum -a 256 <$2 | cut -d' ' -f1)" ] || { echo HASH; exit 1; }
adb shell input keyevent KEYCODE_WAKEUP; adb shell wm dismiss-keyguard; adb shell wm size reset; sleep 3
adb shell settings put system accelerometer_rotation 0; adb shell settings put system user_rotation 1; sleep 1
adb logcat -G 16M; adb logcat -c
adb shell am start -n $P/com.unity3d.player.UnityPlayerActivity -e unity "'-renderer painter -pulse 0'" >/dev/null; sleep 12
for e in surfaces typography layout E0 E1 S1 A1 A6 N400 G1 RR1; do
  adb exec-out screencap -p > $O/$e-painter.png
  if [ $1 = main ]; then adb shell input keyevent 31; sleep 2; adb exec-out screencap -p > $O/$e-canvas.png
    adb shell input keyevent 31; sleep 1; adb shell input keyevent 31; sleep 1; fi
  adb shell input keyevent 93; sleep 2
done
adb logcat -d -v raw -s Unity:I | tr -d '\r' | grep -aE '\[showcase\] (drew|renderer|drawable|pulse)' > $O/log.txt
adb shell am force-stop $P; grep -a drawable $O/log.txt; grep -ac drew $O/log.txt
