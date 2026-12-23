#!/bin/bash
# cadence.sh <n>: one take of the compositor side (D2 of the budget record) for
# round n. Per state, one launch of one player; for each scene the renderers are
# cycled with the C key and read with gpu-capture.sh, DS_GPU_WINDOW=10, 5 s after
# each switch. Refuses a reading whose renderer or scene readback is wrong.
# After each capture, one /proc snapshot names the core of each busy thread.
# Adapted from probe-1488/table-gpu.sh.
set -uo pipefail
. "$(cd "$(dirname "$0")" && pwd)/common.sh"
N=$1; S="rest transition"; [ $((N % 2)) = 0 ] && S="transition rest"
last() { $ADB logcat -d | tr -d '\r' | LC_ALL=C grep -aF "$1" | tail -1 | sed 's/^.*I Unity *: //'; }
hash_check || exit 1
ACT=$($ADB shell cmd package resolve-activity --brief $P | tr -d '\r' | tail -1)
for s in $S; do
  pulse=0; [ $s = transition ] && pulse=0.5
  out=$O/c$N/$s; mkdir -p "$out"
  $ADB shell am force-stop $P; wake; $ADB shell wm size reset; sleep 2
  $ADB shell settings put system accelerometer_rotation 0; $ADB shell settings put system user_rotation 1
  $ADB logcat -c; $ADB shell am start -n "$ACT" -e unity "'-renderer painter -pulse $pulse'" > /dev/null; sleep 12
  echo "== c$N $s $(last '[showcase] pulse:') $(state_line)"
  case "$s:$(last '[showcase] pulse:')" in rest:*"pulse: off"*|transition:*"every 0.5 s"*) ;; *) echo "PULSE READBACK WRONG"; exit 1;; esac
  for scene in surfaces typography layout; do
    for want in painter canvas none; do
      got=$(last '[showcase] renderer:' | sed 's/.*renderer: //'); drew=$(last '[showcase] drew scene')
      [ "$got" = $want ] || { echo "RENDERER READBACK '$got' not $want"; exit 1; }
      case "$drew" in *"drew scene $scene:"*) ;; *) echo "SCENE READBACK '$drew' not $scene"; exit 1;; esac
      d=$out/$scene-$want; mkdir -p "$d"
      DS_GPU_WINDOW=10 $T/measure/android/gpu-capture.sh "$d" $P > "$d/console.txt" 2>&1 || { echo "CAPTURE FAILED"; cat "$d/console.txt"; exit 1; }
      pid=$($ADB shell pidof $P | tr -d '\r')
      $ADB shell "cat /proc/$pid/task/*/stat; sleep 1; echo ==; cat /proc/$pid/task/*/stat; cat /sys/devices/system/cpu/cpu*/cpufreq/scaling_cur_freq" > "$d/threads.txt" 2>&1
      python3 $O/latency-cadence.py "$d/sf-latency.txt" > "$d/cadence.txt"
      echo "  $s $scene $want | $(grep 'frameReady' "$d/cadence.txt" | sed 's/.*: //') | $(tr -d '\r' < "$d/sf-timestats.txt" | grep -A40 "layerName.*BLAST" | grep -m1 averageFPS)"
      $ADB shell input keyevent 31; sleep 5
    done
    [ $scene = layout ] || { $ADB shell input keyevent 93; sleep 5; }
  done
  $ADB logcat -v epoch -d | tr -d '\r' | LC_ALL=C grep -aE '\[showcase\]|\[dashscene\]' > "$out/showcase.log"
done
$ADB shell am force-stop $P
hash_check || exit 1
echo "CADENCE $N DONE"
