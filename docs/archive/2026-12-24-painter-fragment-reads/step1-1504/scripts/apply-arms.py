"""Scratch, Task 6 of #1504: edits the tree at argv[1] so one player holds the arms
before, float and after-float. Run once on a clean tree at 85c93064 with the probe's
documents applied. Every replacement must match exactly once."""
import subprocess as sp, sys
T = sys.argv[1]; P = T + '/unity/com.driftsys.dashscene/'
def sub(path, *pairs):
    s = open(path).read()
    for old, new in pairs:
        assert s.count(old) == 1, (path, s.count(old), old)
        s = s.replace(old, new)
    open(path, 'w').write(s)

base = sp.run(['git', '-C', T, 'show', '7bdb1bfd:unity/com.driftsys.dashscene/Runtime/Shaders/DashsceneInstance.hlsl'],
              capture_output=True, text=True, check=True).stdout
for name in ('_DsGradientStrip', '_DsAtlas'):
    old = f'TEXTURE2D({name});\n'
    assert base.count(old) == 1
    base = base.replace(old, f'#ifdef DS_ARM_FLOAT\nTEXTURE2D_FLOAT({name});\n#else\nTEXTURE2D({name});\n#endif\n')
open(P + 'Runtime/Shaders/DashsceneInstanceBase.hlsl', 'w').write(base)

INC = '            #include "Packages/com.driftsys.dashscene/Runtime/Shaders/DashsceneInstance.hlsl"\n'
KEY = '            #pragma multi_compile_local _ DASHSCENE_PROCEDURAL\n'
for shader in ('UnlitOverlay', 'Text'):
    sub(P + f'Runtime/Resources/Dashscene/{shader}.shader',
        (KEY, KEY + '            #pragma multi_compile_local DS_ARM_AFTER_FLOAT DS_ARM_BEFORE DS_ARM_FLOAT\n'),
        (INC, '#if defined(DS_ARM_BEFORE) || defined(DS_ARM_FLOAT)\n'
              + INC.replace('DashsceneInstance.hlsl', 'DashsceneInstanceBase.hlsl')
              + '#else\n' + INC + '#endif\n'))

sub(P + 'Runtime/Engine/BrgPainter.cs',
    ('''        private static void EnableProcedural(Material material)
        {
''', '''        // Scratch, #1504 Task 6: the arm every ordered material is drawn with.
        public static string ArmKeyword = "DS_ARM_AFTER_FLOAT";

        // The keywords read back from the materials of the runs the ordered pass draws.
        public string ArmReadback()
        {
            var seen = new HashSet<Material>();
            var words = new SortedSet<string>(StringComparer.Ordinal);
            foreach (var run in OrderedRuns)
            {
                if (!seen.Add(run.Material)) { continue; }
                var names = new List<string>();
                foreach (var k in run.Material.enabledKeywords) { names.Add(k.name); }
                names.Sort(StringComparer.Ordinal);
                words.Add($"{run.Material.shader.name}:{string.Join("+", names)}");
            }
            return $"{seen.Count} material(s), {OrderedRuns.Count} run(s) [{string.Join("] [", words)}]";
        }

        // The largest TextAtlas.PixelRange of the packed glyph runs, 0 with none.
        public float LargestPixelRange()
        {
            var largest = 0.0f;
            for (var i = 6; i < _packer.GlyphFloats; i += 8) { largest = Math.Max(largest, _packer.Glyphs[i]); }
            return largest;
        }

        private static void EnableProcedural(Material material)
        {
            if (!Declares(material, ArmKeyword, out var arm))
            {
                throw new DashscenePainterException($"{material.shader.name} does not declare {ArmKeyword}");
            }
            material.SetKeyword(arm, true);
'''))

sub(P + 'Samples~/Showcase/DashsceneCanvasBaseline.cs',
    ('''            _judgeDirectory = ArgumentAfter(args, "-judge");

''', '''            _judgeDirectory = ArgumentAfter(args, "-judge");

            // Scratch, #1504 Task 6. The painter needs an arm; the others take none.
            _arm = ArgumentAfter(args, "-arm") ?? "-";
            var known = Array.IndexOf(new[] { "before", "float", "after-float" }, _arm) >= 0;
            if (known != (_renderer == Renderer.Painter) || (!known && _arm != "-"))
            {
                Fail($"-arm '{_arm}' is not an arm of renderer {Name(_renderer)}: the painter "
                     + "takes before, float or after-float, and the others take none.");
                Application.Quit(1);
                return;
            }
            if (known) { BrgPainter.ArmKeyword = "DS_ARM_" + _arm.ToUpperInvariant().Replace('-', '_'); }

'''),
    ('''        private void Update()
        {
''', '''        private string _arm;

        private void SayArm()
        {
            Debug.Log($"[showcase] arm {_arm}, renderer {Name(_renderer)}, {_entryLabel} at "
                      + $"{Screen.width}x{Screen.height}, "
                      + (_painter == null
                          ? "no painter"
                          : "pixel range " + _painter.LargestPixelRange().ToString("R", CultureInfo.InvariantCulture)
                            + ", " + _painter.ArmReadback()));
        }

        private void Update()
        {
'''),
    ('''                Debug.Log($"[showcase] gpu time — {gpu.Line()}");
''', '''                Debug.Log($"[showcase] gpu time — {gpu.Line()}");
                SayArm();
'''),
    ('''                    _drawnEntries.Add(_index);
                    ReportDrew();
''', '''                    _drawnEntries.Add(_index);
                    ReportDrew();
                    SayArm();
'''))

sub(T + '/unity/demo/DemoBuild.cs',
    ('''        PlayerSettings.enableFrameTimingStats = true;
''', '''        PlayerSettings.enableFrameTimingStats = true;
        // Scratch, #1504 Task 6: a missing variant draws the error shader, not a near match.
        PlayerSettings.strictShaderVariantMatching = true;
        Debug.Log($"[demo-build] strict variant matching {PlayerSettings.strictShaderVariantMatching}");
        ArmDump();
'''),
    ('''    public static void Build()
    {
''', '''    // Scratch, #1504 Task 6: each arm's GLES text. Unity compiles both GLES stages
    // into the vertex program.
    private static void ArmDump()
    {
        System.IO.Directory.CreateDirectory("ArmDump");
        foreach (var file in new[] { "UnlitOverlay", "Text" })
        {
            var pass = ShaderUtil.GetShaderData(Resources.Load<Shader>("Dashscene/" + file)).GetSubshader(0).GetPass(0);
            foreach (var arm in new[] { "BEFORE", "FLOAT", "AFTER_FLOAT" })
            {
                foreach (var kind in new[] { "", "-DS_HAS_CLIPS", "-DS_HAS_STROKES", "-DS_HAS_CLIPS-DS_HAS_STROKES" })
                {
                    if (file == "Text" && kind.Contains("STROKES")) { continue; }
                    var words = ("DASHSCENE_PROCEDURAL-DS_ARM_" + arm + kind).Split('-');
                    var info = pass.CompileVariant(UnityEditor.Rendering.ShaderType.Vertex, words,
                        UnityEditor.Rendering.ShaderCompilerPlatform.GLES3x, BuildTarget.Android);
                    System.IO.File.WriteAllBytes($"ArmDump/{arm}+{file}-DASHSCENE_PROCEDURAL{kind}.glsl", info.ShaderData ?? new byte[0]);
                    Debug.Log($"[demo-build] arm dump {arm} {file}{kind}: success {info.Success}, {info.ShaderData?.Length} bytes");
                }
            }
        }
    }

    public static void Build()
    {
'''))
