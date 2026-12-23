#!/bin/bash
# probe-1488: #1448 and #1450 before/after, interleaved. Usage: interleave.sh <outdir> <rounds> <arm>...
# Each round runs every arm once, the order rotated by one per round. Per arm:
# force-stop, adb install -r, hash-compare the device's base.apk with the local
# APK (abort on mismatch), launch as the recipe does (monkey LAUNCHER), wait 10 s,
# then for each of the three scenes (entry 0, then PAGE_DOWN): D2's two
# compositor readings by gpu-capture.sh with DS_GPU_WINDOW=10, the entry named
# by the player's own `drew` line before and after the window.
set -euo pipefail
OUT=$1; ROUNDS=$2; shift 2; ARMS=("$@")
export ANDROID_SERIAL=11181FDD4002MY
ADB=<android-sdk>/platform-tools/adb
APP=com.driftsys.dashscene.showcase
HERE=docs/archive/2026-12-23-v021-canvas-comparison/probe-1488
CAP=<worktrees>/p1488-main/measure/android/gpu-capture.sh
mkdir -p "$OUT"
drew() { $ADB logcat -d | grep -F '[showcase] drew' | tail -1 | sed 's/^.*I Unity *: //' | cut -c1-80; }
n=${#ARMS[@]}
for r in $(seq 1 "$ROUNDS"); do
  for k in $(seq 0 $((n-1))); do
    arm=${ARMS[$(( (k + r - 1) % n ))]}
    d="$OUT/r$r-$arm"; mkdir -p "$d"
    apk="$HERE/apks/unity-$arm.apk"
    echo "=== round $r arm $arm $(date '+%H:%M:%S')" | tee -a "$OUT/run.log"
    $ADB shell am force-stop $APP
    $ADB install -r "$apk" > "$d/install.txt" 2>&1
    $ADB pull "$($ADB shell pm path $APP | sed 's/^package://' | tr -d '\r')" "$d/device.apk" > /dev/null
    a=$(shasum -a 256 "$apk" | cut -d' ' -f1); b=$(shasum -a 256 "$d/device.apk" | cut -d' ' -f1); rm -f "$d/device.apk"
    echo "sha256 local $a device $b" | tee -a "$d/install.txt" >> "$OUT/run.log"
    [ "$a" = "$b" ] || { echo "HASH MISMATCH on $arm" | tee -a "$OUT/run.log"; exit 1; }
    $ADB logcat -c
    $ADB shell monkey -p $APP -c android.intent.category.LAUNCHER 1 > /dev/null 2>&1
    sleep 10
    for i in 0 1 2; do
      before=$(drew)
      name=$(echo "$before" | sed -E 's/^\[showcase\] drew (scene )?([a-z]+).*/\2/')
      ADB="$ADB" DS_GPU_WINDOW=10 "$CAP" "$d/$name" "$APP" > "$d/$name.capture.txt" 2>&1 || true
      after=$(drew)
      echo "entry $i: $before" >> "$d/entries.txt"
      [ "$before" = "$after" ] || echo "WARNING entry changed: $after" | tee -a "$d/entries.txt" "$OUT/run.log"
      python3 "$HERE/latency-cadence.py" "$d/$name/sf-latency.txt" > "$d/$name.cadence.txt" 2>&1 || true
      fr=$(grep -m1 'frameReady' "$d/$name.cadence.txt" || echo "no cadence")
      fps=$(tr -d '\r' < "$d/$name/sf-timestats.txt" 2>/dev/null | grep -m1 '^averageFPS' || echo "averageFPS ?")
      echo "  $arm r$r $name | $fr | $fps" | tee -a "$OUT/run.log"
      if [ $i -lt 2 ]; then $ADB shell input keyevent 93; sleep 6; fi
    done
    $ADB logcat -d | grep -F '[showcase]' | sed 's/^.*I Unity *: //' > "$d/showcase.log" || true
    $ADB shell am force-stop $APP
  done
done
echo "=== done $(date '+%H:%M:%S')" | tee -a "$OUT/run.log"
