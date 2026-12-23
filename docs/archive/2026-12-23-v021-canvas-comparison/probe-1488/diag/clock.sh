#!/bin/bash
# Wave 11: GPU clock under load, by atrace, 5 s per arm. Usage: clock.sh <main|const> <apk>
set -uo pipefail
export ANDROID_SERIAL=11181FDD4002MY PATH=$PATH:<android-sdk>/platform-tools
P=com.driftsys.dashscene.showcase; O=$(cd "$(dirname "$0")" && pwd)/clock-$1; mkdir -p $O
adb shell am force-stop $P; adb install -r $2 >/dev/null
[ "$(adb shell "sha256sum \$(pm path $P | sed s/^package://)" | cut -d' ' -f1)" = "$(shasum -a 256 <$2 | cut -d' ' -f1)" ] || { echo HASH; exit 1; }
adb shell input keyevent KEYCODE_WAKEUP; adb shell wm dismiss-keyguard; adb shell wm size reset; sleep 3
adb shell settings put system accelerometer_rotation 0; adb shell settings put system user_rotation 1; sleep 1
adb logcat -c
adb shell am start -n $P/com.unity3d.player.UnityPlayerActivity -e unity "'-renderer painter -pulse 0'" >/dev/null; sleep 12
for e in surfaces typography layout E0 E1 S1 A1 A6 N400 G1; do
  case $e in surfaces|typography|layout|S1|A6|G1) sleep 4; adb shell atrace -t 5 freq gfx > $O/$e.txt 2>&1
    echo "$1 $e: $(grep -a -c gpu_frequency $O/$e.txt) events; $(grep -a -o 'gpu_frequency:.*' $O/$e.txt | sort | uniq -c | sort -rn | head -6 | tr '\n' ';' | tr -s ' ')";; esac
  adb shell input keyevent 93; sleep 2
done
adb logcat -d -v raw -s Unity:I | tr -d '\r' | grep -aE '\[showcase\] (drew|renderer|drawable|pulse)' > $O/log.txt; adb shell am force-stop $P
