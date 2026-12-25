#!/bin/bash
# usage: rounds.sh <round> <fwd|back>. One launch per entry; a dropped log stream repeats the entry.
D=$(dirname "$0"); E="typography surfaces layout"; [ "$2" = back ] && E="layout surfaces typography"; [ -n "$3" ] && E="$3"
for e in $E; do for try in 1 2 3; do
  R=$D/../raw/r$1; mkdir -p $R; cp $R/run.log $R/before.log 2>/dev/null || : > $R/before.log
  python3 $D/drive.py round $1 $2 $e a,e,ec,de,xc,xc2,canvas,none; s=$?; [ $s = 0 ] && break
  [ $s = 3 ] || exit $s
  mv $R/run.log $R/dropped-$e-$try.log; mv $R/before.log $R/run.log; echo "== $e repeated"
done; [ $s = 0 ] || exit 1; done; echo "== round $1 complete"
