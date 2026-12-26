#!/bin/bash
# Task 9's mutations. Each is reverted from the index, so the change must be staged.
# usage: task9-mutations.sh <worktree> <log directory> <gate: render|cargo|ffi|editor> <name>...
W=$1; L=$2; K=$3; shift 3; cd "$W" || exit 1
P=unity/com.driftsys.dashscene/Runtime; H=$P/Shaders/DashsceneInstance.hlsl
sub() { python3 - "$@" <<'PY'
import sys
path, old, new = sys.argv[1:]
s = open(path).read()
assert s.count(old) == 1, (path, s.count(old), old)
open(path, 'w').write(s.replace(old, new))
PY
}
DEPTH='float depth = stroke_hole_inset(band.x, clamped, _DsGlobals.x);'
LOCAL='float2 local = float2(corner.x > 0.5 ? high.x : low.x, corner.y > 0.5 ? high.y : low.y);'
for name in "$@"; do
  git diff --quiet || { echo "the tree has unstaged changes"; exit 1; }
  case $name in
    # Trapezoid 0, the top one, made narrower or wider at both of its shared edges.
    gap) sub $H "$LOCAL" "$LOCAL
    if (input.vertexID / 6u == 0u) { local.x += (corner.x > 0.5 ? -0.02 : 0.02) * _DsGlobals.x; }" ;;
    overlap) sub $H "$LOCAL" "$LOCAL
    if (input.vertexID / 6u == 0u) { local.x += (corner.x > 0.5 ? 0.25 : -0.25) * _DsGlobals.x; }" ;;
    left-out) sub $H "$LOCAL" "$LOCAL
    if (input.vertexID / 6u == 2u) { local = lo; }" ;;
    no-margin) sub $H "$DEPTH" 'float depth = stroke_hole_inset(band.x, clamped, 0.0);' ;;
    no-radius) sub $H "$DEPTH" 'float depth = stroke_hole_inset(band.x, float4(0.0, 0.0, 0.0, 0.0), _DsGlobals.x);' ;;
    no-band) sub $H "$DEPTH" 'float depth = stroke_hole_inset(0.0, clamped, _DsGlobals.x);' ;;
    not-stopped) sub $H 'clamp(min(quad.xy + depth.xx, centre), lo, hi)' 'clamp(quad.xy + depth.xx, lo, hi)'
      sub $H 'clamp(max(quad.xy + quad.zw - depth.xx, centre), lo, hi)' 'clamp(quad.xy + quad.zw - depth.xx, lo, hi)' ;;
    not-clamped) sub $H 'clamp(min(quad.xy + depth.xx, centre), lo, hi)' 'min(quad.xy + depth.xx, centre)'
      sub $H 'clamp(max(quad.xy + quad.zw - depth.xx, centre), lo, hi)' 'max(quad.xy + quad.zw - depth.xx, centre)' ;;
    raw-radii) sub $H "$DEPTH" 'float depth = stroke_hole_inset(band.x, corners, _DsGlobals.x);' ;;
    never-opens) sub $H "$DEPTH" 'float depth = stroke_hole_inset(band.x, clamped, _DsGlobals.x) + quad.z + quad.w;' ;;
    vertices-six) sub $P/DrawRouting.cs 'OrderedProgram.Stroke ? 24 : 6' 'OrderedProgram.Stroke ? 6 : 6' ;;
    literal-six) sub $P/Engine/OrderedDrawPass.cs 'run.Vertices, run.Count' '6, run.Count' ;;
    rows-twice) sub $H '        band = stroke_band(rows.row1.x, rows.row1.y);' '        DsRows again = DsFixedRows(kind, paint.y + (input.vertexID / 24u));
        band = stroke_band(rows.row1.x, again.row1.y);' ;;
    *) echo "no mutation $name"; exit 1 ;;
  esac
  git diff > "$L/task-9-mut-$name.diff"; LOG="$L/task-9-mut-$name-$K.log"
  case $K in
    render) just unity-render > "$LOG" 2>&1 ;;
    cargo) cargo test -q --no-fail-fast -p package-gate > "$LOG" 2>&1 ;;
    ffi) just unity-ffi > "$LOG" 2>&1 ;;
    editor) just unity-editor > "$LOG" 2>&1 ;;
  esac
  echo "=== $K $name rc=$?"; grep -E "error CS|Shader error|FAILURE|FAIL  |against stroke|panicked|no longer draws|does not place|FAIL[: ]" "$LOG" | cut -c1-330 | sort -u | head -8
  git checkout -- unity
done
git status --short | grep -v '^[AM] '
