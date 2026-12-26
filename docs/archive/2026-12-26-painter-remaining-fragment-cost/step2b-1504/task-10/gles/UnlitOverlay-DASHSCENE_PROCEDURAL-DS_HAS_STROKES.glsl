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
 struct _DsStrokes_type {
	uint[4] value;
};

layout(std430, binding = 1) readonly buffer _DsStrokes {
	_DsStrokes_type _DsStrokes_buf[];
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
vec4 u_xlat0;
int u_xlati0;
bvec4 u_xlatb0;
vec4 u_xlat1;
vec4 u_xlat2;
vec4 u_xlat3;
uvec4 u_xlatu4;
vec4 u_xlat5;
vec4 u_xlat6;
vec3 u_xlat7;
ivec4 u_xlati7;
vec4 u_xlat8;
ivec2 u_xlati8;
bvec2 u_xlatb8;
vec2 u_xlat9;
bvec4 u_xlatb9;
float u_xlat10;
vec2 u_xlat11;
vec2 u_xlat12;
vec3 u_xlat15;
ivec3 u_xlati15;
uvec3 u_xlatu15;
bool u_xlatb15;
vec2 u_xlat17;
float u_xlat25;
vec2 u_xlat26;
uint u_xlatu26;
vec2 u_xlat27;
bool u_xlatb27;
vec2 u_xlat32;
ivec2 u_xlati32;
bvec2 u_xlatb32;
uint u_xlatu36;
bool u_xlatb37;
float u_xlat38;
float u_xlat43;
uint u_xlatu43;
bool u_xlatb43;
int u_xlati44;
void main()
{
    u_xlati0 = gl_InstanceID + _DsFirstInstance;
    u_xlat1 = vec4(uintBitsToFloat(_DsInstances_buf[u_xlati0].value[(0 >> 2) + 0]), uintBitsToFloat(_DsInstances_buf[u_xlati0].value[(0 >> 2) + 1]), uintBitsToFloat(_DsInstances_buf[u_xlati0].value[(0 >> 2) + 2]), uintBitsToFloat(_DsInstances_buf[u_xlati0].value[(0 >> 2) + 3]));
    u_xlat2 = vec4(uintBitsToFloat(_DsInstances_buf[u_xlati0].value[(16 >> 2) + 0]), uintBitsToFloat(_DsInstances_buf[u_xlati0].value[(16 >> 2) + 1]), uintBitsToFloat(_DsInstances_buf[u_xlati0].value[(16 >> 2) + 2]), uintBitsToFloat(_DsInstances_buf[u_xlati0].value[(16 >> 2) + 3]));
    u_xlat3 = vec4(uintBitsToFloat(_DsInstances_buf[u_xlati0].value[(32 >> 2) + 0]), uintBitsToFloat(_DsInstances_buf[u_xlati0].value[(32 >> 2) + 1]), uintBitsToFloat(_DsInstances_buf[u_xlati0].value[(32 >> 2) + 2]), uintBitsToFloat(_DsInstances_buf[u_xlati0].value[(32 >> 2) + 3]));
    u_xlat12.xy = vec2(uintBitsToFloat(_DsInstances_buf[u_xlati0].value[(48 >> 2) + 0]), uintBitsToFloat(_DsInstances_buf[u_xlati0].value[(48 >> 2) + 1]));
    u_xlatu4 = uvec4(_DsInstances_buf[u_xlati0].value[(64 >> 2) + 1], _DsInstances_buf[u_xlati0].value[(64 >> 2) + 0], _DsInstances_buf[u_xlati0].value[(64 >> 2) + 2], _DsInstances_buf[u_xlati0].value[(64 >> 2) + 3]);
    u_xlat0.x = u_xlat3.y + _DsGlobals.x;
    u_xlat5.xy = (-u_xlat0.xx) + u_xlat1.xy;
    u_xlat6.xy = u_xlat1.zw + u_xlat1.xy;
    u_xlat5.zw = u_xlat0.xx + u_xlat6.xy;
    u_xlatu36 = uint(u_xlat3.w);
    u_xlatu15.x = u_xlatu36 >> (4u & uint(0x1F));
    u_xlati15.x = int(u_xlatu15.x) + int(0xFFFFFFFFu);
    u_xlat6 = vec4(uintBitsToFloat(_DsExtents_buf[u_xlati15.x].value[(0 >> 2) + 0]), uintBitsToFloat(_DsExtents_buf[u_xlati15.x].value[(0 >> 2) + 1]), uintBitsToFloat(_DsExtents_buf[u_xlati15.x].value[(0 >> 2) + 2]), uintBitsToFloat(_DsExtents_buf[u_xlati15.x].value[(0 >> 2) + 3]));
    u_xlati7 = ivec4(uvec4(u_xlatu36) & uvec4(1u, 2u, 4u, 8u));
    u_xlat15.xz = (-u_xlat0.xx) + u_xlat6.xy;
    u_xlat8.x = (u_xlati7.x != 0) ? u_xlat15.x : u_xlat6.x;
    u_xlat8.y = (u_xlati7.y != 0) ? u_xlat15.z : u_xlat6.y;
    u_xlat15.xz = u_xlat0.xx + u_xlat6.zw;
    u_xlat8.z = (u_xlati7.z != 0) ? u_xlat15.x : u_xlat6.z;
    u_xlat8.w = (u_xlati7.w != 0) ? u_xlat15.z : u_xlat6.w;
    u_xlat5 = (uint(u_xlatu36) != uint(0)) ? u_xlat8 : u_xlat5;
    u_xlatb0.xw = equal(ivec4(u_xlatu4.yyyy), ivec4(2, 0, 0, 1)).xw;
    if(u_xlatb0.x){
        u_xlati15.x = int(u_xlatu4.x) << (1 & int(0x1F));
        u_xlat6 = vec4(uintBitsToFloat(_DsStrokes_buf[u_xlati15.x].value[(0 >> 2) + 0]), uintBitsToFloat(_DsStrokes_buf[u_xlati15.x].value[(0 >> 2) + 1]), uintBitsToFloat(_DsStrokes_buf[u_xlati15.x].value[(0 >> 2) + 2]), uintBitsToFloat(_DsStrokes_buf[u_xlati15.x].value[(0 >> 2) + 3]));
        u_xlati15.x = int(bitfieldInsert(1, int(u_xlatu4.x), 1 & int(0x1F), 31));
        u_xlat7.xyz = vec3(uintBitsToFloat(_DsStrokes_buf[u_xlati15.x].value[(0 >> 2) + 0]), uintBitsToFloat(_DsStrokes_buf[u_xlati15.x].value[(0 >> 2) + 1]), uintBitsToFloat(_DsStrokes_buf[u_xlati15.x].value[(0 >> 2) + 2]));
    } else {
        u_xlatu15.xz = uvec2(_DsGlobals.yz);
        u_xlati32.x = int(u_xlatu4.x) + int(u_xlatu15.x);
        u_xlatb15 = int(u_xlatu4.y)==1;
        u_xlati8.x = int(u_xlatu4.x) * 12 + int(u_xlatu15.z);
        u_xlati8.y = int(1);
        u_xlati32.y = int(0);
        u_xlati15.xz = (bool(u_xlatb15)) ? u_xlati8.xy : u_xlati32.xy;
        u_xlat6 = vec4(uintBitsToFloat(_DsPaints_buf[u_xlati15.x].value[(0 >> 2) + 0]), uintBitsToFloat(_DsPaints_buf[u_xlati15.x].value[(0 >> 2) + 1]), uintBitsToFloat(_DsPaints_buf[u_xlati15.x].value[(0 >> 2) + 2]), uintBitsToFloat(_DsPaints_buf[u_xlati15.x].value[(0 >> 2) + 3]));
        u_xlati15.x = u_xlati15.z + u_xlati15.x;
        u_xlat7.xyz = vec3(uintBitsToFloat(_DsPaints_buf[u_xlati15.x].value[(0 >> 2) + 0]), uintBitsToFloat(_DsPaints_buf[u_xlati15.x].value[(0 >> 2) + 1]), uintBitsToFloat(_DsPaints_buf[u_xlati15.x].value[(0 >> 2) + 2]));
    }
    u_xlat15.xz = u_xlat1.zw * vec2(0.5, 0.5);
    u_xlat8 = u_xlat2.ywzx + u_xlat2.xzyw;
    u_xlatb9 = lessThan(vec4(0.0, 0.0, 0.0, 0.0), u_xlat8);
    u_xlat8 = u_xlat1.zzww / u_xlat8;
    u_xlat43 = min(u_xlat8.x, 1.0);
    u_xlat43 = (u_xlatb9.x) ? u_xlat43 : 1.0;
    u_xlat8.x = min(u_xlat8.y, u_xlat43);
    u_xlat43 = (u_xlatb9.y) ? u_xlat8.x : u_xlat43;
    u_xlat8.x = min(u_xlat8.z, u_xlat43);
    u_xlat43 = (u_xlatb9.z) ? u_xlat8.x : u_xlat43;
    u_xlat8.x = min(u_xlat8.w, u_xlat43);
    u_xlat43 = (u_xlatb9.w) ? u_xlat8.x : u_xlat43;
    u_xlat2 = u_xlat2 * vec4(u_xlat43);
    u_xlatb8.xy = lessThan(u_xlat7.yyyy, vec4(0.5, 1.5, 0.0, 0.0)).xy;
    u_xlat32.xy = u_xlat7.xx * vec2(-0.5, 0.5);
    u_xlat43 = (u_xlatb8.y) ? 0.0 : u_xlat32.y;
    u_xlat43 = (u_xlatb8.x) ? u_xlat32.x : u_xlat43;
    u_xlat8.x = (-u_xlat7.x) * 0.5 + u_xlat43;
    u_xlat8.y = u_xlat7.x * 0.5 + u_xlat43;
    u_xlat8.xy = u_xlatb0.x ? u_xlat8.xy : vec2(0.0, 0.0);
    u_xlatb43 = uint(gl_VertexID)<3u;
    u_xlatb32.x = gl_VertexID==3;
    u_xlati44 = gl_VertexID + int(0xFFFFFFFEu);
    u_xlati32.x = (u_xlatb32.x) ? 0 : u_xlati44;
    u_xlatu43 = (u_xlatb43) ? uint(gl_VertexID) : uint(u_xlati32.x);
    u_xlatb32.xy = equal(ivec4(u_xlatu43), ivec4(1, 2, 1, 2)).xy;
    u_xlatb32.x = u_xlatb32.y || u_xlatb32.x;
    u_xlatb43 = u_xlatu43>=2u;
    u_xlat9.y = (u_xlatb32.x) ? u_xlat5.z : u_xlat5.x;
    u_xlat9.x = (u_xlatb43) ? u_xlat5.w : u_xlat5.y;
    u_xlat5.x = sin(u_xlat3.z);
    u_xlat10 = cos(u_xlat3.z);
    u_xlat17.xy = (-u_xlat12.yx) + u_xlat9.xy;
    u_xlat5.xw = u_xlat5.xx * u_xlat17.xy;
    u_xlat11.x = u_xlat17.y * u_xlat10 + (-u_xlat5.x);
    u_xlat11.y = u_xlat17.x * u_xlat10 + u_xlat5.w;
    u_xlat12.xy = u_xlat12.xy + u_xlat11.xy;
    u_xlatb27 = 0.0<_DsGlobals.x;
    u_xlat27.x = (u_xlatb27) ? _DsGlobals.x : 1.0;
    u_xlat5.xy = u_xlat1.zw * vec2(0.5, 0.5) + u_xlat1.xy;
    u_xlat5.xy = (-u_xlat5.xy) + u_xlat9.yx;
    vs_TEXCOORD0.xy = u_xlat5.xy / u_xlat27.xx;
    u_xlat5.xy = u_xlat15.xz / u_xlat27.xx;
    vs_TEXCOORD2 = u_xlat2 / u_xlat27.xxxx;
    u_xlat2.xy = u_xlat8.xy / u_xlat27.xx;
    u_xlat2.xy = u_xlatb0.x ? u_xlat2.xy : vec2(0.0, 0.0);
    if(u_xlatb0.w){
        u_xlat8 = u_xlat6 * u_xlat1.zwzw + u_xlat1.xyxy;
        u_xlat0.xw = u_xlat7.yx * u_xlat1.wz + u_xlat1.yx;
        u_xlat1.xy = (-u_xlat8.yx) + u_xlat8.wz;
        u_xlat0.xw = (-u_xlat8.yx) + u_xlat0.xw;
        u_xlat25 = u_xlat0.w * u_xlat1.x;
        u_xlat25 = u_xlat1.y * u_xlat0.x + (-u_xlat25);
        u_xlatb37 = 9.99999968e-21<abs(u_xlat25);
        u_xlat26.xy = (-u_xlat8.yx) + u_xlat9.xy;
        u_xlat15.x = u_xlat0.w * u_xlat26.x;
        u_xlat27.x = u_xlat26.y * u_xlat0.x + (-u_xlat15.x);
        u_xlat38 = u_xlat1.x * u_xlat26.y;
        u_xlat27.y = u_xlat1.y * u_xlat26.x + (-u_xlat38);
        u_xlat26.xy = u_xlat27.xy / vec2(u_xlat25);
        vs_TEXCOORD0.zw = bool(u_xlatb37) ? u_xlat26.xy : vec2(0.0, 0.0);
        u_xlatu26 = uint(u_xlat7.z);
        u_xlat38 = float(u_xlatu4.x);
        u_xlat38 = u_xlat38 + 0.5;
        u_xlat5.z = u_xlat38 / _DsGlobals.w;
        u_xlat38 = max(_DsGlobals.x, 0.0);
        u_xlat7.xy = u_xlat0.xw * vec2(u_xlat38);
        u_xlat8.yz = u_xlat1.xy * vec2(u_xlat38);
        u_xlat7.z = (-u_xlat8.y);
        u_xlat0.xw = u_xlat7.xz / vec2(u_xlat25);
        u_xlat0.xw = bool(u_xlatb37) ? u_xlat0.xw : vec2(0.0, 0.0);
        u_xlat8.x = (-u_xlat7.y);
        u_xlat1.xy = u_xlat8.xz / vec2(u_xlat25);
        u_xlat1.xy = bool(u_xlatb37) ? u_xlat1.xy : vec2(0.0, 0.0);
        u_xlat1.xy = u_xlat1.xy * u_xlat1.xy;
        u_xlat0.xw = u_xlat0.xw * u_xlat0.xw + u_xlat1.xy;
        u_xlat0.xw = sqrt(u_xlat0.xw);
        vs_TEXCOORD3.xy = u_xlat0.xw * vec2(0.015625, 0.015625);
        vs_TEXCOORD3.z = 0.0;
        vs_TEXCOORD3.w = u_xlat3.x;
        u_xlatu4.x = u_xlatu26;
    } else {
        vs_TEXCOORD3.w = u_xlat3.x * u_xlat6.w;
        vs_TEXCOORD3.xyz = u_xlat6.xyz;
        vs_TEXCOORD0.zw = vec2(0.0, 0.0);
        u_xlat5.z = u_xlat2.x;
        u_xlatu4.x = 0u;
    }
    u_xlat1 = u_xlat12.yyyy * hlslcc_mtx4x4unity_ObjectToWorld[1];
    u_xlat0 = hlslcc_mtx4x4unity_ObjectToWorld[0] * u_xlat12.xxxx + u_xlat1;
    u_xlat0 = u_xlat0 + hlslcc_mtx4x4unity_ObjectToWorld[3];
    u_xlat1 = u_xlat0.yyyy * hlslcc_mtx4x4unity_MatrixVP[1];
    u_xlat1 = hlslcc_mtx4x4unity_MatrixVP[0] * u_xlat0.xxxx + u_xlat1;
    u_xlat1 = hlslcc_mtx4x4unity_MatrixVP[2] * u_xlat0.zzzz + u_xlat1;
    gl_Position = hlslcc_mtx4x4unity_MatrixVP[3] * u_xlat0.wwww + u_xlat1;
    u_xlat5.w = u_xlat2.y;
    vs_TEXCOORD1 = u_xlat5;
    vs_TEXCOORD4 = u_xlatu4.yxzw;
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
layout(location = 0) out highp vec4 SV_Target0;
float u_xlat0;
bvec2 u_xlatb0;
vec4 u_xlat1;
vec2 u_xlat2;
bvec2 u_xlatb2;
float u_xlat3;
bool u_xlatb3;
bvec2 u_xlatb4;
vec2 u_xlat5;
bvec2 u_xlatb5;
float u_xlat6;
bool u_xlatb6;
float u_xlat7;
bool u_xlatb7;
void main()
{
    u_xlatb0.xy = lessThan(vs_TEXCOORD0.yxyy, vec4(0.0, 0.0, 0.0, 0.0)).xy;
    u_xlat2.xy = (u_xlatb0.y) ? vs_TEXCOORD2.xw : vs_TEXCOORD2.yz;
    u_xlat0 = (u_xlatb0.x) ? u_xlat2.x : u_xlat2.y;
    u_xlat2.xy = abs(vs_TEXCOORD0.xy) + (-vs_TEXCOORD1.xy);
    u_xlat2.xy = vec2(u_xlat0) + u_xlat2.xy;
    u_xlat6 = max(u_xlat2.y, u_xlat2.x);
    u_xlat6 = min(u_xlat6, 0.0);
    u_xlat2.xy = max(u_xlat2.xy, vec2(0.0, 0.0));
    u_xlat2.x = dot(u_xlat2.xy, u_xlat2.xy);
    u_xlat2.x = sqrt(u_xlat2.x);
    u_xlat2.x = u_xlat2.x + u_xlat6;
    u_xlat0 = (-u_xlat0) + u_xlat2.x;
    u_xlatb2.xy = equal(ivec4(vs_TEXCOORD4.xxxx), ivec4(2, 1, 0, 0)).xy;
    u_xlat1.xy = vec2(u_xlat0) + (-vs_TEXCOORD1.wz);
    u_xlatb6 = 0.0<_DsGlobals.x;
    u_xlatb5.xy = greaterThanEqual(vec4(0.0, 0.0, 0.0, 0.0), u_xlat1.xyxy).xy;
    u_xlat5.x = (u_xlatb5.x) ? float(-0.5) : float(0.5);
    u_xlat5.y = (u_xlatb5.y) ? float(-0.5) : float(0.5);
    u_xlat1.xy = (bool(u_xlatb6)) ? u_xlat1.xy : u_xlat5.xy;
    u_xlat1.xy = (-u_xlat1.xy) + vec2(0.5, 0.5);
    u_xlat1.xy = clamp(u_xlat1.xy, 0.0, 1.0);
    u_xlat1.x = (-u_xlat1.y) + u_xlat1.x;
    u_xlat1.x = max(u_xlat1.x, 0.0);
    u_xlatb3 = 0.0>=u_xlat0;
    u_xlat3 = (u_xlatb3) ? -0.5 : 0.5;
    u_xlat0 = (u_xlatb6) ? u_xlat0 : u_xlat3;
    u_xlat0 = (-u_xlat0) + 0.5;
    u_xlat0 = clamp(u_xlat0, 0.0, 1.0);
    u_xlat0 = (u_xlatb2.x) ? u_xlat1.x : u_xlat0;
    if(u_xlatb2.y){
        u_xlatb2.x = int(vs_TEXCOORD4.y)==2;
        if(u_xlatb2.x){
            u_xlatb2.xy = greaterThanEqual(abs(vs_TEXCOORD0.wzww), vs_TEXCOORD3.yxyy).xy;
            u_xlat2.x = u_xlatb2.x ? float(1.0) : 0.0;
            u_xlat2.y = u_xlatb2.y ? float(1.0) : 0.0;
;
            u_xlat2.xy = u_xlat2.xy * vs_TEXCOORD0.wz;
            u_xlat6 = dot(u_xlat2.xy, u_xlat2.xy);
            u_xlatb6 = 0.0<u_xlat6;
            u_xlat1.x = min(abs(u_xlat2.y), abs(u_xlat2.x));
            u_xlat3 = max(abs(u_xlat2.y), abs(u_xlat2.x));
            u_xlat3 = float(1.0) / u_xlat3;
            u_xlat1.x = u_xlat3 * u_xlat1.x;
            u_xlat3 = u_xlat1.x * u_xlat1.x;
            u_xlat5.x = u_xlat3 * 0.0208350997 + -0.0851330012;
            u_xlat5.x = u_xlat3 * u_xlat5.x + 0.180141002;
            u_xlat5.x = u_xlat3 * u_xlat5.x + -0.330299497;
            u_xlat3 = u_xlat3 * u_xlat5.x + 0.999866009;
            u_xlat5.x = u_xlat3 * u_xlat1.x;
            u_xlatb7 = abs(u_xlat2.y)<abs(u_xlat2.x);
            u_xlat5.x = u_xlat5.x * -2.0 + 1.57079637;
            u_xlat5.x = u_xlatb7 ? u_xlat5.x : float(0.0);
            u_xlat1.x = u_xlat1.x * u_xlat3 + u_xlat5.x;
            u_xlatb3 = u_xlat2.y<(-u_xlat2.y);
            u_xlat3 = u_xlatb3 ? -3.14159274 : float(0.0);
            u_xlat1.x = u_xlat3 + u_xlat1.x;
            u_xlat3 = min(u_xlat2.y, u_xlat2.x);
            u_xlat2.x = max(u_xlat2.y, u_xlat2.x);
            u_xlatb4.x = u_xlat3<(-u_xlat3);
            u_xlatb2.x = u_xlat2.x>=(-u_xlat2.x);
            u_xlatb2.x = u_xlatb2.x && u_xlatb4.x;
            u_xlat2.x = (u_xlatb2.x) ? (-u_xlat1.x) : u_xlat1.x;
            u_xlat2.x = u_xlat2.x * 0.159154937;
            u_xlat2.x = fract(u_xlat2.x);
            u_xlat1.x = u_xlatb6 ? u_xlat2.x : float(0.0);
        } else {
            u_xlat2.x = dot(vs_TEXCOORD0.zw, vs_TEXCOORD0.zw);
            u_xlat2.x = sqrt(u_xlat2.x);
            u_xlat2.x = min(u_xlat2.x, 1.0);
            u_xlatb4.xy = equal(ivec4(vs_TEXCOORD4.yyyy), ivec4(1, 3, 1, 3)).xy;
            u_xlat5.x = abs(vs_TEXCOORD0.w) + abs(vs_TEXCOORD0.z);
            u_xlat5.x = min(u_xlat5.x, 1.0);
            u_xlat7 = vs_TEXCOORD0.z;
            u_xlat7 = clamp(u_xlat7, 0.0, 1.0);
            u_xlat6 = (u_xlatb4.y) ? u_xlat5.x : u_xlat7;
            u_xlat1.x = (u_xlatb4.x) ? u_xlat2.x : u_xlat6;
        }
        u_xlat1.y = vs_TEXCOORD1.z;
        u_xlat1 = textureLod(_DsGradientStrip, u_xlat1.xy, 0.0);
        u_xlat2.x = u_xlat1.w * vs_TEXCOORD3.w;
        SV_Target0.xyz = u_xlat1.xyz;
    } else {
        SV_Target0.xyz = vs_TEXCOORD3.xyz;
        u_xlat2.x = vs_TEXCOORD3.w;
    }
    SV_Target0.w = u_xlat0 * u_xlat2.x;
    return;
}

#endif
