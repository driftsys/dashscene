#!/bin/bash
O=$(cd "$(dirname "$0")" && pwd)
until grep -qE 'ROUND 1 DONE|REFUSED TWICE|MISMATCH|MOVED' $O/round-1.console.txt; do sleep 5; done
grep -q 'ROUND 1 DONE' $O/round-1.console.txt || { echo "round 1 stopped"; exit 1; }
sleep 5; python3 $O/ref-check.py || { echo "REFERENCE OFF"; exit 1; }
for n in 2 3; do
  $O/cadence.sh $n > $O/cadence-$n.console.txt 2>&1 || { tail -3 $O/cadence-$n.console.txt; exit 1; }
  $O/round.sh $n > $O/round-$n.console.txt 2>&1 || { tail -8 $O/round-$n.console.txt; exit 1; }
done
echo "ALL ROUNDS DONE $(date)"
