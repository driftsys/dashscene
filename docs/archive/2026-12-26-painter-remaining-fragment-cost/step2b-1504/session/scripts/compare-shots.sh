#!/bin/bash
# Every picture comparison of step 5. Prints each verdict; writes ../pictures.txt.
cd "$(dirname "$0")/.." || exit 1
A=../../../2026-12-24-painter-run-programs/step2a-1504/session/shots; P="uv run -q scripts/pictures.py"; SC="surfaces typography layout"; D="S1 RR1 G1 A6"
c() { echo; echo "### $1"; shift; $P "$@"; echo "exit $?"; }
{
c "control: product against a second launch of it, limit 0" shots/product shots/product-2 0 0 $SC $D K400 rows33 thin thick stroke
c "hollow (product) against full-quad strokes, limit 1 level" shots/product shots/full 9999999 1 $SC $D K400 rows33 thin thick
c "hollow with the loop (LoopForOneBox) against full-quad strokes, limit 1 level" shots/loop shots/full 9999999 1 $SC stroke
c "product against LoopForOneBox" shots/product shots/loop 9999999 255 $SC $D K400 rows33 thin thick stroke
c "full-quad strokes against step 2a's product, limit 200 px and 2 levels" shots/full $A/product 200 2 $SC
c "product against step 2a's product, information" shots/product $A/product 9999999 255 $SC $D K400
echo; echo "### edges.py on layout"; for s in product full; do uv run -q --with numpy --with pillow scripts/edges.py shots/$s/layout.png; echo "$s exit $?"; done
echo; echo "### seams.py"; uv run -q --with numpy --with pillow scripts/seams.py; echo "exit $?"
} > pictures.txt 2>&1; cat pictures.txt
