#!/bin/bash
# round.sh <n>: one round of the CPU and GPU-time side. Checks the installed
# hash, then one unity-frame-cost.sh launch (one sweep) for each state and
# renderer. Order rotates by round. The floor draws no frame, so the script only
# takes it with -pulse 0: it is launched beside each state, both times at rest.
set -uo pipefail
. "$(cd "$(dirname "$0")" && pwd)/common.sh"
N=$1
case $((N % 3)) in
  1) S="rest transition"; R="painter canvas none" ;;
  2) S="transition rest"; R="canvas none painter" ;;
  0) S="rest transition"; R="none painter canvas" ;;
esac
hash_check || exit 1
for s in $S; do for r in $R; do
  pulse=0; [ "$s" = transition ] && [ "$r" != none ] && pulse=0.5
  d=$O/r$N/$s-$r; mkdir -p "$d"; wake
  echo "== r$N $s $r pulse $pulse $(state_line)"
  for try in 1 2; do
    ( cd $T && DS_DISPLAY=rotate DS_SWEEPS=1 DS_DWELL=25 DS_UNITY_ARGS="-renderer $r -pulse $pulse" \
        ./measure/android/unity-frame-cost.sh $P "$d" ) > "$d/console.txt" 2>&1; rc=$?
    tail -4 "$d/console.txt"; echo "exit $rc (try $try)"
    [ $rc = 0 ] && break
    cp -R "$d" "$d-refused-$try"
  done
  [ $rc = 0 ] || { echo "REFUSED TWICE r$N $s $r"; exit 1; }
done; done
hash_check || exit 1
echo "ROUND $N DONE"
