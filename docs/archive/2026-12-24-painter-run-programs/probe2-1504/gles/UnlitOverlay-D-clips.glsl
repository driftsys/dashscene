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
layout(location = 6) out highp vec2 vs_TEXCOORD4;
layout(location = 4) flat out highp uvec4 vs_TEXCOORD5;
layout(location = 5) out highp vec2 vs_TEXCOORD6;
vec3 u_xlat0;
ivec2 u_xlati0;
uvec2 u_xlatu0;
bvec3 u_xlatb0;
vec4 u_xlat1;
vec4 u_xlat2;
vec4 u_xlat3;
ivec2 u_xlati3;
vec4 u_xlat4;
ivec4 u_xlati4;
bvec4 u_xlatb4;
vec4 u_xlat5;
uvec4 u_xlatu5;
vec4 u_xlat6;
vec3 u_xlat7;
vec4 u_xlat8;
vec2 u_xlat9;
uint u_xlatu10;
bvec2 u_xlatb10;
vec2 u_xlat11;
vec2 u_xlat20;
ivec2 u_xlati20;
uint u_xlatu20;
bool u_xlatb20;
float u_xlat21;
int u_xlati21;
uint u_xlatu21;
ivec2 u_xlati23;
vec2 u_xlat24;
float u_xlat30;
uint u_xlatu30;
void main()
{
    {
        uint rem = uint(gl_VertexID) % 6u;
        u_xlatu0.x = rem;
    }
    u_xlatb10.x = int(u_xlatu0.x)==3;
    u_xlatu20 = u_xlatu0.x + 4294967294u;
    u_xlatu10 = (u_xlatb10.x) ? 0u : u_xlatu20;
    u_xlatb20 = u_xlatu0.x<3u;
    u_xlatu0.x = (u_xlatb20) ? u_xlatu0.x : u_xlatu10;
    u_xlatb10.xy = equal(ivec4(u_xlatu0.xxxx), ivec4(1, 2, 0, 0)).xy;
    u_xlati0.x = int((u_xlatu0.x>=2u) ? 0xFFFFFFFFu : uint(0));
    u_xlati0.y = int((uint(u_xlatb10.y) * 0xffffffffu) | (uint(u_xlatb10.x) * 0xffffffffu));
    u_xlati20.x = gl_InstanceID + _DsFirstInstance;
    u_xlat1 = vec4(uintBitsToFloat(_DsInstances_buf[u_xlati20.x].value[(32 >> 2) + 1]), uintBitsToFloat(_DsInstances_buf[u_xlati20.x].value[(32 >> 2) + 2]), uintBitsToFloat(_DsInstances_buf[u_xlati20.x].value[(32 >> 2) + 3]), uintBitsToFloat(_DsInstances_buf[u_xlati20.x].value[(32 >> 2) + 0]));
    u_xlatu30 = uint(u_xlat1.z);
    u_xlatu21 = u_xlatu30 >> (4u & uint(0x1F));
    u_xlati21 = int(u_xlatu21) + int(0xFFFFFFFFu);
    u_xlat2 = vec4(uintBitsToFloat(_DsExtents_buf[u_xlati21].value[(0 >> 2) + 0]), uintBitsToFloat(_DsExtents_buf[u_xlati21].value[(0 >> 2) + 1]), uintBitsToFloat(_DsExtents_buf[u_xlati21].value[(0 >> 2) + 2]), uintBitsToFloat(_DsExtents_buf[u_xlati21].value[(0 >> 2) + 3]));
    u_xlat21 = u_xlat1.x + _DsGlobals.x;
    u_xlat3.xy = (-vec2(u_xlat21)) + u_xlat2.xy;
    u_xlati4 = ivec4(uvec4(u_xlatu30) & uvec4(1u, 2u, 4u, 8u));
    {
        vec4 hlslcc_movcTemp = u_xlat3;
        hlslcc_movcTemp.x = (u_xlati4.x != 0) ? u_xlat3.x : u_xlat2.x;
        hlslcc_movcTemp.y = (u_xlati4.y != 0) ? u_xlat3.y : u_xlat2.y;
        u_xlat3 = hlslcc_movcTemp;
    }
    u_xlat2.xy = vec2(u_xlat21) + u_xlat2.zw;
    u_xlat3.z = (u_xlati4.z != 0) ? u_xlat2.x : u_xlat2.z;
    u_xlat3.w = (u_xlati4.w != 0) ? u_xlat2.y : u_xlat2.w;
    u_xlat2 = vec4(uintBitsToFloat(_DsInstances_buf[u_xlati20.x].value[(0 >> 2) + 0]), uintBitsToFloat(_DsInstances_buf[u_xlati20.x].value[(0 >> 2) + 1]), uintBitsToFloat(_DsInstances_buf[u_xlati20.x].value[(0 >> 2) + 2]), uintBitsToFloat(_DsInstances_buf[u_xlati20.x].value[(0 >> 2) + 3]));
    u_xlat4.xy = u_xlat2.zw + u_xlat2.xy;
    u_xlat4.zw = vec2(u_xlat21) + u_xlat4.xy;
    u_xlat4.xy = (-vec2(u_xlat21)) + u_xlat2.xy;
    u_xlat3 = (uint(u_xlatu30) != uint(0)) ? u_xlat3 : u_xlat4;
    u_xlat4.x = (u_xlati0.x != 0) ? u_xlat3.w : u_xlat3.y;
    u_xlat4.y = (u_xlati0.y != 0) ? u_xlat3.z : u_xlat3.x;
    u_xlat0.xy = vec2(uintBitsToFloat(_DsInstances_buf[u_xlati20.x].value[(48 >> 2) + 0]), uintBitsToFloat(_DsInstances_buf[u_xlati20.x].value[(48 >> 2) + 1]));
    u_xlat3.xy = (-u_xlat0.yx) + u_xlat4.xy;
    u_xlat5.x = sin(u_xlat1.y);
    u_xlat6.x = cos(u_xlat1.y);
    u_xlat11.xy = u_xlat3.xy * u_xlat5.xx;
    u_xlat5.x = u_xlat3.y * u_xlat6.x + (-u_xlat11.x);
    u_xlat5.y = u_xlat3.x * u_xlat6.x + u_xlat11.y;
    u_xlat0.xy = u_xlat0.xy + u_xlat5.xy;
    u_xlat3 = u_xlat0.yyyy * hlslcc_mtx4x4unity_ObjectToWorld[1];
    u_xlat3 = hlslcc_mtx4x4unity_ObjectToWorld[0] * u_xlat0.xxxx + u_xlat3;
    vs_TEXCOORD6.xy = u_xlat0.xy;
    u_xlat3 = u_xlat3 + hlslcc_mtx4x4unity_ObjectToWorld[3];
    u_xlat5 = u_xlat3.yyyy * hlslcc_mtx4x4unity_MatrixVP[1];
    u_xlat5 = hlslcc_mtx4x4unity_MatrixVP[0] * u_xlat3.xxxx + u_xlat5;
    u_xlat5 = hlslcc_mtx4x4unity_MatrixVP[2] * u_xlat3.zzzz + u_xlat5;
    gl_Position = hlslcc_mtx4x4unity_MatrixVP[3] * u_xlat3.wwww + u_xlat5;
    u_xlati3.y = int(1);
    u_xlati23.y = int(0);
    u_xlatu0.xy = uvec2(_DsGlobals.yz);
    u_xlatu5 = uvec4(_DsInstances_buf[u_xlati20.x].value[(64 >> 2) + 0], _DsInstances_buf[u_xlati20.x].value[(64 >> 2) + 1], _DsInstances_buf[u_xlati20.x].value[(64 >> 2) + 2], _DsInstances_buf[u_xlati20.x].value[(64 >> 2) + 3]);
    u_xlat6 = vec4(uintBitsToFloat(_DsInstances_buf[u_xlati20.x].value[(16 >> 2) + 0]), uintBitsToFloat(_DsInstances_buf[u_xlati20.x].value[(16 >> 2) + 1]), uintBitsToFloat(_DsInstances_buf[u_xlati20.x].value[(16 >> 2) + 2]), uintBitsToFloat(_DsInstances_buf[u_xlati20.x].value[(16 >> 2) + 3]));
    u_xlati23.x = int(u_xlatu0.x) + int(u_xlatu5.y);
    u_xlati3.x = int(u_xlatu5.y) * 12 + int(u_xlatu0.y);
    u_xlatb0.xy = equal(ivec4(u_xlatu5.xxxx), ivec4(1, 2, 0, 0)).xy;
    u_xlati20.xy = (u_xlatb0.x) ? u_xlati3.xy : u_xlati23.xy;
    u_xlat3 = vec4(uintBitsToFloat(_DsPaints_buf[u_xlati20.x].value[(0 >> 2) + 0]), uintBitsToFloat(_DsPaints_buf[u_xlati20.x].value[(0 >> 2) + 1]), uintBitsToFloat(_DsPaints_buf[u_xlati20.x].value[(0 >> 2) + 2]), uintBitsToFloat(_DsPaints_buf[u_xlati20.x].value[(0 >> 2) + 3]));
    u_xlati20.x = u_xlati20.y + u_xlati20.x;
    u_xlat7.xyz = vec3(uintBitsToFloat(_DsPaints_buf[u_xlati20.x].value[(0 >> 2) + 0]), uintBitsToFloat(_DsPaints_buf[u_xlati20.x].value[(0 >> 2) + 1]), uintBitsToFloat(_DsPaints_buf[u_xlati20.x].value[(0 >> 2) + 2]));
    u_xlat8 = u_xlat3 * u_xlat2.zwzw + u_xlat2.xyxy;
    u_xlat20.xy = u_xlat4.xy + (-u_xlat8.yx);
    u_xlat11.xy = (-u_xlat8.xy) + u_xlat8.zw;
    u_xlat24.x = u_xlat20.y * u_xlat11.y;
    u_xlat9.y = u_xlat11.x * u_xlat20.x + (-u_xlat24.x);
    u_xlat24.xy = u_xlat7.yx * u_xlat2.wz + u_xlat2.yx;
    u_xlat24.xy = (-u_xlat8.yx) + u_xlat24.xy;
    u_xlat20.x = u_xlat20.x * u_xlat24.y;
    u_xlat9.x = u_xlat20.y * u_xlat24.x + (-u_xlat20.x);
    u_xlat20.x = u_xlat11.y * u_xlat24.y;
    u_xlat20.x = u_xlat11.x * u_xlat24.x + (-u_xlat20.x);
    u_xlat11.xy = u_xlat9.xy / u_xlat20.xx;
    u_xlatb20 = 9.99999968e-21<abs(u_xlat20.x);
    u_xlat8.xy = bool(u_xlatb20) ? u_xlat11.xy : vec2(0.0, 0.0);
    u_xlat20.x = float(u_xlatu5.y);
    vs_TEXCOORD5 = u_xlatu5;
    u_xlat20.x = u_xlat20.x + 0.5;
    u_xlat8.w = u_xlat20.x / _DsGlobals.w;
    u_xlat8.z = u_xlat7.z;
    u_xlat5 = u_xlatb0.x ? u_xlat8 : vec4(0.0, 0.0, 0.0, 0.0);
    vs_TEXCOORD0.zw = u_xlat5.xy;
    vs_TEXCOORD1.zw = u_xlat5.zw;
    u_xlat20.xy = u_xlat2.zw * vec2(0.5, 0.5) + u_xlat2.xy;
    u_xlat20.xy = (-u_xlat20.xy) + u_xlat4.yx;
    vs_TEXCOORD0.xy = u_xlat20.xy / _DsGlobals.xx;
    u_xlat20.xy = u_xlat2.zw * vec2(0.5, 0.5);
    vs_TEXCOORD1.xy = u_xlat20.xy / _DsGlobals.xx;
    u_xlat4 = u_xlat6.ywzx + u_xlat6.xzyw;
    u_xlat2 = u_xlat2.zzww / u_xlat4;
    u_xlatb4 = lessThan(vec4(0.0, 0.0, 0.0, 0.0), u_xlat4);
    u_xlat20.x = min(u_xlat2.x, 1.0);
    u_xlat20.x = (u_xlatb4.x) ? u_xlat20.x : 1.0;
    u_xlat30 = min(u_xlat2.y, u_xlat20.x);
    u_xlat20.x = (u_xlatb4.y) ? u_xlat30 : u_xlat20.x;
    u_xlat30 = min(u_xlat2.z, u_xlat20.x);
    u_xlat20.x = (u_xlatb4.z) ? u_xlat30 : u_xlat20.x;
    u_xlat30 = min(u_xlat2.w, u_xlat20.x);
    u_xlat20.x = (u_xlatb4.w) ? u_xlat30 : u_xlat20.x;
    u_xlat2 = u_xlat20.xxxx * u_xlat6;
    vs_TEXCOORD2 = u_xlat2 / _DsGlobals.xxxx;
    u_xlat3.w = u_xlat1.w * u_xlat3.w;
    u_xlat1.x = 0.0;
    vs_TEXCOORD3 = (u_xlatb0.x) ? u_xlat1.xxxw : u_xlat3;
    u_xlatb0.xz = lessThan(u_xlat7.yyyy, vec4(0.5, 0.0, 1.5, 0.0)).xz;
    u_xlat1.xy = u_xlat7.xx * vec2(-0.5, 0.5);
    u_xlat20.x = (u_xlatb0.z) ? 0.0 : u_xlat1.y;
    u_xlat0.x = (u_xlatb0.x) ? u_xlat1.x : u_xlat20.x;
    u_xlat1.x = u_xlat7.x * 0.5 + u_xlat0.x;
    u_xlat1.y = (-u_xlat7.x) * 0.5 + u_xlat0.x;
    u_xlat0.xz = u_xlat1.xy / _DsGlobals.xx;
    vs_TEXCOORD4.xy = u_xlatb0.y ? u_xlat0.xz : vec2(0.0, 0.0);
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
layout(location = 4) flat in highp  uvec4 vs_TEXCOORD5;
layout(location = 5) in highp  vec2 vs_TEXCOORD6;
layout(location = 0) out highp vec4 SV_Target0;
vec3 u_xlat0;
bvec2 u_xlatb0;
vec4 u_xlat1;
uint u_xlatu1;
vec4 u_xlat2;
bvec3 u_xlatb2;
vec4 u_xlat3;
vec4 u_xlat4;
bvec4 u_xlatb5;
vec2 u_xlat6;
bool u_xlatb6;
vec2 u_xlat7;
int u_xlati7;
bool u_xlatb7;
float u_xlat12;
uint u_xlatu12;
bool u_xlatb12;
float u_xlat13;
int u_xlati13;
bool u_xlatb13;
float u_xlat18;
float u_xlat19;
bool u_xlatb19;
bool u_xlatb20;
void main()
{
    u_xlatb0.xy = lessThan(vs_TEXCOORD0.xyxx, vec4(0.0, 0.0, 0.0, 0.0)).xy;
    u_xlat0.xz = (u_xlatb0.x) ? vs_TEXCOORD2.xw : vs_TEXCOORD2.yz;
    u_xlat0.x = (u_xlatb0.y) ? u_xlat0.x : u_xlat0.z;
    u_xlat6.xy = abs(vs_TEXCOORD0.xy) + (-vs_TEXCOORD1.xy);
    u_xlat6.xy = u_xlat0.xx + u_xlat6.xy;
    u_xlat18 = max(u_xlat6.y, u_xlat6.x);
    u_xlat18 = min(u_xlat18, 0.0);
    u_xlat6.xy = max(u_xlat6.xy, vec2(0.0, 0.0));
    u_xlat6.x = dot(u_xlat6.xy, u_xlat6.xy);
    u_xlat6.x = sqrt(u_xlat6.x);
    u_xlat6.x = u_xlat6.x + u_xlat18;
    u_xlat0.x = (-u_xlat0.x) + u_xlat6.x;
    u_xlat0.x = (-u_xlat0.x) + 0.5;
    u_xlat0.x = clamp(u_xlat0.x, 0.0, 1.0);
    u_xlatb6 = int(vs_TEXCOORD5.x)==1;
    if(u_xlatb6){
        u_xlat6.x = vs_TEXCOORD0.z;
        u_xlat6.x = clamp(u_xlat6.x, 0.0, 1.0);
        u_xlatu12 = uint(vs_TEXCOORD1.z);
        u_xlat18 = dot(vs_TEXCOORD0.zw, vs_TEXCOORD0.zw);
        u_xlat1.x = sqrt(u_xlat18);
        u_xlat1.y = abs(vs_TEXCOORD0.w) + abs(vs_TEXCOORD0.z);
        u_xlat1.xy = min(u_xlat1.xy, vec2(1.0, 1.0));
        u_xlatb2.xyz = equal(ivec4(u_xlatu12), ivec4(1, 3, 2, 0)).xyz;
        u_xlatb12 = 0.0>=u_xlat18;
        u_xlat18 = min(abs(vs_TEXCOORD0.z), abs(vs_TEXCOORD0.w));
        u_xlat13 = max(abs(vs_TEXCOORD0.z), abs(vs_TEXCOORD0.w));
        u_xlat13 = float(1.0) / u_xlat13;
        u_xlat18 = u_xlat18 * u_xlat13;
        u_xlat13 = u_xlat18 * u_xlat18;
        u_xlat19 = u_xlat13 * 0.0208350997 + -0.0851330012;
        u_xlat19 = u_xlat13 * u_xlat19 + 0.180141002;
        u_xlat19 = u_xlat13 * u_xlat19 + -0.330299497;
        u_xlat13 = u_xlat13 * u_xlat19 + 0.999866009;
        u_xlat19 = u_xlat18 * u_xlat13;
        u_xlatb20 = abs(vs_TEXCOORD0.z)<abs(vs_TEXCOORD0.w);
        u_xlat19 = u_xlat19 * -2.0 + 1.57079637;
        u_xlat19 = u_xlatb20 ? u_xlat19 : float(0.0);
        u_xlat18 = u_xlat18 * u_xlat13 + u_xlat19;
        u_xlatb13 = vs_TEXCOORD0.z<(-vs_TEXCOORD0.z);
        u_xlat13 = u_xlatb13 ? -3.14159274 : float(0.0);
        u_xlat18 = u_xlat18 + u_xlat13;
        u_xlat13 = min(vs_TEXCOORD0.z, vs_TEXCOORD0.w);
        u_xlat19 = max(vs_TEXCOORD0.z, vs_TEXCOORD0.w);
        u_xlatb13 = u_xlat13<(-u_xlat13);
        u_xlatb19 = u_xlat19>=(-u_xlat19);
        u_xlatb13 = u_xlatb19 && u_xlatb13;
        u_xlat18 = (u_xlatb13) ? (-u_xlat18) : u_xlat18;
        u_xlat18 = u_xlat18 * 0.159154937;
        u_xlat18 = fract(u_xlat18);
        u_xlat12 = (u_xlatb12) ? 0.0 : u_xlat18;
        u_xlat6.x = (u_xlatb2.z) ? u_xlat12 : u_xlat6.x;
        u_xlat6.x = (u_xlatb2.y) ? u_xlat1.y : u_xlat6.x;
        u_xlat1.x = (u_xlatb2.x) ? u_xlat1.x : u_xlat6.x;
        u_xlat1.y = vs_TEXCOORD1.w;
        u_xlat1 = textureLod(_DsGradientStrip, u_xlat1.xy, 0.0);
        u_xlat6.x = u_xlat1.w * vs_TEXCOORD3.w;
        SV_Target0.xyz = u_xlat1.xyz;
    } else {
        SV_Target0.xyz = vs_TEXCOORD3.xyz;
        u_xlat6.x = vs_TEXCOORD3.w;
    }
    u_xlatb12 = 0.0<_DsGlobals.x;
    u_xlat18 = 1.0;
    for(uint u_xlatu_loop_1 = 0u ; u_xlatu_loop_1<vs_TEXCOORD5.w ; u_xlatu_loop_1++)
    {
        u_xlati7 = int(u_xlatu_loop_1) + int(vs_TEXCOORD5.z);
        u_xlati13 = u_xlati7 << (1 & int(0x1F));
        u_xlat2 = vec4(uintBitsToFloat(_DsClipBoxes_buf[u_xlati13].value[(0 >> 2) + 0]), uintBitsToFloat(_DsClipBoxes_buf[u_xlati13].value[(0 >> 2) + 1]), uintBitsToFloat(_DsClipBoxes_buf[u_xlati13].value[(0 >> 2) + 2]), uintBitsToFloat(_DsClipBoxes_buf[u_xlati13].value[(0 >> 2) + 3]));
        u_xlati7 = int(bitfieldInsert(1, u_xlati7, 1 & int(0x1F), 31));
        u_xlat3 = vec4(uintBitsToFloat(_DsClipBoxes_buf[u_xlati7].value[(0 >> 2) + 0]), uintBitsToFloat(_DsClipBoxes_buf[u_xlati7].value[(0 >> 2) + 1]), uintBitsToFloat(_DsClipBoxes_buf[u_xlati7].value[(0 >> 2) + 2]), uintBitsToFloat(_DsClipBoxes_buf[u_xlati7].value[(0 >> 2) + 3]));
        u_xlat7.xy = u_xlat2.zw * vec2(0.5, 0.5) + u_xlat2.xy;
        u_xlat7.xy = (-u_xlat7.xy) + vs_TEXCOORD6.xy;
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
        u_xlatb13 = 0.0>=u_xlat7.x;
        u_xlat13 = u_xlatb13 ? 1.0 : float(0.0);
        u_xlat7.x = u_xlat7.x / _DsGlobals.x;
        u_xlat7.x = (-u_xlat7.x) + 0.5;
        u_xlat7.x = clamp(u_xlat7.x, 0.0, 1.0);
        u_xlat7.x = (u_xlatb12) ? u_xlat7.x : u_xlat13;
        u_xlat18 = min(u_xlat18, u_xlat7.x);
    }
    u_xlat0.x = u_xlat18 * u_xlat0.x;
    SV_Target0.w = u_xlat0.x * u_xlat6.x;
    return;
}

#endif
