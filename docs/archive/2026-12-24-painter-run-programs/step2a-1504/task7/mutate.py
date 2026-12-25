"""usage: python3 mutate.py <log> <name>... ; each mutation is one or more exact replacements."""
import subprocess, sys, re, pathlib
W = pathlib.Path('<worktrees>/v021-fragment-cost-2')
RT = 'unity/com.driftsys.dashscene/Runtime/'
HL, DR, KW, BP = RT+'Shaders/DashsceneInstance.hlsl', RT+'DrawRouting.cs', RT+'KindSetKeywords.cs', RT+'Engine/BrgPainter.cs'
RG, EG, FR = 'unity/render-gate/DashsceneRenderGate.cs', 'unity/editor-compat/DashsceneEditorCompat.cs', 'unity/package-gate/tests/fragment_reads.rs'
PG = ['cargo', 'nextest', 'run', '-p', 'package-gate', '--no-fail-fast']
FFI, ED, RE = ['just', 'unity-ffi'], ['just', 'unity-editor'], ['just', 'unity-render']
L2 = ['cargo', 'nextest', 'run', '-p', 'dashscene-gpu', '--test', 'layer2_conformance', '--no-fail-fast']
CO = ['just', 'unity-conformance']
M = {
 # package gate
 'branch-helper-ignores-nested-if': (PG, [(FR, 'if directive.starts_with("#if") {\n            depth += 1;', 'if directive.starts_with("#ifnever") {\n            depth += 1;')]),
 'an-unnamed-function': (PG, [(HL, 'float DsStripRow(uint row)\n{', 'float DsUnnamed(float a)\n{\n    return a;\n}\n\nfloat DsStripRow(uint row)\n{')]),
 'vertex-reads-clip-boxes-itself': (PG, [(HL, '    float4 quad = _DsQuad;\n    float4 shade = _DsShade;', '    float4 quad = _DsQuad + 0.0 * _DsClipBoxes[0];\n    float4 shade = _DsShade;')]),
 'clip-box-corners-from-bounds-row': (PG, [(HL, '_DsClipBoxes[row * DS_CLIP_WORDS + 1u]', '_DsClipBoxes[row * DS_CLIP_WORDS]')]),
 'fragment-writes-an-interpolant': (PG, [(HL, '    float4 colour = input.colour;\n', '    input.paint.y = 0u;\n    float4 colour = input.colour;\n')]),
 'second-reader-of-the-paint-table': (PG, [(HL, '    float4 stop = DsStripColour', '    float4 stop = _DsPaints[0] * 0.0 + DsStripColour')]),
 'stroke-arm-asks-with-a-variable-kind': (PG, [(HL, 'DsFixedRows(DS_KIND_STROKE, row)', 'DsFixedRows(kind, row)')]),
 'stroke-rows-exchanged': (PG, [(HL, 'rows.row1 = _DsStrokes[row * DS_STROKE_WORDS + 1u];', 'rows.row1 = _DsStrokes[row * DS_STROKE_WORDS];')]),
 'fragment-reads-the-instance-row': (PG, [(HL, '    return float4(colour.rgb, colour.a * shape);', '    return float4(colour.rgb, colour.a * shape * _DsShade.x);')]),
 'keywords-file-names-unityengine': (PG, [(KW, 'using System.Collections.Generic;', 'using System.Collections.Generic;\nusing UnityEngine;')]),
 'apply-kind-set-skips-the-first-material': (PG, [(BP, 'for (var i = 0; i < _classMaterials.Length; i++)\n            {\n                var own =', 'for (var i = 1; i < _classMaterials.Length; i++)\n            {\n                var own =')]),
 'readback-ignores-the-one-box-keyword': (PG, [(BP, '(Array.IndexOf(expected, KindSetKeywords.OneClipBox) >= 0)', '(Array.IndexOf(expected, KindSetKeywords.Clips) >= 0)')]),
 'run-readback-ignores-the-clip-state': (PG, [(BP, '_runs[r].Material, bits, DrawPath.Ordered, run.Program, run.Clip)', '_runs[r].Material, bits, DrawPath.Ordered, run.Program, OrderedClip.None)')]),
 'a-frame-calls-the-run-readback': (PG, [(BP, '            ApplyKindSet(lease.Runtime.KindSet());', '            ApplyKindSet(lease.Runtime.KindSet());\n            OrderedRunAgreement(_kindSet);')]),
 'render-gate-does-not-judge-the-runs': (PG, [(RG, '        JudgeOverlayRuns();\n', '')]),
 'recipe-does-not-stage-the-clip-fixture': (PG, [('justfile', '    cp "${clip}" "${project}/Assets/StreamingAssets/clip.dsb"\n', '')]),
 'class-material-without-its-clip-state': (PG, [(BP, '                        SetClipState(_classMaterials[i], DrawRouting.ClassClipAt(i));\n', '')]),
 'glyph-rows-on-the-class-material': (PG, [(BP, '_textMaterials[i].SetBuffer(GlyphsId, _glyphBuffer);', '_classMaterials[0].SetBuffer(GlyphsId, _glyphBuffer);')]),
 'generated-hlsl-lacks-a-function': (PG, [(RT+'Shaders/Sdf.hlsl', 'float coverage_ramp(float scaled)', 'float coverage_rampx(float scaled)')]),
 # ffi-check
 'stray-glyph-takes-the-general-program': (FFI, [(DR, '                case PaintKindTag.FillSolid:\n                case PaintKindTag.Text:\n', '                case PaintKindTag.FillSolid:\n')]),
 'unknown-kind-takes-the-solid-program': (FFI, [(DR, '                default:\n                    return OrderedProgram.General;', '                default:\n                    return OrderedProgram.Solid;')]),
 'atlas-bound-is-one-too-far': (FFI, [(DR, 'index >= 0 && index < atlases', 'index >= 0 && index <= atlases')]),
 'no-path-guard': (FFI, [(DR, 'if (PathOf(paint, at, c) != DrawPath.Ordered)\n            {\n                return (NotOrdered', 'if (atlas == null)\n            {\n                return (NotOrdered')]),
 'stray-lit-glyph-is-drawn': (FFI, [(DR, 'if (PathFor(c) != DrawPath.Ordered)\n                {', 'if (atlas == null)\n                {')]),
 'general-one-box-lookup-gives-none': (FFI, [(DR, 'return clip == OrderedClip.None ? 0 : 1;', 'return clip == OrderedClip.Loop ? 1 : 0;')]),
 'one-box-keyword-not-named': (FFI, [(KW, 'if (path == DrawPath.Ordered && clip == OrderedClip.OneBox)', 'if (path == DrawPath.Brg && clip == OrderedClip.OneBox)')]),
 # editor gate
 'E-one-box-vertex-reads-no-clip-box': (ED, [(HL, '    DsClipBox clipBox = DsClipBoxAt(paint.z);\n    output', '    DsClipBox clipBox = (DsClipBox)0;\n    output')]),
 'E-location-parser-finds-nothing': (ED, [(EG, '"\\\\bout\\\\s[^;{}()]*', '"\\\\bnever\\\\s[^;{}()]*')]),
 'E-one-box-sets-not-compiled': (ED, [(EG, '                    keywordSets.Add(new[] { ProceduralKeyword, OneClipKeyword, only });\n                    keywordSets.Add(new[] { DotsKeyword, ProceduralKeyword, OneClipKeyword, only });\n', ''), (EG, '                    keywordSets.Add(new[] { ProceduralKeyword, OneClipKeyword });\n                    keywordSets.Add(new[] { DotsKeyword, ProceduralKeyword, OneClipKeyword });\n', '')]),
 # render gate
 'R-readback-skips-a-class-material': (RE, [(BP, 'for (var i = 0; i < _classMaterials.Length; i++)\n            {\n                compared++;', 'for (var i = 1; i < _classMaterials.Length; i++)\n            {\n                compared++;')]),
 'R-readback-skips-a-text-material': (RE, [(BP, 'for (var i = 0; i < _textMaterials.Length; i++)\n            {\n                compared++;', 'for (var i = 1; i < _textMaterials.Length; i++)\n            {\n                compared++;')]),
 'R-one-box-runs-draw-with-the-loop-material': (RE, [(BP, '_classMaterials[DrawRouting.ClassMaterialAt(run.Program, run.Clip)]\n                    : _textMaterials[DrawRouting.TextMaterialAt(run.Key, run.Clip)];', '_classMaterials[DrawRouting.ClassMaterialAt(run.Program, run.Clip == OrderedClip.OneBox ? OrderedClip.Loop : run.Clip)]\n                    : _textMaterials[DrawRouting.TextMaterialAt(run.Key, run.Clip == OrderedClip.OneBox ? OrderedClip.Loop : run.Clip)];')]),
 'R-clip-fixture-not-staged': (RE, [('justfile', '    cp "${clip}" "${project}/Assets/StreamingAssets/clip.dsb"\n', '')]),
 # conformance
 'C-band-and-snap-kernels': (CO, [('unity/hlsl-conformance/SdfConformance.compute', 'else { _Results[i] = band.y; }', 'else { _Results[i] = band.x; }'), ('unity/hlsl-conformance/SdfConformance.compute', 'gradient_angular_snapped_from_local(probe.p, probe.q)', 'gradient_angular_from_local(probe.p)')]),
}
import json
def first_number(text):
    """Add 1 to the first solid colour component or size found in a fixture's bounding box of a node."""
    m = re.search(r'"width": ([0-9.]+)', text); return text[:m.start(1)] + str(float(m[1]) + 1) + text[m.end(1):]
def nested_box(text):
    i = text.index('"name": "nested"'); m = re.compile(r'"height": ([0-9.]+)').search(text, i)
    return text[:m.start(1)] + str(float(m[1]) - 40) + text[m.end(1):]
def table(text):
    t = json.loads(text)
    for f in t['functions']:
        if f['name'] in ('rounded_box_sdf_clamped','coverage_ramp','gradient_linear_from_local','gradient_radial_from_local','gradient_angular_from_local','gradient_angular_snapped_from_local','gradient_diamond_from_local','stroke_band','stroke_band_coverage'):
            e = f['probes'][0]['expected']
            if isinstance(e, list): e[0] += 0.5
            else: f['probes'][0]['expected'] = e + 0.5
    return json.dumps(t, indent=2) + '\n'
M['order-fixture-source-changed'] = (PG, [('unity/render-gate/order.json', first_number)])
M['clip-fixture-source-changed'] = (PG, [('unity/render-gate/clip.json', nested_box)])
M['T-one-recorded-value-of-each-new-function'] = (L2, [('conformance/layer2-probes.json', table)])
M['R-kind-probe-refusals'] = (RE, [
  (RG, 'var undrawn = Distance(Read(control, probe.Point), probe.Expected);', 'var undrawn = Distance(Read(overlay, probe.Point), probe.Expected);'),
  (RG, '            else if (kind == (uint)PaintKindTag.FillGradient)\n', '            else if (kind == (uint)PaintKindTag.FillGradient + 90u)\n')])
M['R-clip-probe-refusals'] = (RE, [
  (RG, 'var undrawn = Distance(Read(control, point), probe.Colour);', 'var undrawn = Distance(Read(clip, point), probe.Colour);'),
  (RG, 'ClipAt("solid", solid, 1, 180, 160, true, red)', 'ClipAt("solid", solid, 2, 180, 160, true, red)')])
M['R-clip-node-not-found'] = (RE, [(RG, 'ClipInstance(packer, PaintKindTag.FillSolid, 720, 120)', 'ClipInstance(packer, PaintKindTag.FillSolid, 721, 120)')])
M['generated-hlsl-names-a-function-nowhere'] = (PG, [(RT+'Shaders/Sdf.hlsl', lambda t: t.replace('coverage_ramp(', 'renamed_part('))])
M['editor-gate-drops-the-one-box-sets'] = (PG, M['E-one-box-sets-not-compiled'][1])
def clean(): return subprocess.run(['git', '-C', str(W), 'status', '--short'], capture_output=True, text=True).stdout
def main():
    log, names = open(sys.argv[1], 'a'), sys.argv[2:]
    assert not clean(), clean()
    for n in names:
        cmd, edits = M[n]; keep = {}
        try:
            for e in edits:
                p = W/e[0]; keep.setdefault(p, p.read_bytes()); s = p.read_text(); f = e[0]
                if callable(e[1]):
                    new = e[1](s); assert new != s; p.write_text(new); continue
                a, b = e[1:]
                assert s.count(a) == 1, f'{n}: {s.count(a)} matches in {f}'
                p.write_text(s.replace(a, b))
            r = subprocess.run(cmd, cwd=W, capture_output=True, text=True); out = r.stdout + r.stderr
        finally:
            for p, b in keep.items(): p.write_bytes(b)
        assert not clean(), clean()
        pathlib.Path(sys.argv[1]).with_name(n + '.out').write_text(out)
        hits = [l for l in out.splitlines() if re.search(r'^\s*FAIL |FAILURE|problem\(s\)|Summary|checks (passed|failed)|must |does not contain|differ|error CS|^error|\[unity-editor\] .*(not |more than|reads \[)|panicked', l)]
        log.write(f'== {n} | {" ".join(cmd)} | rc={r.returncode}\n' + '\n'.join('   ' + l.strip()[:420] for l in dict.fromkeys(hits)) + '\n'); log.flush()
        print(n, r.returncode, flush=True)
    log.write('tree clean after the last restore\n'); print('done, clean')
if __name__ == '__main__': main()
