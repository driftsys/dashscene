#!/bin/bash
# One take of the base: the GLES text, the render gate's frames and the painter's
# seven comparison pictures. usage: take.sh <worktree> <output directory>
# The project target/unity-editor-compat must exist (just unity-editor).
# Prints each command's exit code and stops at the first failure.
W=$1; D=$2; HERE=$(cd "$(dirname "$0")" && pwd)
U=/Applications/Unity/Hub/Editor/6000.3.23f1/Unity.app/Contents/MacOS/Unity
[ -n "$D" ] && [ ! -e "$D/gles" ] && [ ! -e "$D/render" ] && [ ! -e "$D/compare" ] || { echo "refused: $D already holds a take"; exit 1; }
mkdir -p "$D"; D=$(cd "$D" && pwd); cd "$W" || exit 1
step() { echo "[$(date +%T)] $1 rc=$2"; [ "$2" -eq 0 ] || exit 1; }
cp "$HERE/DumpGles.cs" target/unity-editor-compat/Assets/Editor/; step "copy DumpGles.cs" $?
DS_DUMP="$D/gles" "$U" -batchmode -quit -projectPath "$W/target/unity-editor-compat" \
  -executeMethod DumpGles.Run -logFile "$D/dump.log"; step "DumpGles.Run" $?
echo "files $(ls "$D/gles" | wc -l) empty $(find "$D/gles" -type f -empty | wc -l) True $(grep -cE '^\[dump\] .* True ' "$D/dump.log") procedural $(ls "$D/gles" | grep -c DASHSCENE_PROCEDURAL) dots $(ls "$D/gles" | grep -c DOTS_INSTANCING_ON)"
just unity-render > "$D/unity-render.log" 2>&1; r=$?; tail -1 "$D/unity-render.log"; step "just unity-render" $r
mkdir "$D/render"; cp target/unity-render-gate/frames/*.png "$D/render/"; step "copy the frames" $?
just unity-demo 6000.3.23f1 compare > "$D/unity-demo.log" 2>&1; r=$?; grep -E 'PASS|FAIL|band' "$D/unity-demo.log" | tail -5; step "just unity-demo compare" $r
echo "the run's last lines:"; tail -4 "$D/unity-demo.log"
mkdir "$D/compare"; cp target/unity-demo/compare/painter/*.png "$D/compare/"; step "copy the painter's pictures" $?
