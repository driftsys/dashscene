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
vec4 u_xlat0;
ivec2 u_xlati0;
uint u_xlatu0;
bool u_xlatb0;
vec4 u_xlat1;
uvec4 u_xlatu1;
bvec4 u_xlatb1;
vec4 u_xlat2;
vec4 u_xlat3;
vec4 u_xlat4;
ivec4 u_xlati4;
bool u_xlatb4;
vec4 u_xlat5;
int u_xlati6;
bvec2 u_xlatb6;
vec3 u_xlat7;
vec2 u_xlat12;
int u_xlati12;
vec2 u_xlat16;
vec2 u_xlat17;
uint u_xlatu18;
int u_xlati19;
uint u_xlatu19;
float u_xlat22;
bool u_xlatb22;
void main()
{
    u_xlatb0 = gl_VertexID==3;
    u_xlati6 = gl_VertexID + int(0xFFFFFFFEu);
    u_xlati0.x = (u_xlatb0) ? 0 : u_xlati6;
    u_xlatb6.x = uint(gl_VertexID)<3u;
    u_xlatu0 = (u_xlatb6.x) ? uint(gl_VertexID) : uint(u_xlati0.x);
    u_xlatb6.xy = equal(ivec4(u_xlatu0), ivec4(1, 2, 0, 0)).xy;
    u_xlati0.x = int((u_xlatu0>=2u) ? 0xFFFFFFFFu : uint(0));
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
    u_xlat4.x = (u_xlati0.x != 0) ? u_xlat3.w : u_xlat3.y;
    u_xlat4.y = (u_xlati0.y != 0) ? u_xlat3.z : u_xlat3.x;
    u_xlat0.xy = vec2(uintBitsToFloat(_DsInstances_buf[u_xlati12].value[(48 >> 2) + 0]), uintBitsToFloat(_DsInstances_buf[u_xlati12].value[(48 >> 2) + 1]));
    u_xlat7.xz = (-u_xlat0.yx) + u_xlat4.xy;
    u_xlat3.x = sin(u_xlat1.z);
    u_xlat5.x = cos(u_xlat1.z);
    vs_TEXCOORD3.w = u_xlat1.x;
    u_xlat1.xz = u_xlat7.xz * u_xlat3.xx;
    u_xlat3.x = u_xlat7.z * u_xlat5.x + (-u_xlat1.x);
    u_xlat3.y = u_xlat7.x * u_xlat5.x + u_xlat1.z;
    u_xlat0.xy = u_xlat0.xy + u_xlat3.xy;
    u_xlat1 = u_xlat0.yyyy * hlslcc_mtx4x4unity_ObjectToWorld[1];
    u_xlat1 = hlslcc_mtx4x4unity_ObjectToWorld[0] * u_xlat0.xxxx + u_xlat1;
    vs_TEXCOORD5.xy = u_xlat0.xy;
    u_xlat1 = u_xlat1 + hlslcc_mtx4x4unity_ObjectToWorld[3];
    u_xlat3 = u_xlat1.yyyy * hlslcc_mtx4x4unity_MatrixVP[1];
    u_xlat3 = hlslcc_mtx4x4unity_MatrixVP[0] * u_xlat1.xxxx + u_xlat3;
    u_xlat3 = hlslcc_mtx4x4unity_MatrixVP[2] * u_xlat1.zzzz + u_xlat3;
    gl_Position = hlslcc_mtx4x4unity_MatrixVP[3] * u_xlat1.wwww + u_xlat3;
    u_xlatu0 = uint(_DsGlobals.z);
    u_xlatu1 = uvec4(_DsInstances_buf[u_xlati12].value[(64 >> 2) + 0], _DsInstances_buf[u_xlati12].value[(64 >> 2) + 1], _DsInstances_buf[u_xlati12].value[(64 >> 2) + 2], _DsInstances_buf[u_xlati12].value[(64 >> 2) + 3]);
    u_xlat3 = vec4(uintBitsToFloat(_DsInstances_buf[u_xlati12].value[(16 >> 2) + 0]), uintBitsToFloat(_DsInstances_buf[u_xlati12].value[(16 >> 2) + 1]), uintBitsToFloat(_DsInstances_buf[u_xlati12].value[(16 >> 2) + 2]), uintBitsToFloat(_DsInstances_buf[u_xlati12].value[(16 >> 2) + 3]));
    u_xlati0.x = int(u_xlatu1.y) * 12 + int(u_xlatu0);
    u_xlat5 = vec4(uintBitsToFloat(_DsPaints_buf[u_xlati0.x].value[(0 >> 2) + 0]), uintBitsToFloat(_DsPaints_buf[u_xlati0.x].value[(0 >> 2) + 1]), uintBitsToFloat(_DsPaints_buf[u_xlati0.x].value[(0 >> 2) + 2]), uintBitsToFloat(_DsPaints_buf[u_xlati0.x].value[(0 >> 2) + 3]));
    u_xlati0.x = u_xlati0.x + 1;
    u_xlat0.xyz = vec3(uintBitsToFloat(_DsPaints_buf[u_xlati0.x].value[(0 >> 2) + 0]), uintBitsToFloat(_DsPaints_buf[u_xlati0.x].value[(0 >> 2) + 1]), uintBitsToFloat(_DsPaints_buf[u_xlati0.x].value[(0 >> 2) + 2]));
    u_xlat5 = u_xlat5 * u_xlat2.zwzw + u_xlat2.xyxy;
    u_xlat16.xy = u_xlat4.xy + (-u_xlat5.yx);
    u_xlat0.xy = u_xlat0.yx * u_xlat2.wz + u_xlat2.yx;
    vs_TEXCOORD4.y = uint(u_xlat0.z);
    u_xlat0.xy = (-u_xlat5.yx) + u_xlat0.xy;
    u_xlat12.xy = (-u_xlat5.yx) + u_xlat5.wz;
    u_xlat5.x = u_xlat0.y * u_xlat16.x;
    u_xlat17.x = u_xlat16.y * u_xlat0.x + (-u_xlat5.x);
    u_xlat22 = u_xlat16.y * u_xlat12.x;
    u_xlat17.y = u_xlat12.y * u_xlat16.x + (-u_xlat22);
    u_xlat16.x = u_xlat0.y * u_xlat12.x;
    u_xlat16.x = u_xlat12.y * u_xlat0.x + (-u_xlat16.x);
    u_xlat5.xy = u_xlat17.xy / u_xlat16.xx;
    u_xlatb22 = 9.99999968e-21<abs(u_xlat16.x);
    vs_TEXCOORD0.zw = bool(u_xlatb22) ? u_xlat5.xy : vec2(0.0, 0.0);
    u_xlat2.xy = u_xlat2.zw * vec2(0.5, 0.5) + u_xlat2.xy;
    u_xlat2.xy = (-u_xlat2.xy) + u_xlat4.yx;
    u_xlatb4 = 0.0<_DsGlobals.x;
    u_xlat4.x = (u_xlatb4) ? _DsGlobals.x : 1.0;
    vs_TEXCOORD0.xy = u_xlat2.xy / u_xlat4.xx;
    u_xlat2.xy = u_xlat2.zw * vec2(0.5, 0.5);
    vs_TEXCOORD1.xy = u_xlat2.xy / u_xlat4.xx;
    u_xlat7.x = float(u_xlatu1.y);
    vs_TEXCOORD4.xzw = u_xlatu1.xzw;
    u_xlat1.x = u_xlat7.x + 0.5;
    vs_TEXCOORD1.z = u_xlat1.x / _DsGlobals.w;
    vs_TEXCOORD1.w = 0.0;
    u_xlat1 = u_xlat3.ywzx + u_xlat3.xzyw;
    u_xlat2 = u_xlat2.zzww / u_xlat1;
    u_xlatb1 = lessThan(vec4(0.0, 0.0, 0.0, 0.0), u_xlat1);
    u_xlat2.x = min(u_xlat2.x, 1.0);
    u_xlat1.x = (u_xlatb1.x) ? u_xlat2.x : 1.0;
    u_xlat2.x = min(u_xlat2.y, u_xlat1.x);
    u_xlat1.x = (u_xlatb1.y) ? u_xlat2.x : u_xlat1.x;
    u_xlat7.x = min(u_xlat2.z, u_xlat1.x);
    u_xlat1.x = (u_xlatb1.z) ? u_xlat7.x : u_xlat1.x;
    u_xlat7.x = min(u_xlat2.w, u_xlat1.x);
    u_xlat1.x = (u_xlatb1.w) ? u_xlat7.x : u_xlat1.x;
    u_xlat1 = u_xlat1.xxxx * u_xlat3;
    vs_TEXCOORD2 = u_xlat1 / u_xlat4.xxxx;
    u_xlat1.x = max(_DsGlobals.x, 0.0);
    u_xlat2.xy = u_xlat0.xy * u_xlat1.xx;
    u_xlat0.yz = u_xlat12.xy * u_xlat1.xx;
    u_xlat0.x = (-u_xlat2.y);
    u_xlat0.xz = u_xlat0.xz / u_xlat16.xx;
    u_xlat2.z = (-u_xlat0.y);
    u_xlat0.yw = u_xlat2.xz / u_xlat16.xx;
    u_xlat0 = bool(u_xlatb22) ? u_xlat0 : vec4(0.0, 0.0, 0.0, 0.0);
    u_xlat0.xz = u_xlat0.xz * u_xlat0.xz;
    u_xlat0.xy = u_xlat0.yw * u_xlat0.yw + u_xlat0.xz;
    u_xlat0.xy = sqrt(u_xlat0.xy);
    vs_TEXCOORD3.xy = u_xlat0.xy * vec2(0.015625, 0.015625);
    vs_TEXCOORD3.z = 0.0;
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
bool u_xlatb1;
vec4 u_xlat2;
int u_xlati2;
bool u_xlatb2;
vec4 u_xlat3;
vec4 u_xlat4;
bvec2 u_xlatb4;
bvec4 u_xlatb5;
vec2 u_xlat6;
bool u_xlatb6;
float u_xlat7;
vec2 u_xlat8;
int u_xlati8;
bool u_xlatb8;
float u_xlat10;
vec2 u_xlat12;
bvec2 u_xlatb12;
float u_xlat13;
bvec2 u_xlatb13;
float u_xlat18;
bool u_xlatb18;
float u_xlat19;
uint u_xlatu19;
float u_xlat20;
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
    u_xlatb6 = 0.0<_DsGlobals.x;
    u_xlatb12.x = 0.0>=u_xlat0;
    u_xlat12.x = (u_xlatb12.x) ? -0.5 : 0.5;
    u_xlat0 = (u_xlatb6) ? u_xlat0 : u_xlat12.x;
    u_xlat0 = (-u_xlat0) + 0.5;
    u_xlat0 = clamp(u_xlat0, 0.0, 1.0);
    u_xlatb12.x = int(vs_TEXCOORD4.y)==2;
    if(u_xlatb12.x){
        u_xlatb12.xy = greaterThanEqual(abs(vs_TEXCOORD0.wzwz), vs_TEXCOORD3.yxyx).xy;
        u_xlat12.x = u_xlatb12.x ? float(1.0) : 0.0;
        u_xlat12.y = u_xlatb12.y ? float(1.0) : 0.0;
;
        u_xlat12.xy = u_xlat12.xy * vs_TEXCOORD0.wz;
        u_xlat1.x = dot(u_xlat12.xy, u_xlat12.xy);
        u_xlatb1 = 0.0<u_xlat1.x;
        u_xlat7 = min(abs(u_xlat12.y), abs(u_xlat12.x));
        u_xlat13 = max(abs(u_xlat12.y), abs(u_xlat12.x));
        u_xlat13 = float(1.0) / u_xlat13;
        u_xlat7 = u_xlat13 * u_xlat7;
        u_xlat13 = u_xlat7 * u_xlat7;
        u_xlat19 = u_xlat13 * 0.0208350997 + -0.0851330012;
        u_xlat19 = u_xlat13 * u_xlat19 + 0.180141002;
        u_xlat19 = u_xlat13 * u_xlat19 + -0.330299497;
        u_xlat13 = u_xlat13 * u_xlat19 + 0.999866009;
        u_xlat19 = u_xlat13 * u_xlat7;
        u_xlatb2 = abs(u_xlat12.y)<abs(u_xlat12.x);
        u_xlat19 = u_xlat19 * -2.0 + 1.57079637;
        u_xlat19 = u_xlatb2 ? u_xlat19 : float(0.0);
        u_xlat7 = u_xlat7 * u_xlat13 + u_xlat19;
        u_xlatb13.x = u_xlat12.y<(-u_xlat12.y);
        u_xlat13 = u_xlatb13.x ? -3.14159274 : float(0.0);
        u_xlat7 = u_xlat13 + u_xlat7;
        u_xlat13 = min(u_xlat12.y, u_xlat12.x);
        u_xlat12.x = max(u_xlat12.y, u_xlat12.x);
        u_xlatb18 = u_xlat13<(-u_xlat13);
        u_xlatb12.x = u_xlat12.x>=(-u_xlat12.x);
        u_xlatb12.x = u_xlatb12.x && u_xlatb18;
        u_xlat12.x = (u_xlatb12.x) ? (-u_xlat7) : u_xlat7;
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
    u_xlat12.x = u_xlat1.w * vs_TEXCOORD3.w;
    u_xlat18 = 1.0;
    for(uint u_xlatu_loop_1 = 0u ; u_xlatu_loop_1<vs_TEXCOORD4.w ; u_xlatu_loop_1++)
    {
        u_xlati2 = int(u_xlatu_loop_1) + int(vs_TEXCOORD4.z);
        u_xlati8 = u_xlati2 << (1 & int(0x1F));
        u_xlat3 = vec4(uintBitsToFloat(_DsClipBoxes_buf[u_xlati8].value[(0 >> 2) + 0]), uintBitsToFloat(_DsClipBoxes_buf[u_xlati8].value[(0 >> 2) + 1]), uintBitsToFloat(_DsClipBoxes_buf[u_xlati8].value[(0 >> 2) + 2]), uintBitsToFloat(_DsClipBoxes_buf[u_xlati8].value[(0 >> 2) + 3]));
        u_xlati2 = int(bitfieldInsert(1, u_xlati2, 1 & int(0x1F), 31));
        u_xlat2 = vec4(uintBitsToFloat(_DsClipBoxes_buf[u_xlati2].value[(0 >> 2) + 0]), uintBitsToFloat(_DsClipBoxes_buf[u_xlati2].value[(0 >> 2) + 1]), uintBitsToFloat(_DsClipBoxes_buf[u_xlati2].value[(0 >> 2) + 2]), uintBitsToFloat(_DsClipBoxes_buf[u_xlati2].value[(0 >> 2) + 3]));
        u_xlat3.xy = u_xlat3.zw * vec2(0.5, 0.5) + u_xlat3.xy;
        u_xlat3.xy = (-u_xlat3.xy) + vs_TEXCOORD5.xy;
        u_xlat4 = u_xlat2.ywzx + u_xlat2.xzyw;
        u_xlatb5 = lessThan(vec4(0.0, 0.0, 0.0, 0.0), u_xlat4);
        u_xlat4 = u_xlat3.zzww / u_xlat4;
        u_xlat4.x = min(u_xlat4.x, 1.0);
        u_xlat4.x = (u_xlatb5.x) ? u_xlat4.x : 1.0;
        u_xlat10 = min(u_xlat4.y, u_xlat4.x);
        u_xlat4.x = (u_xlatb5.y) ? u_xlat10 : u_xlat4.x;
        u_xlat10 = min(u_xlat4.z, u_xlat4.x);
        u_xlat4.x = (u_xlatb5.z) ? u_xlat10 : u_xlat4.x;
        u_xlat10 = min(u_xlat4.w, u_xlat4.x);
        u_xlat4.x = (u_xlatb5.w) ? u_xlat10 : u_xlat4.x;
        u_xlat2 = u_xlat2 * u_xlat4.xxxx;
        u_xlatb4.xy = lessThan(u_xlat3.yxyy, vec4(0.0, 0.0, 0.0, 0.0)).xy;
        u_xlat2.xy = (u_xlatb4.y) ? u_xlat2.xw : u_xlat2.yz;
        u_xlat2.x = (u_xlatb4.x) ? u_xlat2.x : u_xlat2.y;
        u_xlat8.xy = (-u_xlat3.zw) * vec2(0.5, 0.5) + abs(u_xlat3.xy);
        u_xlat8.xy = u_xlat2.xx + u_xlat8.xy;
        u_xlat20 = max(u_xlat8.y, u_xlat8.x);
        u_xlat20 = min(u_xlat20, 0.0);
        u_xlat8.xy = max(u_xlat8.xy, vec2(0.0, 0.0));
        u_xlat8.x = dot(u_xlat8.xy, u_xlat8.xy);
        u_xlat8.x = sqrt(u_xlat8.x);
        u_xlat8.x = u_xlat8.x + u_xlat20;
        u_xlat2.x = (-u_xlat2.x) + u_xlat8.x;
        u_xlatb8 = 0.0>=u_xlat2.x;
        u_xlat8.x = u_xlatb8 ? 1.0 : float(0.0);
        u_xlat2.x = u_xlat2.x / _DsGlobals.x;
        u_xlat2.x = (-u_xlat2.x) + 0.5;
        u_xlat2.x = clamp(u_xlat2.x, 0.0, 1.0);
        u_xlat2.x = (u_xlatb6) ? u_xlat2.x : u_xlat8.x;
        u_xlat18 = min(u_xlat18, u_xlat2.x);
    }
    u_xlat0 = u_xlat18 * u_xlat0;
    SV_Target0.w = u_xlat0 * u_xlat12.x;
    SV_Target0.xyz = u_xlat1.xyz;
    return;
}

#endif
