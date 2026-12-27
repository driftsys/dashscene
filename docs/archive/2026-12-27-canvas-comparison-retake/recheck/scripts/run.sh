#!/bin/bash
# install, then four at-rest launches; continues past a refused launch
cd "$(dirname "$0")"
S="python3 session.py"; A=surfaces,typography,layout; B=layout,typography,surfaces
$S install || exit 1
for x in "r1-painter-rest painter $A" "r1-canvas-rest canvas $A" "r2-painter-rest painter $B" "r2-canvas-rest canvas $B"; do
  set -- $x
  $S cost $1 "-renderer $2 -pulse 0 -entries $3"; rc=$?
  echo "$1 exit $rc"; [ $rc = 0 ] || [ $rc = 3 ] || break
done
echo done
