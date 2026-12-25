#!/bin/bash
# usage: rounds.sh <round> <fwd|back>. One launch per entry; a dropped log stream repeats the entry.
D=$(dirname "$0"); E="surfaces typography layout S1 RR1 G1 A6"; [ "$2" = back ] && E="A6 G1 RR1 S1 layout typography surfaces"
for e in $E; do for try in 1 2 3; do
  R=$D/../raw/r$1; mkdir -p $R; cp $R/run.log $R/before.log 2>/dev/null || : > $R/before.log
  python3 $D/drive.py round $1 $2 $e; s=$?; [ $s = 0 ] && break
  [ $s = 3 ] || exit $s
  mv $R/run.log $R/dropped-$e-$try.log; mv $R/before.log $R/run.log; echo "== $e repeated"
done; [ $s = 0 ] || exit 1; done; echo "== round $1 complete"
