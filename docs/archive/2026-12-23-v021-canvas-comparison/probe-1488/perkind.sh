#!/bin/bash
# probe-1488 #1413: one launch of the per-kind APK, D2's two readings on entries 6-10.
# Usage: perkind.sh <outdir> <apk>
set -uo pipefail
export ANDROID_SERIAL=11181FDD4002MY
D=$1; APK=$2; P=com.driftsys.dashscene.showcase; H=docs/archive/2026-12-23-v021-canvas-comparison/probe-1488
CAP=<worktrees>/p1488-main/measure/android/gpu-capture.sh
mkdir -p $D; adb shell am force-stop $P; adb install -r $APK >/dev/null
adb pull $(adb shell pm path $P | sed 's/^package://' | tr -d '\r') $D/dev.apk >/dev/null
[ "$(shasum -a 256 <$APK)" = "$(shasum -a 256 <$D/dev.apk)" ] && echo "hash-ok $(shasum -a 256 <$APK | cut -c1-12)" | tee $D/install.txt || { echo HASH MISMATCH; exit 1; }; rm $D/dev.apk
adb logcat -c; adb shell monkey -p $P -c android.intent.category.LAUNCHER 1 >/dev/null 2>&1; sleep 10
for k in 1 2 3 4 5 6; do adb shell input keyevent 93; sleep 3; done; sleep 4
for i in solid linear radial stroke glyph; do
  drew=$(adb logcat -d | grep -F '[showcase] drew' | tail -1 | sed 's/^.*I Unity *: //' | cut -c1-70)
  ADB=$(which adb) DS_GPU_WINDOW=10 $CAP $D/$i $P >/dev/null 2>&1
  after=$(adb logcat -d | grep -F '[showcase] drew' | tail -1 | sed 's/^.*I Unity *: //' | cut -c1-70)
  [ "$drew" = "$after" ] || echo "WARNING entry changed during $i"
  fr=$(python3 $H/latency-cadence.py $D/$i/sf-latency.txt | grep frameReady | sed 's/.*: //')
  fps=$(tr -d '\r' <$D/$i/sf-timestats.txt | grep -m1 averageFPS)
  echo "$i | $drew | $fr | $fps" | tee -a $D/entries.txt
  adb shell input keyevent 93; sleep 6
done
adb logcat -d | grep -F '[showcase]' | sed 's/^.*I Unity *: //' > $D/showcase.log; adb shell am force-stop $P
