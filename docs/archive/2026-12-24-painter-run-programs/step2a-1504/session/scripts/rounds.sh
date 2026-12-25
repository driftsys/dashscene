#!/bin/bash
# usage: rounds.sh six | clip | draws; the second round of each is the first one in reverse order
R="$(dirname "$0")/run.sh"; P='-renderer painter'
arm() { case "$1" in
  painter-rest)   echo "$P -pulse 0" ;;
  painter-pulse)  echo "$P -pulse 0.5" ;;
  canvas-rest)    echo "-renderer canvas -pulse 0" ;;
  canvas-pulse)   echo "-renderer canvas -pulse 0.5" ;;
  none-rest)      echo "-renderer none -pulse 0" ;;
  clip-product)   echo "$P -pulse 0" ;;
  clip-noneloop)  echo "$P -pulse 0 -clip-state none-as-loop" ;;
  clip-oneloop)   echo "$P -pulse 0 -clip-state onebox-as-loop" ;;
  rest-bound0)    echo "$P -pulse 0 -most-runs 0" ;;
  rest-unbounded) echo "$P -pulse 0 -most-runs 1000000" ;;
  every-bound0)   echo "$P -pulse 0 -most-runs 0 -draw-every-frame" ;;
  every-unbounded) echo "$P -pulse 0 -most-runs 1000000 -draw-every-frame" ;;
  every-product)  echo "$P -pulse 0 -draw-every-frame" ;;
esac; }
case "$1" in
  six)   a="painter-rest painter-pulse canvas-rest canvas-pulse none-rest"; b="none-rest canvas-pulse canvas-rest painter-pulse painter-rest" ;;
  clip)  a="clip-product clip-noneloop clip-oneloop"; b="clip-oneloop clip-noneloop clip-product" ;;
  draws) a="rest-bound0 rest-unbounded every-bound0 every-unbounded every-product"; b="every-product every-unbounded every-bound0 rest-unbounded rest-bound0" ;;
  *) exit 2 ;;
esac
for x in $a; do "$R" cost "r1-$x" "$(arm "$x")" || echo "failed r1-$x"; done
for x in $b; do "$R" cost "r2-$x" "$(arm "$x")" || echo "failed r2-$x"; done
