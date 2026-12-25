#ifdef VERTEX
#version 310 es

#define HLSLCC_ENABLE_UNIFORM_BUFFERS 1
#if HLSLCC_ENABLE_UNIFORM_BUFFERS
#define UNITY_UNIFORM
#else
#define UNITY_UNIFORM uniform
#endif
#define UNITY_SUPPORTS_UNIFORM_LOCATION 1
#if UNITY_SUPPORTS_UNIFORM_LOCATION
#define UNITY_LOCATION(x) layout(location = x)
#define UNITY_BINDING(x) layout(binding = x, std140)
#else
#define UNITY_LOCATION(x)
#define UNITY_BINDING(x) layout(std140)
#endif
uniform 	vec4 hlslcc_mtx4x4unity_MatrixVP[4];
uniform 	int _DsFirstInstance;
UNITY_BINDING(1) uniform UnityPerDraw {
	vec4                hlslcc_mtx4x4unity_ObjectToWorld[4];
	vec4 Xhlslcc_UnusedXhlslcc_mtx4x4unity_WorldToObject[4];
	vec4 Xhlslcc_UnusedXunity_LODFade;
	mediump vec4 Xhlslcc_UnusedXunity_WorldTransformParams;
	vec4 Xhlslcc_UnusedXunity_RenderingLayer;
	mediump vec4 Xhlslcc_UnusedXunity_LightData;
	mediump vec4 Xhlslcc_UnusedXunity_LightIndices[2];
	vec4 Xhlslcc_UnusedXunity_ProbesOcclusion;
	mediump vec4 Xhlslcc_UnusedXunity_SpecCube0_HDR;
	mediump vec4 Xhlslcc_UnusedXunity_SpecCube1_HDR;
	vec4 Xhlslcc_UnusedXunity_SpecCube0_BoxMax;
	vec4 Xhlslcc_UnusedXunity_SpecCube0_BoxMin;
	vec4 Xhlslcc_UnusedXunity_SpecCube0_ProbePosition;
	vec4 Xhlslcc_UnusedXunity_SpecCube0_Rotation;
	vec4 Xhlslcc_UnusedXunity_SpecCube1_BoxMax;
	vec4 Xhlslcc_UnusedXunity_SpecCube1_BoxMin;
	vec4 Xhlslcc_UnusedXunity_SpecCube1_ProbePosition;
	vec4 Xhlslcc_UnusedXunity_SpecCube1_Rotation;
	vec4 Xhlslcc_UnusedXunity_LightmapST;
	vec4 Xhlslcc_UnusedXunity_DynamicLightmapST;
	mediump vec4 Xhlslcc_UnusedXunity_SHAr;
	mediump vec4 Xhlslcc_UnusedXunity_SHAg;
	mediump vec4 Xhlslcc_UnusedXunity_SHAb;
	mediump vec4 Xhlslcc_UnusedXunity_SHBr;
	mediump vec4 Xhlslcc_UnusedXunity_SHBg;
	mediump vec4 Xhlslcc_UnusedXunity_SHBb;
	mediump vec4 Xhlslcc_UnusedXunity_SHC;
	vec4 Xhlslcc_UnusedXunity_RendererBounds_Min;
	vec4 Xhlslcc_UnusedXunity_RendererBounds_Max;
	vec4 Xhlslcc_UnusedXhlslcc_mtx4x4unity_MatrixPreviousM[4];
	vec4 Xhlslcc_UnusedXhlslcc_mtx4x4unity_MatrixPreviousMI[4];
	vec4 Xhlslcc_UnusedXunity_MotionVectorsParams;
	vec4 Xhlslcc_UnusedXunity_SpriteColor;
	vec4 Xhlslcc_UnusedXunity_SpriteProps;
};
UNITY_BINDING(0) uniform UnityPerMaterial {
	vec4 Xhlslcc_UnusedX_DsQuad;
	vec4 Xhlslcc_UnusedX_DsCorners;
	vec4 Xhlslcc_UnusedX_DsShade;
	vec4 Xhlslcc_UnusedX_DsPivot;
	uvec4 Xhlslcc_UnusedX_DsPaint;
	vec4                _DsGlobals;
	float Xhlslcc_UnusedX_DsCutoff;
};
 struct _DsExtents_type {
	uint[4] value;
};

layout(std430, binding = 1) readonly buffer _DsExtents {
	_DsExtents_type _DsExtents_buf[];
};
 struct _DsGlyphs_type {
	uint[4] value;
};

layout(std430, binding = 2) readonly buffer _DsGlyphs {
	_DsGlyphs_type _DsGlyphs_buf[];
};
 struct _DsInstances_type {
	uint[20] value;
};

layout(std430, binding = 3) readonly buffer _DsInstances {
	_DsInstances_type _DsInstances_buf[];
};
layout(location = 0) out highp vec4 vs_TEXCOORD0;
layout(location = 6) out highp vec4 vs_TEXCOORD1;
layout(location = 1) flat out highp vec4 vs_TEXCOORD2;
layout(location = 2) flat out highp vec4 vs_TEXCOORD3;
layout(location = 3) flat out highp vec2 vs_TEXCOORD4;
layout(location = 4) flat out highp uvec4 vs_TEXCOORD5;
layout(location = 5) out highp vec2 vs_TEXCOORD6;
vec4 u_xlat0;
ivec2 u_xlati0;
uvec4 u_xlatu0;
bool u_xlatb0;
vec4 u_xlat1;
vec4 u_xlat2;
vec4 u_xlat3;
vec4 u_xlat4;
ivec4 u_xlati4;
vec4 u_xlat5;
uint u_xlatu6;
bvec2 u_xlatb6;
vec3 u_xlat7;
int u_xlati7;
int u_xlati12;
uint u_xlatu12;
bool u_xlatb12;
vec2 u_xlat14;
float u_xlat18;
uint u_xlatu18;
int u_xlati19;
uint u_xlatu19;
void main()
{
    {
        uint rem = uint(gl_VertexID) % 6u;
        u_xlatu0.x = rem;
    }
    u_xlatb6.x = int(u_xlatu0.x)==3;
    u_xlatu12 = u_xlatu0.x + 4294967294u;
    u_xlatu6 = (u_xlatb6.x) ? 0u : u_xlatu12;
    u_xlatb12 = u_xlatu0.x<3u;
    u_xlatu0.x = (u_xlatb12) ? u_xlatu0.x : u_xlatu6;
    u_xlatb6.xy = equal(ivec4(u_xlatu0.xxxx), ivec4(1, 2, 0, 0)).xy;
    u_xlati0.x = int((u_xlatu0.x>=2u) ? 0xFFFFFFFFu : uint(0));
    u_xlati0.y = int((uint(u_xlatb6.y) * 0xffffffffu) | (uint(u_xlatb6.x) * 0xffffffffu));
    u_xlati12 = gl_InstanceID + _DsFirstInstance;
    u_xlat1 = vec4(uintBitsToFloat(_DsInstances_buf[u_xlati12].value[(32 >> 2) + 0]), uintBitsToFloat(_DsInstances_buf[u_xlati12].value[(32 >> 2) + 1]), uintBitsToFloat(_DsInstances_buf[u_xlati12].value[(32 >> 2) + 2]), uintBitsToFloat(_DsInstances_buf[u_xlati12].value[(32 >> 2) + 3]));
    u_xlatu18 = uint(u_xlat1.w);
    u_xlatu19 = u_xlatu18 >> (4u & uint(0x1F));
    u_xlati19 = int(u_xlatu19) + int(0xFFFFFFFFu);
    u_xlat2 = vec4(uintBitsToFloat(_DsExtents_buf[u_xlati19].value[(0 >> 2) + 0]), uintBitsToFloat(_DsExtents_buf[u_xlati19].value[(0 >> 2) + 1]), uintBitsToFloat(_DsExtents_buf[u_xlati19].value[(0 >> 2) + 2]), uintBitsToFloat(_DsExtents_buf[u_xlati19].value[(0 >> 2) + 3]));
    u_xlat7.x = u_xlat1.y + _DsGlobals.x;
    u_xlat3.xy = (-u_xlat7.xx) + u_xlat2.xy;
    u_xlati4 = ivec4(uvec4(u_xlatu18) & uvec4(1u, 2u, 4u, 8u));
    {
        vec4 hlslcc_movcTemp = u_xlat3;
        hlslcc_movcTemp.x = (u_xlati4.x != 0) ? u_xlat3.x : u_xlat2.x;
        hlslcc_movcTemp.y = (u_xlati4.y != 0) ? u_xlat3.y : u_xlat2.y;
        u_xlat3 = hlslcc_movcTemp;
    }
    u_xlat2.xy = u_xlat7.xx + u_xlat2.zw;
    u_xlat3.z = (u_xlati4.z != 0) ? u_xlat2.x : u_xlat2.z;
    u_xlat3.w = (u_xlati4.w != 0) ? u_xlat2.y : u_xlat2.w;
    u_xlat2 = vec4(uintBitsToFloat(_DsInstances_buf[u_xlati12].value[(0 >> 2) + 0]), uintBitsToFloat(_DsInstances_buf[u_xlati12].value[(0 >> 2) + 1]), uintBitsToFloat(_DsInstances_buf[u_xlati12].value[(0 >> 2) + 2]), uintBitsToFloat(_DsInstances_buf[u_xlati12].value[(0 >> 2) + 3]));
    u_xlat4.xy = u_xlat2.zw + u_xlat2.xy;
    u_xlat4.zw = u_xlat7.xx + u_xlat4.xy;
    u_xlat4.xy = (-u_xlat7.xx) + u_xlat2.xy;
    u_xlat3 = (uint(u_xlatu18) != uint(0)) ? u_xlat3 : u_xlat4;
    u_xlat4.x = (u_xlati0.y != 0) ? u_xlat3.z : u_xlat3.x;
    u_xlat4.y = (u_xlati0.x != 0) ? u_xlat3.w : u_xlat3.y;
    u_xlat0.xy = vec2(uintBitsToFloat(_DsInstances_buf[u_xlati12].value[(48 >> 2) + 0]), uintBitsToFloat(_DsInstances_buf[u_xlati12].value[(48 >> 2) + 1]));
    u_xlat7.xz = (-u_xlat0.yx) + u_xlat4.yx;
    u_xlat2.xy = (-u_xlat2.xy) + u_xlat4.xy;
    u_xlat2.xy = u_xlat2.xy / u_xlat2.zw;
    u_xlat3.x = sin(u_xlat1.z);
    u_xlat4.x = cos(u_xlat1.z);
    u_xlat14.xy = u_xlat7.xz * u_xlat3.xx;
    u_xlat3.x = u_xlat7.z * u_xlat4.x + (-u_xlat14.x);
    u_xlat3.y = u_xlat7.x * u_xlat4.x + u_xlat14.y;
    u_xlat0.xy = u_xlat0.xy + u_xlat3.xy;
    u_xlat3 = u_xlat0.yyyy * hlslcc_mtx4x4unity_ObjectToWorld[1];
    u_xlat3 = hlslcc_mtx4x4unity_ObjectToWorld[0] * u_xlat0.xxxx + u_xlat3;
    vs_TEXCOORD6.xy = u_xlat0.xy;
    u_xlat3 = u_xlat3 + hlslcc_mtx4x4unity_ObjectToWorld[3];
    u_xlat4 = u_xlat3.yyyy * hlslcc_mtx4x4unity_MatrixVP[1];
    u_xlat4 = hlslcc_mtx4x4unity_MatrixVP[0] * u_xlat3.xxxx + u_xlat4;
    u_xlat4 = hlslcc_mtx4x4unity_MatrixVP[2] * u_xlat3.zzzz + u_xlat4;
    gl_Position = hlslcc_mtx4x4unity_MatrixVP[3] * u_xlat3.wwww + u_xlat4;
    u_xlat3 = vec4(uintBitsToFloat(_DsInstances_buf[u_xlati12].value[(16 >> 2) + 0]), uintBitsToFloat(_DsInstances_buf[u_xlati12].value[(16 >> 2) + 1]), uintBitsToFloat(_DsInstances_buf[u_xlati12].value[(16 >> 2) + 2]), uintBitsToFloat(_DsInstances_buf[u_xlati12].value[(16 >> 2) + 3]));
    u_xlatu0 = uvec4(_DsInstances_buf[u_xlati12].value[(64 >> 2) + 0], _DsInstances_buf[u_xlati12].value[(64 >> 2) + 1], _DsInstances_buf[u_xlati12].value[(64 >> 2) + 2], _DsInstances_buf[u_xlati12].value[(64 >> 2) + 3]);
    u_xlati7 = int(bitfieldInsert(1, int(u_xlatu0.y), 1 & int(0x1F), 31));
    u_xlat4 = vec4(uintBitsToFloat(_DsGlyphs_buf[u_xlati7].value[(0 >> 2) + 0]), uintBitsToFloat(_DsGlyphs_buf[u_xlati7].value[(0 >> 2) + 1]), uintBitsToFloat(_DsGlyphs_buf[u_xlati7].value[(0 >> 2) + 2]), uintBitsToFloat(_DsGlyphs_buf[u_xlati7].value[(0 >> 2) + 3]));
    u_xlat5 = u_xlat3 * u_xlat4.xyxy;
    u_xlat7.x = u_xlat2.x * u_xlat5.z;
    vs_TEXCOORD0.x = u_xlat3.x * u_xlat4.x + u_xlat7.x;
    u_xlat7.xyz = u_xlat5.wzw + u_xlat5.yxy;
    vs_TEXCOORD0.y = (-u_xlat2.y) * u_xlat5.w + u_xlat7.x;
    u_xlat7.xy = (-u_xlat4.xy) * vec2(0.5, 0.5) + u_xlat7.yz;
    vs_TEXCOORD0.zw = vec2(0.0, 0.0);
    vs_TEXCOORD1 = vec4(0.0, 0.0, 0.0, 0.0);
    u_xlat2.xy = u_xlat4.xy * vec2(0.5, 0.5);
    u_xlat2.xy = u_xlat3.xy * u_xlat4.xy + u_xlat2.xy;
    vs_TEXCOORD2.xy = min(u_xlat7.xy, u_xlat2.xy);
    vs_TEXCOORD2.zw = max(u_xlat7.xy, u_xlat2.xy);
    u_xlati7 = int(u_xlatu0.y) << (1 & int(0x1F));
    vs_TEXCOORD5 = u_xlatu0;
    u_xlat0 = vec4(uintBitsToFloat(_DsGlyphs_buf[u_xlati7].value[(0 >> 2) + 0]), uintBitsToFloat(_DsGlyphs_buf[u_xlati7].value[(0 >> 2) + 1]), uintBitsToFloat(_DsGlyphs_buf[u_xlati7].value[(0 >> 2) + 2]), uintBitsToFloat(_DsGlyphs_buf[u_xlati7].value[(0 >> 2) + 3]));
    u_xlat18 = u_xlat1.x * u_xlat0.w;
    vs_TEXCOORD3.xyz = u_xlat0.xyz;
    u_xlatb0 = u_xlat4.w==0.0;
    vs_TEXCOORD4.x = u_xlat4.z;
    vs_TEXCOORD3.w = (u_xlatb0) ? 0.0 : u_xlat18;
    vs_TEXCOORD4.y = 0.0;
    return;
}

#endif
#ifdef FRAGMENT
#version 310 es
#ifdef GL_EXT_shader_texture_lod
#extension GL_EXT_shader_texture_lod : enable
#endif

precision highp float;
precision highp int;
#define HLSLCC_ENABLE_UNIFORM_BUFFERS 1
#if HLSLCC_ENABLE_UNIFORM_BUFFERS
#define UNITY_UNIFORM
#else
#define UNITY_UNIFORM uniform
#endif
#define UNITY_SUPPORTS_UNIFORM_LOCATION 1
#if UNITY_SUPPORTS_UNIFORM_LOCATION
#define UNITY_LOCATION(x) layout(location = x)
#define UNITY_BINDING(x) layout(binding = x, std140)
#else
#define UNITY_LOCATION(x)
#define UNITY_BINDING(x) layout(std140)
#endif
UNITY_BINDING(0) uniform UnityPerMaterial {
	vec4 Xhlslcc_UnusedX_DsQuad;
	vec4 Xhlslcc_UnusedX_DsCorners;
	vec4 Xhlslcc_UnusedX_DsShade;
	vec4 Xhlslcc_UnusedX_DsPivot;
	uvec4 Xhlslcc_UnusedX_DsPaint;
	vec4                _DsGlobals;
	float Xhlslcc_UnusedX_DsCutoff;
};
 struct _DsClipBoxes_type {
	uint[4] value;
};

layout(std430, binding = 0) readonly buffer _DsClipBoxes {
	_DsClipBoxes_type _DsClipBoxes_buf[];
};
UNITY_LOCATION(0) uniform highp sampler2D _DsAtlas;
layout(location = 0) in highp  vec4 vs_TEXCOORD0;
layout(location = 1) flat in highp  vec4 vs_TEXCOORD2;
layout(location = 2) flat in highp  vec4 vs_TEXCOORD3;
layout(location = 3) flat in highp  vec2 vs_TEXCOORD4;
layout(location = 4) flat in highp  uvec4 vs_TEXCOORD5;
layout(location = 5) in highp  vec2 vs_TEXCOORD6;
layout(location = 0) out highp vec4 SV_Target0;
vec3 u_xlat0;
vec4 u_xlat1;
int u_xlati1;
bool u_xlatb1;
vec4 u_xlat2;
vec4 u_xlat3;
bvec2 u_xlatb3;
bvec4 u_xlatb4;
bool u_xlatb5;
vec2 u_xlat6;
int u_xlati6;
bool u_xlatb6;
float u_xlat8;
float u_xlat10;
float u_xlat15;
uint u_xlatu15;
float u_xlat16;
void main()
{
    u_xlat0.xy = max(vs_TEXCOORD0.xy, vs_TEXCOORD2.xy);
    u_xlat0.xy = min(u_xlat0.xy, vs_TEXCOORD2.zw);
    u_xlat0.xyz = textureLod(_DsAtlas, u_xlat0.xy, 0.0).xyz;
    u_xlat15 = min(u_xlat0.y, u_xlat0.x);
    u_xlat0.x = max(u_xlat0.y, u_xlat0.x);
    u_xlat0.x = min(u_xlat0.z, u_xlat0.x);
    u_xlat0.x = max(u_xlat0.x, u_xlat15);
    u_xlat0.x = u_xlat0.x + -0.5;
    u_xlat0.x = u_xlat0.x * vs_TEXCOORD4.x + 0.5;
    u_xlat0.x = clamp(u_xlat0.x, 0.0, 1.0);
    u_xlatb5 = 0.0<_DsGlobals.x;
    u_xlat10 = float(1.0);
    for(uint u_xlatu_loop_1 = uint(0u) ; u_xlatu_loop_1<vs_TEXCOORD5.w ; u_xlatu_loop_1++)
    {
        u_xlati1 = int(u_xlatu_loop_1) + int(vs_TEXCOORD5.z);
        u_xlati6 = u_xlati1 << (1 & int(0x1F));
        u_xlat2 = vec4(uintBitsToFloat(_DsClipBoxes_buf[u_xlati6].value[(0 >> 2) + 0]), uintBitsToFloat(_DsClipBoxes_buf[u_xlati6].value[(0 >> 2) + 1]), uintBitsToFloat(_DsClipBoxes_buf[u_xlati6].value[(0 >> 2) + 2]), uintBitsToFloat(_DsClipBoxes_buf[u_xlati6].value[(0 >> 2) + 3]));
        u_xlati1 = int(bitfieldInsert(1, u_xlati1, 1 & int(0x1F), 31));
        u_xlat1 = vec4(uintBitsToFloat(_DsClipBoxes_buf[u_xlati1].value[(0 >> 2) + 0]), uintBitsToFloat(_DsClipBoxes_buf[u_xlati1].value[(0 >> 2) + 1]), uintBitsToFloat(_DsClipBoxes_buf[u_xlati1].value[(0 >> 2) + 2]), uintBitsToFloat(_DsClipBoxes_buf[u_xlati1].value[(0 >> 2) + 3]));
        u_xlat2.xy = u_xlat2.zw * vec2(0.5, 0.5) + u_xlat2.xy;
        u_xlat2.xy = (-u_xlat2.xy) + vs_TEXCOORD6.xy;
        u_xlat3 = u_xlat1.ywzx + u_xlat1.xzyw;
        u_xlatb4 = lessThan(vec4(0.0, 0.0, 0.0, 0.0), u_xlat3);
        u_xlat3 = u_xlat2.zzww / u_xlat3;
        u_xlat3.x = min(u_xlat3.x, 1.0);
        u_xlat3.x = (u_xlatb4.x) ? u_xlat3.x : 1.0;
        u_xlat8 = min(u_xlat3.y, u_xlat3.x);
        u_xlat3.x = (u_xlatb4.y) ? u_xlat8 : u_xlat3.x;
        u_xlat8 = min(u_xlat3.z, u_xlat3.x);
        u_xlat3.x = (u_xlatb4.z) ? u_xlat8 : u_xlat3.x;
        u_xlat8 = min(u_xlat3.w, u_xlat3.x);
        u_xlat3.x = (u_xlatb4.w) ? u_xlat8 : u_xlat3.x;
        u_xlat1 = u_xlat1 * u_xlat3.xxxx;
        u_xlatb3.xy = lessThan(u_xlat2.yxyy, vec4(0.0, 0.0, 0.0, 0.0)).xy;
        u_xlat1.xy = (u_xlatb3.y) ? u_xlat1.xw : u_xlat1.yz;
        u_xlat1.x = (u_xlatb3.x) ? u_xlat1.x : u_xlat1.y;
        u_xlat6.xy = (-u_xlat2.zw) * vec2(0.5, 0.5) + abs(u_xlat2.xy);
        u_xlat6.xy = u_xlat1.xx + u_xlat6.xy;
        u_xlat16 = max(u_xlat6.y, u_xlat6.x);
        u_xlat16 = min(u_xlat16, 0.0);
        u_xlat6.xy = max(u_xlat6.xy, vec2(0.0, 0.0));
        u_xlat6.x = dot(u_xlat6.xy, u_xlat6.xy);
        u_xlat6.x = sqrt(u_xlat6.x);
        u_xlat6.x = u_xlat6.x + u_xlat16;
        u_xlat1.x = (-u_xlat1.x) + u_xlat6.x;
        u_xlatb6 = 0.0>=u_xlat1.x;
        u_xlat6.x = u_xlatb6 ? 1.0 : float(0.0);
        u_xlat1.x = u_xlat1.x / _DsGlobals.x;
        u_xlat1.x = (-u_xlat1.x) + 0.5;
        u_xlat1.x = clamp(u_xlat1.x, 0.0, 1.0);
        u_xlat1.x = (u_xlatb5) ? u_xlat1.x : u_xlat6.x;
        u_xlat10 = min(u_xlat10, u_xlat1.x);
    }
    u_xlat0.x = u_xlat10 * u_xlat0.x;
    SV_Target0.w = u_xlat0.x * vs_TEXCOORD3.w;
    SV_Target0.xyz = vs_TEXCOORD3.xyz;
    return;
}

#endif
