#!/bin/bash
# The untimed launches of RULES.md, then the six rounds. Stops at the first stop of session.py.
D=$(cd "$(dirname "$0")" && pwd)
while read -r mode name renderer; do
  for _ in 1 2 3 4; do python3 "$D/session.py" "$mode" "$name" "$renderer" rest < /dev/null; s=$?; [ $s -ne 3 ] && break; done
  [ $s -ne 0 ] && { echo "$name: exit $s"; exit 1; }
done <<L
cost u-rest-painter painter
cost u-rest-canvas canvas
cost u-rest-none none
cadence uc-rest painter
L
python3 "$D/rounds.py" 1,2,3,4,5,6
