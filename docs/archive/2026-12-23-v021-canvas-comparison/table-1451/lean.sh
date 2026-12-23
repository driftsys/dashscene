#!/bin/bash
# lean.sh <n>: the lean painter's row, release demo-android at 2340x1080. Per
# scene: frame-capture.sh (Timing's own line, three samples of 240 drawn frames,
# with the CPU sampler), one invocation per scene so the rotation can be set
# after the previous stop; then a new launch read by gpu-capture.sh over 10 s.
set -uo pipefail
. "$(cd "$(dirname "$0")" && pwd)/common.sh"
L=$O/apks/lean-e64fdd0.apk; Q=dev.driftsys.dashscene.demo; N=$1
[ "$(shasum -a 256 < $L)" = "$(shasum -a 256 < $T/target/android-demo/showcase.apk)" ] || { echo "LEAN APK MOVED"; exit 1; }
$ADB shell am force-stop $P; $ADB shell wm size reset
turn() { $ADB shell am force-stop $Q; wake; sleep 2; $ADB shell settings put system accelerometer_rotation 0; $ADB shell settings put system user_rotation 1; sleep 1; }
for s in surfaces typography layout; do
  d=$O/lean$N/$s; mkdir -p $d; turn; echo "== lean$N $s $(state_line)"
  ( cd $T && ./measure/android/frame-capture.sh $d release $s ) > $d/console.txt 2>&1; echo "exit $?"; tail -2 $d/console.txt
  dev=$($ADB shell sha256sum "$($ADB shell pm path $Q | sed 's/^package://' | tr -d '\r')" | cut -d' ' -f1)
  [ "$dev" = "$(shasum -a 256 $L | cut -d' ' -f1)" ] && echo "hash-ok $dev" || { echo "HASH MISMATCH"; exit 1; }
  grep '^| ' $d/frames.md
  turn; $ADB logcat -c; $ADB shell am start -W -n $Q/dev.driftsys.dashscene.demo.DemoActivity --es scene $s > /dev/null; sleep 8
  DS_GPU_WINDOW=10 $T/measure/android/gpu-capture.sh $d/compositor $Q > $d/compositor.console.txt 2>&1; echo "gpu-capture exit $?"
  python3 $O/latency-cadence.py $d/compositor/sf-latency.txt | grep mean
  tr -d '\r' < $d/compositor/sf-timestats.txt | grep -A60 'layerName.*BLAST' | grep -E 'averageFPS|droppedFrames|totalFrames'
  $ADB logcat -d | grep -E 'dashscene: (scene|attached)' | tail -2
done
$ADB shell am force-stop $Q
echo "LEAN $N DONE"
