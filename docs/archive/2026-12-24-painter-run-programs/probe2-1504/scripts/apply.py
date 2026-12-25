"""Apply the probe's edits to the scratch worktree. usage: apply.py <worktree>"""
import sys
W=sys.argv[1]; R=W+'/unity/com.driftsys.dashscene/Runtime/'
def edit(path,pairs):
    s=open(path).read()
    for a,b in pairs:
        assert s.count(a)==1,(path,s.count(a),a[:80])
        s=s.replace(a,b)
    open(path,'w').write(s)

# ---------------------------------------------------------------- shader files
common='''            #pragma multi_compile_local _ DASHSCENE_PROCEDURAL
            // p1504 step 2 probe. MEDIUM is A0, CONST is K, LEAN is D, the rest are E's kinds.
            #pragma multi_compile_local _ DS_P_MEDIUM DS_P_CONST
            #pragma multi_compile_local _ DS_P_LEAN
            #pragma multi_compile_local _ %s
            #pragma multi_compile_local _ DS_CLIP_ONE
'''
for f,k,ret in (('UnlitOverlay','DS_K_SOLID DS_K_SQUARE DS_K_GRADIENT DS_K_LINEAR DS_K_STROKE DS_K_RADIAL DS_K_ANGULAR DS_K_DIAMOND DS_K_RING','                float4 shaded = DsShade(input);\n'),
                ('Text','DS_K_TEXT','                // Straight alpha, not premultiplied, matching the blend state\n                // above and the overlay class beside it.\n')):
    edit(R+f'Resources/Dashscene/{f}.shader',[
        ('            #pragma multi_compile_local _ DASHSCENE_PROCEDURAL\n',common%k),
        (ret,'#ifdef DS_P_CONST\n                return float4(1.0, 0.0, 1.0, 1.0);\n#endif\n'+ret)])

H=R+'Shaders/DashsceneInstance.hlsl'
edit(H,[
('TEXTURE2D_FLOAT(_DsGradientStrip);','''#ifdef DS_P_MEDIUM
TEXTURE2D(_DsGradientStrip);
#else
TEXTURE2D_FLOAT(_DsGradientStrip);
#endif'''),
('TEXTURE2D_FLOAT(_DsAtlas);','''#ifdef DS_P_MEDIUM
TEXTURE2D(_DsAtlas);
#else
TEXTURE2D_FLOAT(_DsAtlas);
#endif'''),
('#define DS_GRADIENT_LINEAR  0u\n','''// p1504 probe: the kind a keyed program draws. Without one, the instance says.
#if defined(DASHSCENE_PROCEDURAL) && (defined(DS_K_SOLID) || defined(DS_K_SQUARE))
#define DS_PROBE_KIND(p) DS_KIND_FILL_SOLID
#elif defined(DASHSCENE_PROCEDURAL) && (defined(DS_K_GRADIENT) || defined(DS_K_LINEAR) || defined(DS_K_RADIAL) || defined(DS_K_ANGULAR) || defined(DS_K_DIAMOND))
#define DS_PROBE_KIND(p) DS_KIND_FILL_GRADIENT
#elif defined(DASHSCENE_PROCEDURAL) && (defined(DS_K_STROKE) || defined(DS_K_RING))
#define DS_PROBE_KIND(p) DS_KIND_STROKE
#elif defined(DASHSCENE_PROCEDURAL) && defined(DS_K_TEXT)
#define DS_PROBE_KIND(p) DS_KIND_TEXT
#else
#define DS_PROBE_KIND(p) (p)
#endif
#if defined(DASHSCENE_PROCEDURAL) && defined(DS_P_LEAN)
#define DS_LEAN 1
#else
#define DS_LEAN 0
#endif

#define DS_GRADIENT_LINEAR  0u
'''),
('''struct DsVaryings
{
    float4 positionCS : SV_POSITION;
''','''#if DS_LEAN
// p1504 probe, D. Lengths are in units of the anti-aliasing width.
struct DsVaryings
{
    float4 positionCS : SV_POSITION;
    // Node: (p - centre) / aa, then gradient_local(p). Glyph: atlas uv.
    float4 lPos : TEXCOORD0;
    nointerpolation float4 lBox : TEXCOORD1;   // half / aa, gradient kind, strip v
    nointerpolation float4 lRad : TEXCOORD2;   // clamped radii / aa. Glyph: uv lo, hi
    nointerpolation float4 lCol : TEXCOORD3;   // colour, alpha times opacity
    nointerpolation float2 lExt : TEXCOORD4;   // stroke hi, lo. Glyph: px range
    nointerpolation uint4  lPaint : TEXCOORD5;
#if DS_HAS_CLIPS
    float2 lPlaced : TEXCOORD6;                // CLIP_ONE: from the clip centre, / aa
#ifdef DS_CLIP_ONE
    nointerpolation float2 lClipHalf : TEXCOORD7;
    nointerpolation float4 lClipRad  : TEXCOORD8;
#endif
#endif
};
#else
struct DsVaryings
{
    float4 positionCS : SV_POSITION;
'''),
('''    UNITY_VERTEX_INPUT_INSTANCE_ID
#endif
};

// The material's own constant buffer.''','''    UNITY_VERTEX_INPUT_INSTANCE_ID
#endif
};
#endif

// The material's own constant buffer.'''),
('''    DsVaryings output = (DsVaryings)0;
    output.quad = _DsQuad;''','''    DsVaryings output = (DsVaryings)0;
#if !DS_LEAN
    output.quad = _DsQuad;'''),
('''    output.row1 = rows.row1;
#else''','''    output.row1 = rows.row1;
#endif
#else'''),
('''    output.local = local;
    output.placed = placed;
''','''#if DS_LEAN
    DsLeanVertex(output, local, placed);
#else
    output.local = local;
    output.placed = placed;
#endif
'''),
('''    float2 corner = DsProceduralCorner(input.vertexID);
''','''    float2 corner = DsProceduralCorner(input.vertexID % 6u);
#ifdef DS_K_RING
    // p1504 probe: four quads round the part of a stroke that cannot be inked.
    {
        float2 ring = DsFixedRows(DS_KIND_STROKE, _DsPaint.y).row1.xy;
        float depth = ring.y < 0.5 ? ring.x : (ring.y < 1.5 ? ring.x * 0.5 : 0.0);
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
#endif
'''),
('DsVaryings DsVertex(DsAttributes input)\n','''#if DS_LEAN
void DsLeanVertex(inout DsVaryings o, float2 local, float2 placed)
{
    float4 quad = _DsQuad;
    float aa = _DsGlobals.x;
    uint kind = DS_PROBE_KIND(_DsPaint.x);
    uint row = _DsPaint.y;
    DsRows rows = DsFixedRows(kind, row);
    o.lPaint = _DsPaint;
    o.lCol = float4(rows.row0.rgb, rows.row0.a * _DsShade.x);
#ifdef DASHSCENE_CLASS_TEXT
    if (kind == DS_KIND_TEXT)
    {
        float2 scale = rows.row1.xy;
        float4 rect = float4(_DsCorners.xy * scale, _DsCorners.zw * scale);
        float2 t = (local - quad.xy) / quad.zw;
        o.lPos.xy = float2(rect.x + t.x * rect.z, rect.y + rect.w - t.y * rect.w);
        float2 a = rect.xy + 0.5 * scale;
        float2 b = rect.xy + rect.zw - 0.5 * scale;
        o.lRad = float4(min(a, b), max(a, b));
        o.lExt.x = rows.row1.z;
        // A row nothing resolved draws nothing.
        if (rows.row1.w == 0.0) { o.lCol.a = 0.0; }
    }
    else
#endif
    {
        float2 halfSize = quad.zw * 0.5;
        o.lPos.xy = (local - (quad.xy + halfSize)) / aa;
        o.lBox.xy = halfSize / aa;
        o.lRad = clamp_radii(halfSize, _DsCorners) / aa;
        if (kind == DS_KIND_STROKE)
        {
            float width = rows.row1.x;
            float centre = rows.row1.y < 0.5 ? -width * 0.5 : (rows.row1.y < 1.5 ? 0.0 : width * 0.5);
            o.lExt = float2(centre + width * 0.5, centre - width * 0.5) / aa;
        }
        if (kind == DS_KIND_FILL_GRADIENT)
        {
            o.lPos.zw = gradient_local(local, quad.xy + rows.row0.xy * quad.zw,
                quad.xy + rows.row0.zw * quad.zw, quad.xy + rows.row1.xy * quad.zw);
            o.lBox.zw = float2(rows.row1.z, ((float)row + 0.5) / _DsGlobals.w);
            o.lCol = float4(0.0, 0.0, 0.0, _DsShade.x);
        }
    }
#if DS_HAS_CLIPS
#ifdef DS_CLIP_ONE
    float4 box = _DsClipBoxes[_DsPaint.z * DS_CLIP_WORDS];
    float2 clipHalf = box.zw * 0.5;
    o.lPlaced = (placed - (box.xy + clipHalf)) / aa;
    o.lClipHalf = clipHalf / aa;
    o.lClipRad = clamp_radii(clipHalf, _DsClipBoxes[_DsPaint.z * DS_CLIP_WORDS + 1u]) / aa;
#else
    o.lPlaced = placed;
#endif
#endif
}

// `rounded_box_sdf` after its radius clamp.
float DsLeanBox(float2 p, float2 halfSize, float4 radii)
{
    float2 side = p.x < 0.0 ? radii.xw : radii.yz;
    float r = p.y < 0.0 ? side.x : side.y;
    float2 q = abs(p) - halfSize + r;
    return min(max(q.x, q.y), 0.0) + length(max(q, 0.0)) - r;
}

float4 DsShadeLean(DsVaryings i)
{
    uint kind = DS_PROBE_KIND(i.lPaint.x);
    float4 colour = i.lCol;
    float shape;
#ifdef DASHSCENE_CLASS_TEXT
    if (kind == DS_KIND_TEXT)
    {
        float2 uv = clamp(i.lPos.xy, i.lRad.xy, i.lRad.zw);
        shape = msdf_coverage(SAMPLE_TEXTURE2D_LOD(_DsAtlas, sampler_DsAtlas, uv, 0).rgb, i.lExt.x);
    }
    else
#endif
    {
#ifdef DS_K_SQUARE
        float d = DsLeanBox(i.lPos.xy, i.lBox.xy, float4(0.0, 0.0, 0.0, 0.0));
#else
        float d = DsLeanBox(i.lPos.xy, i.lBox.xy, i.lRad);
#endif
#if DS_HAS_STROKES || defined(DS_K_STROKE) || defined(DS_K_RING)
        if (kind == DS_KIND_STROKE)
        {
            shape = saturate(saturate(0.5 - (d - i.lExt.x)) - saturate(0.5 - (d - i.lExt.y)));
        }
        else
#endif
        {
            shape = saturate(0.5 - d);
        }
        if (kind == DS_KIND_FILL_GRADIENT)
        {
            float2 g = i.lPos.zw;
            float t = saturate(g.x);
#if defined(DS_K_RADIAL)
            t = saturate(length(g));
#elif defined(DS_K_DIAMOND)
            t = saturate(abs(g.x) + abs(g.y));
#elif defined(DS_K_ANGULAR)
            t = dot(g, g) <= 0.0 ? 0.0 : frac(atan2(g.y, g.x) / 6.2831855 + 1.0);
#elif !defined(DS_K_LINEAR)
            uint shapeOf = (uint)i.lBox.z;
            if (shapeOf == DS_GRADIENT_RADIAL) { t = saturate(length(g)); }
            else if (shapeOf == DS_GRADIENT_DIAMOND) { t = saturate(abs(g.x) + abs(g.y)); }
            else if (shapeOf == DS_GRADIENT_ANGULAR)
            {
                t = dot(g, g) <= 0.0 ? 0.0 : frac(atan2(g.y, g.x) / 6.2831855 + 1.0);
            }
#endif
            colour = SAMPLE_TEXTURE2D_LOD(_DsGradientStrip, sampler_DsGradientStrip, float2(t, i.lBox.w), 0);
            colour.a *= i.lCol.a;
        }
    }
#if DS_HAS_CLIPS
#ifdef DS_CLIP_ONE
    shape *= saturate(0.5 - DsLeanBox(i.lPlaced, i.lClipHalf, i.lClipRad));
#else
    shape *= DsClipCoverage(i.lPaint.z, i.lPaint.w, i.lPlaced);
#endif
#endif
    return float4(colour.rgb, colour.a * shape);
}
#endif

DsVaryings DsVertex(DsAttributes input)
'''),
('''DsRows DsShadeRows(DsVaryings input, uint kind, uint row)
''','''#if !DS_LEAN
DsRows DsShadeRows(DsVaryings input, uint kind, uint row)
'''),
('''    return DsFixedRows(kind, row);
#endif
}
''','''    return DsFixedRows(kind, row);
#endif
}
#endif
'''),
('''float4 DsShade(DsVaryings input)
{
''','''float4 DsShade(DsVaryings input)
{
#if DS_LEAN
    return DsShadeLean(input);
#else
'''),
('    uint kind = paint.x;\n    uint row = paint.y;\n','    uint kind = DS_PROBE_KIND(paint.x);\n    uint row = paint.y;\n'),
('''    return float4(colour.rgb, colour.a * cover);
}

#endif // DASHSCENE''','''    return float4(colour.rgb, colour.a * cover);
#endif
}

#endif // DASHSCENE'''),
])
s=open(H).read()
assert s.count('#if DS_HAS_STROKES\n')==2
s=s.replace('#if DS_HAS_STROKES\n','#if DS_HAS_STROKES || defined(DS_K_STROKE) || defined(DS_K_RING)\n'); open(H,'w').write(s)

# ---------------------------------------------------------------- the painter
B=R+'Engine/BrgPainter.cs'
edit(B,[
('''        private static void EnableProcedural(Material material)
        {''','''        // p1504 step 2 probe -------------------------------------------------
        public static string ProbeArm = "a";
        private readonly string _probeArm = ProbeArm;
        private readonly Dictionary<int, Material> _probeMaterials = new Dictionary<int, Material>();
        // 0: runs as shipped. 1: one kind a run. 2: also none, one or many clips.
        // 3: also square or rounded, and linear or other gradient. 4: also each
        // gradient type, and strokes as four quads round their empty middle.
        // 5: clips alone, not kinds.
        private int ProbeKeying => _probeArm == "e" || _probeArm == "de" ? 1
            : _probeArm == "xc" || _probeArm == "ec" ? 2 : _probeArm == "xf" || _probeArm == "kx" ? 3
            : _probeArm == "xg" || _probeArm == "kg" ? 4 : _probeArm == "dc" ? 5 : 0;
        private bool ProbeLean => _probeArm == "d" || _probeArm == "de" || _probeArm == "xc"
            || _probeArm == "xf" || _probeArm == "kx" || _probeArm == "xg" || _probeArm == "kg" || _probeArm == "dc";

        private static readonly string[] ProbeKinds =
            { "", "DS_K_SOLID", "DS_K_SQUARE", "DS_K_GRADIENT", "DS_K_LINEAR", "DS_K_STROKE", "DS_K_TEXT", "DS_K_RADIAL", "DS_K_ANGULAR", "DS_K_DIAMOND", "DS_K_RING" };

        // kind + 16 * clip (0: as the document, 1: none, 2: one, 3: many).
        private int ProbeKey(int i)
        {
            var keying = ProbeKeying;
            if (keying == 0) { return 0; }
            var paint = _packer.Paint;
            int kind;
            switch ((PaintKindTag)paint[i * 4])
            {
                case PaintKindTag.Text: kind = 6; break;
                case PaintKindTag.Stroke: kind = keying == 4 ? 10 : 5; break;
                case PaintKindTag.FillGradient:
                    kind = 3;
                    var type = (int)_packer.Paints[(_packer.GradientBase + (int)paint[i * 4 + 1] * PaintHeap.GradientWords + 1) * 4 + 2];
                    if (keying >= 3 && keying <= 4 && type == 0) { kind = 4; }
                    else if (keying == 4) { kind = 6 + type; }
                    break;
                default:
                    kind = 1;
                    var c = _packer.Corners;
                    if (keying >= 3 && keying <= 4 && c[i * 4] == 0 && c[i * 4 + 1] == 0 && c[i * 4 + 2] == 0 && c[i * 4 + 3] == 0) { kind = 2; }
                    break;
            }
            if (keying < 2) { return kind; }
            var count = (int)paint[i * 4 + 3];
            var clip = count == 0 || ProbeClipsNothing(i, count) ? 1 : count == 1 ? 2 : 3;
            return (keying == 5 ? 0 : kind) + 16 * clip;
        }

        // The rect an instance can ink, in document space: its piece or its box.
        private void ProbeInk(int i, float grow, out float l, out float t, out float r, out float b)
        {
            var q = _packer.Quad;
            var piece = (int)_packer.Shade[i * 4 + 3];
            l = q[i * 4]; t = q[i * 4 + 1]; r = l + q[i * 4 + 2]; b = t + q[i * 4 + 3];
            if (piece != 0)
            {
                var e = (piece / PaintHeap.ExtentIndexScale - 1) * 4;
                l = _packer.Extents[e]; t = _packer.Extents[e + 1]; r = _packer.Extents[e + 2]; b = _packer.Extents[e + 3];
            }
            l -= grow; t -= grow; r += grow; b += grow;
        }

        // Every clip box covers all of the instance's ink at full coverage.
        private bool ProbeClipsNothing(int i, int count)
        {
            if (_packer.Shade[i * 4 + 2] != 0.0f) { return false; }
            var aa = EdgeWidth;
            ProbeInk(i, _packer.Shade[i * 4 + 1] + aa, out var l, out var t, out var r, out var b);
            for (var k = 0; k < count; k++)
            {
                var at = ((int)_packer.Paint[i * 4 + 2] + k) * PaintHeap.ClipWords * 4;
                var c = _packer.ClipBoxes;
                var rad = Math.Max(Math.Max(c[at + 4], c[at + 5]), Math.Max(c[at + 6], c[at + 7]));
                float x0 = c[at], y0 = c[at + 1], x1 = x0 + c[at + 2], y1 = y0 + c[at + 3];
                if (l < x0 + aa || t < y0 + aa || r > x1 - aa || b > y1 - aa) { return false; }
                var wide = l >= x0 + rad && r <= x1 - rad;
                var tall = t >= y0 + rad && b <= y1 - rad;
                if (!wide && !tall) { return false; }
            }
            return true;
        }

        private static void ProbeSet(Material m, string name, bool on, bool must)
        {
            if (Declares(m, name, out var k)) { m.SetKeyword(k, on); }
            else if (must && on) { throw new DashscenePainterException($"{m.shader.name} does not declare {name}"); }
        }

        private Material ProbeMaterial(Material from, int baseKey, int key)
        {
            var id = (baseKey + 1) * 64 + key;
            if (!_probeMaterials.TryGetValue(id, out var m))
            {
                m = new Material(from) { hideFlags = HideFlags.HideAndDontSave };
                EnableProcedural(m);
                ProbeSet(m, "DS_P_MEDIUM", _probeArm == "a0", true);
                ProbeSet(m, "DS_P_CONST", _probeArm == "k" || _probeArm == "kx" || _probeArm == "kg", true);
                ProbeSet(m, "DS_P_LEAN", ProbeLean, true);
                if (key % 16 != 0) { ProbeSet(m, ProbeKinds[key % 16], true, true); }
                ProbeSet(m, "DS_CLIP_ONE", key / 16 == 2, true);
                _probeMaterials.Add(id, m);
                ProbeBind(m);
            }
            foreach (var name in KindSetKeywords.KeywordsFor(KindSetKeywords.Known))
            {
                var on = Declares(from, name, out var k) && from.IsKeywordEnabled(k);
                if (name == "DS_HAS_CLIPS" && key / 16 != 0) { on = key / 16 > 1; }
                if (name == "DS_HAS_STROKES" && key % 16 != 0) { on = key % 16 == 5 || key % 16 == 10; }
                ProbeSet(m, name, on, false);
            }
            return m;
        }

        private void ProbeBind(Material m)
        {
            BindHeapTo(m, Scalars());
            if (_glyphBuffer != null) { m.SetBuffer(GlyphsId, _glyphBuffer); }
        }

        /// Cut each shipped run again where the key changes, in the same order.
        private void ProbeCut()
        {
            _runs.Clear();
            foreach (var run in _keyedRuns)
            {
                var from = run.Key == DrawRouting.ClassMaterial ? _material : _textMaterials[run.Key];
                var start = run.Offset;
                for (var i = run.Offset + 1; i <= run.Offset + run.Count; i++)
                {
                    if (i < run.Offset + run.Count && ProbeKey(i) == ProbeKey(i - 1)) { continue; }
                    _runs.Add(new OrderedRun(ProbeMaterial(from, run.Key, ProbeKey(i - 1)), start, i - start, ProbeKey(i - 1) % 16 == 10 ? 24 : 6));
                    start = i;
                }
            }
        }

        /// What the drawn materials carry: `<draws>:<sorted probe keywords>`.
        public string ProbeReadback()
        {
            var every = new SortedSet<string>();
            var some = new SortedSet<string>();
            var first = true;
            foreach (var run in _runs)
            {
                var here = new SortedSet<string>();
                foreach (var k in run.Material.enabledKeywords)
                {
                    if (k.name.StartsWith("DS_P_")) { here.Add(k.name.Substring(5)); }
                    if (k.name.StartsWith("DS_K_")) { here.Add("KIND"); some.Add(k.name.Substring(5)); }
                    if (k.name == "DS_CLIP_ONE") { some.Add("CLIP1"); }
                }
                if (first) { every = here; first = false; }
                else if (!every.SetEquals(here)) { every.Add("MIXED"); }
            }
            return $"{_runs.Count}:{string.Join("+", every)}:{string.Join("+", some)}";
        }

        /// Count and quad area of each finest key, whatever the arm, plus the runs drawn.
        public IEnumerable<string> ProbeCensus(float width, float height)
        {
            var names = new[] { "?", "rounded", "square", "gradient-other", "gradient-linear", "stroke", "glyph" };
            var rows = new SortedDictionary<string, (int N, double A)>();
            for (var i = 0; i < InstanceCount; i++)
            {
                var p = _packer.Paint; var c = _packer.Corners;
                var kind = 6;
                var uniform = true;
                switch ((PaintKindTag)p[i * 4])
                {
                    case PaintKindTag.Text: break;
                    case PaintKindTag.Stroke: kind = 5; break;
                    case PaintKindTag.FillGradient:
                        kind = _packer.Paints[(_packer.GradientBase + (int)p[i * 4 + 1] * PaintHeap.GradientWords + 1) * 4 + 2] == 0.0f ? 4 : 3; break;
                    default: kind = c[i * 4] == 0 && c[i * 4 + 1] == 0 && c[i * 4 + 2] == 0 && c[i * 4 + 3] == 0 ? 2 : 1; break;
                }
                if (kind != 6) { uniform = c[i * 4] == c[i * 4 + 1] && c[i * 4] == c[i * 4 + 2] && c[i * 4] == c[i * 4 + 3]; }
                var n = (int)p[i * 4 + 3];
                var name = $"{names[kind]}{(uniform ? "" : "/mixed-radii")} clips={n}{(n > 0 && ProbeClipsNothing(i, n) ? "/none-cuts" : "")}{(_packer.Shade[i * 4 + 2] != 0 ? " rotated" : "")}";
                ProbeInk(i, _packer.Shade[i * 4 + 1], out var l, out var t, out var r, out var b);
                var area = Math.Max(0.0, Math.Min(r, width) - Math.Max(l, 0)) * Math.Max(0.0, Math.Min(b, height) - Math.Max(t, 0));
                rows.TryGetValue(name, out var had);
                rows[name] = (had.N + 1, had.A + area);
            }
            foreach (var row in rows)
            {
                yield return $"{row.Key}: {row.Value.N} instance(s), {row.Value.A / 1e6:F4} M unit2";
            }
        }
        // ---------------------------------------------------------------------

        private static void EnableProcedural(Material material)
        {'''),
('''                _textMaterials[i].SetBuffer(GlyphsId, _glyphBuffer);
            }
''','''                _textMaterials[i].SetBuffer(GlyphsId, _glyphBuffer);
            }
            foreach (var m in _probeMaterials.Values) { ProbeBind(m); }
'''),
('''                _runs.Add(new OrderedRun(material, run.Offset, run.Count));
            }
''','''                _runs.Add(new OrderedRun(material, run.Offset, run.Count));
            }
            ProbeCut();
'''),
])

# ---------------------------------------------------------------- the host
C=W+'/unity/com.driftsys.dashscene/Samples~/Showcase/DashsceneCanvasBaseline.cs'
edit(C,[
('''                      + $"{SystemInfo.graphicsDeviceName}");

            Show(0);
        }
''','''                      + $"{SystemInfo.graphicsDeviceName}");

            var probeArg = ArgumentAfter(args, "-probe") ?? "a";
            _arm = Array.IndexOf(Arms, probeArg);
            if (_arm < 0) { Fail($"-probe {probeArg} is not one of {string.Join(" ", Arms)}"); return; }
            Debug.Log($"[probe] launch argument {probeArg}, document camera size {_documentSize} at {_documentCameraPosition}");
            SetArm(_arm);
        }

        // p1504 probe: one key steps through every arm; N forward, B back.
        private static readonly string[] Arms = { "a", "a0", "d", "e", "de", "dc", "ec", "xc", "xf", "xg", "k", "kx", "kg", "canvas", "none" };
        private int _arm;
        private void SetArm(int arm)
        {
            _arm = arm;
            var name = Arms[arm];
            _renderer = name == "canvas" ? Renderer.Canvas : name == "none" ? Renderer.None : Renderer.Painter;
            BrgPainter.ProbeArm = _renderer == Renderer.Painter ? name : "a";
            _gpuTime.Reset();
            Debug.Log($"[showcase] renderer: {Name(_renderer)}");
            Debug.Log($"[probe] arm: {name}");
            Show(_index);
        }
'''),
('            ReadInput();\n            AdvanceOnItsOwn();\n','''            if (Input.GetKeyDown(KeyCode.N)) { SetArm((_arm + 1) % Arms.Length); }
            else if (Input.GetKeyDown(KeyCode.B)) { SetArm((_arm + Arms.Length - 1) % Arms.Length); }
            ReadInput();
            AdvanceOnItsOwn();
'''),
('Debug.Log($"[showcase] gpu time — {gpu.Line()}");','Debug.Log($"[showcase] gpu time — {gpu.Line()} | arm {Arms[_arm]}, renderer {Name(_renderer)}, materials {(_painter == null ? "-" : _painter.ProbeReadback())}");'),
('''                    ReportDrew();
''','''                    ReportDrew();
                    if (_painter != null)
                    {
                        Debug.Log($"[probe] drawn {_entryLabel} arm {Arms[_arm]}: {_painter.ProbeReadback()}");
                        if (Arms[_arm] == "a")
                        {
                            foreach (var line in _painter.ProbeCensus(Screen.width, Screen.height)) { Debug.Log($"[probe] census {_entryLabel}: {line}"); }
                        }
                    }
'''),
])

s=open(B).read(); i=s.index('        public void Dispose()\n'); j=s.index('            _disposed = true;\n',i)
s=s[:j]+'            foreach (var m in _probeMaterials.Values) { UnityEngine.Object.DestroyImmediate(m); }\n            _probeMaterials.Clear();\n'+s[j:]; open(B,'w').write(s)

# ---------------------------------------------------------------- GLES text of every program
edit(W+'/unity/demo/DemoBuild.cs',[
('    public static void Build()\n','''    // p1504: GLES text of the programs, from the front end Vulkan shares.
    private static void ProbeDump()
    {
        System.IO.Directory.CreateDirectory("ProbeDump");
        var programs = new (string File, string Name, string Words)[]
        {
            ("UnlitOverlay", "A", ""), ("UnlitOverlay", "A0", "DS_P_MEDIUM"), ("UnlitOverlay", "D", "DS_P_LEAN"),
            ("UnlitOverlay", "E-solid", "DS_K_SOLID"), ("UnlitOverlay", "E-gradient", "DS_K_GRADIENT"), ("UnlitOverlay", "E-stroke", "DS_K_STROKE"),
            ("UnlitOverlay", "DE-solid", "DS_P_LEAN DS_K_SOLID"), ("UnlitOverlay", "DE-gradient", "DS_P_LEAN DS_K_GRADIENT"), ("UnlitOverlay", "DE-stroke", "DS_P_LEAN DS_K_STROKE"),
            ("UnlitOverlay", "XC-solid-clip1", "DS_P_LEAN DS_K_SOLID DS_CLIP_ONE"), ("UnlitOverlay", "XF-square", "DS_P_LEAN DS_K_SQUARE"), ("UnlitOverlay", "XF-linear", "DS_P_LEAN DS_K_LINEAR"), ("UnlitOverlay", "XG-ring", "DS_P_LEAN DS_K_RING"), ("UnlitOverlay", "XG-radial", "DS_P_LEAN DS_K_RADIAL"), ("UnlitOverlay", "XG-angular", "DS_P_LEAN DS_K_ANGULAR"), ("UnlitOverlay", "XG-diamond", "DS_P_LEAN DS_K_DIAMOND"),
            ("Text", "A", ""), ("Text", "D", "DS_P_LEAN"), ("Text", "E", "DS_K_TEXT"), ("Text", "DE", "DS_P_LEAN DS_K_TEXT"), ("Text", "XC-clip1", "DS_P_LEAN DS_K_TEXT DS_CLIP_ONE"),
        };
        foreach (var p in programs)
        {
            foreach (var clips in new[] { "", "DS_HAS_CLIPS" })
            {
                var pass = ShaderUtil.GetShaderData(Resources.Load<Shader>("Dashscene/" + p.File)).GetSubshader(0).GetPass(0);
                var words = ("DASHSCENE_PROCEDURAL " + p.Words + " " + clips).Split(new[] { ' ' }, System.StringSplitOptions.RemoveEmptyEntries);
                var info = pass.CompileVariant(UnityEditor.Rendering.ShaderType.Vertex, words, UnityEditor.Rendering.ShaderCompilerPlatform.GLES3x, BuildTarget.Android);
                System.IO.File.WriteAllBytes($"ProbeDump/{p.File}-{p.Name}{(clips == "" ? "" : "-clips")}.glsl", info.ShaderData ?? new byte[0]);
                Debug.Log($"[demo-build] probe dump {p.File} {p.Name} {clips}: success {info.Success}, {info.ShaderData?.Length} bytes");
            }
        }
    }

    public static void Build()
'''),
('        PlayerSettings.strictShaderVariantMatching = true;\n','        PlayerSettings.strictShaderVariantMatching = true;\n        ProbeDump();\n'),
])

edit(R+'Engine/OrderedDrawPass.cs',[
('OrderedRun(Material material, int offset, int count)','OrderedRun(Material material, int offset, int count, int vertices = 6)'),
('            Material = material;\n','            Material = material;\n            Vertices = vertices;\n'),
('        internal Material Material { get; }\n','        internal Material Material { get; }\n\n        internal int Vertices { get; }\n'),
('MeshTopology.Triangles, 6, run.Count','MeshTopology.Triangles, run.Vertices, run.Count')])
