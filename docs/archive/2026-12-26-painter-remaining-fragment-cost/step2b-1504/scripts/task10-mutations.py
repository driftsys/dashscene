#!/usr/bin/env python3
"""Task 10's mutations, one per run, in a scratch worktree of the commit.
usage: task10-mutations.py <scratch worktree> <log directory> [--gates cargo,ffi,editor,render] [name ...]
Each mutation is applied, run against its gates, and reverted with git checkout.
Writes <name>.diff and <name>-<gate>.log, and one summary line per gate to summary.txt."""
import json, re, subprocess, sys, time
W, L = sys.argv[1], sys.argv[2]; rest = sys.argv[3:]
gates = ['cargo', 'ffi', 'editor', 'render']
if rest and rest[0] == '--gates': gates = rest[1].split(','); rest = rest[2:]
P = 'unity/com.driftsys.dashscene/Runtime/'
D, H, B, O = P+'DrawRouting.cs', P+'Shaders/DashsceneInstance.hlsl', P+'Engine/BrgPainter.cs', P+'Engine/OrderedDrawPass.cs'
U = P+'Resources/Dashscene/UnlitOverlay.shader'
G, E = 'unity/render-gate/DashsceneRenderGate.cs', 'unity/editor-compat/DashsceneEditorCompat.cs'
def clip(node, **kw):
    def f():
        p = f'{W}/unity/render-gate/clip.json'; d = json.load(open(p)); hit = []
        def walk(n):
            if n.get('name') == node: hit.append(n)
            for c in n.get('children', []): walk(c)
        walk(d['document']); assert len(hit) == 1, (node, len(hit))
        if 'gradient' in kw: hit[0]['fills'][0]['type'] = kw['gradient']
        else: hit[0].update(kw)
        json.dump(d, open(p, 'w'), indent=2)
    return f
R = 'corners[row] == 0.0f\n                        && corners[row + 1] == 0.0f\n                        && corners[row + 2] == 0.0f\n                        && corners[row + 3] == 0.0f'
WIDTH = '!(inputs.EdgeWidth >= LeastEdgeWidth)'
WHILE = 'while (cut != RunCut.ByKey && into.Count > most && into.Count > runsByKey)'
M = {
 't2-cut-ignores-width': ([(D, f'general || {WIDTH} ?', 'general ?')], 'ffi render'),
 't2-cut-tests-le-zero': ([(D, WIDTH, 'inputs.EdgeWidth <= 0.0f')], 'ffi'),
 't2-cut-tests-not-above-zero': ([(D, WIDTH, '!(inputs.EdgeWidth > 0.0f)')], 'ffi'),
 't2-test-in-every-program': ([(H, '#if DS_GENERAL\n    return _DsGlobals', '#if 1\n    return _DsGlobals')], 'cargo editor'),
 't2-general-loses-test': ([(H, '#if DS_GENERAL\n    return _DsGlobals', '#if 0\n    return _DsGlobals')], 'cargo editor render'),
 't2-check-reads-vertex': ([(E, 'var fragment = GlesSection(text, "#ifdef FRAGMENT", null);\n        return fragment != null && Regex.IsMatch(fragment, "\\\\b_DsGlobals\\\\b");', 'var fragment = GlesSection(text, "#ifdef VERTEX", "#ifdef FRAGMENT");\n        return fragment != null && Regex.IsMatch(fragment, "\\\\b_DsGlobals\\\\b");')], 'cargo editor'),
 't2-no-such-pixel': ([(G, 'MostInsideAHardEdge = 0.4f', 'MostInsideAHardEdge = 0.3f')], 'cargo render'),
 't3-text-kind-with-one-box-alone': ([(H, '#elif DS_ORDERED && defined(DASHSCENE_CLASS_TEXT)\n    return DS_KIND_TEXT', '#elif DS_ORDERED && DS_ONE_CLIP_BOX && defined(DASHSCENE_CLASS_TEXT)\n    return DS_KIND_TEXT')], 'cargo editor'),
 't3-no-glyph-textures-row': ([(E, '        ("glyph", new[] { "_DsAtlas" }),\n', '')], 'cargo'),
 't3-no-glyph-foreign-row': ([(E, '        ("glyph", new[] { "_DsPaints", "_DsStrokes" }),\n', '')], 'cargo'),
 't4-three-radii': ([(D, '\n                        && corners[row + 3] == 0.0f', '')], 'ffi'),
 't4-no-radius-above-zero': ([(D, R, R.replace('==', '<='))], 'ffi'),
 't4-nan-is-square': ([(D, R, R.replace('corners[row] == 0.0f', '(corners[row] == 0.0f || float.IsNaN(corners[row]))'))], 'ffi'),
 't4-radii-of-a-glyph': ([(D, 'case PaintKindTag.FillSolid:\n                    var corners', 'case PaintKindTag.FillSolid:\n                case PaintKindTag.Text:\n                    var corners'),
                          (D, '                case PaintKindTag.Text:\n                    return OrderedProgram.Solid;\n', '')], 'ffi'),
 't4-radii-of-instance-0': ([(D, 'var row = at * 4;\n                    return corners[row]', 'var row = 0;\n                    return corners[row]')], 'ffi'),
 't4-kept-with-the-packed-row': ([(D, 'return (ClassMaterial, ProgramFor(paint, inputs, at));', 'if (!Kept.TryGetValue((paint, at), out var kept)) { Kept[(paint, at)] = kept = ProgramFor(paint, inputs, at); }\n            return (ClassMaterial, kept);'),
                                  (D, '        internal const int NotOrdered = -2;', '        internal const int NotOrdered = -2;\n        private static readonly Dictionary<(uint[], int), OrderedProgram> Kept = new Dictionary<(uint[], int), OrderedProgram>();')], 'ffi'),
 't4-exchange-the-two-distance-calls': ([(H, '#if DS_ONLY_SQUARE\n        float d', '#if !DS_ONLY_SQUARE\n        float d')], 'cargo render'),
 't4-pragma-without-square': ([(U, 'DS_ONLY_SOLID DS_ONLY_SQUARE DS_ONLY_LINEAR', 'DS_ONLY_SOLID DS_ONLY_LINEAR')], 'cargo editor'),
 't4-solid-with-square-material': ([(B, 'DrawRouting.ClassMaterialAt(run.Program, run.Clip)]', 'DrawRouting.ClassMaterialAt(run.Program == OrderedProgram.Solid ? OrderedProgram.Square : run.Program, run.Clip)]')], 'cargo render'),
 't4-kind-without-square': ([(H, '#if DS_ORDERED && (DS_ONLY_SOLID || DS_ONLY_SQUARE)', '#if DS_ORDERED && DS_ONLY_SOLID')], 'cargo editor'),
 't4-paints-foreign-to-square': ([(E, '("DS_ONLY_SQUARE", new[] { "_DsGlyphs", "_DsStrokes" })', '("DS_ONLY_SQUARE", new[] { "_DsGlyphs", "_DsPaints", "_DsStrokes" })')], 'cargo editor'),
 't4-fixture-radius-0': (clip('rounded', cornerRadius=0), 'cargo'),
 't5-radial-takes-diamond': ([(D, 'GradientKind.Radial ? OrderedProgram.Radial', 'GradientKind.Radial ? OrderedProgram.Diamond')], 'ffi render'),
 't5-row-zero': ([(D, '(row * PaintHeap.GradientWords)', '(0 * PaintHeap.GradientWords)')], 'ffi'),
 't5-ignore-the-base': ([(D, '((inputs.GradientBase + (row', '((0 + (row')], 'ffi'),
 't5-unknown-is-linear': ([(D, 'OrderedProgram.Diamond\n                : OrderedProgram.General;', 'OrderedProgram.Diamond\n                : OrderedProgram.Linear;')], 'ffi'),
 't5-radial-arm-calls-diamond': ([(H, '#elif DS_ONLY_RADIAL\n    return gradient_radial_from_local(at);', '#elif DS_ONLY_RADIAL\n    return gradient_diamond_from_local(at);')], 'cargo render'),
 't5-angular-arm-calls-linear': ([(H, '#elif DS_ONLY_ANGULAR\n    return gradient_angular_snapped_from_local(at, tolerance);', '#elif DS_ONLY_ANGULAR\n    return gradient_linear_from_local(at);')], 'cargo render'),
 't5-one-gradient-without-diamond': ([(H, 'DS_ONLY_ANGULAR || DS_ONLY_DIAMOND)\n#define DS_ONE_GRADIENT 1', 'DS_ONLY_ANGULAR)\n#define DS_ONE_GRADIENT 1')], 'cargo editor'),
 't5-pragma-without-diamond': ([(U, 'DS_ONLY_ANGULAR DS_ONLY_DIAMOND DS_ONLY_STROKE', 'DS_ONLY_ANGULAR DS_ONLY_STROKE')], 'cargo editor'),
 't5-wrong-ramp-position': ([(G, 'GradientKind.Angular, 829, 137, 0.176208f', 'GradientKind.Angular, 829, 137, 0.18f')], 'cargo'),
 't5-probe-moved': ([(G, 'GradientKind.Radial, 605, 137', 'GradientKind.Radial, 565, 137')], 'cargo'),
 't5-probe-point-not-from-the-table': ([(G, 'own = known.Document;', 'own = new Vector2(known.Document.x, known.Document.y);')], 'cargo'),
 't5-probe-at-the-origin': ([(G, 'GradientKind.Radial, 605, 137, 0.559017f', 'GradientKind.Radial, 580, 102, 0f')], 'cargo'),
 't5-fixture-diamond-is-radial': (clip('diamond', gradient='GRADIENT_RADIAL'), 'cargo'),
 't5-22-class-materials': ([(G, 'OverlayClassMaterials = 23', 'OverlayClassMaterials = 22')], 'cargo render'),
 't6-drop-test-against-key-runs': ([(D, WHILE, 'while (cut != RunCut.ByKey && into.Count > most)')], 'ffi'),
 't6-drop-test-against-most': ([(D, WHILE, 'while (cut != RunCut.ByKey && into.Count > runsByKey)')], 'ffi'),
 't6-no-merge-at-the-rejection': ([(D, '                    ChangeTo(cut, into, documentClip);\n', '')], 'ffi'),
 't6-join-across-not-ordered': ([(D, 'run.Clip == next.Clip\n                && run.Offset + run.Count == next.Offset;', 'run.Clip == next.Clip;')], 'ffi'),
 't6-count-key-runs-one-high': ([(D, 'var runsByKey = 0;', 'var runsByKey = 1;')], 'ffi'),
 't6-new-list-in-the-merge': ([(D, 'var kept = 0;\n            for (var r = 0; r < runs.Count', 'var kept = 0;\n            var copy = new List<KeyedRun>(runs);\n            for (var r = 0; r < copy.Count')], 'ffi'),
 't6-square-not-merged': ([(D, 'return cut == RunCut.MergedSolids && run.Program == OrderedProgram.Square', 'return cut == RunCut.MergedSolids && run.Program == OrderedProgram.Stroke && run.Count < 0')], 'ffi'),
 't6-general-ignored': ([(D, f'general || {WIDTH} ?', f'{WIDTH} ?')], 'ffi'),
 't6-draw-not-ordered': ([(D, 'if (key == NotOrdered)\n                {\n                    continue;', 'if (key == NotOrdered && at < 0)\n                {\n                    continue;')], 'ffi'),
 't6-no-clear': ([(D, 'into.Clear();\n            var cut', 'var cut')], 'ffi'),
 't6-clip-kept-in-the-key-cut': ([(D, 'new KeyedRun(run.Key, OrderedProgram.General, documentClip, run.Offset, run.Count)', 'new KeyedRun(run.Key, OrderedProgram.General, run.Clip, run.Offset, run.Count)')], 'ffi'),
 't6-painter-starts-general': ([(B, 'var general = false;', 'var general = true;')], 'cargo'),
 't6-painter-names-most': ([(B, '                general);\n', '                general,\n                most: 64);\n')], 'cargo'),
 't6-gate-does-not-set-general': ([(B, '                general = true;\n', '')], 'cargo render'),
 't6-default-bound-70': ([(D, 'int most = MostOrderedRuns)', 'int most = 70)')], 'ffi'),
 't5-recorded-bound-18': ([(D, 'MostOrderedRuns = 64;', 'MostOrderedRuns = 18;')], 'ffi'),
 't8-stroke-moved-a-quarter-pixel': ([(H, '    output.positionCS = TransformObjectToHClip(float3(placed, 0.0));', '#if defined(DS_ONLY_STROKE)\n    placed += 0.25 * _DsGlobals.xx;\n#endif\n    output.positionCS = TransformObjectToHClip(float3(placed, 0.0));')], 'render'),
 't8-stroke-drawn-twice': ([(O, '                        ctx.cmd.DrawProcedural(', '                        if (run.Material.IsKeywordEnabled("DS_ONLY_STROKE")) ctx.cmd.DrawProcedural(d.Sheet, run.Material, 0, MeshTopology.Triangles, run.Vertices, run.Count, d.Block);\n                        ctx.cmd.DrawProcedural(')], 'render'),
 't8-full-quad-strokes-no-effect': ([(B, 'CutForGate == GateCut.FullQuadStrokes && r <', 'CutForGate == GateCut.FullQuadStrokes && r < 0 && r <')], 'cargo render'),
 't8-full-quad-keeps-one-box': ([(B, 'run.Clip == OrderedClip.OneBox ? OrderedClip.Loop : run.Clip,', 'run.Clip,')], 'cargo render'),
 't8-same-picture-in-the-call': ([(G, 'JudgeStrokePictures("stroke-loop", "stroke-full");', 'JudgeStrokePictures("stroke-loop", "stroke-loop");')], 'cargo render'),
 't8-same-picture-in-the-body': ([(G, 'var full = Shot(generalProgram);', 'var full = Shot(strokeProgram);')], 'cargo render'),
 't8-ink-at-width-0': ([(H, 'band = stroke_band(rows.row1.x, rows.row1.y);', 'band = stroke_band(max(rows.row1.x, 2.0), rows.row1.y);')], 'cargo render'),
 't8-probe-points-moved': ([(G, 'new Vector2(size.x * 0.5f, size.y + outside),', 'new Vector2(size.x * 0.5f, size.y + outside + 20.0f),'), (G, 'oneBox, 1, 535, 530, false', 'oneBox, 1, 480, 510, false')], 'render'),
 't9-stroke-6-vertices': ([(D, 'program == OrderedProgram.Stroke ? 24 : 6', 'program == OrderedProgram.Stroke ? 6 : 6')], 'cargo ffi render'),
 't9-solid-24-vertices': ([(D, 'program == OrderedProgram.Stroke ? 24 : 6', 'program == OrderedProgram.Stroke || program == OrderedProgram.Solid ? 24 : 6')], 'cargo ffi render'),
 't9-run-is-given-6': ([(B, 'DrawRouting.VerticesOf(run.Program)', '6')], 'cargo'),
 't9-readback-states-24': ([(B, 'strokeVertices += _runs[r].Vertices;', 'strokeVertices += 24;')], 'cargo'),
 't9-gate-wants-6': ([(G, 'RingVertices = 24', 'RingVertices = 6')], 'cargo render'),
 't9-band-not-divided-by-the-width': ([(H, 'box.zw = band / width;', 'box.zw = band;')], 'cargo'),
}
CMD = {'cargo': ['cargo', 'test', '--no-fail-fast', '-p', 'package-gate'], 'ffi': ['just', 'unity-ffi'], 'editor': ['just', 'unity-editor'], 'render': ['just', 'unity-render']}
PICK = {'cargo': r'panicked at|^test .*FAILED|error(\[|:)', 'ffi': r'^\s*FAIL |checks failed|checks passed|error CS', 'editor': r'^\[unity-editor\]|error CS|Shader error|unity-editor: (OK|FAILED)', 'render': r'FAILURE|error CS|Shader error|against stroke|unity-render: (OK|FAIL)'}
def git(*a): return subprocess.run(['git', '-C', W, *a], capture_output=True, text=True, check=True).stdout
def unity(): return subprocess.run(['pgrep', '-f', 'Unity.app/Contents/MacOS/Unity'], capture_output=True).returncode == 0
names = rest or list(M)
for name in names:
    edits, wanted = M[name]
    todo = [g for g in wanted.split() if g in gates] or gates[:gates == ['dry']]
    if not todo: continue
    assert git('status', '--short') == '', git('status', '--short')
    try:
        if callable(edits): edits()
        else:
            for path, old, new in edits:
                s = open(f'{W}/{path}').read(); assert s.count(old) == 1, (name, path, s.count(old), old)
                open(f'{W}/{path}', 'w').write(s.replace(old, new))
        if gates == ['dry']: continue
        open(f'{L}/{name}.diff', 'w').write(git('diff'))
        for g in todo:
            while g in ('editor', 'render') and unity(): time.sleep(5)
            t = time.time()
            with open(f'{L}/{name}-{g}.log', 'w') as f:
                rc = subprocess.run(CMD[g], cwd=W, stdout=f, stderr=subprocess.STDOUT).returncode
            text = re.sub(r'\x1b\[[0-9;]*m', '', open(f'{L}/{name}-{g}.log', errors='replace').read())
            lines = [x.strip() for x in text.splitlines() if re.search(PICK[g], x)]
            seen = list(dict.fromkeys(lines))
            with open(f'{L}/summary.txt', 'a') as f:
                f.write(f'== {name} | {g} | rc={rc} | {time.time()-t:.0f}s | {len(lines)} line(s)\n' + ''.join(f'   {x[:420]}\n' for x in seen[:7] + (seen[7:][-1:])))
    finally:
        git('checkout', '--', '.')
print('done', git('status', '--short') or 'clean')
