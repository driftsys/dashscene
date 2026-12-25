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
 struct _DsPaints_type {
	uint[4] value;
};

layout(std430, binding = 0) readonly buffer _DsPaints {
	_DsPaints_type _DsPaints_buf[];
};
 struct _DsClipBoxes_type {
	uint[4] value;
};

layout(std430, binding = 1) readonly buffer _DsClipBoxes {
	_DsClipBoxes_type _DsClipBoxes_buf[];
};
 struct _DsExtents_type {
	uint[4] value;
};

layout(std430, binding = 2) readonly buffer _DsExtents {
	_DsExtents_type _DsExtents_buf[];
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
layout(location = 4) flat out highp uvec4 vs_TEXCOORD4;
layout(location = 5) out highp vec2 vs_TEXCOORD5;
layout(location = 6) flat out highp vec2 vs_TEXCOORD6;
layout(location = 7) flat out highp vec4 vs_TEXCOORD7;
vec4 u_xlat0;
ivec2 u_xlati0;
uint u_xlatu0;
bvec4 u_xlatb0;
vec4 u_xlat1;
uvec4 u_xlatu1;
vec4 u_xlat2;
vec4 u_xlat3;
vec4 u_xlat4;
ivec4 u_xlati4;
bool u_xlatb4;
vec4 u_xlat5;
vec4 u_xlat6;
bvec4 u_xlatb6;
float u_xlat7;
int u_xlati7;
bvec2 u_xlatb7;
vec3 u_xlat8;
vec3 u_xlat9;
vec2 u_xlat14;
int u_xlati14;
vec2 u_xlat18;
vec2 u_xlat19;
float u_xlat21;
int u_xlati21;
uint u_xlatu21;
bool u_xlatb21;
int u_xlati22;
uint u_xlatu22;
void main()
{
    u_xlatb0.x = gl_VertexID==3;
    u_xlati7 = gl_VertexID + int(0xFFFFFFFEu);
    u_xlati0.x = (u_xlatb0.x) ? 0 : u_xlati7;
    u_xlatb7.x = uint(gl_VertexID)<3u;
    u_xlatu0 = (u_xlatb7.x) ? uint(gl_VertexID) : uint(u_xlati0.x);
    u_xlatb7.xy = equal(ivec4(u_xlatu0), ivec4(1, 2, 0, 0)).xy;
    u_xlati0.x = int((u_xlatu0>=2u) ? 0xFFFFFFFFu : uint(0));
    u_xlati0.y = int((uint(u_xlatb7.y) * 0xffffffffu) | (uint(u_xlatb7.x) * 0xffffffffu));
    u_xlati14 = gl_InstanceID + _DsFirstInstance;
    u_xlat1 = vec4(uintBitsToFloat(_DsInstances_buf[u_xlati14].value[(32 >> 2) + 0]), uintBitsToFloat(_DsInstances_buf[u_xlati14].value[(32 >> 2) + 1]), uintBitsToFloat(_DsInstances_buf[u_xlati14].value[(32 >> 2) + 2]), uintBitsToFloat(_DsInstances_buf[u_xlati14].value[(32 >> 2) + 3]));
    u_xlatu21 = uint(u_xlat1.w);
    u_xlatu22 = u_xlatu21 >> (4u & uint(0x1F));
    u_xlati22 = int(u_xlatu22) + int(0xFFFFFFFFu);
    u_xlat2 = vec4(uintBitsToFloat(_DsExtents_buf[u_xlati22].value[(0 >> 2) + 0]), uintBitsToFloat(_DsExtents_buf[u_xlati22].value[(0 >> 2) + 1]), uintBitsToFloat(_DsExtents_buf[u_xlati22].value[(0 >> 2) + 2]), uintBitsToFloat(_DsExtents_buf[u_xlati22].value[(0 >> 2) + 3]));
    u_xlat8.x = u_xlat1.y + _DsGlobals.x;
    u_xlat3.xy = (-u_xlat8.xx) + u_xlat2.xy;
    u_xlati4 = ivec4(uvec4(u_xlatu21) & uvec4(1u, 2u, 4u, 8u));
    {
        vec4 hlslcc_movcTemp = u_xlat3;
        hlslcc_movcTemp.x = (u_xlati4.x != 0) ? u_xlat3.x : u_xlat2.x;
        hlslcc_movcTemp.y = (u_xlati4.y != 0) ? u_xlat3.y : u_xlat2.y;
        u_xlat3 = hlslcc_movcTemp;
    }
    u_xlat2.xy = u_xlat8.xx + u_xlat2.zw;
    u_xlat3.z = (u_xlati4.z != 0) ? u_xlat2.x : u_xlat2.z;
    u_xlat3.w = (u_xlati4.w != 0) ? u_xlat2.y : u_xlat2.w;
    u_xlat2 = vec4(uintBitsToFloat(_DsInstances_buf[u_xlati14].value[(0 >> 2) + 0]), uintBitsToFloat(_DsInstances_buf[u_xlati14].value[(0 >> 2) + 1]), uintBitsToFloat(_DsInstances_buf[u_xlati14].value[(0 >> 2) + 2]), uintBitsToFloat(_DsInstances_buf[u_xlati14].value[(0 >> 2) + 3]));
    u_xlat4.xy = u_xlat2.zw + u_xlat2.xy;
    u_xlat4.zw = u_xlat8.xx + u_xlat4.xy;
    u_xlat4.xy = (-u_xlat8.xx) + u_xlat2.xy;
    u_xlat3 = (uint(u_xlatu21) != uint(0)) ? u_xlat3 : u_xlat4;
    u_xlat4.x = (u_xlati0.x != 0) ? u_xlat3.w : u_xlat3.y;
    u_xlat4.y = (u_xlati0.y != 0) ? u_xlat3.z : u_xlat3.x;
    u_xlat0.xy = vec2(uintBitsToFloat(_DsInstances_buf[u_xlati14].value[(48 >> 2) + 0]), uintBitsToFloat(_DsInstances_buf[u_xlati14].value[(48 >> 2) + 1]));
    u_xlat8.xz = (-u_xlat0.yx) + u_xlat4.xy;
    u_xlat3.x = sin(u_xlat1.z);
    u_xlat5.x = cos(u_xlat1.z);
    vs_TEXCOORD3.w = u_xlat1.x;
    u_xlat1.xz = u_xlat8.xz * u_xlat3.xx;
    u_xlat3.x = u_xlat8.z * u_xlat5.x + (-u_xlat1.x);
    u_xlat3.y = u_xlat8.x * u_xlat5.x + u_xlat1.z;
    u_xlat0.xy = u_xlat0.xy + u_xlat3.xy;
    u_xlat1 = u_xlat0.yyyy * hlslcc_mtx4x4unity_ObjectToWorld[1];
    u_xlat1 = hlslcc_mtx4x4unity_ObjectToWorld[0] * u_xlat0.xxxx + u_xlat1;
    u_xlat1 = u_xlat1 + hlslcc_mtx4x4unity_ObjectToWorld[3];
    u_xlat3 = u_xlat1.yyyy * hlslcc_mtx4x4unity_MatrixVP[1];
    u_xlat3 = hlslcc_mtx4x4unity_MatrixVP[0] * u_xlat1.xxxx + u_xlat3;
    u_xlat3 = hlslcc_mtx4x4unity_MatrixVP[2] * u_xlat1.zzzz + u_xlat3;
    gl_Position = hlslcc_mtx4x4unity_MatrixVP[3] * u_xlat1.wwww + u_xlat3;
    u_xlatu21 = uint(_DsGlobals.z);
    u_xlatu1 = uvec4(_DsInstances_buf[u_xlati14].value[(64 >> 2) + 0], _DsInstances_buf[u_xlati14].value[(64 >> 2) + 1], _DsInstances_buf[u_xlati14].value[(64 >> 2) + 2], _DsInstances_buf[u_xlati14].value[(64 >> 2) + 3]);
    u_xlat3 = vec4(uintBitsToFloat(_DsInstances_buf[u_xlati14].value[(16 >> 2) + 0]), uintBitsToFloat(_DsInstances_buf[u_xlati14].value[(16 >> 2) + 1]), uintBitsToFloat(_DsInstances_buf[u_xlati14].value[(16 >> 2) + 2]), uintBitsToFloat(_DsInstances_buf[u_xlati14].value[(16 >> 2) + 3]));
    u_xlati14 = int(u_xlatu1.y) * 12 + int(u_xlatu21);
    u_xlat5 = vec4(uintBitsToFloat(_DsPaints_buf[u_xlati14].value[(0 >> 2) + 0]), uintBitsToFloat(_DsPaints_buf[u_xlati14].value[(0 >> 2) + 1]), uintBitsToFloat(_DsPaints_buf[u_xlati14].value[(0 >> 2) + 2]), uintBitsToFloat(_DsPaints_buf[u_xlati14].value[(0 >> 2) + 3]));
    u_xlati14 = u_xlati14 + 1;
    u_xlat6.xyz = vec3(uintBitsToFloat(_DsPaints_buf[u_xlati14].value[(0 >> 2) + 0]), uintBitsToFloat(_DsPaints_buf[u_xlati14].value[(0 >> 2) + 1]), uintBitsToFloat(_DsPaints_buf[u_xlati14].value[(0 >> 2) + 2]));
    u_xlat5 = u_xlat5 * u_xlat2.zwzw + u_xlat2.xyxy;
    u_xlat14.xy = u_xlat4.xy + (-u_xlat5.yx);
    u_xlat18.xy = u_xlat6.yx * u_xlat2.wz + u_xlat2.yx;
    vs_TEXCOORD4.y = uint(u_xlat6.z);
    u_xlat18.xy = (-u_xlat5.yx) + u_xlat18.xy;
    u_xlat5.xy = (-u_xlat5.yx) + u_xlat5.wz;
    u_xlat19.x = u_xlat14.x * u_xlat18.y;
    u_xlat19.x = u_xlat14.y * u_xlat18.x + (-u_xlat19.x);
    u_xlat21 = u_xlat14.y * u_xlat5.x;
    u_xlat19.y = u_xlat5.y * u_xlat14.x + (-u_xlat21);
    u_xlat14.x = u_xlat18.y * u_xlat5.x;
    u_xlat14.x = u_xlat5.y * u_xlat18.x + (-u_xlat14.x);
    u_xlat19.xy = u_xlat19.xy / u_xlat14.xx;
    u_xlatb21 = 9.99999968e-21<abs(u_xlat14.x);
    vs_TEXCOORD0.zw = bool(u_xlatb21) ? u_xlat19.xy : vec2(0.0, 0.0);
    u_xlat2.xy = u_xlat2.zw * vec2(0.5, 0.5) + u_xlat2.xy;
    u_xlat2.xy = (-u_xlat2.xy) + u_xlat4.yx;
    u_xlatb4 = 0.0<_DsGlobals.x;
    u_xlat4.x = (u_xlatb4) ? _DsGlobals.x : 1.0;
    vs_TEXCOORD0.xy = u_xlat2.xy / u_xlat4.xx;
    u_xlat8.x = float(u_xlatu1.y);
    u_xlat8.x = u_xlat8.x + 0.5;
    vs_TEXCOORD1.z = u_xlat8.x / _DsGlobals.w;
    vs_TEXCOORD1.w = 0.0;
    u_xlat2.xy = u_xlat2.zw * vec2(0.5, 0.5);
    vs_TEXCOORD1.xy = u_xlat2.xy / u_xlat4.xx;
    u_xlat6 = u_xlat3.ywzx + u_xlat3.xzyw;
    u_xlat2 = u_xlat2.zzww / u_xlat6;
    u_xlatb6 = lessThan(vec4(0.0, 0.0, 0.0, 0.0), u_xlat6);
    u_xlat8.x = min(u_xlat2.x, 1.0);
    u_xlat8.x = (u_xlatb6.x) ? u_xlat8.x : 1.0;
    u_xlat2.x = min(u_xlat2.y, u_xlat8.x);
    u_xlat8.x = (u_xlatb6.y) ? u_xlat2.x : u_xlat8.x;
    u_xlat2.x = min(u_xlat2.z, u_xlat8.x);
    u_xlat8.x = (u_xlatb6.z) ? u_xlat2.x : u_xlat8.x;
    u_xlat2.x = min(u_xlat2.w, u_xlat8.x);
    u_xlat8.x = (u_xlatb6.w) ? u_xlat2.x : u_xlat8.x;
    u_xlat2 = u_xlat8.xxxx * u_xlat3;
    vs_TEXCOORD2 = u_xlat2 / u_xlat4.xxxx;
    u_xlat8.x = max(_DsGlobals.x, 0.0);
    u_xlat2.xy = u_xlat18.xy * u_xlat8.xx;
    u_xlat3.yz = u_xlat8.xx * u_xlat5.xy;
    u_xlat3.x = (-u_xlat2.y);
    u_xlat9.xz = u_xlat3.xz / u_xlat14.xx;
    u_xlat2.z = (-u_xlat3.y);
    u_xlat2.xz = u_xlat2.xz / u_xlat14.xx;
    u_xlat2.xz = bool(u_xlatb21) ? u_xlat2.xz : vec2(0.0, 0.0);
    u_xlat14.xy = bool(u_xlatb21) ? u_xlat9.xz : vec2(0.0, 0.0);
    u_xlat14.xy = u_xlat14.xy * u_xlat14.xy;
    u_xlat14.xy = u_xlat2.xz * u_xlat2.xz + u_xlat14.xy;
    u_xlat14.xy = sqrt(u_xlat14.xy);
    vs_TEXCOORD3.xy = u_xlat14.xy * vec2(0.015625, 0.015625);
    vs_TEXCOORD3.z = 0.0;
    vs_TEXCOORD4.xzw = u_xlatu1.xzw;
    u_xlati14 = int(u_xlatu1.z) << (1 & int(0x1F));
    u_xlati21 = int(bitfieldInsert(1, int(u_xlatu1.z), 1 & int(0x1F), 31));
    u_xlat1 = vec4(uintBitsToFloat(_DsClipBoxes_buf[u_xlati21].value[(0 >> 2) + 0]), uintBitsToFloat(_DsClipBoxes_buf[u_xlati21].value[(0 >> 2) + 1]), uintBitsToFloat(_DsClipBoxes_buf[u_xlati21].value[(0 >> 2) + 2]), uintBitsToFloat(_DsClipBoxes_buf[u_xlati21].value[(0 >> 2) + 3]));
    u_xlat2 = vec4(uintBitsToFloat(_DsClipBoxes_buf[u_xlati14].value[(0 >> 2) + 0]), uintBitsToFloat(_DsClipBoxes_buf[u_xlati14].value[(0 >> 2) + 1]), uintBitsToFloat(_DsClipBoxes_buf[u_xlati14].value[(0 >> 2) + 2]), uintBitsToFloat(_DsClipBoxes_buf[u_xlati14].value[(0 >> 2) + 3]));
    u_xlat14.xy = u_xlat2.zw * vec2(0.5, 0.5) + u_xlat2.xy;
    u_xlat0.xy = (-u_xlat14.xy) + u_xlat0.xy;
    vs_TEXCOORD5.xy = u_xlat0.xy / u_xlat4.xx;
    u_xlat0.xy = u_xlat2.zw * vec2(0.5, 0.5);
    vs_TEXCOORD6.xy = u_xlat0.xy / u_xlat4.xx;
    u_xlat0 = u_xlat1.ywzx + u_xlat1.xzyw;
    u_xlat2 = u_xlat2.zzww / u_xlat0;
    u_xlatb0 = lessThan(vec4(0.0, 0.0, 0.0, 0.0), u_xlat0);
    u_xlat2.x = min(u_xlat2.x, 1.0);
    u_xlat0.x = (u_xlatb0.x) ? u_xlat2.x : 1.0;
    u_xlat2.x = min(u_xlat2.y, u_xlat0.x);
    u_xlat0.x = (u_xlatb0.y) ? u_xlat2.x : u_xlat0.x;
    u_xlat7 = min(u_xlat2.z, u_xlat0.x);
    u_xlat0.x = (u_xlatb0.z) ? u_xlat7 : u_xlat0.x;
    u_xlat7 = min(u_xlat2.w, u_xlat0.x);
    u_xlat0.x = (u_xlatb0.w) ? u_xlat7 : u_xlat0.x;
    u_xlat0 = u_xlat0.xxxx * u_xlat1;
    vs_TEXCOORD7 = u_xlat0 / u_xlat4.xxxx;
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
UNITY_LOCATION(0) uniform highp sampler2D _DsGradientStrip;
layout(location = 0) in highp  vec4 vs_TEXCOORD0;
layout(location = 1) flat in highp  vec4 vs_TEXCOORD1;
layout(location = 2) flat in highp  vec4 vs_TEXCOORD2;
layout(location = 3) flat in highp  vec4 vs_TEXCOORD3;
layout(location = 4) flat in highp  uvec4 vs_TEXCOORD4;
layout(location = 5) in highp  vec2 vs_TEXCOORD5;
layout(location = 6) flat in highp  vec2 vs_TEXCOORD6;
layout(location = 7) flat in highp  vec4 vs_TEXCOORD7;
layout(location = 0) out highp vec4 SV_Target0;
vec2 u_xlat0;
bvec2 u_xlatb0;
vec4 u_xlat1;
bool u_xlatb1;
vec2 u_xlat2;
bvec2 u_xlatb2;
vec2 u_xlat3;
bool u_xlatb3;
float u_xlat4;
vec2 u_xlat5;
vec2 u_xlat6;
bvec2 u_xlatb6;
float u_xlat7;
bvec2 u_xlatb7;
float u_xlat9;
bool u_xlatb9;
float u_xlat10;
bool u_xlatb10;
void main()
{
    u_xlatb0.xy = lessThan(vs_TEXCOORD0.yxyy, vec4(0.0, 0.0, 0.0, 0.0)).xy;
    u_xlat3.xy = (u_xlatb0.y) ? vs_TEXCOORD2.xw : vs_TEXCOORD2.yz;
    u_xlat0.x = (u_xlatb0.x) ? u_xlat3.x : u_xlat3.y;
    u_xlat3.xy = abs(vs_TEXCOORD0.xy) + (-vs_TEXCOORD1.xy);
    u_xlat3.xy = u_xlat0.xx + u_xlat3.xy;
    u_xlat9 = max(u_xlat3.y, u_xlat3.x);
    u_xlat9 = min(u_xlat9, 0.0);
    u_xlat3.xy = max(u_xlat3.xy, vec2(0.0, 0.0));
    u_xlat3.x = dot(u_xlat3.xy, u_xlat3.xy);
    u_xlat3.x = sqrt(u_xlat3.x);
    u_xlat3.x = u_xlat3.x + u_xlat9;
    u_xlat0.x = (-u_xlat0.x) + u_xlat3.x;
    u_xlatb3 = 0.0<_DsGlobals.x;
    u_xlatb6.x = 0.0>=u_xlat0.x;
    u_xlat6.x = (u_xlatb6.x) ? -0.5 : 0.5;
    u_xlat0.x = (u_xlatb3) ? u_xlat0.x : u_xlat6.x;
    u_xlatb6.x = int(vs_TEXCOORD4.y)==2;
    if(u_xlatb6.x){
        u_xlatb6.xy = greaterThanEqual(abs(vs_TEXCOORD0.wzwz), vs_TEXCOORD3.yxyx).xy;
        u_xlat6.x = u_xlatb6.x ? float(1.0) : 0.0;
        u_xlat6.y = u_xlatb6.y ? float(1.0) : 0.0;
;
        u_xlat6.xy = u_xlat6.xy * vs_TEXCOORD0.wz;
        u_xlat1.x = dot(u_xlat6.xy, u_xlat6.xy);
        u_xlatb1 = 0.0<u_xlat1.x;
        u_xlat4 = min(abs(u_xlat6.y), abs(u_xlat6.x));
        u_xlat7 = max(abs(u_xlat6.y), abs(u_xlat6.x));
        u_xlat7 = float(1.0) / u_xlat7;
        u_xlat4 = u_xlat7 * u_xlat4;
        u_xlat7 = u_xlat4 * u_xlat4;
        u_xlat10 = u_xlat7 * 0.0208350997 + -0.0851330012;
        u_xlat10 = u_xlat7 * u_xlat10 + 0.180141002;
        u_xlat10 = u_xlat7 * u_xlat10 + -0.330299497;
        u_xlat7 = u_xlat7 * u_xlat10 + 0.999866009;
        u_xlat10 = u_xlat7 * u_xlat4;
        u_xlatb2.x = abs(u_xlat6.y)<abs(u_xlat6.x);
        u_xlat10 = u_xlat10 * -2.0 + 1.57079637;
        u_xlat10 = u_xlatb2.x ? u_xlat10 : float(0.0);
        u_xlat4 = u_xlat4 * u_xlat7 + u_xlat10;
        u_xlatb7.x = u_xlat6.y<(-u_xlat6.y);
        u_xlat7 = u_xlatb7.x ? -3.14159274 : float(0.0);
        u_xlat4 = u_xlat7 + u_xlat4;
        u_xlat7 = min(u_xlat6.y, u_xlat6.x);
        u_xlat6.x = max(u_xlat6.y, u_xlat6.x);
        u_xlatb9 = u_xlat7<(-u_xlat7);
        u_xlatb6.x = u_xlat6.x>=(-u_xlat6.x);
        u_xlatb6.x = u_xlatb6.x && u_xlatb9;
        u_xlat6.x = (u_xlatb6.x) ? (-u_xlat4) : u_xlat4;
        u_xlat6.x = u_xlat6.x * 0.159154937;
        u_xlat6.x = fract(u_xlat6.x);
        u_xlat1.x = u_xlatb1 ? u_xlat6.x : float(0.0);
    } else {
        u_xlat6.x = dot(vs_TEXCOORD0.zw, vs_TEXCOORD0.zw);
        u_xlat6.x = sqrt(u_xlat6.x);
        u_xlatb7.xy = equal(ivec4(vs_TEXCOORD4.yyyy), ivec4(1, 3, 1, 3)).xy;
        u_xlat6.y = abs(vs_TEXCOORD0.w) + abs(vs_TEXCOORD0.z);
        u_xlat6.xy = min(u_xlat6.xy, vec2(1.0, 1.0));
        u_xlat2.x = vs_TEXCOORD0.z;
        u_xlat2.x = clamp(u_xlat2.x, 0.0, 1.0);
        u_xlat9 = (u_xlatb7.y) ? u_xlat6.y : u_xlat2.x;
        u_xlat1.x = (u_xlatb7.x) ? u_xlat6.x : u_xlat9;
    }
    u_xlat1.y = vs_TEXCOORD1.z;
    u_xlat1 = textureLod(_DsGradientStrip, u_xlat1.xy, 0.0);
    u_xlat6.x = u_xlat1.w * vs_TEXCOORD3.w;
    u_xlatb2.xy = lessThan(vs_TEXCOORD5.yxyy, vec4(0.0, 0.0, 0.0, 0.0)).xy;
    u_xlat5.xy = (u_xlatb2.y) ? vs_TEXCOORD7.xw : vs_TEXCOORD7.yz;
    u_xlat9 = (u_xlatb2.x) ? u_xlat5.x : u_xlat5.y;
    u_xlat2.xy = abs(vs_TEXCOORD5.xy) + (-vs_TEXCOORD6.xy);
    u_xlat2.xy = vec2(u_xlat9) + u_xlat2.xy;
    u_xlat10 = max(u_xlat2.y, u_xlat2.x);
    u_xlat10 = min(u_xlat10, 0.0);
    u_xlat2.xy = max(u_xlat2.xy, vec2(0.0, 0.0));
    u_xlat2.x = dot(u_xlat2.xy, u_xlat2.xy);
    u_xlat2.x = sqrt(u_xlat2.x);
    u_xlat10 = u_xlat10 + u_xlat2.x;
    u_xlat9 = (-u_xlat9) + u_xlat10;
    u_xlatb10 = 0.0>=u_xlat9;
    u_xlat10 = (u_xlatb10) ? -0.5 : 0.5;
    u_xlat0.y = (u_xlatb3) ? u_xlat9 : u_xlat10;
    u_xlat0.xy = (-u_xlat0.xy) + vec2(0.5, 0.5);
    u_xlat0.xy = clamp(u_xlat0.xy, 0.0, 1.0);
    u_xlat0.x = u_xlat0.y * u_xlat0.x;
    SV_Target0.w = u_xlat0.x * u_xlat6.x;
    SV_Target0.xyz = u_xlat1.xyz;
    return;
}

#endif
