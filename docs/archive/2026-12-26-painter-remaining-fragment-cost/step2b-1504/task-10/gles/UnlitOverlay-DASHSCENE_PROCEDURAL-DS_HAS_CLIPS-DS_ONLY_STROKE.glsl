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
layout(location = 5) out highp vec2 vs_TEXCOORD5;
vec4 u_xlat0;
ivec3 u_xlati0;
uvec2 u_xlatu0;
bool u_xlatb0;
vec4 u_xlat1;
uint u_xlatu1;
vec4 u_xlat2;
uvec4 u_xlatu3;
bvec4 u_xlatb3;
vec4 u_xlat4;
vec2 u_xlat5;
vec4 u_xlat6;
vec4 u_xlat7;
vec4 u_xlat8;
ivec4 u_xlati9;
vec4 u_xlat10;
vec3 u_xlat11;
uint u_xlatu11;
bool u_xlatb11;
vec2 u_xlat13;
int u_xlati13;
vec3 u_xlat17;
vec2 u_xlat22;
int u_xlati22;
uint u_xlatu22;
bvec2 u_xlatb22;
float u_xlat24;
bvec2 u_xlatb24;
vec2 u_xlat27;
int u_xlati33;
uint u_xlatu33;
float u_xlat35;
int u_xlati35;
uint u_xlatu35;
void main()
{
    {
        uint quo = uint(gl_VertexID) / 6u;
        uint rem = uint(gl_VertexID) % 6u;
        u_xlatu0.x = quo;
        u_xlatu1 = rem;
    }
    u_xlatb11 = int(u_xlatu1)==3;
    u_xlatu22 = u_xlatu1 + 4294967294u;
    u_xlatu11 = (u_xlatb11) ? 0u : u_xlatu22;
    u_xlatb22.x = u_xlatu1<3u;
    u_xlatu0.y = (u_xlatb22.x) ? u_xlatu1 : u_xlatu11;
    u_xlatb22.xy = equal(ivec4(u_xlatu0.yyyy), ivec4(1, 2, 1, 2)).xy;
    u_xlatb22.x = u_xlatb22.y || u_xlatb22.x;
    u_xlati22 = u_xlatb22.x ? 1 : int(0);
    u_xlati0.x = u_xlati22 + int(u_xlatu0.x);
    u_xlatu0.x = uint(u_xlati0.x) & 3u;
    u_xlatb22.xy = equal(ivec4(u_xlatu0.xxxx), ivec4(1, 2, 1, 2)).xy;
    u_xlati0.xy = ivec2(uvec2(greaterThanEqual(u_xlatu0.xyxx, uvec4(2u, 2u, 0u, 0u)).xy) * 0xFFFFFFFFu);
    u_xlati0.z = int((uint(u_xlatb22.y) * 0xffffffffu) | (uint(u_xlatb22.x) * 0xffffffffu));
    u_xlati33 = gl_InstanceID + _DsFirstInstance;
    u_xlat1 = vec4(uintBitsToFloat(_DsInstances_buf[u_xlati33].value[(16 >> 2) + 0]), uintBitsToFloat(_DsInstances_buf[u_xlati33].value[(16 >> 2) + 1]), uintBitsToFloat(_DsInstances_buf[u_xlati33].value[(16 >> 2) + 2]), uintBitsToFloat(_DsInstances_buf[u_xlati33].value[(16 >> 2) + 3]));
    u_xlat2 = u_xlat1.ywzx + u_xlat1.xzyw;
    u_xlatb3 = lessThan(vec4(0.0, 0.0, 0.0, 0.0), u_xlat2);
    u_xlat4 = vec4(uintBitsToFloat(_DsInstances_buf[u_xlati33].value[(0 >> 2) + 0]), uintBitsToFloat(_DsInstances_buf[u_xlati33].value[(0 >> 2) + 1]), uintBitsToFloat(_DsInstances_buf[u_xlati33].value[(0 >> 2) + 2]), uintBitsToFloat(_DsInstances_buf[u_xlati33].value[(0 >> 2) + 3]));
    u_xlat2 = u_xlat4.zzww / u_xlat2;
    u_xlat2.x = min(u_xlat2.x, 1.0);
    u_xlat2.x = (u_xlatb3.x) ? u_xlat2.x : 1.0;
    u_xlat13.x = min(u_xlat2.y, u_xlat2.x);
    u_xlat2.x = (u_xlatb3.y) ? u_xlat13.x : u_xlat2.x;
    u_xlat13.x = min(u_xlat2.z, u_xlat2.x);
    u_xlat2.x = (u_xlatb3.z) ? u_xlat13.x : u_xlat2.x;
    u_xlat13.x = min(u_xlat2.w, u_xlat2.x);
    u_xlat2.x = (u_xlatb3.w) ? u_xlat13.x : u_xlat2.x;
    u_xlat1 = u_xlat1 * u_xlat2.xxxx;
    u_xlat2.xy = max(u_xlat1.yw, u_xlat1.xz);
    u_xlat2.x = max(u_xlat2.y, u_xlat2.x);
    u_xlatu3 = uvec4(_DsInstances_buf[u_xlati33].value[(64 >> 2) + 0], _DsInstances_buf[u_xlati33].value[(64 >> 2) + 1], _DsInstances_buf[u_xlati33].value[(64 >> 2) + 2], _DsInstances_buf[u_xlati33].value[(64 >> 2) + 3]);
    u_xlati13 = int(bitfieldInsert(1, int(u_xlatu3.y), 1 & int(0x1F), 31));
    u_xlat13.xy = vec2(uintBitsToFloat(_DsStrokes_buf[u_xlati13].value[(0 >> 2) + 0]), uintBitsToFloat(_DsStrokes_buf[u_xlati13].value[(0 >> 2) + 1]));
    u_xlatb24.xy = lessThan(u_xlat13.yyyy, vec4(0.5, 1.5, 0.5, 1.5)).xy;
    u_xlat5.xy = u_xlat13.xx * vec2(-0.5, 0.5);
    u_xlat35 = (u_xlatb24.y) ? 0.0 : u_xlat5.y;
    u_xlat24 = (u_xlatb24.x) ? u_xlat5.x : u_xlat35;
    u_xlat27.x = (-u_xlat13.x) * 0.5 + u_xlat24;
    u_xlat27.y = u_xlat13.x * 0.5 + u_xlat24;
    u_xlat13.x = max((-u_xlat27.x), 0.0);
    u_xlat2.x = u_xlat2.x + u_xlat13.x;
    u_xlat2.x = u_xlat2.x + _DsGlobals.x;
    u_xlat13.xy = u_xlat2.xx + u_xlat4.xy;
    u_xlat5.xy = u_xlat4.zw * vec2(0.5, 0.5) + u_xlat4.xy;
    u_xlat13.xy = min(u_xlat13.xy, u_xlat5.xy);
    u_xlat6 = vec4(uintBitsToFloat(_DsInstances_buf[u_xlati33].value[(32 >> 2) + 0]), uintBitsToFloat(_DsInstances_buf[u_xlati33].value[(32 >> 2) + 1]), uintBitsToFloat(_DsInstances_buf[u_xlati33].value[(32 >> 2) + 2]), uintBitsToFloat(_DsInstances_buf[u_xlati33].value[(32 >> 2) + 3]));
    u_xlat7.xy = vec2(uintBitsToFloat(_DsInstances_buf[u_xlati33].value[(48 >> 2) + 0]), uintBitsToFloat(_DsInstances_buf[u_xlati33].value[(48 >> 2) + 1]));
    u_xlatu33 = uint(u_xlat6.w);
    u_xlatu35 = u_xlatu33 >> (4u & uint(0x1F));
    u_xlati35 = int(u_xlatu35) + int(0xFFFFFFFFu);
    u_xlat8 = vec4(uintBitsToFloat(_DsExtents_buf[u_xlati35].value[(0 >> 2) + 0]), uintBitsToFloat(_DsExtents_buf[u_xlati35].value[(0 >> 2) + 1]), uintBitsToFloat(_DsExtents_buf[u_xlati35].value[(0 >> 2) + 2]), uintBitsToFloat(_DsExtents_buf[u_xlati35].value[(0 >> 2) + 3]));
    u_xlat35 = u_xlat6.y + _DsGlobals.x;
    u_xlat17.xz = (-vec2(u_xlat35)) + u_xlat8.xy;
    u_xlati9 = ivec4(uvec4(u_xlatu33) & uvec4(1u, 2u, 4u, 8u));
    u_xlat10.x = (u_xlati9.x != 0) ? u_xlat17.x : u_xlat8.x;
    u_xlat10.y = (u_xlati9.y != 0) ? u_xlat17.z : u_xlat8.y;
    u_xlat17.xz = vec2(u_xlat35) + u_xlat8.zw;
    u_xlat10.z = (u_xlati9.z != 0) ? u_xlat17.x : u_xlat8.z;
    u_xlat10.w = (u_xlati9.w != 0) ? u_xlat17.z : u_xlat8.w;
    u_xlat17.xz = u_xlat4.zw + u_xlat4.xy;
    u_xlat8.zw = vec2(u_xlat35) + u_xlat17.xz;
    u_xlat17.xz = (-u_xlat2.xx) + u_xlat17.xz;
    u_xlat17.xz = max(u_xlat5.xy, u_xlat17.xz);
    u_xlat8.xy = (-vec2(u_xlat35)) + u_xlat4.xy;
    u_xlat2.xw = u_xlat4.zw * vec2(0.5, 0.5);
    u_xlat4 = (uint(u_xlatu33) != uint(0)) ? u_xlat10 : u_xlat8;
    u_xlat13.xy = max(u_xlat13.xy, u_xlat4.xy);
    u_xlat13.xy = min(u_xlat4.zw, u_xlat13.xy);
    u_xlat13.xy = (u_xlati0.y != 0) ? u_xlat13.xy : u_xlat4.xy;
    u_xlat4.xy = max(u_xlat4.xy, u_xlat17.xz);
    u_xlat4.xy = min(u_xlat4.zw, u_xlat4.xy);
    u_xlat11.xz = (u_xlati0.y != 0) ? u_xlat4.xy : u_xlat4.zw;
    u_xlat4.x = (u_xlati0.z != 0) ? u_xlat11.x : u_xlat13.x;
    u_xlat4.y = (u_xlati0.x != 0) ? u_xlat11.z : u_xlat13.y;
    u_xlat0.xy = (-u_xlat7.yx) + u_xlat4.yx;
    u_xlat22.xy = (-u_xlat5.xy) + u_xlat4.xy;
    u_xlat4.x = sin(u_xlat6.z);
    u_xlat5.x = cos(u_xlat6.z);
    u_xlat13.xy = u_xlat0.xy * u_xlat4.xx;
    u_xlat4.x = u_xlat0.y * u_xlat5.x + (-u_xlat13.x);
    u_xlat4.y = u_xlat0.x * u_xlat5.x + u_xlat13.y;
    u_xlat0.xy = u_xlat4.xy + u_xlat7.xy;
    u_xlat4 = u_xlat0.yyyy * hlslcc_mtx4x4unity_ObjectToWorld[1];
    u_xlat4 = hlslcc_mtx4x4unity_ObjectToWorld[0] * u_xlat0.xxxx + u_xlat4;
    vs_TEXCOORD5.xy = u_xlat0.xy;
    u_xlat4 = u_xlat4 + hlslcc_mtx4x4unity_ObjectToWorld[3];
    u_xlat7 = u_xlat4.yyyy * hlslcc_mtx4x4unity_MatrixVP[1];
    u_xlat7 = hlslcc_mtx4x4unity_MatrixVP[0] * u_xlat4.xxxx + u_xlat7;
    u_xlat7 = hlslcc_mtx4x4unity_MatrixVP[2] * u_xlat4.zzzz + u_xlat7;
    gl_Position = hlslcc_mtx4x4unity_MatrixVP[3] * u_xlat4.wwww + u_xlat7;
    u_xlatb0 = 0.0<_DsGlobals.x;
    u_xlat0.x = (u_xlatb0) ? _DsGlobals.x : 1.0;
    vs_TEXCOORD0.xy = u_xlat22.xy / u_xlat0.xx;
    vs_TEXCOORD0.zw = vec2(0.0, 0.0);
    vs_TEXCOORD1.xy = u_xlat2.xw / u_xlat0.xx;
    vs_TEXCOORD1.zw = u_xlat27.xy / u_xlat0.xx;
    vs_TEXCOORD2 = u_xlat1 / u_xlat0.xxxx;
    u_xlati0.x = int(u_xlatu3.y) << (1 & int(0x1F));
    vs_TEXCOORD4.xzw = u_xlatu3.xzw;
    u_xlat0 = vec4(uintBitsToFloat(_DsStrokes_buf[u_xlati0.x].value[(0 >> 2) + 0]), uintBitsToFloat(_DsStrokes_buf[u_xlati0.x].value[(0 >> 2) + 1]), uintBitsToFloat(_DsStrokes_buf[u_xlati0.x].value[(0 >> 2) + 2]), uintBitsToFloat(_DsStrokes_buf[u_xlati0.x].value[(0 >> 2) + 3]));
    vs_TEXCOORD3.w = u_xlat6.x * u_xlat0.w;
    vs_TEXCOORD3.xyz = u_xlat0.xyz;
    vs_TEXCOORD4.y = 0u;
    return;
}

#endif
#ifdef FRAGMENT
#version 310 es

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
layout(location = 0) in highp  vec4 vs_TEXCOORD0;
layout(location = 1) flat in highp  vec4 vs_TEXCOORD1;
layout(location = 2) flat in highp  vec4 vs_TEXCOORD2;
layout(location = 3) flat in highp  vec4 vs_TEXCOORD3;
layout(location = 4) flat in highp  uvec4 vs_TEXCOORD4;
layout(location = 5) in highp  vec2 vs_TEXCOORD5;
layout(location = 0) out highp vec4 SV_Target0;
vec2 u_xlat0;
bvec2 u_xlatb0;
vec4 u_xlat1;
int u_xlati1;
bool u_xlatb1;
vec4 u_xlat2;
vec4 u_xlat3;
bvec2 u_xlatb3;
bvec4 u_xlatb4;
vec2 u_xlat5;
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
    u_xlatb0.xy = lessThan(vs_TEXCOORD0.yxyy, vec4(0.0, 0.0, 0.0, 0.0)).xy;
    u_xlat5.xy = (u_xlatb0.y) ? vs_TEXCOORD2.xw : vs_TEXCOORD2.yz;
    u_xlat0.x = (u_xlatb0.x) ? u_xlat5.x : u_xlat5.y;
    u_xlat5.xy = abs(vs_TEXCOORD0.xy) + (-vs_TEXCOORD1.xy);
    u_xlat5.xy = u_xlat0.xx + u_xlat5.xy;
    u_xlat15 = max(u_xlat5.y, u_xlat5.x);
    u_xlat15 = min(u_xlat15, 0.0);
    u_xlat5.xy = max(u_xlat5.xy, vec2(0.0, 0.0));
    u_xlat5.x = dot(u_xlat5.xy, u_xlat5.xy);
    u_xlat5.x = sqrt(u_xlat5.x);
    u_xlat5.x = u_xlat5.x + u_xlat15;
    u_xlat0.x = (-u_xlat0.x) + u_xlat5.x;
    u_xlat0.xy = u_xlat0.xx + (-vs_TEXCOORD1.wz);
    u_xlat0.xy = (-u_xlat0.xy) + vec2(0.5, 0.5);
    u_xlat0.xy = clamp(u_xlat0.xy, 0.0, 1.0);
    u_xlat0.x = (-u_xlat0.y) + u_xlat0.x;
    u_xlat0.x = max(u_xlat0.x, 0.0);
    u_xlatb5 = 0.0<_DsGlobals.x;
    u_xlat10 = float(1.0);
    for(uint u_xlatu_loop_1 = uint(0u) ; u_xlatu_loop_1<vs_TEXCOORD4.w ; u_xlatu_loop_1++)
    {
        u_xlati1 = int(u_xlatu_loop_1) + int(vs_TEXCOORD4.z);
        u_xlati6 = u_xlati1 << (1 & int(0x1F));
        u_xlat2 = vec4(uintBitsToFloat(_DsClipBoxes_buf[u_xlati6].value[(0 >> 2) + 0]), uintBitsToFloat(_DsClipBoxes_buf[u_xlati6].value[(0 >> 2) + 1]), uintBitsToFloat(_DsClipBoxes_buf[u_xlati6].value[(0 >> 2) + 2]), uintBitsToFloat(_DsClipBoxes_buf[u_xlati6].value[(0 >> 2) + 3]));
        u_xlati1 = int(bitfieldInsert(1, u_xlati1, 1 & int(0x1F), 31));
        u_xlat1 = vec4(uintBitsToFloat(_DsClipBoxes_buf[u_xlati1].value[(0 >> 2) + 0]), uintBitsToFloat(_DsClipBoxes_buf[u_xlati1].value[(0 >> 2) + 1]), uintBitsToFloat(_DsClipBoxes_buf[u_xlati1].value[(0 >> 2) + 2]), uintBitsToFloat(_DsClipBoxes_buf[u_xlati1].value[(0 >> 2) + 3]));
        u_xlat2.xy = u_xlat2.zw * vec2(0.5, 0.5) + u_xlat2.xy;
        u_xlat2.xy = (-u_xlat2.xy) + vs_TEXCOORD5.xy;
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
