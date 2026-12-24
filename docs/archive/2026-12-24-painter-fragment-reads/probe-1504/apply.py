# p1504 scratch: applies the probe edits to the worktree given as argv[1].
import sys,re
W=sys.argv[1]
def sub(path, pairs):
    p=W+'/'+path; s=open(p).read()
    for old,new in pairs:
        assert s.count(old)==1,(path,s.count(old),old[:70])
        s=s.replace(old,new)
    open(p,'w').write(s)
PK='unity/com.driftsys.dashscene/'
sub(PK+'Runtime/Shaders/DashsceneInstance.hlsl',[
('#include "Sdf.hlsl"\n','''#include "Sdf.hlsl"

// p1504 probe. B and D pass the instance row flat; C and F pass it and the two
// table rows flat. K, R and F shade nothing, see DsShade and the shaders.
#if defined(DASHSCENE_PROCEDURAL) && (defined(DS_PROBE_C) || defined(DS_PROBE_F))
#define DS_PROBE_ROWS 1
#else
#define DS_PROBE_ROWS 0
#endif
#if defined(DASHSCENE_PROCEDURAL) && (defined(DS_PROBE_B) || DS_PROBE_ROWS)
#define DS_PROBE_FLAT 1
#else
#define DS_PROBE_FLAT 0
#endif
'''),
('''    nointerpolation uint instance : TEXCOORD2;
''','''#if DS_PROBE_FLAT
    nointerpolation float4 fQuad    : TEXCOORD2;
    nointerpolation float4 fCorners : TEXCOORD3;
    nointerpolation float4 fShade   : TEXCOORD4;
    nointerpolation float4 fPivot   : TEXCOORD5;
    nointerpolation uint4  fPaint   : TEXCOORD6;
#if DS_PROBE_ROWS
    nointerpolation float4 fRow0    : TEXCOORD7;
    nointerpolation float4 fRow1    : TEXCOORD8;
#endif
#else
    nointerpolation uint instance : TEXCOORD2;
#endif
'''),
('''// The unit-quad corner for vertex `vertexId` of six.''','''#if DS_PROBE_ROWS
// Every kind reads exactly two fixed rows: solid (colour, unused), gradient
// (handles, frame), stroke (colour, params), glyph run (colour, msdf params).
static float4 ds_Row0;
static float4 ds_Row1;
void DsLoadRows()
{
    uint4 paint = _DsPaint;
    ds_Row1 = 0.0;
#ifdef DASHSCENE_CLASS_TEXT
    if (paint.x == DS_KIND_TEXT)
    {
        ds_Row0 = _DsGlyphs[paint.y * DS_GLYPH_WORDS];
        ds_Row1 = _DsGlyphs[paint.y * DS_GLYPH_WORDS + 1u];
        return;
    }
#endif
#if DS_HAS_STROKES
    if (paint.x == DS_KIND_STROKE)
    {
        ds_Row0 = _DsStrokes[paint.y * DS_STROKE_WORDS];
        ds_Row1 = _DsStrokes[paint.y * DS_STROKE_WORDS + 1u];
        return;
    }
#endif
    if (paint.x == DS_KIND_FILL_GRADIENT)
    {
        uint base = (uint)_DsGlobals.z + paint.y * DS_GRADIENT_WORDS;
        ds_Row0 = _DsPaints[base];
        ds_Row1 = _DsPaints[base + 1u];
        return;
    }
    ds_Row0 = _DsPaints[(uint)_DsGlobals.y + paint.y];
}
#endif

// The unit-quad corner for vertex `vertexId` of six.'''),
('''    float4 handles = _DsPaints[base];
    float4 frame = _DsPaints[base + 1u];
''','''#if DS_PROBE_ROWS
    float4 handles = ds_Row0;
    float4 frame = ds_Row1;
#else
    float4 handles = _DsPaints[base];
    float4 frame = _DsPaints[base + 1u];
#endif
'''),
('''    output.instance = input.instanceID;
''','''#if DS_PROBE_FLAT
    output.fQuad = _DsQuad;
    output.fCorners = _DsCorners;
    output.fShade = _DsShade;
    output.fPivot = _DsPivot;
    output.fPaint = _DsPaint;
#if DS_PROBE_ROWS
    DsLoadRows();
    output.fRow0 = ds_Row0;
    output.fRow1 = ds_Row1;
#endif
#else
    output.instance = input.instanceID;
#endif
'''),
('''    DsLoad(input.instance);
#else
    UNITY_SETUP_INSTANCE_ID(input);
#endif

    float4 quad = _DsQuad;
    uint4 paint''','''#if DS_PROBE_FLAT
    ds_Instance.Quad = input.fQuad;
    ds_Instance.Corners = input.fCorners;
    ds_Instance.Shade = input.fShade;
    ds_Instance.Pivot = input.fPivot;
    ds_Instance.Paint = input.fPaint;
#if DS_PROBE_ROWS
    ds_Row0 = input.fRow0;
    ds_Row1 = input.fRow1;
#endif
#else
    DsLoad(input.instance);
#endif
#else
    UNITY_SETUP_INSTANCE_ID(input);
#endif

    // R: the solid path's reads and no coverage. F: the same from interpolants.
    // The 1e-12 terms keep the quad and corner members live.
#if defined(DS_PROBE_R)
    float4 readOnly = _DsPaints[(uint)_DsGlobals.y + _DsPaint.y];
    return float4(readOnly.rgb, readOnly.a * _DsShade.x + dot(_DsQuad + _DsCorners, 1e-12));
#elif defined(DS_PROBE_F)
    return float4(ds_Row0.rgb, ds_Row0.a * _DsShade.x + dot(_DsQuad + _DsCorners, 1e-12));
#endif

    float4 quad = _DsQuad;
    uint4 paint'''),
('''        colour = _DsGlyphs[row * DS_GLYPH_WORDS];
        float4 msdf = _DsGlyphs[row * DS_GLYPH_WORDS + 1u];
''','''#if DS_PROBE_ROWS
        colour = ds_Row0;
        float4 msdf = ds_Row1;
#else
        colour = _DsGlyphs[row * DS_GLYPH_WORDS];
        float4 msdf = _DsGlyphs[row * DS_GLYPH_WORDS + 1u];
#endif
'''),
('''        float4 plainColour = _DsPaints[(uint)_DsGlobals.y + row];
''','''#if DS_PROBE_ROWS
        float4 plainColour = ds_Row0;
#else
        float4 plainColour = _DsPaints[(uint)_DsGlobals.y + row];
#endif
'''),
('''        colour = _DsStrokes[row * DS_STROKE_WORDS];
        float4 params = _DsStrokes[row * DS_STROKE_WORDS + 1u];
''','''#if DS_PROBE_ROWS
        colour = ds_Row0;
        float4 params = ds_Row1;
#else
        colour = _DsStrokes[row * DS_STROKE_WORDS];
        float4 params = _DsStrokes[row * DS_STROKE_WORDS + 1u];
#endif
'''),
('''            colour = _DsPaints[(uint)_DsGlobals.y + row];
        }
''','''#if DS_PROBE_ROWS
            colour = ds_Row0;
#else
            colour = _DsPaints[(uint)_DsGlobals.y + row];
#endif
        }
'''),
])
for f in ('UnlitOverlay','Text'):
    sub(PK+f'Runtime/Resources/Dashscene/{f}.shader',[
    ('            #pragma multi_compile_local _ DASHSCENE_PROCEDURAL\n','            #pragma multi_compile_local _ DASHSCENE_PROCEDURAL\n            #pragma multi_compile_local _ DS_PROBE_B DS_PROBE_C DS_PROBE_K DS_PROBE_R DS_PROBE_F\n'),
    ('            float4 DsFragmentStage(DsVaryings input) : SV_Target\n            {\n','            float4 DsFragmentStage(DsVaryings input) : SV_Target\n            {\n#ifdef DS_PROBE_K\n                return float4(1.0, 0.0, 1.0, 1.0);\n#endif\n'),
    ])
sub(PK+'Runtime/Engine/BrgPainter.cs',[
('''        private static void EnableProcedural(Material material)
        {
''','''        // p1504 probe: "" is A, the shader as it is.
        public static string ProbeKeyword = "";
        public string ProbeReadback()
        {
            var seen = new System.Collections.Generic.HashSet<Material>();
            var names = new System.Collections.Generic.SortedSet<string>();
            var words = "";
            foreach (var run in OrderedRuns)
            {
                if (!seen.Add(run.Material)) { continue; }
                var found = "a";
                foreach (var k in run.Material.enabledKeywords)
                {
                    if (k.name.StartsWith("DS_PROBE_")) { found = k.name.Substring(9).ToLowerInvariant(); }
                }
                names.Add(found);
                words += $" [{run.Material.shader.name}:{string.Join("+", run.Material.shaderKeywords)}]";
            }
            return $"{string.Join(",", names)} on {seen.Count} material(s), {OrderedRuns.Count} run(s){words}";
        }

        private static void EnableProcedural(Material material)
        {
            if (ProbeKeyword != "")
            {
                if (!Declares(material, ProbeKeyword, out var probe))
                {
                    throw new DashscenePainterException($"{material.shader.name} does not declare {ProbeKeyword}");
                }
                material.SetKeyword(probe, true);
            }
'''),
])
sub(PK+'Samples~/Showcase/DashsceneCanvasBaseline.cs',[
('''            Show(0);
        }
''','''            var probeArg = ArgumentAfter(args, "-probe") ?? "a";
            _arm = Array.IndexOf(Arms, probeArg);
            if (_arm < 0) { Fail($"-probe {probeArg} is not one of {string.Join(" ", Arms)}"); return; }
            Debug.Log($"[probe] launch argument {probeArg}, document camera size {_documentSize} at {_documentCameraPosition}");
            SetArm(_arm);
        }

        // p1504 probe: one key steps through every arm; N forward, B back.
        private static readonly string[] Arms = { "a", "b", "c", "k", "r", "f", "canvas", "none" };
        private int _arm;
        private int _armSwitches;
        private void SetArm(int arm)
        {
            _arm = arm;
            var name = Arms[arm];
            _renderer = name == "canvas" ? Renderer.Canvas : name == "none" ? Renderer.None : Renderer.Painter;
            BrgPainter.ProbeKeyword = _renderer != Renderer.Painter || name == "a" ? "" : "DS_PROBE_" + name.ToUpperInvariant();
            _gpuTime.Reset();
            Debug.Log($"[showcase] renderer: {Name(_renderer)}");
            Debug.Log($"[probe] arm: {name}");
            Show(_index);
        }
'''),
('''            ReadInput();
''','''            if (Input.GetKeyDown(KeyCode.N)) { SetArm((_arm + 1) % Arms.Length); }
            else if (Input.GetKeyDown(KeyCode.B)) { SetArm((_arm + Arms.Length - 1) % Arms.Length); }
            ReadInput();
'''),
('''                Debug.Log($"[showcase] gpu time — {gpu.Line()}");
''','''                Debug.Log($"[showcase] gpu time — {gpu.Line()} | arm {Arms[_arm]}, renderer {Name(_renderer)}, materials {(_painter == null ? "-" : _painter.ProbeReadback())}");
'''),
])
sub('unity/demo/DemoBuild.cs',[
('''        PlayerSettings.enableFrameTimingStats = true;
''','''        PlayerSettings.enableFrameTimingStats = true;
        // p1504: a stripped variant draws the error shader rather than a near match.
        PlayerSettings.strictShaderVariantMatching = true;
        ProbeDump();
'''),
('''    public static void Build()
''','''    // p1504: each variant's shader text for GLES, from the front end Vulkan shares.
    private static void ProbeDump()
    {
        System.IO.Directory.CreateDirectory("ProbeDump");
        foreach (var file in new[] { "UnlitOverlay", "Text" })
        {
            var shader = Resources.Load<Shader>("Dashscene/" + file);
            var pass = ShaderUtil.GetShaderData(shader).GetSubshader(0).GetPass(0);
            foreach (var arm in new[] { "A", "B", "C", "K", "R", "F" })
            {
                var words = new System.Collections.Generic.List<string> { "DASHSCENE_PROCEDURAL" };
                if (arm != "A") { words.Add("DS_PROBE_" + arm); }
                foreach (var platform in new[] { UnityEditor.Rendering.ShaderCompilerPlatform.GLES3x, UnityEditor.Rendering.ShaderCompilerPlatform.Vulkan })
                {
                    var info = pass.CompileVariant(UnityEditor.Rendering.ShaderType.Fragment, words.ToArray(), platform, BuildTarget.Android);
                    // Unity compiles both GLES stages into the vertex program.
                    if (platform == UnityEditor.Rendering.ShaderCompilerPlatform.GLES3x)
                    {
                        info = pass.CompileVariant(UnityEditor.Rendering.ShaderType.Vertex, words.ToArray(), platform, BuildTarget.Android);
                    }
                    System.IO.File.WriteAllBytes($"ProbeDump/{file}-{arm}-{platform}.bin", info.ShaderData ?? new byte[0]);
                    Debug.Log($"[demo-build] probe dump {file} {arm} {platform}: success {info.Success}, {info.ShaderData?.Length} bytes");
                }
            }
        }
    }

    public static void Build()
'''),
])
s=open(W+'/justfile').read()
old=re.search(r'    documents=\(\n      "v03-paint\.dsb\|paint: fills, strokes, corners, and one image fill the painter refuses\|0\|false"\n.*?\n    \)\n',s[s.index('\nunity-demo-android '):],re.S).group(0)
assert s.count(old)>=1
i=s.index(old,s.index('\nunity-demo-android '))
s=s[:i]+'    documents=(\n'+''.join(f'      "diag-{a}.dsb|diag {a}|0|false"\n' for a in ('S1','RR1','G1','A6'))+'    )\n'+s[i+len(old):]
open(W+'/justfile','w').write(s)
