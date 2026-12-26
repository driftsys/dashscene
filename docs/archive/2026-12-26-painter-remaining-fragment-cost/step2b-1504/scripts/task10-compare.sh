#!/bin/bash
# Task 10: steps 2 and 3. usage: task10-compare.sh   (writes task-10/compare.txt)
cd docs/archive/2026-12-26-painter-remaining-fragment-cost/step2b-1504 || exit 1
c() { echo "--- $*"; uv run -q scripts/compare.py "$@"; echo "exit $?"; }
{
echo "## dump"; ls task-10/gles | wc -l; find task-10/gles -empty | wc -l
grep -cE '^\[dump\] .* True ' task-10/dump.log
echo "procedural: Text $(ls task-10/gles | grep '^Text' | grep -c PROCEDURAL), overlay general $(ls task-10/gles | grep UnlitOverlay | grep PROCEDURAL | grep -vc DS_ONLY), one kind $(ls task-10/gles | grep PROCEDURAL | grep -c DS_ONLY), all $(ls task-10/gles | grep -c PROCEDURAL)"
for k in SOLID SQUARE LINEAR RADIAL ANGULAR DIAMOND STROKE; do echo "  DS_ONLY_$k $(ls task-10/gles | grep -c DS_ONLY_$k)"; done
ls task-10/gles | grep PROCEDURAL
n=0; e=0; for f in base/gles/*DOTS_INSTANCING_ON*; do n=$((n+1)); cmp -s "$f" "task-10/gles/$(basename "$f")" && e=$((e+1)) || echo "DOTS DIFF $(basename "$f")"; done; echo "DOTS $e of $n equal the base; $(ls task-10/gles | grep -c DOTS_INSTANCING_ON) in the dump"
for b in task-9 task-8 base; do n=0; for f in task-10/gles/*; do g=$b/gles/$(basename "$f"); if [ ! -e "$g" ]; then echo "$b: absent $(basename "$f")"; elif ! cmp -s "$f" "$g"; then echo "$b: differs $(basename "$f")"; else n=$((n+1)); fi; done; for g in $b/gles/*; do [ -e "task-10/gles/$(basename "$g")" ] || echo "$b: gone $(basename "$g")"; done; echo "$b: $n equal"; done
echo "## committed build, demo pictures"
c task-9/compare task-10/compare 0 0
c task-10/compare task-10/gate-cut/commit-None/painter 0 0
c task-3/compare task-10/gate-cut/commit-FullQuadStrokes/painter 0 0
c base/compare task-10/gate-cut/commit-FullQuadStrokes/painter 200 2
c task-10/gate-cut/commit-FullQuadStrokes/painter task-10/gate-cut/commit-None/painter 1000000 1
c base/compare task-10/compare 200 2
echo "## render frames"
c base/render task-10/render 0 0 --names control.png,cutout-high.png,cutout-low.png,order.png
c base/render task-10/render 1000000 1 --names overlay.png,settle.png,settle-1.png,settle-60.png,thread-cost.png
c task-5/render task-10/render 1000000 1 --names clip.png,clip-general.png,clip-general-unclipped.png,clip-loop.png,clip-hard.png
c task-9/render task-10/render 0 0
echo "## stroke takes"
c task-8/render task-10/render 0 0 --names stroke-full.png
c task-8/render task-10/render 1000000 1 --names stroke.png,stroke-loop.png
mkdir -p task-10/pair/a task-10/pair/b; for s in stroke stroke-loop; do cp task-10/render/stroke-full.png task-10/pair/a/$s.png; cp task-10/render/$s.png task-10/pair/b/$s.png; done
c task-10/pair/a task-10/pair/b 1000000 1
echo "## edges"; uv run -q scripts/mac-edges-check.py task-10/compare/02.png; echo "exit $?"
uv run -q scripts/mac-edges-check.py task-10/compare/02.png --base base/mac-edges.json; echo "exit $?"
} > task-10/compare.txt 2>&1
