// The unlit overlay class — `docs/decisions/unity-painter-uses-brg.md` D1's
// first, and the one the bulk of a UI takes.
//
// Alpha-blended, writing no depth and testing none, so a document draws over
// whatever the engine drew before it. Coverage IS the alpha here, which is what
// lets a rounded corner, a stroke and a clip edge all be anti-aliased; the two
// lit classes below it cannot express partial coverage that way and say so.
//
// **Drawn on the ordered pass since story #1448**, through the
// `DASHSCENE_PROCEDURAL` variant: one `DrawProcedural` per contiguous run of
// one shader program and one clip state, in document order, with no sorting key —
// `docs/design/unity-csharp-host.md`, "Two draw paths". The
// `DOTS_INSTANCING_ON` variant is still built and is the BatchRendererGroup
// path's.
//
// **On the ordered pass there is a program for each kind of paint, beside the
// general one that draws them all** (story #1504). `DS_ONLY_SOLID` or
// `DS_ONLY_STROKE` selects the program that holds the code of that kind and of no
// other. `DS_ONLY_SQUARE` selects a second one for solids, for those whose four
// corner radii are 0. `DS_ONLY_LINEAR`, `DS_ONLY_RADIAL`, `DS_ONLY_ANGULAR` and
// `DS_ONLY_DIAMOND` each select the program for one type of gradient. The clip
// keywords below give each of the eight its clip states. `BrgPainter` has
// twenty-three materials over this shader: three for each of these seven programs,
// without clip code, with the code for one clip box and with the loop, and two for
// the general program, without clip code and with the loop. A run draws with the one
// for its kind, for its corners if it is of solids, for its type if it is of
// gradients, and for its clip state. The general program draws a kind or a gradient
// type that it does not know, and every node but the glyphs of a frame that
// `DrawRouting.CutRuns` cuts by material key alone: one whose programs and clip
// states add too many runs, or whose edge width is below
// `DrawRouting.LeastEdgeWidth`. In such a frame neither the program nor the clip
// state ends a run. Before that, `CutRuns` gives the square solids of a frame with
// too many runs to `DS_ONLY_SOLID`.
Shader "Dashscene/UnlitOverlay"
{
    Properties
    {
        // Declared so a tool can enumerate the per-instance surface, and so
        // `unity/package-gate` can hold this shader and the C# packer to one
        // list of names. The values are never read from here: every one of
        // them is overridden per instance — from the `_DsInstances` row under
        // `DASHSCENE_PROCEDURAL`, the variant the ordered pass draws, and from
        // the BatchRendererGroup buffer under `DOTS_INSTANCING_ON`.
        _DsQuad("Node box (x, y, w, h)", Vector) = (0, 0, 0, 0)
        _DsCorners("Corner radii (tl, tr, br, bl)", Vector) = (0, 0, 0, 0)
        _DsShade("Opacity, outset, rotation", Vector) = (1, 0, 0, 0)
        _DsPivot("Rotation pivot", Vector) = (0, 0, 0, 0)
        _DsPaint("Kind, row, clip offset, clip count", Vector) = (0, 0, 0, 0)

        // Per material, not per instance, and declared here because a
        // `UnityPerMaterial` member the property section does not declare
        // makes the pass SRP-Batcher-incompatible — which a
        // BatchRendererGroup draw refuses outright.
        // `Runtime/Shaders/DashsceneInstance.hlsl` carries the rule, the run
        // that measured it, and why no default here can be an obvious absence.
        // The painter writes the value with `Material.SetVector` every frame.
        _DsGlobals("Edge width, solid base, gradient base, strip rows", Vector) = (1, 0, 0, 1)

        // The baked gradient strip, per material like the atlas and for
        // the same reason: a texture cannot be a `UnityPerMaterial`
        // member, so it is bound with `Material.SetTexture` and declared
        // here. The painter writes it on every frame whose binding went
        // stale; the default is never read.
        _DsGradientStrip("Baked gradient strip (linear)", 2D) = "black" {}

        // Declared by a class that never reads it, for the reason above:
        // every `UnityPerMaterial` member is declared by every shader.
        _DsCutoff("Coverage below which a fragment is discarded", Range(0, 1)) = 0.5
    }

    SubShader
    {
        Tags
        {
            "RenderType" = "Transparent"
            "Queue" = "Transparent"
            "RenderPipeline" = "UniversalPipeline"
            // Declared as well as pragma'd. Unity reads this tag to decide
            // whether a SubShader is usable at all on the running device, and
            // a BatchRendererGroup needs 4.5 — a pass whose pragma says so on
            // a SubShader that does not declare it is selected and then fails.
            "ShaderModel" = "4.5"
        }

        Pass
        {
            Name "DashsceneUnlitOverlay"
            Tags { "LightMode" = "UniversalForward" }

            Blend SrcAlpha OneMinusSrcAlpha
            ZWrite Off
            ZTest Always
            Cull Off

            HLSLPROGRAM
            // R-E11. 4.5 is Unity's spelling of Shader Model 5.0, which is what
            // `BatchRendererGroup` needs and what GLES 3.1 and above satisfy.
            #pragma target 4.5
            // R-E12. Unity refuses a BRG pass without the variant, naming it.
            #pragma multi_compile _ DOTS_INSTANCING_ON
            // Story #1449. LOCAL, so it takes no slot in Unity's
            // process-wide keyword budget: nothing here varies per
            // anything but a material. Story #1504: the clip code of a
            // run, on ONE line because the names exclude each other. The
            // empty choice has none, DS_ONE_CLIP_BOX has the code for
            // exactly one clip box, which the vertex stage reads, and
            // DS_HAS_CLIPS has the loop in `DsClipCoverage`.
            // `DrawRouting.ClipStateOf` says which an instance needs. The
            // general program has no material with DS_ONE_CLIP_BOX, and
            // `DrawRouting.RunClipOf` says why; the shading compiles the
            // loop in that program. That keyword has an effect with
            // DASHSCENE_PROCEDURAL alone.
            #pragma multi_compile_local _ DS_ONE_CLIP_BOX DS_HAS_CLIPS
            // Story #1449, and NOT on Text.shader: the text arm returns
            // before the stroke branch, so the keyword would remove no
            // code there and R-E6's `KeepAll` would compile both halves
            // of it anyway.
            #pragma multi_compile_local _ DS_HAS_STROKES
            // Story #1448. The variant the ordered pass draws with
            // `DrawProcedural`: no mesh, the corner from the vertex id, the
            // instance row from `_DsInstances`. LOCAL, like `DS_HAS_CLIPS`
            // above, so it takes no slot in the process-wide keyword budget.
            // `DashsceneInstance.hlsl` lets it win over DOTS_INSTANCING_ON
            // when both are set, a combination compiled and never drawn.
            #pragma multi_compile_local _ DASHSCENE_PROCEDURAL
            // Story #1504. One program for solids and a second one for those with
            // square corners, one per type of gradient, and one for strokes, on
            // ONE line because the names exclude each other. The empty choice is
            // the general program. They have an effect with DASHSCENE_PROCEDURAL
            // alone; without it each compiles to the same code as the empty
            // choice. DS_HAS_STROKES changes nothing in these seven programs, and
            // `BrgPainter` never sets the two together.
            #pragma multi_compile_local _ DS_ONLY_SOLID DS_ONLY_SQUARE DS_ONLY_LINEAR DS_ONLY_RADIAL DS_ONLY_ANGULAR DS_ONLY_DIAMOND DS_ONLY_STROKE
            #pragma vertex DsVertexStage
            #pragma fragment DsFragmentStage

            #define DASHSCENE_CLASS_UNLIT_OVERLAY
            #include "Packages/com.driftsys.dashscene/Runtime/Shaders/DashsceneInstance.hlsl"

            DsVaryings DsVertexStage(DsAttributes input)
            {
                return DsVertex(input);
            }

            float4 DsFragmentStage(DsVaryings input) : SV_Target
            {
                float4 shaded = DsShade(input);
                // Straight alpha, not premultiplied: the blend state above is
                // `SrcAlpha OneMinusSrcAlpha`, and
                // `docs/decisions/blur-blends-in-srgb-encoded-space.md` makes
                // the space a term of boundary B rather than a painter's
                // choice.
                //
                // **The lean painter differs here, in the destination alpha
                // only.** It uses `PREMULTIPLIED_ALPHA_BLENDING` and
                // premultiplies in the shader, so the two agree on every colour
                // channel and disagree on what accumulates in the target's
                // alpha — `src.a` there against `src.a * src.a` here.
                // Irrelevant against an opaque backbuffer, and not irrelevant
                // the moment a host draws the document into a render texture
                // whose alpha it then consumes.
                return shaded;
            }
            ENDHLSL
        }
    }

    Fallback Off
}
