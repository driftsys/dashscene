#!/bin/bash
# Task 10: every Mac gate, one after another. Continues past a failure and records each exit code.
W=<worktrees>/v021-fragment-cost-3
O=docs/archive/2026-12-26-painter-remaining-fragment-cost/step2b-1504
L=$O/task-10/logs; R=$O/task-10/results.txt
cd "$W" || exit 1
echo "HEAD $(git rev-parse HEAD) started $(date); git status: '$(git status --short)'" > "$R"
gate() { n=$1; shift
  while pgrep -f 'Unity.app/Contents/MacOS/Unity' >/dev/null; do sleep 10; done
  t=$(date +%s); "$@" > "$L/$n.log" 2>&1; r=$?
  sum=$(sed $'s/\033\\[[0-9;]*m//g' "$L/$n.log" | grep -E 'tests run:|checks passed|checks failed|cases held|: OK|: PASS|PASS —|commits? valid|[0-9]+/[0-9]+ valid|allowed warnings|pattern grep|already current' | tail -3 | paste -sd';' -)
  [ -n "$sum" ] || sum=$(grep -v '^[[:space:]]*$' "$L/$n.log" | tail -1)
  echo "[$(date +%T)] rc=$r $(( $(date +%s) - t ))s | $* | $sum" >> "$R"
  s=$(git status --short); [ -z "$s" ] || echo "    git status after $n: $s" >> "$R"; }
gate just-test just test
gate just-test-regression just test-regression
gate just-lint just lint
gate just-harness-tests just harness-tests
gate just-verify just verify
gate verify-step-commit-lint git std lint --range origin/main..HEAD
gate verify-step-audit just audit
gate verify-step-secrets just secrets "--all --not --remotes"
gate sdf-hlsl just sdf-hlsl
gate unity-ffi just unity-ffi
gate unity-editor just unity-editor
gate unity-conformance just unity-conformance
gate unity-conformance-negative just unity-conformance-negative
gate take bash "$O/scripts/take.sh" "$W" "$O/task-10"
echo "finished $(date); git status: '$(git status --short)'" >> "$R"
