// Scratch, task 4 of #1504: compiles all 64 keyword sets of UnlitOverlay, and
// compares each set that has no DASHSCENE_PROCEDURAL with the same set without
// its DS_ONLY_* keyword.
using System;
using System.Collections.Generic;
using System.Linq;
using UnityEditor;
using UnityEditor.Rendering;
using UnityEngine;
public static class CheckCombos
{
    public static void Run()
    {
        var pass = ShaderUtil.GetShaderData(AssetDatabase.LoadAssetAtPath<Shader>(
            "Packages/com.driftsys.dashscene/Runtime/Resources/Dashscene/UnlitOverlay.shader")).GetSubshader(0).GetPass(0);
        int compiled = 0, failed = 0, same = 0, differ = 0, empty = 0;
        foreach (var (platform, target) in new[] {
            (ShaderCompilerPlatform.GLES3x, BuildTarget.Android),
            (ShaderCompilerPlatform.Vulkan, BuildTarget.Android),
            (ShaderCompilerPlatform.Metal, BuildTarget.StandaloneOSX) })
        foreach (var stage in new[] { UnityEditor.Rendering.ShaderType.Vertex, UnityEditor.Rendering.ShaderType.Fragment })
        for (var bits = 0; bits < 16; bits++)
        {
            var set = new[] { "DOTS_INSTANCING_ON", "DS_HAS_CLIPS", "DS_HAS_STROKES", "DASHSCENE_PROCEDURAL" }
                .Where((_, i) => (bits >> i & 1) != 0).ToArray();
            byte[] general = null;
            foreach (var only in new[] { null, "DS_ONLY_SOLID", "DS_ONLY_GRADIENT", "DS_ONLY_STROKE" })
            {
                var info = pass.CompileVariant(stage, only == null ? set : set.Append(only).ToArray(), platform, target);
                var bytes = info.ShaderData ?? new byte[0];
                var name = $"{platform}/{stage} [{string.Join(" ", set)}] {only}";
                if (info.Success) { compiled++; } else { failed++; Debug.Log($"[combo] FAILED {name}"); }
                if (bytes.Length == 0) { empty++; }
                if (only == null) { general = bytes; }
                else if ((bits & 8) == 0 && bytes.Length > 0)
                {
                    if (bytes.SequenceEqual(general)) { same++; } else { differ++; Debug.Log($"[combo] DIFFERS {name}"); }
                }
            }
        }
        foreach (var draw in new[] { new[] { "DASHSCENE_PROCEDURAL" }, new[] { "DASHSCENE_PROCEDURAL", "DS_HAS_CLIPS" } })
        foreach (var only in new[] { "DS_ONLY_SOLID", "DS_ONLY_GRADIENT", "DS_ONLY_STROKE" })
        {
            byte[] Gles(params string[] more) => pass.CompileVariant(UnityEditor.Rendering.ShaderType.Vertex,
                draw.Append(only).Concat(more).ToArray(), ShaderCompilerPlatform.GLES3x, BuildTarget.Android).ShaderData;
            var plain = Gles();
            Debug.Log($"[combo] {string.Join(" ", draw)} {only}: DS_HAS_STROKES changes the GLES text: {!plain.SequenceEqual(Gles("DS_HAS_STROKES"))}, {plain.Length} bytes");
        }
        Debug.Log($"[combo] compiled {compiled} failed {failed} empty {empty}; without DASHSCENE_PROCEDURAL: same {same} differ {differ}");
        EditorApplication.Exit(0);
    }
}
