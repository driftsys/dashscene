#!/bin/bash
# Task 10, after task10-gates.sh: the Android build, the forced cuts, then the Unity mutations.
W=<worktrees>/v021-fragment-cost-3
S=<worktrees>/scratch-task10
O=docs/archive/2026-12-26-painter-remaining-fragment-cost/step2b-1504; T=$O/task-10; R=$T/after.txt
say() { echo "[$(date +%T)] $*" | tee -a "$R"; }
until grep -q '^finished' "$T/results.txt"; do sleep 5; done
while pgrep -f 'Unity.app/Contents/MacOS/Unity' >/dev/null; do sleep 5; done
# Step 5: the Android build, in the branch's worktree, without a patch.
cd "$W" || exit 1
rm -rf "$W/target/unity-demo-android"
say "android build: HEAD $(git rev-parse HEAD), status '$(git status --short)', load $(uptime | sed 's/.*averages: //')"
( while sleep 15; do echo "$(date +%T) $(uptime | sed 's/.*averages: //')"; done > "$T/android-build.load" ) & load=$!
t=$(date +%s)
just unity-demo-android 6000.3.23f1 build 2>&1 | while IFS= read -r l; do echo "$(date +%T) $l"; done > "$T/logs/android-build.log"; r=${PIPESTATUS[0]}
kill $load
say "android build: rc=$r wall $(( $(date +%s) - t )) s, status '$(git status --short)'"
for a in $(find target/unity-demo-android -name '*.apk'); do cp "$a" "$T/"; say "apk $a $(stat -f %z "$a") bytes $(shasum -a 256 "$a" | cut -d' ' -f1)"; done
cp target/unity-demo-android/editor.log "$T/logs/android-build-editor.log"
# Step 3: the forced cuts, in the scratch worktree with the scratch patch.
cd "$S" || exit 1
[ -z "$(git status --short)" ] || { say "scratch tree not clean"; exit 1; }
cuts() { # build label, then the cuts to take
  b=$1; shift
  just unity-demo 6000.3.23f1 build > "$T/logs/demo-$b.log" 2>&1; say "demo build $b rc=$?"
  player=$(cat target/unity-demo/Build/player-path.txt)
  for c in "$@"; do mkdir -p "$T/gate-cut/$b-$c"
    "$player" -batchmode -logFile "$T/gate-cut/$b-$c.log" -renderer painter -judge "$T/gate-cut/$b-$c" -gate-cut "$c" -quit; say "$b $c rc=$? pictures $(find "$T/gate-cut/$b-$c" -name '*.png' | wc -l) lines naming the cut $(grep -c "gate cut — .*: cut $c," "$T/gate-cut/$b-$c.log") of $(grep -c 'gate cut — ' "$T/gate-cut/$b-$c.log")"; done; }
git apply "$O/scripts/gate-cut.patch" || { say "patch failed"; exit 1; }
cuts commit None FullQuadStrokes
python3 - <<'PY'
p='unity/com.driftsys.dashscene/Runtime/Engine/OrderedDrawPass.cs'; s=open(p).read()
old='                        ctx.cmd.DrawProcedural('; assert s.count(old)==1
open(p,'w').write(s.replace(old,'                        if (!run.Material.IsKeywordEnabled("DS_ONLY_STROKE")) ctx.cmd.DrawProcedural('))
PY
cuts nostroke None
git checkout -- . ; git clean -fdq unity; say "scratch status '$(git status --short)'"
# Step 4: the Unity mutations.
python3 "$O/scripts/task10-mutations.py" "$S" "$T/mutations" --gates editor,render; say "mutations rc=$?"
bash "$O/scripts/task8-mutations.sh" "$S" "$T/mutations" lost-cases > "$T/mutations/lost-cases-summary.txt" 2>&1; say "lost-cases done"
git checkout -- .; say "scratch status '$(git status --short)'"
just unity-render > "$T/mutations/M0-after-render.log" 2>&1; say "scratch unity-render after the mutations rc=$?"
just unity-editor > "$T/mutations/M0-after-editor.log" 2>&1; say "scratch unity-editor after the mutations rc=$?"
# The branch's own worktree, last.
cd "$W" || exit 1
just test > "$T/logs/after-just-test.log" 2>&1; say "just test rc=$? $(grep 'tests run:' "$T/logs/after-just-test.log" | sed $'s/\033\\[[0-9;]*m//g')"
just unity-ffi > "$T/logs/after-unity-ffi.log" 2>&1; say "just unity-ffi rc=$? $(grep 'checks passed' "$T/logs/after-unity-ffi.log" | paste -sd';' -)"
say "finished; status '$(git status --short)'"
