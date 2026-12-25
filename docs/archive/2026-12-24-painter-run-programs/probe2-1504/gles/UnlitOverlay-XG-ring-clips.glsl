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
layout(location = 4) flat out highp vec2 vs_TEXCOORD4;
layout(location = 5) flat out highp uvec4 vs_TEXCOORD5;
layout(location = 6) out highp vec2 vs_TEXCOORD6;
vec4 u_xlat0;
int u_xlati0;
bvec4 u_xlatb0;
vec4 u_xlat1;
vec4 u_xlat2;
uint u_xlatu2;
bvec2 u_xlatb2;
vec4 u_xlat3;
ivec4 u_xlati3;
vec4 u_xlat4;
uvec4 u_xlatu5;
vec2 u_xlat6;
bvec2 u_xlatb7;
vec4 u_xlat8;
vec4 u_xlat9;
uint u_xlatu10;
vec3 u_xlat11;
uint u_xlatu11;
bvec3 u_xlatb11;
vec3 u_xlat12;
float u_xlat22;
int u_xlati22;
uint u_xlatu22;
vec2 u_xlat28;
vec2 u_xlat29;
float u_xlat33;
int u_xlati33;
uint u_xlatu33;
bool u_xlatb33;
void main()
{
    u_xlati0 = gl_InstanceID + _DsFirstInstance;
    u_xlat1 = vec4(uintBitsToFloat(_DsInstances_buf[u_xlati0].value[(32 >> 2) + 0]), uintBitsToFloat(_DsInstances_buf[u_xlati0].value[(32 >> 2) + 1]), uintBitsToFloat(_DsInstances_buf[u_xlati0].value[(32 >> 2) + 2]), uintBitsToFloat(_DsInstances_buf[u_xlati0].value[(32 >> 2) + 3]));
    u_xlatu11 = uint(u_xlat1.w);
    u_xlatu22 = u_xlatu11 >> (4u & uint(0x1F));
    u_xlati22 = int(u_xlatu22) + int(0xFFFFFFFFu);
    u_xlat2 = vec4(uintBitsToFloat(_DsExtents_buf[u_xlati22].value[(0 >> 2) + 0]), uintBitsToFloat(_DsExtents_buf[u_xlati22].value[(0 >> 2) + 1]), uintBitsToFloat(_DsExtents_buf[u_xlati22].value[(0 >> 2) + 2]), uintBitsToFloat(_DsExtents_buf[u_xlati22].value[(0 >> 2) + 3]));
    u_xlat22 = u_xlat1.y + _DsGlobals.x;
    u_xlat12.xz = (-vec2(u_xlat22)) + u_xlat2.xy;
    u_xlati3 = ivec4(uvec4(u_xlatu11) & uvec4(1u, 2u, 4u, 8u));
    u_xlat4.x = (u_xlati3.x != 0) ? u_xlat12.x : u_xlat2.x;
    u_xlat4.y = (u_xlati3.y != 0) ? u_xlat12.z : u_xlat2.y;
    u_xlat12.xz = vec2(u_xlat22) + u_xlat2.zw;
    u_xlat4.z = (u_xlati3.z != 0) ? u_xlat12.x : u_xlat2.z;
    u_xlat4.w = (u_xlati3.w != 0) ? u_xlat12.z : u_xlat2.w;
    u_xlat2 = vec4(uintBitsToFloat(_DsInstances_buf[u_xlati0].value[(0 >> 2) + 0]), uintBitsToFloat(_DsInstances_buf[u_xlati0].value[(0 >> 2) + 1]), uintBitsToFloat(_DsInstances_buf[u_xlati0].value[(0 >> 2) + 2]), uintBitsToFloat(_DsInstances_buf[u_xlati0].value[(0 >> 2) + 3]));
    u_xlat12.xz = u_xlat2.zw + u_xlat2.xy;
    u_xlat3.zw = vec2(u_xlat22) + u_xlat12.xz;
    u_xlat3.xy = (-vec2(u_xlat22)) + u_xlat2.xy;
    u_xlat3 = (uint(u_xlatu11) != uint(0)) ? u_xlat4 : u_xlat3;
    u_xlat4 = vec4(uintBitsToFloat(_DsInstances_buf[u_xlati0].value[(16 >> 2) + 0]), uintBitsToFloat(_DsInstances_buf[u_xlati0].value[(16 >> 2) + 1]), uintBitsToFloat(_DsInstances_buf[u_xlati0].value[(16 >> 2) + 2]), uintBitsToFloat(_DsInstances_buf[u_xlati0].value[(16 >> 2) + 3]));
    u_xlat11.xy = max(u_xlat4.yw, u_xlat4.xz);
    u_xlat11.x = max(u_xlat11.y, u_xlat11.x);
    u_xlatu5 = uvec4(_DsInstances_buf[u_xlati0].value[(64 >> 2) + 0], _DsInstances_buf[u_xlati0].value[(64 >> 2) + 1], _DsInstances_buf[u_xlati0].value[(64 >> 2) + 2], _DsInstances_buf[u_xlati0].value[(64 >> 2) + 3]);
    u_xlat0.xz = vec2(uintBitsToFloat(_DsInstances_buf[u_xlati0].value[(48 >> 2) + 0]), uintBitsToFloat(_DsInstances_buf[u_xlati0].value[(48 >> 2) + 1]));
    u_xlati33 = int(bitfieldInsert(1, int(u_xlatu5.y), 1 & int(0x1F), 31));
    u_xlat6.xy = vec2(uintBitsToFloat(_DsStrokes_buf[u_xlati33].value[(0 >> 2) + 0]), uintBitsToFloat(_DsStrokes_buf[u_xlati33].value[(0 >> 2) + 1]));
    u_xlat28.xy = u_xlat6.xx * vec2(0.5, -0.5);
    u_xlatb7.xy = lessThan(u_xlat6.yyyy, vec4(0.5, 1.5, 0.0, 0.0)).xy;
    u_xlat33 = u_xlatb7.y ? u_xlat28.x : float(0.0);
    u_xlat33 = (u_xlatb7.x) ? u_xlat6.x : u_xlat33;
    u_xlat11.x = u_xlat11.x + u_xlat33;
    u_xlat11.x = u_xlat11.x + _DsGlobals.x;
    u_xlat29.xy = u_xlat11.xx + u_xlat2.xy;
    u_xlat11.xz = (-u_xlat11.xx) + u_xlat12.xz;
    u_xlat12.xz = u_xlat2.zw * vec2(0.5, 0.5) + u_xlat2.xy;
    u_xlat2.xy = min(u_xlat12.xz, u_xlat29.xy);
    u_xlat2.xy = max(u_xlat3.xy, u_xlat2.xy);
    u_xlat8.xy = min(u_xlat3.zw, u_xlat2.xy);
    u_xlat11.xz = max(u_xlat11.xz, u_xlat12.xz);
    u_xlat11.xz = max(u_xlat3.xy, u_xlat11.xz);
    u_xlat9.xy = min(u_xlat3.zw, u_xlat11.xz);
    u_xlat8.z = u_xlat3.x;
    u_xlat9.z = u_xlat3.z;
    {
        uint quo = uint(gl_VertexID) / 6u;
        uint rem = uint(gl_VertexID) % 6u;
        u_xlatu2 = quo;
        u_xlatu10 = rem;
    }
    u_xlatb11.xz = equal(ivec4(u_xlatu2), ivec4(1, 0, 2, 2)).xz;
    u_xlat8.xz = (u_xlatb11.z) ? u_xlat8.zx : u_xlat9.xz;
    u_xlat8.w = u_xlat9.y;
    u_xlat9.xzw = u_xlat3.xzw;
    u_xlat9 = (u_xlatb11.x) ? u_xlat9 : u_xlat8;
    u_xlat3.w = u_xlat8.y;
    u_xlat3 = (uint(u_xlatu2) != uint(0)) ? u_xlat9 : u_xlat3;
    u_xlatb11.x = int(u_xlatu10)==3;
    u_xlatu33 = u_xlatu10 + 4294967294u;
    u_xlatu11 = (u_xlatb11.x) ? 0u : u_xlatu33;
    u_xlatb33 = u_xlatu10<3u;
    u_xlatu11 = (u_xlatb33) ? u_xlatu10 : u_xlatu11;
    u_xlatb2.xy = equal(ivec4(u_xlatu11), ivec4(1, 2, 0, 0)).xy;
    u_xlatb11.x = u_xlatu11>=2u;
    u_xlat8.y = (u_xlatb11.x) ? u_xlat3.w : u_xlat3.y;
    u_xlatb11.x = u_xlatb2.y || u_xlatb2.x;
    u_xlat8.x = (u_xlatb11.x) ? u_xlat3.z : u_xlat3.x;
    u_xlat11.xz = (-u_xlat0.zx) + u_xlat8.yx;
    u_xlat12.xz = (-u_xlat12.xz) + u_xlat8.xy;
    vs_TEXCOORD0.xy = u_xlat12.xz / _DsGlobals.xx;
    u_xlat2.x = sin(u_xlat1.z);
    u_xlat3.x = cos(u_xlat1.z);
    u_xlat12.xy = u_xlat11.xz * u_xlat2.xx;
    u_xlat2.x = u_xlat11.z * u_xlat3.x + (-u_xlat12.x);
    u_xlat2.y = u_xlat11.x * u_xlat3.x + u_xlat12.y;
    u_xlat0.xy = u_xlat0.xz + u_xlat2.xy;
    u_xlat3 = u_xlat0.yyyy * hlslcc_mtx4x4unity_ObjectToWorld[1];
    u_xlat3 = hlslcc_mtx4x4unity_ObjectToWorld[0] * u_xlat0.xxxx + u_xlat3;
    vs_TEXCOORD6.xy = u_xlat0.xy;
    u_xlat0 = u_xlat3 + hlslcc_mtx4x4unity_ObjectToWorld[3];
    u_xlat3 = u_xlat0.yyyy * hlslcc_mtx4x4unity_MatrixVP[1];
    u_xlat3 = hlslcc_mtx4x4unity_MatrixVP[0] * u_xlat0.xxxx + u_xlat3;
    u_xlat3 = hlslcc_mtx4x4unity_MatrixVP[2] * u_xlat0.zzzz + u_xlat3;
    gl_Position = hlslcc_mtx4x4unity_MatrixVP[3] * u_xlat0.wwww + u_xlat3;
    vs_TEXCOORD0.zw = vec2(0.0, 0.0);
    u_xlat0.xy = u_xlat2.zw * vec2(0.5, 0.5);
    vs_TEXCOORD1.xy = u_xlat0.xy / _DsGlobals.xx;
    vs_TEXCOORD1.zw = vec2(0.0, 0.0);
    u_xlat0 = u_xlat4.ywzx + u_xlat4.xzyw;
    u_xlat2 = u_xlat2.zzww / u_xlat0;
    u_xlatb0 = lessThan(vec4(0.0, 0.0, 0.0, 0.0), u_xlat0);
    u_xlat12.x = min(u_xlat2.x, 1.0);
    u_xlat0.x = (u_xlatb0.x) ? u_xlat12.x : 1.0;
    u_xlat12.x = min(u_xlat2.y, u_xlat0.x);
    u_xlat0.x = (u_xlatb0.y) ? u_xlat12.x : u_xlat0.x;
    u_xlat11.x = min(u_xlat2.z, u_xlat0.x);
    u_xlat0.x = (u_xlatb0.z) ? u_xlat11.x : u_xlat0.x;
    u_xlat11.x = min(u_xlat2.w, u_xlat0.x);
    u_xlat0.x = (u_xlatb0.w) ? u_xlat11.x : u_xlat0.x;
    u_xlat0 = u_xlat0.xxxx * u_xlat4;
    vs_TEXCOORD2 = u_xlat0 / _DsGlobals.xxxx;
    u_xlati0 = int(u_xlatu5.y) << (1 & int(0x1F));
    vs_TEXCOORD5 = u_xlatu5;
    u_xlat0 = vec4(uintBitsToFloat(_DsStrokes_buf[u_xlati0].value[(0 >> 2) + 0]), uintBitsToFloat(_DsStrokes_buf[u_xlati0].value[(0 >> 2) + 1]), uintBitsToFloat(_DsStrokes_buf[u_xlati0].value[(0 >> 2) + 2]), uintBitsToFloat(_DsStrokes_buf[u_xlati0].value[(0 >> 2) + 3]));
    vs_TEXCOORD3.w = u_xlat1.x * u_xlat0.w;
    vs_TEXCOORD3.xyz = u_xlat0.xyz;
    u_xlat0.x = (u_xlatb7.y) ? 0.0 : u_xlat28.x;
    u_xlat0.x = (u_xlatb7.x) ? u_xlat28.y : u_xlat0.x;
    u_xlat1.x = u_xlat6.x * 0.5 + u_xlat0.x;
    u_xlat1.y = (-u_xlat6.x) * 0.5 + u_xlat0.x;
    vs_TEXCOORD4.xy = u_xlat1.xy / _DsGlobals.xx;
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
layout(location = 4) flat in highp  vec2 vs_TEXCOORD4;
layout(location = 5) flat in highp  uvec4 vs_TEXCOORD5;
layout(location = 6) in highp  vec2 vs_TEXCOORD6;
layout(location = 0) out highp vec4 SV_Target0;
vec3 u_xlat0;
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
    u_xlatb0.xy = lessThan(vs_TEXCOORD0.xyxx, vec4(0.0, 0.0, 0.0, 0.0)).xy;
    u_xlat0.xz = (u_xlatb0.x) ? vs_TEXCOORD2.xw : vs_TEXCOORD2.yz;
    u_xlat0.x = (u_xlatb0.y) ? u_xlat0.x : u_xlat0.z;
    u_xlat5.xy = abs(vs_TEXCOORD0.xy) + (-vs_TEXCOORD1.xy);
    u_xlat5.xy = u_xlat0.xx + u_xlat5.xy;
    u_xlat15 = max(u_xlat5.y, u_xlat5.x);
    u_xlat15 = min(u_xlat15, 0.0);
    u_xlat5.xy = max(u_xlat5.xy, vec2(0.0, 0.0));
    u_xlat5.x = dot(u_xlat5.xy, u_xlat5.xy);
    u_xlat5.x = sqrt(u_xlat5.x);
    u_xlat5.x = u_xlat5.x + u_xlat15;
    u_xlat0.x = (-u_xlat0.x) + u_xlat5.x;
    u_xlat0.xy = u_xlat0.xx + (-vs_TEXCOORD4.xy);
    u_xlat0.xy = (-u_xlat0.xy) + vec2(0.5, 0.5);
    u_xlat0.xy = clamp(u_xlat0.xy, 0.0, 1.0);
    u_xlat0.x = (-u_xlat0.y) + u_xlat0.x;
    u_xlat0.x = max(u_xlat0.x, 0.0);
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
