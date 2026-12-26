#!/bin/bash
# Task 8's mutations that need the render gate. Each is reverted from the index.
# usage: task8-mutations.sh <worktree> <log directory> <name>...
W=$1; L=$2; shift 2; cd "$W" || exit 1
P=unity/com.driftsys.dashscene/Runtime; G=unity/render-gate/DashsceneRenderGate.cs
sub() { python3 - "$@" <<'PY'
import sys
path, old, new = sys.argv[1:]
s = open(path).read()
assert s.count(old) == 1, (path, s.count(old), old)
open(path, 'w').write(s.replace(old, new))
PY
}
for name in "$@"; do
  git diff --quiet || { echo "the tree has unstaged changes"; exit 1; }
  case $name in
    quarter) sub $P/Shaders/DashsceneInstance.hlsl '    output.positionCS = TransformObjectToHClip(float3(placed, 0.0));' '#if defined(DS_ONLY_STROKE)
    placed += 0.25 * _DsGlobals.xx;
#endif
    output.positionCS = TransformObjectToHClip(float3(placed, 0.0));' ;;
    twice) sub $P/Engine/OrderedDrawPass.cs '                        ctx.cmd.DrawProcedural(' '                        if (run.Material.IsKeywordEnabled("DS_ONLY_STROKE")) ctx.cmd.DrawProcedural(d.Sheet, run.Material, 0, MeshTopology.Triangles, 6, run.Count, d.Block);
                        ctx.cmd.DrawProcedural(' ;;
    keep-one-box) sub $P/Engine/BrgPainter.cs 'run.Clip == OrderedClip.OneBox ? OrderedClip.Loop : run.Clip,' 'run.Clip,' ;;
    self-call) sub $G 'JudgeStrokePictures("stroke-loop", "stroke-full");' 'JudgeStrokePictures("stroke-loop", "stroke-loop");' ;;
    self-body) sub $G 'var full = Shot(generalProgram);' 'var full = Shot(strokeProgram);' ;;
    ink-at-zero) sub $P/Shaders/DashsceneInstance.hlsl 'stroke_band(rows.row1.x, rows.row1.y)' 'stroke_band(max(rows.row1.x, 2.0), rows.row1.y)' ;;
    gate-points) sub $G 'new Vector2(size.x * 0.5f, size.y + outside),' 'new Vector2(size.x * 0.5f, size.y + outside + 20.0f),'
      sub $G 'oneBox, 1, 535, 530, false' 'oneBox, 1, 480, 510, false' ;;
    lost-cases) python3 - <<'PY'
import json
p='unity/render-gate/stroke.json'; d=json.load(open(p))
root=d['document']['children'][0]['children'][0]
root['children']=[c for c in root['children'] if not c['name'].startswith('cover')]
for c in root['children']:
    if c['name']=='zero-width': c['strokeWeight']=4
    if c['name']=='zero-size': c['absoluteBoundingBox'].update(width=4,height=4)
    if c['name']=='pill': c['cornerRadius']=10
    if c['name'].endswith('-half') and 'rotation' in c: del c['strokes'][0]['opacity']
json.dump(d,open(p,'w'),indent=2)
PY
      UPDATE_GOLDENS=1 cargo test -q -p package-gate --test order_fixture the_stroke_fixture_is > /dev/null ;;
    *) echo "no mutation $name"; exit 1 ;;
  esac
  git diff > "$L/task-8-mut-$name.diff"
  just unity-render > "$L/task-8-mut-$name.log" 2>&1; r=$?
  echo "=== $name rc=$r"; grep -E "error CS|Shader error|FAILURE|against stroke|unity-render: (FAIL|PASS|OK)" "$L/task-8-mut-$name.log" | cut -c1-420 | sort | uniq -c | head -14
  git checkout -- unity
done
git status --short | grep -v '^[AM] '
