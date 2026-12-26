#!/bin/bash
# The installation, the refused arguments, the first windows (step 4) and the pictures (step 5). Stops at the first failure.
S="python3 $(dirname "$0")/session.py"
SC=surfaces,typography,layout; ALL=$SC,S1,RR1,G1,A6,K400,rows33,thin,thick,stroke; REV=stroke,thick,thin,rows33,K400,A6,G1,RR1,S1,layout,typography,surfaces
set -e
$S install
$S first first-painter-1 "-renderer painter -pulse 0.5 -entries $ALL"
$S second first-painter-1-again "-renderer painter -pulse 0.5 -entries $ALL"
$S first first-canvas-1 "-renderer canvas -pulse 0.5 -entries $ALL"
$S second first-canvas-1-again "-renderer canvas -pulse 0.5 -entries $ALL"
$S first first-none-1 "-renderer none -pulse 0.5 -entries $ALL"
$S first first-canvas-2 "-renderer canvas -pulse 0.5 -entries $ALL"
$S first first-painter-2 "-renderer painter -pulse 0.5 -entries $ALL"
$S refuse refuse-cut "-renderer painter -pulse 0 -gate-cut Foo -entries $SC"
$S refuse refuse-entries "-renderer painter -pulse 0 -entries surfaces,foo"
$S shots product "-renderer painter -pulse 0 -entries $ALL"
$S shots loop "-renderer painter -pulse 0 -gate-cut LoopForOneBox -entries $ALL"
$S shots full "-renderer painter -pulse 0 -gate-cut FullQuadStrokes -entries $ALL"
$S shots product-2 "-renderer painter -pulse 0 -entries $ALL"
$S shots canvas "-renderer canvas -pulse 0 -entries $ALL"
echo "start.sh complete"
