#!/bin/bash
# probe-1488 #1451: D1's GPU reading. Usage: table-gpu.sh <outdir> <apk> <rounds>
# Per round, per state (rest = -pulse 0, transition = -pulse 0.5; order alternates
# by round): one launch under `-renderer painter -pulse P`; for each scene
# (entries 0-2, PAGE_DOWN between them) read painter, canvas and none in that
# order, cycling with KEYCODE_C (31), 6 s after each switch, by gpu-capture.sh
# with DS_GPU_WINDOW=10. Each reading names the renderer from the player's own
# last `[showcase] renderer:` line and the entry from its last `drew` line, and
# refuses a reading whose renderer is not the one asked for.
set -uo pipefail
export ANDROID_SERIAL=11181FDD4002MY
OUT=$1; APK=$2; ROUNDS=$3; P=com.driftsys.dashscene.showcase
H=docs/archive/2026-12-23-v021-canvas-comparison/probe-1488
CAP=<worktrees>/p1488-main/measure/android/gpu-capture.sh
mkdir -p "$OUT"; ADB=$(which adb)
last() { adb logcat -d | grep -F "$1" | tail -1 | sed 's/^.*I Unity *: //'; }
adb shell am force-stop $P; adb install -r "$APK" > /dev/null
adb pull "$(adb shell pm path $P | sed 's/^package://' | tr -d '\r')" "$OUT/dev.apk" > /dev/null
[ "$(shasum -a 256 < "$APK")" = "$(shasum -a 256 < "$OUT/dev.apk")" ] || { echo "HASH MISMATCH" | tee -a "$OUT/run.log"; exit 1; }
echo "hash-ok $(shasum -a 256 < "$APK" | cut -c1-12)" | tee -a "$OUT/run.log"; rm -f "$OUT/dev.apk"
ACT=$(adb shell cmd package resolve-activity --brief $P | tr -d '\r' | tail -1)
for r in $(seq 1 "$ROUNDS"); do
  if [ $((r % 2)) -eq 1 ]; then states="rest transition"; else states="transition rest"; fi
  for st in $states; do
    [ "$st" = rest ] && pulse=0 || pulse=0.5
    adb shell am force-stop $P; adb logcat -c
    adb shell am start -n "$ACT" -e unity "'-renderer painter -pulse $pulse'" > /dev/null
    sleep 10
    pl=$(last '[showcase] pulse:'); echo "=== round $r $st: $pl $(date '+%H:%M:%S')" | tee -a "$OUT/run.log"
    case "$st:$pl" in rest:*"pulse: off"*|transition:*"every 0.5 s"*) ;; *) echo "PULSE READBACK WRONG" | tee -a "$OUT/run.log"; exit 1;; esac
    for i in 0 1 2; do
      for want in painter canvas none; do
        got=$(last '[showcase] renderer:' | sed 's/.*renderer: //')
        drew=$(last '[showcase] drew' | cut -c1-60)
        scene=$(echo "$drew" | sed -E 's/^\[showcase\] drew (scene )?([a-z]+).*/\2/')
        [ "$got" = "$want" ] || { echo "RENDERER READBACK $got != $want" | tee -a "$OUT/run.log"; exit 1; }
        d="$OUT/r$r-$st/$scene-$want"; mkdir -p "$d"
        ADB=$ADB DS_GPU_WINDOW=10 "$CAP" "$d" $P > "$d.capture.txt" 2>&1
        fr=$(python3 "$H/latency-cadence.py" "$d/sf-latency.txt" | grep frameReady | grep -oE '[0-9]+ intervals, mean [0-9.]+ ms, median [0-9.]+')
        fps=$(tr -d '\r' < "$d/sf-timestats.txt" | grep -m1 averageFPS | sed 's/averageFPS = //')
        echo "  r$r $st $scene $want | $fr | fps $fps" | tee -a "$OUT/run.log"
        adb shell input keyevent 31; sleep 6
      done
      [ $i -lt 2 ] && { adb shell input keyevent 93; sleep 6; }
    done
    adb logcat -d | grep -F '[showcase]' | sed 's/^.*I Unity *: //' > "$OUT/r$r-$st/showcase.log"
  done
done
adb shell am force-stop $P; echo "=== done $(date '+%H:%M:%S')" | tee -a "$OUT/run.log"
