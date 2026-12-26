// Scratch, step 1 of #1504: writes the GLES text of every shader and keyword set.
using System;
using System.Collections.Generic;
using System.IO;
using System.Linq;
using UnityEditor;
using UnityEngine;
public static class DumpGles
{
    public static void Run()
    {
        var outDir = Environment.GetEnvironmentVariable("DS_DUMP");
        Directory.CreateDirectory(outDir);
        var kinds = new[] { new string[0], new[] { "DS_HAS_CLIPS" }, new[] { "DS_HAS_STROKES" }, new[] { "DS_HAS_CLIPS", "DS_HAS_STROKES" } };
        foreach (var path in Directory.GetFiles("Packages/com.driftsys.dashscene/Runtime", "*.shader", SearchOption.AllDirectories))
        {
            var name = Path.GetFileNameWithoutExtension(path);
            var pass = ShaderUtil.GetShaderData(AssetDatabase.LoadAssetAtPath<Shader>(path)).GetSubshader(0).GetPass(0);
            foreach (var draw in new[] { "DASHSCENE_PROCEDURAL", "DOTS_INSTANCING_ON" })
            {
                if (draw == "DASHSCENE_PROCEDURAL" && name.StartsWith("Lit")) { continue; }
                // Tasks 4 and 6b: the overlay's program for one kind, and the glyph's, in the three clip states.
                var ordered = name == "UnlitOverlay" && draw == "DASHSCENE_PROCEDURAL";
                var only = new[] { "DS_ONLY_SOLID", "DS_ONLY_SQUARE", "DS_ONLY_LINEAR", "DS_ONLY_RADIAL", "DS_ONLY_ANGULAR", "DS_ONLY_DIAMOND", "DS_ONLY_STROKE" }
                    .SelectMany(k => new[] { new[] { k }, new[] { "DS_HAS_CLIPS", k }, new[] { "DS_ONE_CLIP_BOX", k } });
                if (name == "Text" && draw == "DASHSCENE_PROCEDURAL") { only = new[] { new[] { "DS_ONE_CLIP_BOX" } }; ordered = true; }
                foreach (var kind in ordered ? kinds.Concat(only) : kinds)
                {
                    if (name == "Text" && kind.Contains("DS_HAS_STROKES")) { continue; }
                    var info = pass.CompileVariant(UnityEditor.Rendering.ShaderType.Vertex,
                        new[] { draw }.Concat(kind).ToArray(),
                        UnityEditor.Rendering.ShaderCompilerPlatform.GLES3x, BuildTarget.Android);
                    var file = $"{name}-{draw}{string.Concat(kind.Select(k => "-" + k))}.glsl";
                    File.WriteAllBytes(Path.Combine(outDir, file), info.ShaderData ?? new byte[0]);
                    Debug.Log($"[dump] {file} {info.Success} {info.ShaderData?.Length}");
                }
            }
        }
        EditorApplication.Exit(0);
    }
}
