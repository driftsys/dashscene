#!/bin/bash
# usage: dump-diff.sh <worktree> <new output dir> <dir to compare with>: names each GLES text that differs.
W=$1; D=$2; B=$3; cp "$(dirname "$0")/DumpGles.cs" "$W/target/unity-editor-compat/Assets/Editor/"
[ -e "$D" ] && { echo "refused: $D exists"; exit 1; }
DS_DUMP="$D" /Applications/Unity/Hub/Editor/6000.3.23f1/Unity.app/Contents/MacOS/Unity -batchmode -quit -projectPath "$W/target/unity-editor-compat" -executeMethod DumpGles.Run -logFile "$D.log"; echo "rc $? texts $(ls "$D" | wc -l) empty $(find "$D" -type f -empty | wc -l)"
for f in "$D"/*; do cmp -s "$f" "$B/$(basename "$f")" || echo "DIFF $(basename "$f")"; done
