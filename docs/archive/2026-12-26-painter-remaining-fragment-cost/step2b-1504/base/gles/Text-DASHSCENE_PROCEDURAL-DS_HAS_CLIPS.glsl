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

layout(std430, binding = 1) readonly buffer _DsPaints {
	_DsPaints_type _DsPaints_buf[];
};
 struct _DsExtents_type {
	uint[4] value;
};

layout(std430, binding = 2) readonly buffer _DsExtents {
	_DsExtents_type _DsExtents_buf[];
};
 struct _DsGlyphs_type {
	uint[4] value;
};

layout(std430, binding = 3) readonly buffer _DsGlyphs {
	_DsGlyphs_type _DsGlyphs_buf[];
};
 struct _DsInstances_type {
	uint[20] value;
};

layout(std430, binding = 4) readonly buffer _DsInstances {
	_DsInstances_type _DsInstances_buf[];
};
layout(location = 0) out highp vec4 vs_TEXCOORD0;
layout(location = 1) flat out highp vec4 vs_TEXCOORD1;
layout(location = 2) flat out highp vec4 vs_TEXCOORD2;
layout(location = 3) flat out highp vec4 vs_TEXCOORD3;
layout(location = 4) flat out highp uvec4 vs_TEXCOORD4;
layout(location = 5) out highp vec2 vs_TEXCOORD5;
vec4 u_xlat0;
ivec4 u_xlati0;
uint u_xlatu0;
bool u_xlatb0;
vec4 u_xlat1;
vec4 u_xlat2;
uint u_xlatu2;
vec4 u_xlat3;
uvec4 u_xlatu4;
vec4 u_xlat5;
vec4 u_xlat6;
vec4 u_xlat7;
ivec4 u_xlati7;
vec4 u_xlat8;
ivec2 u_xlati8;
bvec4 u_xlatb9;
vec2 u_xlat10;
float u_xlat12;
vec3 u_xlat13;
ivec2 u_xlati13;
uvec2 u_xlatu13;
bvec3 u_xlatb13;
float u_xlat20;
bool u_xlatb20;
vec2 u_xlat21;
bool u_xlatb22;
vec2 u_xlat26;
ivec2 u_xlati28;
float u_xlat30;
int u_xlati30;
uint u_xlatu30;
bool u_xlatb30;
float u_xlat32;
float u_xlat36;
void main()
{
    u_xlati0.x = gl_InstanceID + _DsFirstInstance;
    u_xlat1 = vec4(uintBitsToFloat(_DsInstances_buf[u_xlati0.x].value[(0 >> 2) + 0]), uintBitsToFloat(_DsInstances_buf[u_xlati0.x].value[(0 >> 2) + 1]), uintBitsToFloat(_DsInstances_buf[u_xlati0.x].value[(0 >> 2) + 2]), uintBitsToFloat(_DsInstances_buf[u_xlati0.x].value[(0 >> 2) + 3]));
    u_xlat2 = vec4(uintBitsToFloat(_DsInstances_buf[u_xlati0.x].value[(16 >> 2) + 0]), uintBitsToFloat(_DsInstances_buf[u_xlati0.x].value[(16 >> 2) + 1]), uintBitsToFloat(_DsInstances_buf[u_xlati0.x].value[(16 >> 2) + 2]), uintBitsToFloat(_DsInstances_buf[u_xlati0.x].value[(16 >> 2) + 3]));
    u_xlat3 = vec4(uintBitsToFloat(_DsInstances_buf[u_xlati0.x].value[(32 >> 2) + 0]), uintBitsToFloat(_DsInstances_buf[u_xlati0.x].value[(32 >> 2) + 1]), uintBitsToFloat(_DsInstances_buf[u_xlati0.x].value[(32 >> 2) + 2]), uintBitsToFloat(_DsInstances_buf[u_xlati0.x].value[(32 >> 2) + 3]));
    u_xlat10.xy = vec2(uintBitsToFloat(_DsInstances_buf[u_xlati0.x].value[(48 >> 2) + 0]), uintBitsToFloat(_DsInstances_buf[u_xlati0.x].value[(48 >> 2) + 1]));
    u_xlatu4 = uvec4(_DsInstances_buf[u_xlati0.x].value[(64 >> 2) + 1], _DsInstances_buf[u_xlati0.x].value[(64 >> 2) + 0], _DsInstances_buf[u_xlati0.x].value[(64 >> 2) + 2], _DsInstances_buf[u_xlati0.x].value[(64 >> 2) + 3]);
    u_xlat0.x = u_xlat3.y + _DsGlobals.x;
    u_xlat5.xy = (-u_xlat0.xx) + u_xlat1.xy;
    u_xlat6.xy = u_xlat1.zw + u_xlat1.xy;
    u_xlat5.zw = u_xlat0.xx + u_xlat6.xy;
    u_xlatu30 = uint(u_xlat3.w);
    u_xlatu13.x = u_xlatu30 >> (4u & uint(0x1F));
    u_xlati13.x = int(u_xlatu13.x) + int(0xFFFFFFFFu);
    u_xlat6 = vec4(uintBitsToFloat(_DsExtents_buf[u_xlati13.x].value[(0 >> 2) + 0]), uintBitsToFloat(_DsExtents_buf[u_xlati13.x].value[(0 >> 2) + 1]), uintBitsToFloat(_DsExtents_buf[u_xlati13.x].value[(0 >> 2) + 2]), uintBitsToFloat(_DsExtents_buf[u_xlati13.x].value[(0 >> 2) + 3]));
    u_xlati7 = ivec4(uvec4(u_xlatu30) & uvec4(1u, 2u, 4u, 8u));
    u_xlat13.xz = (-u_xlat0.xx) + u_xlat6.xy;
    u_xlat8.x = (u_xlati7.x != 0) ? u_xlat13.x : u_xlat6.x;
    u_xlat8.y = (u_xlati7.y != 0) ? u_xlat13.z : u_xlat6.y;
    u_xlat13.xz = u_xlat0.xx + u_xlat6.zw;
    u_xlat8.z = (u_xlati7.z != 0) ? u_xlat13.x : u_xlat6.z;
    u_xlat8.w = (u_xlati7.w != 0) ? u_xlat13.z : u_xlat6.w;
    u_xlat5 = (uint(u_xlatu30) != uint(0)) ? u_xlat8 : u_xlat5;
    u_xlatb0 = uint(gl_VertexID)<3u;
    u_xlatb30 = gl_VertexID==3;
    u_xlati13.x = gl_VertexID + int(0xFFFFFFFEu);
    u_xlati30 = (u_xlatb30) ? 0 : u_xlati13.x;
    u_xlatu0 = (u_xlatb0) ? uint(gl_VertexID) : uint(u_xlati30);
    u_xlatb13.xz = equal(ivec4(u_xlatu0), ivec4(1, 0, 2, 2)).xz;
    u_xlati0.w = int((uint(u_xlatb13.z) * 0xffffffffu) | (uint(u_xlatb13.x) * 0xffffffffu));
    u_xlati0.x = int((u_xlatu0>=2u) ? 0xFFFFFFFFu : uint(0));
    u_xlat6.x = (u_xlati0.x != 0) ? u_xlat5.w : u_xlat5.y;
    u_xlat6.y = (u_xlati0.w != 0) ? u_xlat5.z : u_xlat5.x;
    u_xlat0.x = sin(u_xlat3.z);
    u_xlat5.x = cos(u_xlat3.z);
    u_xlat13.xy = (-u_xlat10.yx) + u_xlat6.xy;
    u_xlat0.xw = u_xlat0.xx * u_xlat13.xy;
    u_xlat7.x = u_xlat13.y * u_xlat5.x + (-u_xlat0.x);
    u_xlat7.y = u_xlat13.x * u_xlat5.x + u_xlat0.w;
    u_xlat0.xy = u_xlat10.xy + u_xlat7.xy;
    u_xlatb20 = int(u_xlatu4.y)==3;
    if(u_xlatb20){
        u_xlati30 = int(u_xlatu4.x) << (1 & int(0x1F));
        u_xlat5 = vec4(uintBitsToFloat(_DsGlyphs_buf[u_xlati30].value[(0 >> 2) + 0]), uintBitsToFloat(_DsGlyphs_buf[u_xlati30].value[(0 >> 2) + 1]), uintBitsToFloat(_DsGlyphs_buf[u_xlati30].value[(0 >> 2) + 2]), uintBitsToFloat(_DsGlyphs_buf[u_xlati30].value[(0 >> 2) + 3]));
        u_xlati30 = int(bitfieldInsert(1, int(u_xlatu4.x), 1 & int(0x1F), 31));
        u_xlat7 = vec4(uintBitsToFloat(_DsGlyphs_buf[u_xlati30].value[(0 >> 2) + 0]), uintBitsToFloat(_DsGlyphs_buf[u_xlati30].value[(0 >> 2) + 1]), uintBitsToFloat(_DsGlyphs_buf[u_xlati30].value[(0 >> 2) + 2]), uintBitsToFloat(_DsGlyphs_buf[u_xlati30].value[(0 >> 2) + 3]));
    } else {
        u_xlatu13.xy = uvec2(_DsGlobals.yz);
        u_xlati28.x = int(u_xlatu4.x) + int(u_xlatu13.x);
        u_xlatb30 = int(u_xlatu4.y)==1;
        u_xlati8.x = int(u_xlatu4.x) * 12 + int(u_xlatu13.y);
        u_xlati8.y = int(1);
        u_xlati28.y = int(0);
        u_xlati13.xy = (bool(u_xlatb30)) ? u_xlati8.xy : u_xlati28.xy;
        u_xlat5 = vec4(uintBitsToFloat(_DsPaints_buf[u_xlati13.x].value[(0 >> 2) + 0]), uintBitsToFloat(_DsPaints_buf[u_xlati13.x].value[(0 >> 2) + 1]), uintBitsToFloat(_DsPaints_buf[u_xlati13.x].value[(0 >> 2) + 2]), uintBitsToFloat(_DsPaints_buf[u_xlati13.x].value[(0 >> 2) + 3]));
        u_xlati30 = u_xlati13.y + u_xlati13.x;
        u_xlat7 = vec4(uintBitsToFloat(_DsPaints_buf[u_xlati30].value[(0 >> 2) + 0]), uintBitsToFloat(_DsPaints_buf[u_xlati30].value[(0 >> 2) + 1]), uintBitsToFloat(_DsPaints_buf[u_xlati30].value[(0 >> 2) + 2]), uintBitsToFloat(_DsPaints_buf[u_xlati30].value[(0 >> 2) + 3]));
    }
    u_xlat30 = u_xlat3.x * u_xlat5.w;
    if(u_xlatb20){
        u_xlat8 = u_xlat2 * u_xlat7.xyxy;
        u_xlat13.xy = u_xlat7.xy * vec2(0.5, 0.5);
        u_xlat26.xy = (-u_xlat1.xy) + u_xlat6.yx;
        u_xlat26.xy = u_xlat26.xy / u_xlat1.zw;
        u_xlat20 = u_xlat8.z * u_xlat26.x;
        vs_TEXCOORD0.x = u_xlat2.x * u_xlat7.x + u_xlat20;
        u_xlat8.xyz = u_xlat8.wzw + u_xlat8.yxy;
        vs_TEXCOORD0.y = (-u_xlat26.y) * u_xlat8.w + u_xlat8.x;
        u_xlat13.xy = u_xlat2.xy * u_xlat7.xy + u_xlat13.xy;
        u_xlat26.xy = (-u_xlat7.xy) * vec2(0.5, 0.5) + u_xlat8.yz;
        vs_TEXCOORD2.xy = min(u_xlat13.xy, u_xlat26.xy);
        vs_TEXCOORD2.zw = max(u_xlat13.xy, u_xlat26.xy);
        u_xlatb20 = u_xlat7.w==0.0;
        vs_TEXCOORD3.w = (u_xlatb20) ? 0.0 : u_xlat30;
        vs_TEXCOORD0.zw = vec2(0.0, 0.0);
        vs_TEXCOORD3.xyz = u_xlat5.xyz;
        u_xlat7.x = 0.0;
        u_xlat13.xyz = u_xlat7.xxz;
        u_xlatu4.x = 0u;
    } else {
        u_xlatb20 = 0.0<_DsGlobals.x;
        u_xlat20 = (u_xlatb20) ? _DsGlobals.x : 1.0;
        u_xlat26.xy = u_xlat1.zw * vec2(0.5, 0.5);
        u_xlat8.xy = u_xlat1.zw * vec2(0.5, 0.5) + u_xlat1.xy;
        u_xlat8.xy = u_xlat6.yx + (-u_xlat8.xy);
        vs_TEXCOORD0.xy = u_xlat8.xy / vec2(u_xlat20);
        u_xlat13.xy = u_xlat26.xy / vec2(u_xlat20);
        u_xlat8 = u_xlat2.ywzx + u_xlat2.xzyw;
        u_xlatb9 = lessThan(vec4(0.0, 0.0, 0.0, 0.0), u_xlat8);
        u_xlat8 = u_xlat1.zzww / u_xlat8;
        u_xlat26.x = min(u_xlat8.x, 1.0);
        u_xlat26.x = (u_xlatb9.x) ? u_xlat26.x : 1.0;
        u_xlat36 = min(u_xlat8.y, u_xlat26.x);
        u_xlat26.x = (u_xlatb9.y) ? u_xlat36 : u_xlat26.x;
        u_xlat36 = min(u_xlat8.z, u_xlat26.x);
        u_xlat26.x = (u_xlatb9.z) ? u_xlat36 : u_xlat26.x;
        u_xlat36 = min(u_xlat8.w, u_xlat26.x);
        u_xlat26.x = (u_xlatb9.w) ? u_xlat36 : u_xlat26.x;
        u_xlat2 = u_xlat2 * u_xlat26.xxxx;
        vs_TEXCOORD2 = u_xlat2 / vec4(u_xlat20);
        u_xlatb20 = int(u_xlatu4.y)==1;
        if(u_xlatb20){
            u_xlat2 = u_xlat5 * u_xlat1.zwzw + u_xlat1.xyxy;
            u_xlat1.xy = u_xlat7.yx * u_xlat1.wz + u_xlat1.yx;
            u_xlat21.xy = (-u_xlat2.yx) + u_xlat2.wz;
            u_xlat1.xy = (-u_xlat2.yx) + u_xlat1.xy;
            u_xlat20 = u_xlat1.y * u_xlat21.x;
            u_xlat20 = u_xlat21.y * u_xlat1.x + (-u_xlat20);
            u_xlatb22 = 9.99999968e-21<abs(u_xlat20);
            u_xlat2.xy = (-u_xlat2.yx) + u_xlat6.xy;
            u_xlat32 = u_xlat1.y * u_xlat2.x;
            u_xlat26.x = u_xlat2.y * u_xlat1.x + (-u_xlat32);
            u_xlat12 = u_xlat21.x * u_xlat2.y;
            u_xlat26.y = u_xlat21.y * u_xlat2.x + (-u_xlat12);
            u_xlat2.xy = u_xlat26.xy / vec2(u_xlat20);
            vs_TEXCOORD0.zw = bool(u_xlatb22) ? u_xlat2.xy : vec2(0.0, 0.0);
            u_xlatu2 = uint(u_xlat7.z);
            u_xlat12 = float(u_xlatu4.x);
            u_xlat12 = u_xlat12 + 0.5;
            u_xlat13.z = u_xlat12 / _DsGlobals.w;
            u_xlat12 = max(_DsGlobals.x, 0.0);
            u_xlat6.xy = u_xlat1.xy * vec2(u_xlat12);
            u_xlat1.yz = u_xlat21.xy * vec2(u_xlat12);
            u_xlat6.z = (-u_xlat1.y);
            u_xlat1.yw = u_xlat6.xz / vec2(u_xlat20);
            u_xlat1.x = (-u_xlat6.y);
            u_xlat1.xz = u_xlat1.xz / vec2(u_xlat20);
            u_xlat1 = bool(u_xlatb22) ? u_xlat1 : vec4(0.0, 0.0, 0.0, 0.0);
            u_xlat1.xz = u_xlat1.xz * u_xlat1.xz;
            u_xlat1.xy = u_xlat1.yw * u_xlat1.yw + u_xlat1.xz;
            u_xlat1.xy = sqrt(u_xlat1.xy);
            vs_TEXCOORD3.xy = u_xlat1.xy * vec2(0.015625, 0.015625);
            vs_TEXCOORD3.z = 0.0;
            vs_TEXCOORD3.w = u_xlat3.x;
            u_xlatu4.x = u_xlatu2;
        } else {
            vs_TEXCOORD3.xyz = u_xlat5.xyz;
            vs_TEXCOORD3.w = u_xlat30;
            vs_TEXCOORD0.zw = vec2(0.0, 0.0);
            u_xlat13.z = 0.0;
            u_xlatu4.x = 0u;
        }
    }
    u_xlat1 = u_xlat0.yyyy * hlslcc_mtx4x4unity_ObjectToWorld[1];
    u_xlat1 = hlslcc_mtx4x4unity_ObjectToWorld[0] * u_xlat0.xxxx + u_xlat1;
    u_xlat1 = u_xlat1 + hlslcc_mtx4x4unity_ObjectToWorld[3];
    u_xlat2 = u_xlat1.yyyy * hlslcc_mtx4x4unity_MatrixVP[1];
    u_xlat2 = hlslcc_mtx4x4unity_MatrixVP[0] * u_xlat1.xxxx + u_xlat2;
    u_xlat2 = hlslcc_mtx4x4unity_MatrixVP[2] * u_xlat1.zzzz + u_xlat2;
    gl_Position = hlslcc_mtx4x4unity_MatrixVP[3] * u_xlat1.wwww + u_xlat2;
    vs_TEXCOORD1.xyz = u_xlat13.xyz;
    vs_TEXCOORD1.w = 0.0;
    vs_TEXCOORD4 = u_xlatu4.yxzw;
    vs_TEXCOORD5.xy = u_xlat0.xy;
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
UNITY_LOCATION(0) uniform highp sampler2D _DsGradientStrip;
UNITY_LOCATION(1) uniform highp sampler2D _DsAtlas;
layout(location = 0) in highp  vec4 vs_TEXCOORD0;
layout(location = 1) flat in highp  vec4 vs_TEXCOORD1;
layout(location = 2) flat in highp  vec4 vs_TEXCOORD2;
layout(location = 3) flat in highp  vec4 vs_TEXCOORD3;
layout(location = 4) flat in highp  uvec4 vs_TEXCOORD4;
layout(location = 5) in highp  vec2 vs_TEXCOORD5;
layout(location = 0) out highp vec4 SV_Target0;
vec3 u_xlat0;
bool u_xlatb0;
vec4 u_xlat1;
uint u_xlatu1;
bool u_xlatb1;
vec4 u_xlat2;
bvec2 u_xlatb2;
vec4 u_xlat3;
vec4 u_xlat4;
bvec4 u_xlatb5;
float u_xlat6;
vec2 u_xlat7;
int u_xlati7;
bool u_xlatb7;
vec2 u_xlat12;
bvec2 u_xlatb12;
float u_xlat13;
int u_xlati13;
bvec2 u_xlatb13;
float u_xlat18;
bool u_xlatb18;
float u_xlat19;
void main()
{
    u_xlatb0 = int(vs_TEXCOORD4.x)==3;
    if(u_xlatb0){
        u_xlat0.xy = max(vs_TEXCOORD0.xy, vs_TEXCOORD2.xy);
        u_xlat0.xy = min(u_xlat0.xy, vs_TEXCOORD2.zw);
        u_xlat0.xyz = textureLod(_DsAtlas, u_xlat0.xy, 0.0).xyz;
        u_xlat18 = min(u_xlat0.y, u_xlat0.x);
        u_xlat0.x = max(u_xlat0.y, u_xlat0.x);
        u_xlat0.x = min(u_xlat0.z, u_xlat0.x);
        u_xlat0.x = max(u_xlat0.x, u_xlat18);
        u_xlat0.x = u_xlat0.x + -0.5;
        u_xlat0.x = u_xlat0.x * vs_TEXCOORD1.z + 0.5;
        u_xlat0.x = clamp(u_xlat0.x, 0.0, 1.0);
        SV_Target0.xyz = vs_TEXCOORD3.xyz;
        u_xlat6 = vs_TEXCOORD3.w;
    } else {
        u_xlatb12.xy = lessThan(vs_TEXCOORD0.yxyx, vec4(0.0, 0.0, 0.0, 0.0)).xy;
        u_xlat1.xy = (u_xlatb12.y) ? vs_TEXCOORD2.xw : vs_TEXCOORD2.yz;
        u_xlat12.x = (u_xlatb12.x) ? u_xlat1.x : u_xlat1.y;
        u_xlat1.xy = abs(vs_TEXCOORD0.xy) + (-vs_TEXCOORD1.xy);
        u_xlat1.xy = u_xlat12.xx + u_xlat1.xy;
        u_xlat18 = max(u_xlat1.y, u_xlat1.x);
        u_xlat18 = min(u_xlat18, 0.0);
        u_xlat1.xy = max(u_xlat1.xy, vec2(0.0, 0.0));
        u_xlat1.x = dot(u_xlat1.xy, u_xlat1.xy);
        u_xlat1.x = sqrt(u_xlat1.x);
        u_xlat18 = u_xlat18 + u_xlat1.x;
        u_xlat12.x = (-u_xlat12.x) + u_xlat18;
        u_xlatb18 = 0.0<_DsGlobals.x;
        u_xlatb1 = 0.0>=u_xlat12.x;
        u_xlat1.x = (u_xlatb1) ? -0.5 : 0.5;
        u_xlat12.x = (u_xlatb18) ? u_xlat12.x : u_xlat1.x;
        u_xlat0.x = (-u_xlat12.x) + 0.5;
        u_xlat0.x = clamp(u_xlat0.x, 0.0, 1.0);
        u_xlatb12.x = int(vs_TEXCOORD4.x)==1;
        if(u_xlatb12.x){
            u_xlatb12.x = int(vs_TEXCOORD4.y)==2;
            if(u_xlatb12.x){
                u_xlatb12.xy = greaterThanEqual(abs(vs_TEXCOORD0.wzwz), vs_TEXCOORD3.yxyx).xy;
                u_xlat12.x = u_xlatb12.x ? float(1.0) : 0.0;
                u_xlat12.y = u_xlatb12.y ? float(1.0) : 0.0;
;
                u_xlat12.xy = u_xlat12.xy * vs_TEXCOORD0.wz;
                u_xlat1.x = dot(u_xlat12.xy, u_xlat12.xy);
                u_xlatb1 = 0.0<u_xlat1.x;
                u_xlat7.x = min(abs(u_xlat12.y), abs(u_xlat12.x));
                u_xlat13 = max(abs(u_xlat12.y), abs(u_xlat12.x));
                u_xlat13 = float(1.0) / u_xlat13;
                u_xlat7.x = u_xlat13 * u_xlat7.x;
                u_xlat13 = u_xlat7.x * u_xlat7.x;
                u_xlat19 = u_xlat13 * 0.0208350997 + -0.0851330012;
                u_xlat19 = u_xlat13 * u_xlat19 + 0.180141002;
                u_xlat19 = u_xlat13 * u_xlat19 + -0.330299497;
                u_xlat13 = u_xlat13 * u_xlat19 + 0.999866009;
                u_xlat19 = u_xlat13 * u_xlat7.x;
                u_xlatb2.x = abs(u_xlat12.y)<abs(u_xlat12.x);
                u_xlat19 = u_xlat19 * -2.0 + 1.57079637;
                u_xlat19 = u_xlatb2.x ? u_xlat19 : float(0.0);
                u_xlat7.x = u_xlat7.x * u_xlat13 + u_xlat19;
                u_xlatb13.x = u_xlat12.y<(-u_xlat12.y);
                u_xlat13 = u_xlatb13.x ? -3.14159274 : float(0.0);
                u_xlat7.x = u_xlat13 + u_xlat7.x;
                u_xlat13 = min(u_xlat12.y, u_xlat12.x);
                u_xlat12.x = max(u_xlat12.y, u_xlat12.x);
                u_xlatb18 = u_xlat13<(-u_xlat13);
                u_xlatb12.x = u_xlat12.x>=(-u_xlat12.x);
                u_xlatb12.x = u_xlatb12.x && u_xlatb18;
                u_xlat12.x = (u_xlatb12.x) ? (-u_xlat7.x) : u_xlat7.x;
                u_xlat12.x = u_xlat12.x * 0.159154937;
                u_xlat12.x = fract(u_xlat12.x);
                u_xlat1.x = u_xlatb1 ? u_xlat12.x : float(0.0);
            } else {
                u_xlat12.x = dot(vs_TEXCOORD0.zw, vs_TEXCOORD0.zw);
                u_xlat12.x = sqrt(u_xlat12.x);
                u_xlatb13.xy = equal(ivec4(vs_TEXCOORD4.yyyy), ivec4(1, 3, 1, 3)).xy;
                u_xlat12.y = abs(vs_TEXCOORD0.w) + abs(vs_TEXCOORD0.z);
                u_xlat12.xy = min(u_xlat12.xy, vec2(1.0, 1.0));
                u_xlat2.x = vs_TEXCOORD0.z;
                u_xlat2.x = clamp(u_xlat2.x, 0.0, 1.0);
                u_xlat18 = (u_xlatb13.y) ? u_xlat12.y : u_xlat2.x;
                u_xlat1.x = (u_xlatb13.x) ? u_xlat12.x : u_xlat18;
            }
            u_xlat1.y = vs_TEXCOORD1.z;
            u_xlat1 = textureLod(_DsGradientStrip, u_xlat1.xy, 0.0);
            u_xlat6 = u_xlat1.w * vs_TEXCOORD3.w;
            SV_Target0.xyz = u_xlat1.xyz;
        } else {
            SV_Target0.xyz = vs_TEXCOORD3.xyz;
            u_xlat6 = vs_TEXCOORD3.w;
        }
    }
    u_xlatb12.x = 0.0<_DsGlobals.x;
    u_xlat18 = 1.0;
    for(uint u_xlatu_loop_1 = 0u ; u_xlatu_loop_1<vs_TEXCOORD4.w ; u_xlatu_loop_1++)
    {
        u_xlati7 = int(u_xlatu_loop_1) + int(vs_TEXCOORD4.z);
        u_xlati13 = u_xlati7 << (1 & int(0x1F));
        u_xlat2 = vec4(uintBitsToFloat(_DsClipBoxes_buf[u_xlati13].value[(0 >> 2) + 0]), uintBitsToFloat(_DsClipBoxes_buf[u_xlati13].value[(0 >> 2) + 1]), uintBitsToFloat(_DsClipBoxes_buf[u_xlati13].value[(0 >> 2) + 2]), uintBitsToFloat(_DsClipBoxes_buf[u_xlati13].value[(0 >> 2) + 3]));
        u_xlati7 = int(bitfieldInsert(1, u_xlati7, 1 & int(0x1F), 31));
        u_xlat3 = vec4(uintBitsToFloat(_DsClipBoxes_buf[u_xlati7].value[(0 >> 2) + 0]), uintBitsToFloat(_DsClipBoxes_buf[u_xlati7].value[(0 >> 2) + 1]), uintBitsToFloat(_DsClipBoxes_buf[u_xlati7].value[(0 >> 2) + 2]), uintBitsToFloat(_DsClipBoxes_buf[u_xlati7].value[(0 >> 2) + 3]));
        u_xlat7.xy = u_xlat2.zw * vec2(0.5, 0.5) + u_xlat2.xy;
        u_xlat7.xy = (-u_xlat7.xy) + vs_TEXCOORD5.xy;
        u_xlat4 = u_xlat3.ywzx + u_xlat3.xzyw;
        u_xlatb5 = lessThan(vec4(0.0, 0.0, 0.0, 0.0), u_xlat4);
        u_xlat4 = u_xlat2.zzww / u_xlat4;
        u_xlat19 = min(u_xlat4.x, 1.0);
        u_xlat19 = (u_xlatb5.x) ? u_xlat19 : 1.0;
        u_xlat2.x = min(u_xlat4.y, u_xlat19);
        u_xlat19 = (u_xlatb5.y) ? u_xlat2.x : u_xlat19;
        u_xlat2.x = min(u_xlat4.z, u_xlat19);
        u_xlat19 = (u_xlatb5.z) ? u_xlat2.x : u_xlat19;
        u_xlat2.x = min(u_xlat4.w, u_xlat19);
        u_xlat19 = (u_xlatb5.w) ? u_xlat2.x : u_xlat19;
        u_xlat3 = vec4(u_xlat19) * u_xlat3;
        u_xlatb2.xy = lessThan(u_xlat7.yxyy, vec4(0.0, 0.0, 0.0, 0.0)).xy;
        u_xlat3.xy = (u_xlatb2.y) ? u_xlat3.xw : u_xlat3.yz;
        u_xlat19 = (u_xlatb2.x) ? u_xlat3.x : u_xlat3.y;
        u_xlat7.xy = (-u_xlat2.zw) * vec2(0.5, 0.5) + abs(u_xlat7.xy);
        u_xlat7.xy = vec2(u_xlat19) + u_xlat7.xy;
        u_xlat2.x = max(u_xlat7.y, u_xlat7.x);
        u_xlat2.x = min(u_xlat2.x, 0.0);
        u_xlat7.xy = max(u_xlat7.xy, vec2(0.0, 0.0));
        u_xlat7.x = dot(u_xlat7.xy, u_xlat7.xy);
        u_xlat7.x = sqrt(u_xlat7.x);
        u_xlat7.x = u_xlat7.x + u_xlat2.x;
        u_xlat7.x = (-u_xlat19) + u_xlat7.x;
        u_xlatb13.x = 0.0>=u_xlat7.x;
        u_xlat13 = u_xlatb13.x ? 1.0 : float(0.0);
        u_xlat7.x = u_xlat7.x / _DsGlobals.x;
        u_xlat7.x = (-u_xlat7.x) + 0.5;
        u_xlat7.x = clamp(u_xlat7.x, 0.0, 1.0);
        u_xlat7.x = (u_xlatb12.x) ? u_xlat7.x : u_xlat13;
        u_xlat18 = min(u_xlat18, u_xlat7.x);
    }
    u_xlat0.x = u_xlat18 * u_xlat0.x;
    SV_Target0.w = u_xlat0.x * u_xlat6;
    return;
}

#endif
