"""Probe 3 for #1504: the edits on 67fbd84f plus step 2a's applied.patch. Run once on that tree.
usage: apply.py <worktree>. Every replacement must match exactly once."""
import re, sys
W = sys.argv[1]; P = W + '/unity/com.driftsys.dashscene/'
def edit(path, pairs):
    s = open(path).read()
    for old, new in pairs:
        assert s.count(old) == 1, (path, s.count(old), old[:90])
        s = s.replace(old, new)
    open(path, 'w').write(s)

# --- probe 2's lean shading, copied from its patch (arm PORT) -------------------------------
patch = open(W + '/../../dashscene-v021-lanes/probe2-1504/patches/player2-on-fb1be677.patch').read()
def added(start, end):
    i = patch.index('\n+' + start) + 1; j = patch.index('\n+' + end, i)
    lines = patch[i:j].split('\n')
    assert all(l.startswith('+') for l in lines), [l for l in lines if not l.startswith('+')][:3]
    return '\n'.join(l[1:] for l in lines)
varyings = added('// p1504 probe, D. Lengths', '#else')
shading = added('void DsLeanVertex(', '#endif\n+\n DsVaryings DsVertex(')
def port(s):
    for a, b in (('#ifdef DS_CLIP_ONE', '#if DS_CLIP_BOX'),
                 ('#if DS_HAS_CLIPS', '#if DS_CLIP_LOOP || DS_CLIP_BOX'),
                 ('#if DS_HAS_STROKES || defined(DS_K_STROKE) || defined(DS_K_RING)', '#if DS_DRAWS_STROKES'),
                 ('DS_PROBE_KIND(', 'DsKind(')):
        assert a in s or a in varyings + shading, a
        s = s.replace(a, b)
    return s
varyings, shading = port(varyings), port(shading)
assert 'DsRows rows = DsFixedRows(kind, row);' in shading

SOLID = 'defined(DS_ONLY_SOLID) || defined(DS_ONLY_SQUARE)'
GRAD = ' || '.join(f'defined(DS_ONLY_{k})' for k in ('GRADIENT', 'LINEAR', 'RADIAL', 'ANGULAR', 'DIAMOND'))
STROKE = 'defined(DS_ONLY_STROKE) || defined(DS_ONLY_RING)'
edit(P + 'Runtime/Shaders/DashsceneInstance.hlsl', [
    # The kind of a program, with the added ones. The shipped names keep their meaning.
    ('// 1 where the stroke arms are compiled:', f'''// p1504 probe 3 -------------------------------------------------------------
#if {SOLID}
#define DS_PK_SOLID 1
#else
#define DS_PK_SOLID 0
#endif
#if {GRAD}
#define DS_PK_GRADIENT 1
#else
#define DS_PK_GRADIENT 0
#endif
#if {STROKE}
#define DS_PK_STROKE 1
#else
#define DS_PK_STROKE 0
#endif
#if DS_ORDERED && defined(DS_P_PORT)
#define DS_LEAN 1
#else
#define DS_LEAN 0
#endif
#if DS_ORDERED && (defined(DS_P_RAMP) || defined(DS_P_ALL))
#define DS_P_NO_ZERO_WIDTH 1
#else
#define DS_P_NO_ZERO_WIDTH 0
#endif
#if DS_ORDERED && (defined(DS_P_RADSEL) || defined(DS_P_ALL))
#define DS_P_SELECT 1
#else
#define DS_P_SELECT 0
#endif
// ---------------------------------------------------------------------------

// 1 where the stroke arms are compiled:'''),
    ('#if DS_HAS_STROKES || (DS_ORDERED && DS_ONLY_STROKE)', '#if DS_HAS_STROKES || (DS_ORDERED && DS_PK_STROKE)'),
    ('(defined(DASHSCENE_CLASS_TEXT) || DS_ONLY_SOLID || DS_ONLY_GRADIENT || DS_ONLY_STROKE)',
     '(defined(DASHSCENE_CLASS_TEXT) || DS_PK_SOLID || DS_PK_GRADIENT || DS_PK_STROKE)'),
    ('#if DS_ORDERED && DS_ONLY_SOLID\n', '#if DS_ORDERED && DS_PK_SOLID\n'),
    ('#elif DS_ORDERED && DS_ONLY_GRADIENT\n', '#elif DS_ORDERED && DS_PK_GRADIENT\n'),
    ('#elif DS_ORDERED && DS_ONLY_STROKE\n', '#elif DS_ORDERED && DS_PK_STROKE\n'),
    ('#elif DS_ORDERED && DS_ONE_CLIP_BOX && defined(DASHSCENE_CLASS_TEXT)\n',
     '#elif DS_ORDERED && (DS_ONE_CLIP_BOX || defined(DS_P_TEXTONLY) || defined(DS_P_PORT)) && defined(DASHSCENE_CLASS_TEXT)\n'),
    # Interpolants: PORT has probe 2's, LAYOUT adds its unread float2 before `paint`.
    ('struct DsVaryings\n{\n    float4 positionCS : SV_POSITION;\n#if DS_ORDERED\n',
     '#if DS_LEAN\n' + varyings + '\n#else\nstruct DsVaryings\n{\n    float4 positionCS : SV_POSITION;\n#if DS_ORDERED\n'),
    ('    float2 placed     : TEXCOORD1;\n    UNITY_VERTEX_INPUT_INSTANCE_ID\n#endif\n};\n',
     '    float2 placed     : TEXCOORD1;\n    UNITY_VERTEX_INPUT_INSTANCE_ID\n#endif\n};\n#endif\n'),
    ('    nointerpolation uint4  paint  : TEXCOORD4;\n',
     '#if defined(DS_P_LAYOUT) || defined(DS_P_ALL)\n    float2 pad : TEXCOORD8;\n#endif\n    nointerpolation uint4  paint  : TEXCOORD4;\n'),
    # The gradient type as a constant.
    ('    float t;\n    [branch]\n    if (shape == DS_GRADIENT_ANGULAR)\n', '''    float t;
#if defined(DS_ONLY_LINEAR)
    return gradient_linear_from_local(at);
#elif defined(DS_ONLY_RADIAL)
    return gradient_radial_from_local(at);
#elif defined(DS_ONLY_ANGULAR)
    return gradient_angular_snapped_from_local(at, tolerance);
#elif defined(DS_ONLY_DIAMOND)
    return gradient_diamond_from_local(at);
#endif
    [branch]
    if (shape == DS_GRADIENT_ANGULAR)
'''),
    ('DsVaryings DsVertex(DsAttributes input)\n{', '#if DS_LEAN\n' + shading + '\n#endif\n\nDsVaryings DsVertex(DsAttributes input)\n{'),
    # Hollow strokes.
    ('    float2 corner = DsProceduralCorner(input.vertexID);\n', '''#if defined(DS_ONLY_RING)
    float2 corner = DsProceduralCorner(input.vertexID % 6u);
    // p1504 probe 3: four quads round the part of a stroke that cannot be inked.
    {
        float4 ring = DsFixedRows(DS_KIND_STROKE, _DsPaint.y).row1;
        float depth = max(-stroke_band(ring.x, ring.y).x, 0.0);
        float4 rad = _DsCorners;
        float inset = depth + max(max(rad.x, rad.y), max(rad.z, rad.w)) + _DsGlobals.x;
        float2 mid = quad.xy + quad.zw * 0.5;
        float2 holeLo = clamp(min(quad.xy + inset, mid), lo, hi);
        float2 holeHi = clamp(max(quad.xy + quad.zw - inset, mid), lo, hi);
        uint side = input.vertexID / 6u;
        if (side == 0u) { hi.y = holeLo.y; }
        else if (side == 1u) { lo.y = holeHi.y; }
        else
        {
            lo.y = holeLo.y;
            hi.y = holeHi.y;
            if (side == 2u) { hi.x = holeLo.x; } else { lo.x = holeHi.x; }
        }
    }
#else
    float2 corner = DsProceduralCorner(input.vertexID);
#endif
'''),
    ('#if DS_ORDERED\n    // Everything the shading needs that is constant',
     '#if DS_LEAN\n    DsLeanVertex(output, local, placed);\n#elif DS_ORDERED\n    // Everything the shading needs that is constant'),
    ('    output.paint = uint4(paint.x, shape, paint.zw);\n',
     '    output.paint = uint4(paint.x, shape, paint.zw);\n#if defined(DS_P_LAYOUT) || defined(DS_P_ALL)\n    output.pad = float2(0.0, 0.0);\n#endif\n'),
    # The fragment stage.
    ('#if DS_ORDERED\n// A distance in `DsVaryings`', '#if DS_ORDERED && !DS_LEAN\n// A distance in `DsVaryings`'),
    ('    return _DsGlobals.x > 0.0 ? d : 0.5 - coverage(d, 0.0);\n}\n', '''#if DS_P_NO_ZERO_WIDTH
    return d;
#else
    return _DsGlobals.x > 0.0 ? d : 0.5 - coverage(d, 0.0);
#endif
}

// p1504 probe 3: probe 2's form of the corner select, by hand.
float DsProbeBox(float2 p, float2 halfSize, float4 radii)
{
#if DS_P_SELECT
    float2 side = p.x < 0.0 ? radii.xw : radii.yz;
    float r = p.y < 0.0 ? side.x : side.y;
    float2 q = abs(p) - halfSize + r;
    return min(max(q.x, q.y), 0.0) + length(max(q, 0.0)) - r;
#else
    return rounded_box_sdf_clamped(p, halfSize, radii);
#endif
}
'''),
    ('        float d = rounded_box_sdf_clamped(input.position.xy, input.box.xy, input.radii);\n', '''#if defined(DS_ONLY_SQUARE)
        float d = DsProbeBox(input.position.xy, input.box.xy, float4(0.0, 0.0, 0.0, 0.0));
#else
        float d = DsProbeBox(input.position.xy, input.box.xy, input.radii);
#endif
'''),
    ('    float past = rounded_box_sdf_clamped(\n', '    float past = DsProbeBox(\n'),
    ('#if DS_ORDERED\n    return DsShadeOrdered(input);\n',
     '#if DS_LEAN\n    return DsShadeLean(input);\n#elif DS_ORDERED\n    return DsShadeOrdered(input);\n'),
])

Q = '''            // p1504 probe 3.
            #pragma multi_compile_local _ DS_P_CONST DS_P_RAMP DS_P_RADSEL DS_P_LAYOUT DS_P_ALL DS_P_PORT
'''
CONST = '#if defined(DS_P_CONST)\n                return float4(1.0, 0.0, 1.0, 1.0);\n#endif\n'
edit(P + 'Runtime/Resources/Dashscene/UnlitOverlay.shader', [
    ('_ DS_ONLY_SOLID DS_ONLY_GRADIENT DS_ONLY_STROKE\n',
     '_ DS_ONLY_SOLID DS_ONLY_GRADIENT DS_ONLY_STROKE DS_ONLY_SQUARE DS_ONLY_LINEAR DS_ONLY_RADIAL DS_ONLY_ANGULAR DS_ONLY_DIAMOND DS_ONLY_RING\n' + Q),
    ('                float4 shaded = DsShade(input);\n', CONST + '                float4 shaded = DsShade(input);\n')])
edit(P + 'Runtime/Resources/Dashscene/Text.shader', [
    ('            #pragma multi_compile_local _ DASHSCENE_PROCEDURAL\n',
     '            #pragma multi_compile_local _ DASHSCENE_PROCEDURAL\n' + Q + '            #pragma multi_compile_local _ DS_P_TEXTONLY\n'),
    ('            float4 DsFragmentStage(DsVaryings input) : SV_Target\n            {\n',
     '            float4 DsFragmentStage(DsVaryings input) : SV_Target\n            {\n' + CONST)])

edit(P + 'Runtime/Engine/OrderedDrawPass.cs', [
    ('internal OrderedRun(Material material, int offset, int count)\n        {\n',
     'internal OrderedRun(Material material, int offset, int count, int vertices = 6)\n        {\n            Vertices = vertices;\n'),
    ('        internal Material Material { get; }\n', '        internal Material Material { get; }\n\n        internal int Vertices { get; }\n'),
    ('MeshTopology.Triangles, 6, run.Count', 'MeshTopology.Triangles, run.Vertices, run.Count')])

CS = r'''
        // p1504 probe 3 ------------------------------------------------------
        public static string ProbeArm = "p";
        private readonly string _probeArm = ProbeArm;
        private readonly Dictionary<(int, int, int), Material> _probeMaterials = new Dictionary<(int, int, int), Material>();

        // 1: square solids apart. 2: also each gradient type. 3: also hollow strokes.
        private int ProbeLevel => _probeArm == "sq" ? 1 : _probeArm == "sg" ? 2
            : _probeArm == "w" || _probeArm == "wq" || _probeArm == "wqa" ? 3 : 0;

        private string ProbeKeyword => _probeArm switch
        {
            "k" => "DS_P_CONST", "ramp" => "DS_P_RAMP", "radsel" => "DS_P_RADSEL", "layout" => "DS_P_LAYOUT",
            "all" => "DS_P_ALL", "port" => "DS_P_PORT", "wq" => "DS_P_RAMP", "wqa" => "DS_P_ALL", _ => null,
        };

        private bool ProbeTextOnly => _probeArm == "textk" || _probeArm == "wq" || _probeArm == "wqa";

        private static readonly string[] ProbePrograms =
            { null, "DS_ONLY_SQUARE", "DS_ONLY_LINEAR", "DS_ONLY_RADIAL", "DS_ONLY_ANGULAR", "DS_ONLY_DIAMOND", "DS_ONLY_RING" };

        // The finer program of instance `i` in a run of `program`, 0 where it keeps the run's own.
        private int ProbeFine(OrderedProgram program, int i)
        {
            var level = ProbeLevel;
            if (program == OrderedProgram.Solid && level >= 1 && !DrawRouting.IsGlyph(_packer.Paint, i))
            {
                var c = _packer.Corners;
                return c[i * 4] == 0 && c[i * 4 + 1] == 0 && c[i * 4 + 2] == 0 && c[i * 4 + 3] == 0 ? 1 : 0;
            }
            if (program == OrderedProgram.Gradient && level >= 2)
            {
                return 2 + (int)_packer.Paints[(_packer.GradientBase + (int)_packer.Paint[i * 4 + 1] * PaintHeap.GradientWords + 1) * 4 + 2];
            }
            return program == OrderedProgram.Stroke && level >= 3 ? 6 : 0;
        }

        private static void ProbeSet(Material m, string name, bool on)
        {
            if (!Declares(m, name, out var k)) { throw new DashscenePainterException($"{m.shader.name} does not declare {name}"); }
            m.SetKeyword(k, on);
        }

        private Material ProbeMaterial(Material from, KeyedRun run, int fine)
        {
            var id = (run.Key, (int)run.Program * 4 + (int)run.Clip, fine);
            if (_probeMaterials.TryGetValue(id, out var m)) { return m; }
            // The copy has the shipped material's keywords, textures and scalars.
            m = new Material(from) { hideFlags = HideFlags.HideAndDontSave };
            if (ProbeKeyword != null) { ProbeSet(m, ProbeKeyword, true); }
            if (run.Key != DrawRouting.ClassMaterial && ProbeTextOnly) { ProbeSet(m, "DS_P_TEXTONLY", true); }
            if (fine != 0)
            {
                ProbeSet(m, KindSetKeywords.ProgramKeyword(run.Program), false);
                ProbeSet(m, ProbePrograms[fine], true);
            }
            _probeMaterials.Add(id, m);
            ProbeBind(m, Scalars());
            return m;
        }

        private void ProbeBind(Material m, Vector4 scalars)
        {
            BindHeapTo(m, scalars);
            if (_glyphBuffer != null) { m.SetBuffer(GlyphsId, _glyphBuffer); }
        }

        /// Arm P keeps the shipped runs and materials untouched. Every other arm draws copies of
        /// them, and the arms with finer programs cut each shipped run again, in the same order.
        private void ProbeCut()
        {
            if (_probeArm == "p") { return; }
            var shipped = _runs.ToArray();
            _runs.Clear();
            for (var r = 0; r < shipped.Length; r++)
            {
                var run = _keyedRuns[r];
                var start = run.Offset;
                for (var i = run.Offset + 1; i <= run.Offset + run.Count; i++)
                {
                    var fine = ProbeFine(run.Program, i - 1);
                    if (i < run.Offset + run.Count && ProbeFine(run.Program, i) == fine) { continue; }
                    _runs.Add(new OrderedRun(ProbeMaterial(shipped[r].Material, run, fine), start, i - start, fine == 6 ? 24 : 6));
                    start = i;
                }
            }
        }

        /// `<draws>:<probe keywords on every material>:<probe keywords on some>:<runs per program and clip>`,
        /// read back from the drawn materials.
        public string ProbeReadback()
        {
            SortedSet<string> every = null;
            var some = new SortedSet<string>();
            var programs = new SortedDictionary<string, int>();
            foreach (var run in _runs)
            {
                var here = new SortedSet<string>();
                var name = run.Material.shader.name.EndsWith("Text") ? "TEXT" : "GENERAL";
                var clip = "";
                foreach (var k in run.Material.enabledKeywords)
                {
                    if (k.name.StartsWith("DS_P_")) { here.Add(k.name.Substring(5)); }
                    else if (k.name.StartsWith("DS_ONLY_")) { name = k.name.Substring(8); }
                    else if (k.name == "DS_ONE_CLIP_BOX") { clip += "/box"; }
                    else if (k.name == "DS_HAS_CLIPS") { clip += "/loop"; }
                    else if (k.name == "DS_HAS_STROKES") { clip += "/strokes"; }
                    else if (k.name != "DASHSCENE_PROCEDURAL") { clip += "/" + k.name; }
                }
                name += clip + (run.Vertices == 6 ? "" : "/v" + run.Vertices);
                programs.TryGetValue(name, out var had);
                programs[name] = had + 1;
                some.UnionWith(here);
                if (every == null) { every = here; } else { every.IntersectWith(here); }
            }
            some.ExceptWith(every ?? some);
            var list = new List<string>();
            foreach (var p in programs) { list.Add(p.Key + "=" + p.Value); }
            return $"{_runs.Count}:{string.Join("+", every ?? some)}:{string.Join("+", some)}:{string.Join(",", list)}";
        }

        /// How many instances are strokes, and how many of those are rotated.
        public string ProbeStrokes()
        {
            int n = 0, turned = 0;
            for (var i = 0; i < InstanceCount; i++)
            {
                if (_packer.Paint[i * 4] != (uint)PaintKindTag.Stroke) { continue; }
                n++;
                if (_packer.Shade[i * 4 + 2] != 0.0f) { turned++; }
            }
            return $"{n} stroke(s), {turned} rotated, edge width {EdgeWidth:R}";
        }
        // ---------------------------------------------------------------------

'''
edit(P + 'Runtime/Engine/BrgPainter.cs', [
    ('                _runs.Add(new OrderedRun(material, run.Offset, run.Count));\n            }\n        }\n',
     '                _runs.Add(new OrderedRun(material, run.Offset, run.Count));\n            }\n            ProbeCut();\n        }\n' + CS),
    ('                _textMaterials[i].SetBuffer(GlyphsId, _glyphBuffer);\n            }\n        }\n',
     '                _textMaterials[i].SetBuffer(GlyphsId, _glyphBuffer);\n            }\n            foreach (var m in _probeMaterials.Values) { ProbeBind(m, scalars); }\n        }\n'),
    ('            _disposed = true;\n',
     '            _disposed = true;\n            foreach (var m in _probeMaterials.Values) { UnityEngine.Object.DestroyImmediate(m); }\n            _probeMaterials.Clear();\n')])

edit(P + 'Samples~/Showcase/DashsceneCanvasBaseline.cs', [
    ('            Show(0);\n        }\n\n        private void Update()\n', '''            // p1504 probe 3: `-arms a,b,c`; the key N steps forward through the list.
            _arms = (ArgumentAfter(args, "-arms") ?? "p").Split(',');
            foreach (var name in _arms)
            {
                if (Array.IndexOf(Known, name) < 0) { Fail($"-arms {name} is not one of {string.Join(" ", Known)}"); return; }
            }
            Debug.Log($"[probe] launch arms {string.Join(",", _arms)}");
            SetArm(0);
        }

        private static readonly string[] Known =
            { "p", "ramp", "radsel", "layout", "textk", "all", "port", "k", "sq", "sg", "w", "wq", "wqa", "canvas", "none" };
        private string[] _arms;
        private int _arm;

        private void SetArm(int arm)
        {
            _arm = arm;
            var name = _arms[arm];
            _renderer = name == "canvas" ? Renderer.Canvas : name == "none" ? Renderer.None : Renderer.Painter;
            BrgPainter.ProbeArm = _renderer == Renderer.Painter ? name : "p";
            _gpuTime.Reset();
            Debug.Log($"[probe] arm: {name}");
            Show(_index);
        }

        private void Update()
'''),
    ('            ReadInput();\n            AdvanceOnItsOwn();\n',
     '            if (Input.GetKeyDown(KeyCode.N)) { SetArm((_arm + 1) % _arms.Length); }\n            ReadInput();\n            AdvanceOnItsOwn();\n'),
    ('                Debug.Log($"[showcase] gpu time — {gpu.Line()}");\n',
     '                Debug.Log($"[showcase] gpu time — {gpu.Line()} | arm {_arms[_arm]}, renderer {Name(_renderer)}, materials {(_painter == null ? "-" : _painter.ProbeReadback())}");\n'),
    ('                    ReportDrew();\n',
     '                    ReportDrew();\n                    if (_painter != null) { Debug.Log($"[probe] drawn {_entryLabel} arm {_arms[_arm]}: {_painter.ProbeReadback()}; {_painter.ProbeStrokes()}"); }\n')])
print('applied')
