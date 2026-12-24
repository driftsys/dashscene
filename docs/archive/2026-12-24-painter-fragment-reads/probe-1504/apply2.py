# p1504 scratch, second build: variants E, D, H on top of apply.py.
import sys
W=sys.argv[1]
def sub(path, pairs):
    p=W+'/'+path; s=open(p).read()
    for old,new in pairs:
        assert s.count(old)==1,(path,s.count(old),old[:70])
        s=s.replace(old,new)
    open(p,'w').write(s)
PK='unity/com.driftsys.dashscene/'
sub(PK+'Runtime/Shaders/DashsceneInstance.hlsl',[
('#if defined(DASHSCENE_PROCEDURAL) && (defined(DS_PROBE_C) || defined(DS_PROBE_F))\n',
'''// E is C with only the plain path compiled. D and H are "lean" on the overlay
// class and C on the text class: every term affine in position, the radius clamp
// and the gradient basis are computed per vertex. H also passes clip box 0 flat.
#if defined(DASHSCENE_PROCEDURAL) && defined(DASHSCENE_CLASS_UNLIT_OVERLAY) && (defined(DS_PROBE_D) || defined(DS_PROBE_H))
#define DS_PROBE_LEAN 1
#else
#define DS_PROBE_LEAN 0
#endif
#if defined(DASHSCENE_PROCEDURAL) && (defined(DS_PROBE_C) || defined(DS_PROBE_F) || defined(DS_PROBE_E) || defined(DS_PROBE_D) || defined(DS_PROBE_H))
'''),
('''#if DS_PROBE_FLAT
    nointerpolation float4 fQuad ''','''#if DS_PROBE_LEAN
    float4 lCentredGradient : TEXCOORD2;              // p - centre, gradient_local(p)
    nointerpolation float4 lHalfOpacity : TEXCOORD3;  // half size, opacity, 1/aa
    nointerpolation float4 lRadii       : TEXCOORD4;  // already clamped
    nointerpolation float4 lColour      : TEXCOORD5;  // or (gradient kind, v, 0, 0)
    nointerpolation float2 lStroke      : TEXCOORD6;
    nointerpolation uint4  lPaint       : TEXCOORD7;
#if defined(DS_PROBE_H) && DS_HAS_CLIPS
    nointerpolation float4 lClipBox     : TEXCOORD8;  // centre, half size
    nointerpolation float4 lClipRadii   : TEXCOORD9;  // already clamped
#endif
#elif DS_PROBE_FLAT
    nointerpolation float4 fQuad '''),
('''#if DS_PROBE_FLAT
    output.fQuad = _DsQuad;''','''#if DS_PROBE_LEAN
#elif DS_PROBE_FLAT
    output.fQuad = _DsQuad;'''),
('''    output.placed = placed;
''','''    output.placed = placed;
#if DS_PROBE_LEAN
    DsLoadRows();
    float2 lHalf = quad.zw * 0.5;
    output.lHalfOpacity = float4(lHalf, shade.x, 1.0 / _DsGlobals.x);
    output.lRadii = clamp_radii(lHalf, _DsCorners);
    output.lPaint = _DsPaint;
    output.lColour = ds_Row0;
    output.lStroke = ds_Row1.xy;
    float2 lGradient = 0.0;
    if (_DsPaint.x == DS_KIND_FILL_GRADIENT)
    {
        lGradient = gradient_local(local, quad.xy + ds_Row0.xy * quad.zw,
            quad.xy + ds_Row0.zw * quad.zw, quad.xy + ds_Row1.xy * quad.zw);
        output.lColour = float4(ds_Row1.z, ((float)_DsPaint.y + 0.5) / _DsGlobals.w, 0.0, 0.0);
    }
    output.lCentredGradient = float4(local - (quad.xy + lHalf), lGradient);
#if defined(DS_PROBE_H) && DS_HAS_CLIPS
    if (_DsPaint.w != 0u)
    {
        float4 lBox = _DsClipBoxes[_DsPaint.z * DS_CLIP_WORDS];
        output.lClipBox = float4(lBox.xy + lBox.zw * 0.5, lBox.zw * 0.5);
        output.lClipRadii = clamp_radii(lBox.zw * 0.5, _DsClipBoxes[_DsPaint.z * DS_CLIP_WORDS + 1u]);
    }
#endif
#endif
'''),
('''float4 DsShade(DsVaryings input)
{
''','''#if DS_PROBE_LEAN
// `rounded_box_sdf` without the radius clamp, which the vertex stage did.
float DsLeanBox(float2 p, float2 halfSize, float4 radii)
{
    float2 side = p.x < 0.0 ? radii.xw : radii.yz;
    float r = p.y < 0.0 ? side.x : side.y;
    float2 q = abs(p) - halfSize + r;
    return min(max(q.x, q.y), 0.0) + length(max(q, 0.0)) - r;
}

float4 DsShadeLean(DsVaryings input)
{
    float invAa = input.lHalfOpacity.w;
    float d = DsLeanBox(input.lCentredGradient.xy, input.lHalfOpacity.xy, input.lRadii);
    float4 colour = input.lColour;
    float shape = saturate(0.5 - d * invAa);
#if DS_HAS_STROKES
    if (input.lPaint.x == DS_KIND_STROKE)
    {
        shape = stroke_coverage(d, input.lStroke.x, input.lStroke.y, _DsGlobals.x);
    }
#endif
    if (input.lPaint.x == DS_KIND_FILL_GRADIENT)
    {
        float2 g = input.lCentredGradient.zw;
        uint kind = (uint)input.lColour.x;
        float t = saturate(g.x);
        if (kind != DS_GRADIENT_LINEAR)
        {
            t = kind == DS_GRADIENT_RADIAL ? saturate(length(g))
                : kind == DS_GRADIENT_DIAMOND ? saturate(abs(g.x) + abs(g.y))
                : dot(g, g) <= 0.0 ? 0.0 : frac(atan2(g.y, g.x) / 6.2831855 + 1.0);
        }
        colour = SAMPLE_TEXTURE2D_LOD(_DsGradientStrip, sampler_DsGradientStrip, float2(t, input.lColour.y), 0);
    }
    float clip = 1.0;
#if DS_HAS_CLIPS
#if defined(DS_PROBE_H)
    if (input.lPaint.w != 0u)
    {
        clip = saturate(0.5 - DsLeanBox(input.placed - input.lClipBox.xy, input.lClipBox.zw, input.lClipRadii) * invAa);
        if (input.lPaint.w > 1u)
        {
            clip = min(clip, DsClipCoverage(input.lPaint.z + 1u, input.lPaint.w - 1u, input.placed));
        }
    }
#else
    clip = DsClipCoverage(input.lPaint.z, input.lPaint.w, input.placed);
#endif
#endif
    return float4(colour.rgb, colour.a * (shape * clip * input.lHalfOpacity.z));
}
#endif

float4 DsShade(DsVaryings input)
{
#if DS_PROBE_LEAN
    return DsShadeLean(input);
#else
'''),
('''    // R: the solid path's reads''','''#if defined(DS_PROBE_E)
    float2 onlyHalf = _DsQuad.zw * 0.5;
    float onlyD = rounded_box_sdf(input.local - (_DsQuad.xy + onlyHalf), onlyHalf, float4(0.0, 0.0, 0.0, 0.0));
    return float4(ds_Row0.rgb, ds_Row0.a * (coverage(onlyD, _DsGlobals.x) * _DsShade.x));
#endif

    // R: the solid path's reads'''),
('''    return float4(colour.rgb, colour.a * cover);
}

#endif // DASH''','''    return float4(colour.rgb, colour.a * cover);
#endif
}

#endif // DASH'''),
])
# F outside the procedural variant read a row that is not declared there.
sub(PK+'Runtime/Shaders/DashsceneInstance.hlsl',[('#elif defined(DS_PROBE_F)\n','#elif defined(DS_PROBE_F) && DS_PROBE_ROWS\n'),('#if defined(DS_PROBE_E)\n    float2 only','#if defined(DS_PROBE_E) && DS_PROBE_ROWS\n    float2 only')])
for f in ('UnlitOverlay','Text'):
    sub(PK+f'Runtime/Resources/Dashscene/{f}.shader',[('DS_PROBE_R DS_PROBE_F\n','DS_PROBE_R DS_PROBE_F DS_PROBE_E DS_PROBE_D DS_PROBE_H\n')])
sub(PK+'Samples~/Showcase/DashsceneCanvasBaseline.cs',[('"r", "f", "canvas"','"r", "f", "e", "d", "h", "canvas"')])
sub('unity/demo/DemoBuild.cs',[('"K", "R", "F" })','"K", "R", "F", "E", "D", "H" })')])
