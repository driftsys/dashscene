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
 struct _DsStrokes_type {
	uint[4] value;
};

layout(std430, binding = 2) readonly buffer _DsStrokes {
	_DsStrokes_type _DsStrokes_buf[];
};
 struct _DsExtents_type {
	uint[4] value;
};

layout(std430, binding = 3) readonly buffer _DsExtents {
	_DsExtents_type _DsExtents_buf[];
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
bvec2 u_xlatb2;
vec4 u_xlat3;
uvec4 u_xlatu4;
vec4 u_xlat5;
vec4 u_xlat6;
vec3 u_xlat7;
ivec4 u_xlati7;
vec4 u_xlat8;
ivec2 u_xlati8;
vec4 u_xlat9;
bvec4 u_xlatb10;
vec2 u_xlat11;
float u_xlat13;
vec3 u_xlat14;
int u_xlati14;
uint u_xlatu14;
bvec3 u_xlatb14;
vec2 u_xlat22;
bool u_xlatb22;
vec2 u_xlat23;
vec2 u_xlat24;
vec2 u_xlat25;
vec2 u_xlat28;
ivec2 u_xlati28;
uvec2 u_xlatu28;
ivec2 u_xlati30;
float u_xlat33;
int u_xlati33;
uint u_xlatu33;
bool u_xlatb33;
bool u_xlatb35;
float u_xlat36;
void main()
{
    u_xlati0.x = gl_InstanceID + _DsFirstInstance;
    u_xlat1 = vec4(uintBitsToFloat(_DsInstances_buf[u_xlati0.x].value[(0 >> 2) + 0]), uintBitsToFloat(_DsInstances_buf[u_xlati0.x].value[(0 >> 2) + 1]), uintBitsToFloat(_DsInstances_buf[u_xlati0.x].value[(0 >> 2) + 2]), uintBitsToFloat(_DsInstances_buf[u_xlati0.x].value[(0 >> 2) + 3]));
    u_xlat2 = vec4(uintBitsToFloat(_DsInstances_buf[u_xlati0.x].value[(16 >> 2) + 0]), uintBitsToFloat(_DsInstances_buf[u_xlati0.x].value[(16 >> 2) + 1]), uintBitsToFloat(_DsInstances_buf[u_xlati0.x].value[(16 >> 2) + 2]), uintBitsToFloat(_DsInstances_buf[u_xlati0.x].value[(16 >> 2) + 3]));
    u_xlat3 = vec4(uintBitsToFloat(_DsInstances_buf[u_xlati0.x].value[(32 >> 2) + 0]), uintBitsToFloat(_DsInstances_buf[u_xlati0.x].value[(32 >> 2) + 1]), uintBitsToFloat(_DsInstances_buf[u_xlati0.x].value[(32 >> 2) + 2]), uintBitsToFloat(_DsInstances_buf[u_xlati0.x].value[(32 >> 2) + 3]));
    u_xlat11.xy = vec2(uintBitsToFloat(_DsInstances_buf[u_xlati0.x].value[(48 >> 2) + 0]), uintBitsToFloat(_DsInstances_buf[u_xlati0.x].value[(48 >> 2) + 1]));
    u_xlatu4 = uvec4(_DsInstances_buf[u_xlati0.x].value[(64 >> 2) + 1], _DsInstances_buf[u_xlati0.x].value[(64 >> 2) + 0], _DsInstances_buf[u_xlati0.x].value[(64 >> 2) + 2], _DsInstances_buf[u_xlati0.x].value[(64 >> 2) + 3]);
    u_xlat0.x = u_xlat3.y + _DsGlobals.x;
    u_xlat5.xy = (-u_xlat0.xx) + u_xlat1.xy;
    u_xlat6.xy = u_xlat1.zw + u_xlat1.xy;
    u_xlat5.zw = u_xlat0.xx + u_xlat6.xy;
    u_xlatu33 = uint(u_xlat3.w);
    u_xlatu14 = u_xlatu33 >> (4u & uint(0x1F));
    u_xlati14 = int(u_xlatu14) + int(0xFFFFFFFFu);
    u_xlat6 = vec4(uintBitsToFloat(_DsExtents_buf[u_xlati14].value[(0 >> 2) + 0]), uintBitsToFloat(_DsExtents_buf[u_xlati14].value[(0 >> 2) + 1]), uintBitsToFloat(_DsExtents_buf[u_xlati14].value[(0 >> 2) + 2]), uintBitsToFloat(_DsExtents_buf[u_xlati14].value[(0 >> 2) + 3]));
    u_xlati7 = ivec4(uvec4(u_xlatu33) & uvec4(1u, 2u, 4u, 8u));
    u_xlat14.xz = (-u_xlat0.xx) + u_xlat6.xy;
    u_xlat8.x = (u_xlati7.x != 0) ? u_xlat14.x : u_xlat6.x;
    u_xlat8.y = (u_xlati7.y != 0) ? u_xlat14.z : u_xlat6.y;
    u_xlat14.xz = u_xlat0.xx + u_xlat6.zw;
    u_xlat8.z = (u_xlati7.z != 0) ? u_xlat14.x : u_xlat6.z;
    u_xlat8.w = (u_xlati7.w != 0) ? u_xlat14.z : u_xlat6.w;
    u_xlat5 = (uint(u_xlatu33) != uint(0)) ? u_xlat8 : u_xlat5;
    u_xlatb0 = uint(gl_VertexID)<3u;
    u_xlatb33 = gl_VertexID==3;
    u_xlati14 = gl_VertexID + int(0xFFFFFFFEu);
    u_xlati33 = (u_xlatb33) ? 0 : u_xlati14;
    u_xlatu0 = (u_xlatb0) ? uint(gl_VertexID) : uint(u_xlati33);
    u_xlatb14.xz = equal(ivec4(u_xlatu0), ivec4(1, 0, 2, 2)).xz;
    u_xlati0.w = int((uint(u_xlatb14.z) * 0xffffffffu) | (uint(u_xlatb14.x) * 0xffffffffu));
    u_xlati0.x = int((u_xlatu0>=2u) ? 0xFFFFFFFFu : uint(0));
    u_xlat6.x = (u_xlati0.x != 0) ? u_xlat5.w : u_xlat5.y;
    u_xlat6.y = (u_xlati0.w != 0) ? u_xlat5.z : u_xlat5.x;
    u_xlat0.x = sin(u_xlat3.z);
    u_xlat5.x = cos(u_xlat3.z);
    u_xlat14.xy = (-u_xlat11.yx) + u_xlat6.xy;
    u_xlat0.xw = u_xlat0.xx * u_xlat14.xy;
    u_xlat7.x = u_xlat14.y * u_xlat5.x + (-u_xlat0.x);
    u_xlat7.y = u_xlat14.x * u_xlat5.x + u_xlat0.w;
    u_xlat0.xy = u_xlat11.xy + u_xlat7.xy;
    u_xlatb22 = 0.0<_DsGlobals.x;
    u_xlat22.x = (u_xlatb22) ? _DsGlobals.x : 1.0;
    u_xlatb14.xy = equal(ivec4(u_xlatu4.yyyy), ivec4(2, 1, 0, 0)).xy;
    if(u_xlatb14.x){
        u_xlati33 = int(u_xlatu4.x) << (1 & int(0x1F));
        u_xlat5 = vec4(uintBitsToFloat(_DsStrokes_buf[u_xlati33].value[(0 >> 2) + 0]), uintBitsToFloat(_DsStrokes_buf[u_xlati33].value[(0 >> 2) + 1]), uintBitsToFloat(_DsStrokes_buf[u_xlati33].value[(0 >> 2) + 2]), uintBitsToFloat(_DsStrokes_buf[u_xlati33].value[(0 >> 2) + 3]));
        u_xlati33 = int(bitfieldInsert(1, int(u_xlatu4.x), 1 & int(0x1F), 31));
        u_xlat7.xyz = vec3(uintBitsToFloat(_DsStrokes_buf[u_xlati33].value[(0 >> 2) + 0]), uintBitsToFloat(_DsStrokes_buf[u_xlati33].value[(0 >> 2) + 1]), uintBitsToFloat(_DsStrokes_buf[u_xlati33].value[(0 >> 2) + 2]));
    } else {
        u_xlatu28.xy = uvec2(_DsGlobals.yz);
        u_xlati30.x = int(u_xlatu4.x) + int(u_xlatu28.x);
        u_xlatb33 = int(u_xlatu4.y)==1;
        u_xlati8.x = int(u_xlatu4.x) * 12 + int(u_xlatu28.y);
        u_xlati8.y = int(1);
        u_xlati30.y = int(0);
        u_xlati28.xy = (bool(u_xlatb33)) ? u_xlati8.xy : u_xlati30.xy;
        u_xlat5 = vec4(uintBitsToFloat(_DsPaints_buf[u_xlati28.x].value[(0 >> 2) + 0]), uintBitsToFloat(_DsPaints_buf[u_xlati28.x].value[(0 >> 2) + 1]), uintBitsToFloat(_DsPaints_buf[u_xlati28.x].value[(0 >> 2) + 2]), uintBitsToFloat(_DsPaints_buf[u_xlati28.x].value[(0 >> 2) + 3]));
        u_xlati33 = u_xlati28.y + u_xlati28.x;
        u_xlat7.xyz = vec3(uintBitsToFloat(_DsPaints_buf[u_xlati33].value[(0 >> 2) + 0]), uintBitsToFloat(_DsPaints_buf[u_xlati33].value[(0 >> 2) + 1]), uintBitsToFloat(_DsPaints_buf[u_xlati33].value[(0 >> 2) + 2]));
    }
    u_xlat28.xy = u_xlat1.zw * vec2(0.5, 0.5);
    u_xlat8.xy = u_xlat1.zw * vec2(0.5, 0.5) + u_xlat1.xy;
    u_xlat8.xy = u_xlat6.yx + (-u_xlat8.xy);
    vs_TEXCOORD0.xy = u_xlat8.xy / u_xlat22.xx;
    u_xlat8.xy = u_xlat28.xy / u_xlat22.xx;
    u_xlat9 = u_xlat2.ywzx + u_xlat2.xzyw;
    u_xlatb10 = lessThan(vec4(0.0, 0.0, 0.0, 0.0), u_xlat9);
    u_xlat9 = u_xlat1.zzww / u_xlat9;
    u_xlat33 = min(u_xlat9.x, 1.0);
    u_xlat33 = (u_xlatb10.x) ? u_xlat33 : 1.0;
    u_xlat36 = min(u_xlat9.y, u_xlat33);
    u_xlat33 = (u_xlatb10.y) ? u_xlat36 : u_xlat33;
    u_xlat36 = min(u_xlat9.z, u_xlat33);
    u_xlat33 = (u_xlatb10.z) ? u_xlat36 : u_xlat33;
    u_xlat36 = min(u_xlat9.w, u_xlat33);
    u_xlat33 = (u_xlatb10.w) ? u_xlat36 : u_xlat33;
    u_xlat2 = vec4(u_xlat33) * u_xlat2;
    vs_TEXCOORD2 = u_xlat2 / u_xlat22.xxxx;
    u_xlatb2.xy = lessThan(u_xlat7.yyyy, vec4(0.5, 1.5, 0.0, 0.0)).xy;
    u_xlat24.xy = u_xlat7.xx * vec2(-0.5, 0.5);
    u_xlat33 = (u_xlatb2.y) ? 0.0 : u_xlat24.y;
    u_xlat33 = (u_xlatb2.x) ? u_xlat24.x : u_xlat33;
    u_xlat2.x = (-u_xlat7.x) * 0.5 + u_xlat33;
    u_xlat2.y = u_xlat7.x * 0.5 + u_xlat33;
    u_xlat22.xy = u_xlat2.xy / u_xlat22.xx;
    u_xlat22.xy = u_xlatb14.x ? u_xlat22.xy : vec2(0.0, 0.0);
    if(u_xlatb14.y){
        u_xlat2 = u_xlat5 * u_xlat1.zwzw + u_xlat1.xyxy;
        u_xlat1.xy = u_xlat7.yx * u_xlat1.wz + u_xlat1.yx;
        u_xlat23.xy = (-u_xlat2.yx) + u_xlat2.wz;
        u_xlat1.xy = (-u_xlat2.yx) + u_xlat1.xy;
        u_xlat24.x = u_xlat1.y * u_xlat23.x;
        u_xlat24.x = u_xlat23.y * u_xlat1.x + (-u_xlat24.x);
        u_xlatb35 = 9.99999968e-21<abs(u_xlat24.x);
        u_xlat2.xy = (-u_xlat2.yx) + u_xlat6.xy;
        u_xlat14.x = u_xlat1.y * u_xlat2.x;
        u_xlat25.x = u_xlat2.y * u_xlat1.x + (-u_xlat14.x);
        u_xlat13 = u_xlat23.x * u_xlat2.y;
        u_xlat25.y = u_xlat23.y * u_xlat2.x + (-u_xlat13);
        u_xlat2.xy = u_xlat25.xy / u_xlat24.xx;
        vs_TEXCOORD0.zw = bool(u_xlatb35) ? u_xlat2.xy : vec2(0.0, 0.0);
        u_xlatu2 = uint(u_xlat7.z);
        u_xlat13 = float(u_xlatu4.x);
        u_xlat13 = u_xlat13 + 0.5;
        u_xlat8.z = u_xlat13 / _DsGlobals.w;
        u_xlat13 = max(_DsGlobals.x, 0.0);
        u_xlat6.xy = u_xlat1.xy * vec2(u_xlat13);
        u_xlat1.yz = u_xlat23.xy * vec2(u_xlat13);
        u_xlat6.z = (-u_xlat1.y);
        u_xlat1.yw = u_xlat6.xz / u_xlat24.xx;
        u_xlat1.x = (-u_xlat6.y);
        u_xlat1.xz = u_xlat1.xz / u_xlat24.xx;
        u_xlat1 = bool(u_xlatb35) ? u_xlat1 : vec4(0.0, 0.0, 0.0, 0.0);
        u_xlat1.xz = u_xlat1.xz * u_xlat1.xz;
        u_xlat1.xy = u_xlat1.yw * u_xlat1.yw + u_xlat1.xz;
        u_xlat1.xy = sqrt(u_xlat1.xy);
        vs_TEXCOORD3.xy = u_xlat1.xy * vec2(0.015625, 0.015625);
        vs_TEXCOORD3.z = 0.0;
        vs_TEXCOORD3.w = u_xlat3.x;
        u_xlatu4.x = u_xlatu2;
    } else {
        vs_TEXCOORD3.w = u_xlat3.x * u_xlat5.w;
        vs_TEXCOORD3.xyz = u_xlat5.xyz;
        vs_TEXCOORD0.zw = vec2(0.0, 0.0);
        u_xlat8.z = u_xlat22.x;
        u_xlatu4.x = 0u;
    }
    u_xlat1 = u_xlat0.yyyy * hlslcc_mtx4x4unity_ObjectToWorld[1];
    u_xlat1 = hlslcc_mtx4x4unity_ObjectToWorld[0] * u_xlat0.xxxx + u_xlat1;
    u_xlat1 = u_xlat1 + hlslcc_mtx4x4unity_ObjectToWorld[3];
    u_xlat2 = u_xlat1.yyyy * hlslcc_mtx4x4unity_MatrixVP[1];
    u_xlat2 = hlslcc_mtx4x4unity_MatrixVP[0] * u_xlat1.xxxx + u_xlat2;
    u_xlat2 = hlslcc_mtx4x4unity_MatrixVP[2] * u_xlat1.zzzz + u_xlat2;
    gl_Position = hlslcc_mtx4x4unity_MatrixVP[3] * u_xlat1.wwww + u_xlat2;
    u_xlat8.w = u_xlat22.y;
    vs_TEXCOORD1 = u_xlat8;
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
layout(location = 0) in highp  vec4 vs_TEXCOORD0;
layout(location = 1) flat in highp  vec4 vs_TEXCOORD1;
layout(location = 2) flat in highp  vec4 vs_TEXCOORD2;
layout(location = 3) flat in highp  vec4 vs_TEXCOORD3;
layout(location = 4) flat in highp  uvec4 vs_TEXCOORD4;
layout(location = 5) in highp  vec2 vs_TEXCOORD5;
layout(location = 0) out highp vec4 SV_Target0;
float u_xlat0;
bvec2 u_xlatb0;
vec4 u_xlat1;
uint u_xlatu1;
bool u_xlatb1;
vec4 u_xlat2;
bvec2 u_xlatb2;
vec4 u_xlat3;
vec4 u_xlat4;
bvec4 u_xlatb5;
vec2 u_xlat6;
bvec2 u_xlatb6;
vec2 u_xlat7;
int u_xlati7;
bool u_xlatb7;
float u_xlat12;
bool u_xlatb12;
vec2 u_xlat13;
int u_xlati13;
bvec2 u_xlatb13;
float u_xlat18;
bool u_xlatb18;
float u_xlat19;
void main()
{
    u_xlatb0.xy = lessThan(vs_TEXCOORD0.yxyy, vec4(0.0, 0.0, 0.0, 0.0)).xy;
    u_xlat6.xy = (u_xlatb0.y) ? vs_TEXCOORD2.xw : vs_TEXCOORD2.yz;
    u_xlat0 = (u_xlatb0.x) ? u_xlat6.x : u_xlat6.y;
    u_xlat6.xy = abs(vs_TEXCOORD0.xy) + (-vs_TEXCOORD1.xy);
    u_xlat6.xy = vec2(u_xlat0) + u_xlat6.xy;
    u_xlat18 = max(u_xlat6.y, u_xlat6.x);
    u_xlat18 = min(u_xlat18, 0.0);
    u_xlat6.xy = max(u_xlat6.xy, vec2(0.0, 0.0));
    u_xlat6.x = dot(u_xlat6.xy, u_xlat6.xy);
    u_xlat6.x = sqrt(u_xlat6.x);
    u_xlat6.x = u_xlat6.x + u_xlat18;
    u_xlat0 = (-u_xlat0) + u_xlat6.x;
    u_xlatb6.xy = equal(ivec4(vs_TEXCOORD4.xxxx), ivec4(2, 1, 0, 0)).xy;
    u_xlat1.xy = vec2(u_xlat0) + (-vs_TEXCOORD1.wz);
    u_xlatb18 = 0.0<_DsGlobals.x;
    u_xlatb13.xy = greaterThanEqual(vec4(0.0, 0.0, 0.0, 0.0), u_xlat1.xyxy).xy;
    u_xlat13.x = (u_xlatb13.x) ? float(-0.5) : float(0.5);
    u_xlat13.y = (u_xlatb13.y) ? float(-0.5) : float(0.5);
    u_xlat1.xy = (bool(u_xlatb18)) ? u_xlat1.xy : u_xlat13.xy;
    u_xlat1.xy = (-u_xlat1.xy) + vec2(0.5, 0.5);
    u_xlat1.xy = clamp(u_xlat1.xy, 0.0, 1.0);
    u_xlat1.x = (-u_xlat1.y) + u_xlat1.x;
    u_xlat1.x = max(u_xlat1.x, 0.0);
    u_xlatb7 = 0.0>=u_xlat0;
    u_xlat7.x = (u_xlatb7) ? -0.5 : 0.5;
    u_xlat0 = (u_xlatb18) ? u_xlat0 : u_xlat7.x;
    u_xlat0 = (-u_xlat0) + 0.5;
    u_xlat0 = clamp(u_xlat0, 0.0, 1.0);
    u_xlat0 = (u_xlatb6.x) ? u_xlat1.x : u_xlat0;
    if(u_xlatb6.y){
        u_xlatb6.x = int(vs_TEXCOORD4.y)==2;
        if(u_xlatb6.x){
            u_xlatb6.xy = greaterThanEqual(abs(vs_TEXCOORD0.wzww), vs_TEXCOORD3.yxyy).xy;
            u_xlat6.x = u_xlatb6.x ? float(1.0) : 0.0;
            u_xlat6.y = u_xlatb6.y ? float(1.0) : 0.0;
;
            u_xlat6.xy = u_xlat6.xy * vs_TEXCOORD0.wz;
            u_xlat1.x = dot(u_xlat6.xy, u_xlat6.xy);
            u_xlatb1 = 0.0<u_xlat1.x;
            u_xlat7.x = min(abs(u_xlat6.y), abs(u_xlat6.x));
            u_xlat13.x = max(abs(u_xlat6.y), abs(u_xlat6.x));
            u_xlat13.x = float(1.0) / u_xlat13.x;
            u_xlat7.x = u_xlat13.x * u_xlat7.x;
            u_xlat13.x = u_xlat7.x * u_xlat7.x;
            u_xlat19 = u_xlat13.x * 0.0208350997 + -0.0851330012;
            u_xlat19 = u_xlat13.x * u_xlat19 + 0.180141002;
            u_xlat19 = u_xlat13.x * u_xlat19 + -0.330299497;
            u_xlat13.x = u_xlat13.x * u_xlat19 + 0.999866009;
            u_xlat19 = u_xlat13.x * u_xlat7.x;
            u_xlatb2.x = abs(u_xlat6.y)<abs(u_xlat6.x);
            u_xlat19 = u_xlat19 * -2.0 + 1.57079637;
            u_xlat19 = u_xlatb2.x ? u_xlat19 : float(0.0);
            u_xlat7.x = u_xlat7.x * u_xlat13.x + u_xlat19;
            u_xlatb13.x = u_xlat6.y<(-u_xlat6.y);
            u_xlat13.x = u_xlatb13.x ? -3.14159274 : float(0.0);
            u_xlat7.x = u_xlat13.x + u_xlat7.x;
            u_xlat13.x = min(u_xlat6.y, u_xlat6.x);
            u_xlat6.x = max(u_xlat6.y, u_xlat6.x);
            u_xlatb12 = u_xlat13.x<(-u_xlat13.x);
            u_xlatb6.x = u_xlat6.x>=(-u_xlat6.x);
            u_xlatb6.x = u_xlatb6.x && u_xlatb12;
            u_xlat6.x = (u_xlatb6.x) ? (-u_xlat7.x) : u_xlat7.x;
            u_xlat6.x = u_xlat6.x * 0.159154937;
            u_xlat6.x = fract(u_xlat6.x);
            u_xlat1.x = u_xlatb1 ? u_xlat6.x : float(0.0);
        } else {
            u_xlat6.x = dot(vs_TEXCOORD0.zw, vs_TEXCOORD0.zw);
            u_xlat6.x = sqrt(u_xlat6.x);
            u_xlatb13.xy = equal(ivec4(vs_TEXCOORD4.yyyy), ivec4(1, 3, 1, 3)).xy;
            u_xlat6.y = abs(vs_TEXCOORD0.w) + abs(vs_TEXCOORD0.z);
            u_xlat6.xy = min(u_xlat6.xy, vec2(1.0, 1.0));
            u_xlat2.x = vs_TEXCOORD0.z;
            u_xlat2.x = clamp(u_xlat2.x, 0.0, 1.0);
            u_xlat12 = (u_xlatb13.y) ? u_xlat6.y : u_xlat2.x;
            u_xlat1.x = (u_xlatb13.x) ? u_xlat6.x : u_xlat12;
        }
        u_xlat1.y = vs_TEXCOORD1.z;
        u_xlat1 = textureLod(_DsGradientStrip, u_xlat1.xy, 0.0);
        u_xlat6.x = u_xlat1.w * vs_TEXCOORD3.w;
        SV_Target0.xyz = u_xlat1.xyz;
    } else {
        SV_Target0.xyz = vs_TEXCOORD3.xyz;
        u_xlat6.x = vs_TEXCOORD3.w;
    }
    u_xlat12 = 1.0;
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
        u_xlat13.x = u_xlatb13.x ? 1.0 : float(0.0);
        u_xlat7.x = u_xlat7.x / _DsGlobals.x;
        u_xlat7.x = (-u_xlat7.x) + 0.5;
        u_xlat7.x = clamp(u_xlat7.x, 0.0, 1.0);
        u_xlat7.x = (u_xlatb18) ? u_xlat7.x : u_xlat13.x;
        u_xlat12 = min(u_xlat12, u_xlat7.x);
    }
    u_xlat0 = u_xlat12 * u_xlat0;
    SV_Target0.w = u_xlat0 * u_xlat6.x;
    return;
}

#endif
