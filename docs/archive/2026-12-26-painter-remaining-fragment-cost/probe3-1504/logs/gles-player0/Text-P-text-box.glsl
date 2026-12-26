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
 struct _DsClipBoxes_type {
	uint[4] value;
};

layout(std430, binding = 0) readonly buffer _DsClipBoxes {
	_DsClipBoxes_type _DsClipBoxes_buf[];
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
layout(location = 1) flat out highp vec4 vs_TEXCOORD1;
layout(location = 2) flat out highp vec4 vs_TEXCOORD2;
layout(location = 3) flat out highp vec4 vs_TEXCOORD3;
layout(location = 7) flat out highp uvec4 vs_TEXCOORD4;
layout(location = 4) out highp vec2 vs_TEXCOORD5;
layout(location = 5) flat out highp vec2 vs_TEXCOORD6;
layout(location = 6) flat out highp vec4 vs_TEXCOORD7;
vec2 u_xlat0;
ivec2 u_xlati0;
uint u_xlatu0;
bool u_xlatb0;
vec4 u_xlat1;
bvec4 u_xlatb1;
vec4 u_xlat2;
vec4 u_xlat3;
vec4 u_xlat4;
ivec4 u_xlati4;
uvec4 u_xlatu4;
vec4 u_xlat5;
vec4 u_xlat6;
vec4 u_xlat7;
float u_xlat8;
int u_xlati8;
bvec2 u_xlatb8;
vec3 u_xlat9;
vec2 u_xlat16;
ivec2 u_xlati16;
bool u_xlatb16;
vec2 u_xlat18;
uint u_xlatu24;
int u_xlati25;
uint u_xlatu25;
bool u_xlatb25;
void main()
{
    u_xlatb0 = gl_VertexID==3;
    u_xlati8 = gl_VertexID + int(0xFFFFFFFEu);
    u_xlati0.x = (u_xlatb0) ? 0 : u_xlati8;
    u_xlatb8.x = uint(gl_VertexID)<3u;
    u_xlatu0 = (u_xlatb8.x) ? uint(gl_VertexID) : uint(u_xlati0.x);
    u_xlatb8.xy = equal(ivec4(u_xlatu0), ivec4(1, 2, 0, 0)).xy;
    u_xlati0.x = int((u_xlatu0>=2u) ? 0xFFFFFFFFu : uint(0));
    u_xlati0.y = int((uint(u_xlatb8.y) * 0xffffffffu) | (uint(u_xlatb8.x) * 0xffffffffu));
    u_xlati16.x = gl_InstanceID + _DsFirstInstance;
    u_xlat1 = vec4(uintBitsToFloat(_DsInstances_buf[u_xlati16.x].value[(32 >> 2) + 0]), uintBitsToFloat(_DsInstances_buf[u_xlati16.x].value[(32 >> 2) + 1]), uintBitsToFloat(_DsInstances_buf[u_xlati16.x].value[(32 >> 2) + 2]), uintBitsToFloat(_DsInstances_buf[u_xlati16.x].value[(32 >> 2) + 3]));
    u_xlatu24 = uint(u_xlat1.w);
    u_xlatu25 = u_xlatu24 >> (4u & uint(0x1F));
    u_xlati25 = int(u_xlatu25) + int(0xFFFFFFFFu);
    u_xlat2 = vec4(uintBitsToFloat(_DsExtents_buf[u_xlati25].value[(0 >> 2) + 0]), uintBitsToFloat(_DsExtents_buf[u_xlati25].value[(0 >> 2) + 1]), uintBitsToFloat(_DsExtents_buf[u_xlati25].value[(0 >> 2) + 2]), uintBitsToFloat(_DsExtents_buf[u_xlati25].value[(0 >> 2) + 3]));
    u_xlat9.x = u_xlat1.y + _DsGlobals.x;
    u_xlat3.xy = (-u_xlat9.xx) + u_xlat2.xy;
    u_xlati4 = ivec4(uvec4(u_xlatu24) & uvec4(1u, 2u, 4u, 8u));
    {
        vec4 hlslcc_movcTemp = u_xlat3;
        hlslcc_movcTemp.x = (u_xlati4.x != 0) ? u_xlat3.x : u_xlat2.x;
        hlslcc_movcTemp.y = (u_xlati4.y != 0) ? u_xlat3.y : u_xlat2.y;
        u_xlat3 = hlslcc_movcTemp;
    }
    u_xlat2.xy = u_xlat9.xx + u_xlat2.zw;
    u_xlat3.z = (u_xlati4.z != 0) ? u_xlat2.x : u_xlat2.z;
    u_xlat3.w = (u_xlati4.w != 0) ? u_xlat2.y : u_xlat2.w;
    u_xlat2 = vec4(uintBitsToFloat(_DsInstances_buf[u_xlati16.x].value[(0 >> 2) + 0]), uintBitsToFloat(_DsInstances_buf[u_xlati16.x].value[(0 >> 2) + 1]), uintBitsToFloat(_DsInstances_buf[u_xlati16.x].value[(0 >> 2) + 2]), uintBitsToFloat(_DsInstances_buf[u_xlati16.x].value[(0 >> 2) + 3]));
    u_xlat4.xy = u_xlat2.zw + u_xlat2.xy;
    u_xlat4.zw = u_xlat9.xx + u_xlat4.xy;
    u_xlat4.xy = (-u_xlat9.xx) + u_xlat2.xy;
    u_xlat3 = (uint(u_xlatu24) != uint(0)) ? u_xlat3 : u_xlat4;
    u_xlat4.x = (u_xlati0.y != 0) ? u_xlat3.z : u_xlat3.x;
    u_xlat4.y = (u_xlati0.x != 0) ? u_xlat3.w : u_xlat3.y;
    u_xlat0.xy = vec2(uintBitsToFloat(_DsInstances_buf[u_xlati16.x].value[(48 >> 2) + 0]), uintBitsToFloat(_DsInstances_buf[u_xlati16.x].value[(48 >> 2) + 1]));
    u_xlat9.xz = (-u_xlat0.yx) + u_xlat4.yx;
    u_xlat2.xy = (-u_xlat2.xy) + u_xlat4.xy;
    u_xlat2.xy = u_xlat2.xy / u_xlat2.zw;
    u_xlat3.x = sin(u_xlat1.z);
    u_xlat4.x = cos(u_xlat1.z);
    u_xlat18.xy = u_xlat9.xz * u_xlat3.xx;
    u_xlat3.x = u_xlat9.z * u_xlat4.x + (-u_xlat18.x);
    u_xlat3.y = u_xlat9.x * u_xlat4.x + u_xlat18.y;
    u_xlat0.xy = u_xlat0.xy + u_xlat3.xy;
    u_xlat3 = u_xlat0.yyyy * hlslcc_mtx4x4unity_ObjectToWorld[1];
    u_xlat3 = hlslcc_mtx4x4unity_ObjectToWorld[0] * u_xlat0.xxxx + u_xlat3;
    u_xlat3 = u_xlat3 + hlslcc_mtx4x4unity_ObjectToWorld[3];
    u_xlat4 = u_xlat3.yyyy * hlslcc_mtx4x4unity_MatrixVP[1];
    u_xlat4 = hlslcc_mtx4x4unity_MatrixVP[0] * u_xlat3.xxxx + u_xlat4;
    u_xlat4 = hlslcc_mtx4x4unity_MatrixVP[2] * u_xlat3.zzzz + u_xlat4;
    gl_Position = hlslcc_mtx4x4unity_MatrixVP[3] * u_xlat3.wwww + u_xlat4;
    u_xlat3 = vec4(uintBitsToFloat(_DsInstances_buf[u_xlati16.x].value[(16 >> 2) + 0]), uintBitsToFloat(_DsInstances_buf[u_xlati16.x].value[(16 >> 2) + 1]), uintBitsToFloat(_DsInstances_buf[u_xlati16.x].value[(16 >> 2) + 2]), uintBitsToFloat(_DsInstances_buf[u_xlati16.x].value[(16 >> 2) + 3]));
    u_xlatu4 = uvec4(_DsInstances_buf[u_xlati16.x].value[(64 >> 2) + 0], _DsInstances_buf[u_xlati16.x].value[(64 >> 2) + 1], _DsInstances_buf[u_xlati16.x].value[(64 >> 2) + 2], _DsInstances_buf[u_xlati16.x].value[(64 >> 2) + 3]);
    u_xlati16.xy = ivec2(bitfieldInsert(int(1), int(u_xlatu4.y), int(1) & int(0x1F), int(31)), bitfieldInsert(int(1), int(u_xlatu4.z), int(1) & int(0x1F), int(31)));
    u_xlat5 = vec4(uintBitsToFloat(_DsGlyphs_buf[u_xlati16.x].value[(0 >> 2) + 0]), uintBitsToFloat(_DsGlyphs_buf[u_xlati16.x].value[(0 >> 2) + 1]), uintBitsToFloat(_DsGlyphs_buf[u_xlati16.x].value[(0 >> 2) + 2]), uintBitsToFloat(_DsGlyphs_buf[u_xlati16.x].value[(0 >> 2) + 3]));
    u_xlat6 = vec4(uintBitsToFloat(_DsClipBoxes_buf[u_xlati16.y].value[(0 >> 2) + 0]), uintBitsToFloat(_DsClipBoxes_buf[u_xlati16.y].value[(0 >> 2) + 1]), uintBitsToFloat(_DsClipBoxes_buf[u_xlati16.y].value[(0 >> 2) + 2]), uintBitsToFloat(_DsClipBoxes_buf[u_xlati16.y].value[(0 >> 2) + 3]));
    u_xlat7 = u_xlat3 * u_xlat5.xyxy;
    u_xlat16.x = u_xlat2.x * u_xlat7.z;
    vs_TEXCOORD0.x = u_xlat3.x * u_xlat5.x + u_xlat16.x;
    u_xlat9.xyz = u_xlat7.wzw + u_xlat7.yxy;
    vs_TEXCOORD0.y = (-u_xlat2.y) * u_xlat7.w + u_xlat9.x;
    u_xlat16.xy = (-u_xlat5.xy) * vec2(0.5, 0.5) + u_xlat9.yz;
    vs_TEXCOORD0.zw = vec2(0.0, 0.0);
    vs_TEXCOORD1.xyw = vec3(0.0, 0.0, 0.0);
    vs_TEXCOORD1.z = u_xlat5.z;
    u_xlat9.xy = u_xlat5.xy * vec2(0.5, 0.5);
    u_xlat9.xy = u_xlat3.xy * u_xlat5.xy + u_xlat9.xy;
    u_xlatb25 = u_xlat5.w==0.0;
    vs_TEXCOORD2.xy = min(u_xlat16.xy, u_xlat9.xy);
    vs_TEXCOORD2.zw = max(u_xlat16.xy, u_xlat9.xy);
    u_xlati16.xy = ivec2(u_xlatu4.yz) << (ivec2(1, 1) & int(0x1F));
    vs_TEXCOORD4.xzw = u_xlatu4.xzw;
    u_xlat2 = vec4(uintBitsToFloat(_DsGlyphs_buf[u_xlati16.x].value[(0 >> 2) + 0]), uintBitsToFloat(_DsGlyphs_buf[u_xlati16.x].value[(0 >> 2) + 1]), uintBitsToFloat(_DsGlyphs_buf[u_xlati16.x].value[(0 >> 2) + 2]), uintBitsToFloat(_DsGlyphs_buf[u_xlati16.x].value[(0 >> 2) + 3]));
    u_xlat3 = vec4(uintBitsToFloat(_DsClipBoxes_buf[u_xlati16.y].value[(0 >> 2) + 0]), uintBitsToFloat(_DsClipBoxes_buf[u_xlati16.y].value[(0 >> 2) + 1]), uintBitsToFloat(_DsClipBoxes_buf[u_xlati16.y].value[(0 >> 2) + 2]), uintBitsToFloat(_DsClipBoxes_buf[u_xlati16.y].value[(0 >> 2) + 3]));
    u_xlat16.x = u_xlat1.x * u_xlat2.w;
    vs_TEXCOORD3.xyz = u_xlat2.xyz;
    vs_TEXCOORD3.w = (u_xlatb25) ? 0.0 : u_xlat16.x;
    vs_TEXCOORD4.y = 0u;
    u_xlat16.xy = u_xlat3.zw * vec2(0.5, 0.5) + u_xlat3.xy;
    u_xlat0.xy = (-u_xlat16.xy) + u_xlat0.xy;
    u_xlatb16 = 0.0<_DsGlobals.x;
    u_xlat16.x = (u_xlatb16) ? _DsGlobals.x : 1.0;
    vs_TEXCOORD5.xy = u_xlat0.xy / u_xlat16.xx;
    u_xlat0.xy = u_xlat3.zw * vec2(0.5, 0.5);
    vs_TEXCOORD6.xy = u_xlat0.xy / u_xlat16.xx;
    u_xlat1 = u_xlat6.ywzx + u_xlat6.xzyw;
    u_xlat2 = u_xlat3.zzww / u_xlat1;
    u_xlatb1 = lessThan(vec4(0.0, 0.0, 0.0, 0.0), u_xlat1);
    u_xlat0.x = min(u_xlat2.x, 1.0);
    u_xlat0.x = (u_xlatb1.x) ? u_xlat0.x : 1.0;
    u_xlat8 = min(u_xlat2.y, u_xlat0.x);
    u_xlat0.x = (u_xlatb1.y) ? u_xlat8 : u_xlat0.x;
    u_xlat8 = min(u_xlat2.z, u_xlat0.x);
    u_xlat0.x = (u_xlatb1.z) ? u_xlat8 : u_xlat0.x;
    u_xlat8 = min(u_xlat2.w, u_xlat0.x);
    u_xlat0.x = (u_xlatb1.w) ? u_xlat8 : u_xlat0.x;
    u_xlat1 = u_xlat0.xxxx * u_xlat6;
    vs_TEXCOORD7 = u_xlat1 / u_xlat16.xxxx;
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
UNITY_LOCATION(0) uniform highp sampler2D _DsAtlas;
layout(location = 0) in highp  vec4 vs_TEXCOORD0;
layout(location = 1) flat in highp  vec4 vs_TEXCOORD1;
layout(location = 2) flat in highp  vec4 vs_TEXCOORD2;
layout(location = 3) flat in highp  vec4 vs_TEXCOORD3;
layout(location = 4) in highp  vec2 vs_TEXCOORD5;
layout(location = 5) flat in highp  vec2 vs_TEXCOORD6;
layout(location = 6) flat in highp  vec4 vs_TEXCOORD7;
layout(location = 0) out highp vec4 SV_Target0;
float u_xlat0;
bvec2 u_xlatb0;
vec2 u_xlat1;
vec3 u_xlat2;
bool u_xlatb2;
float u_xlat4;
bool u_xlatb4;
float u_xlat6;
void main()
{
    u_xlatb0.xy = lessThan(vs_TEXCOORD5.yxyy, vec4(0.0, 0.0, 0.0, 0.0)).xy;
    u_xlat2.xy = (u_xlatb0.y) ? vs_TEXCOORD7.xw : vs_TEXCOORD7.yz;
    u_xlat0 = (u_xlatb0.x) ? u_xlat2.x : u_xlat2.y;
    u_xlat2.xy = abs(vs_TEXCOORD5.xy) + (-vs_TEXCOORD6.xy);
    u_xlat2.xy = vec2(u_xlat0) + u_xlat2.xy;
    u_xlat1.xy = max(u_xlat2.xy, vec2(0.0, 0.0));
    u_xlat2.x = max(u_xlat2.y, u_xlat2.x);
    u_xlat2.x = min(u_xlat2.x, 0.0);
    u_xlat4 = dot(u_xlat1.xy, u_xlat1.xy);
    u_xlat4 = sqrt(u_xlat4);
    u_xlat2.x = u_xlat4 + u_xlat2.x;
    u_xlat0 = (-u_xlat0) + u_xlat2.x;
    u_xlatb2 = 0.0>=u_xlat0;
    u_xlat2.x = (u_xlatb2) ? -0.5 : 0.5;
    u_xlatb4 = 0.0<_DsGlobals.x;
    u_xlat0 = (u_xlatb4) ? u_xlat0 : u_xlat2.x;
    u_xlat0 = (-u_xlat0) + 0.5;
    u_xlat0 = clamp(u_xlat0, 0.0, 1.0);
    u_xlat2.xy = max(vs_TEXCOORD0.xy, vs_TEXCOORD2.xy);
    u_xlat2.xy = min(u_xlat2.xy, vs_TEXCOORD2.zw);
    u_xlat2.xyz = textureLod(_DsAtlas, u_xlat2.xy, 0.0).xyz;
    u_xlat1.x = max(u_xlat2.y, u_xlat2.x);
    u_xlat6 = min(u_xlat2.z, u_xlat1.x);
    u_xlat2.x = min(u_xlat2.y, u_xlat2.x);
    u_xlat2.x = max(u_xlat6, u_xlat2.x);
    u_xlat2.x = u_xlat2.x + -0.5;
    u_xlat2.x = u_xlat2.x * vs_TEXCOORD1.z + 0.5;
    u_xlat2.x = clamp(u_xlat2.x, 0.0, 1.0);
    u_xlat0 = u_xlat0 * u_xlat2.x;
    SV_Target0.w = u_xlat0 * vs_TEXCOORD3.w;
    SV_Target0.xyz = vs_TEXCOORD3.xyz;
    return;
}

#endif
