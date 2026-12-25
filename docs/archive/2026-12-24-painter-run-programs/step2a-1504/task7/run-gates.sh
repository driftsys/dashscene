#!/bin/bash
# Task 7: every Mac gate, one after another. Continues past a failure and records each exit code.
W=<worktrees>/v021-fragment-cost-2
O=docs/archive/2026-12-24-painter-run-programs/step2a-1504
L=$O/task7/logs; R=$O/task7/results.txt
cd "$W" || exit 1
echo "HEAD $(git rev-parse HEAD) started $(date)" > "$R"
gate() { n=$1; shift
  while pgrep -f 'Unity.app/Contents/MacOS/Unity' >/dev/null; do sleep 10; done
  "$@" > "$L/$n.log" 2>&1; r=$?
  echo "[$(date +%T)] rc=$r | $* | $(grep -v '^[[:space:]]*$' "$L/$n.log" | tail -1)" >> "$R"
  s=$(git status --short); [ -z "$s" ] || echo "    git status after $n: $s" >> "$R"; }
gate just-build just build
gate sdf-hlsl just sdf-hlsl
gate unity-ffi just unity-ffi
gate unity-editor just unity-editor
gate unity-conformance just unity-conformance
gate unity-conformance-negative just unity-conformance-negative
gate take bash "$O/scripts/take.sh" "$W" "$O/task7"
echo "finished $(date)" >> "$R"
