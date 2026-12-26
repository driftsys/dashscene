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

layout(std430, binding = 0) readonly buffer _DsStrokes {
	_DsStrokes_type _DsStrokes_buf[];
};
 struct _DsExtents_type {
	uint[4] value;
};

layout(std430, binding = 1) readonly buffer _DsExtents {
	_DsExtents_type _DsExtents_buf[];
};
 struct _DsInstances_type {
	uint[20] value;
};

layout(std430, binding = 2) readonly buffer _DsInstances {
	_DsInstances_type _DsInstances_buf[];
};
layout(location = 0) out highp vec4 vs_TEXCOORD0;
layout(location = 1) flat out highp vec4 vs_TEXCOORD1;
layout(location = 2) flat out highp vec4 vs_TEXCOORD2;
layout(location = 3) flat out highp vec4 vs_TEXCOORD3;
layout(location = 4) flat out highp uvec4 vs_TEXCOORD4;
vec4 u_xlat0;
int u_xlati0;
uint u_xlatu0;
bool u_xlatb0;
uvec4 u_xlatu1;
vec4 u_xlat2;
bvec4 u_xlatb2;
vec4 u_xlat3;
vec4 u_xlat4;
uint u_xlatu4;
bool u_xlatb4;
vec4 u_xlat5;
vec4 u_xlat6;
vec4 u_xlat7;
vec4 u_xlat8;
ivec4 u_xlati8;
vec4 u_xlat9;
uint u_xlatu9;
vec2 u_xlat10;
int u_xlati10;
bool u_xlatb10;
uint u_xlatu14;
bool u_xlatb14;
float u_xlat15;
bvec3 u_xlatb15;
vec2 u_xlat20;
bvec2 u_xlatb20;
vec2 u_xlat22;
vec2 u_xlat26;
float u_xlat30;
int u_xlati35;
uint u_xlatu35;
void main()
{
    u_xlati0 = gl_InstanceID + _DsFirstInstance;
    u_xlatu1 = uvec4(_DsInstances_buf[u_xlati0].value[(64 >> 2) + 0], _DsInstances_buf[u_xlati0].value[(64 >> 2) + 1], _DsInstances_buf[u_xlati0].value[(64 >> 2) + 2], _DsInstances_buf[u_xlati0].value[(64 >> 2) + 3]);
    u_xlati10 = int(bitfieldInsert(1, int(u_xlatu1.y), 1 & int(0x1F), 31));
    u_xlat10.xy = vec2(uintBitsToFloat(_DsStrokes_buf[u_xlati10].value[(0 >> 2) + 0]), uintBitsToFloat(_DsStrokes_buf[u_xlati10].value[(0 >> 2) + 1]));
    u_xlatb20.xy = lessThan(u_xlat10.yyyy, vec4(0.5, 1.5, 0.5, 1.5)).xy;
    u_xlat2.xy = u_xlat10.xx * vec2(-0.5, 0.5);
    u_xlat30 = (u_xlatb20.y) ? 0.0 : u_xlat2.y;
    u_xlat20.x = (u_xlatb20.x) ? u_xlat2.x : u_xlat30;
    u_xlat22.x = (-u_xlat10.x) * 0.5 + u_xlat20.x;
    u_xlat22.y = u_xlat10.x * 0.5 + u_xlat20.x;
    u_xlat10.x = max((-u_xlat22.x), 0.0);
    u_xlat3 = vec4(uintBitsToFloat(_DsInstances_buf[u_xlati0].value[(16 >> 2) + 0]), uintBitsToFloat(_DsInstances_buf[u_xlati0].value[(16 >> 2) + 1]), uintBitsToFloat(_DsInstances_buf[u_xlati0].value[(16 >> 2) + 2]), uintBitsToFloat(_DsInstances_buf[u_xlati0].value[(16 >> 2) + 3]));
    u_xlat20.xy = max(u_xlat3.yw, u_xlat3.xz);
    u_xlat20.x = max(u_xlat20.y, u_xlat20.x);
    u_xlat10.x = u_xlat20.x + u_xlat10.x;
    u_xlat10.x = u_xlat10.x + _DsGlobals.x;
    u_xlat4 = vec4(uintBitsToFloat(_DsInstances_buf[u_xlati0].value[(0 >> 2) + 0]), uintBitsToFloat(_DsInstances_buf[u_xlati0].value[(0 >> 2) + 1]), uintBitsToFloat(_DsInstances_buf[u_xlati0].value[(0 >> 2) + 2]), uintBitsToFloat(_DsInstances_buf[u_xlati0].value[(0 >> 2) + 3]));
    u_xlat20.xy = u_xlat10.xx + u_xlat4.xy;
    u_xlat2.xy = u_xlat4.zw * vec2(0.5, 0.5) + u_xlat4.xy;
    u_xlat20.xy = min(u_xlat20.xy, u_xlat2.xy);
    u_xlat5 = vec4(uintBitsToFloat(_DsInstances_buf[u_xlati0].value[(32 >> 2) + 0]), uintBitsToFloat(_DsInstances_buf[u_xlati0].value[(32 >> 2) + 1]), uintBitsToFloat(_DsInstances_buf[u_xlati0].value[(32 >> 2) + 2]), uintBitsToFloat(_DsInstances_buf[u_xlati0].value[(32 >> 2) + 3]));
    u_xlat6.xy = vec2(uintBitsToFloat(_DsInstances_buf[u_xlati0].value[(48 >> 2) + 0]), uintBitsToFloat(_DsInstances_buf[u_xlati0].value[(48 >> 2) + 1]));
    u_xlatu0 = uint(u_xlat5.w);
    u_xlatu35 = u_xlatu0 >> (4u & uint(0x1F));
    u_xlati35 = int(u_xlatu35) + int(0xFFFFFFFFu);
    u_xlat7 = vec4(uintBitsToFloat(_DsExtents_buf[u_xlati35].value[(0 >> 2) + 0]), uintBitsToFloat(_DsExtents_buf[u_xlati35].value[(0 >> 2) + 1]), uintBitsToFloat(_DsExtents_buf[u_xlati35].value[(0 >> 2) + 2]), uintBitsToFloat(_DsExtents_buf[u_xlati35].value[(0 >> 2) + 3]));
    u_xlat15 = u_xlat5.y + _DsGlobals.x;
    u_xlat26.xy = (-vec2(u_xlat15)) + u_xlat7.xy;
    u_xlati8 = ivec4(uvec4(u_xlatu0) & uvec4(1u, 2u, 4u, 8u));
    u_xlat9.x = (u_xlati8.x != 0) ? u_xlat26.x : u_xlat7.x;
    u_xlat9.y = (u_xlati8.y != 0) ? u_xlat26.y : u_xlat7.y;
    u_xlat26.xy = vec2(u_xlat15) + u_xlat7.zw;
    u_xlat9.z = (u_xlati8.z != 0) ? u_xlat26.x : u_xlat7.z;
    u_xlat9.w = (u_xlati8.w != 0) ? u_xlat26.y : u_xlat7.w;
    u_xlat26.xy = u_xlat4.zw + u_xlat4.xy;
    u_xlat7.zw = vec2(u_xlat15) + u_xlat26.xy;
    u_xlat26.xy = (-u_xlat10.xx) + u_xlat26.xy;
    u_xlat26.xy = max(u_xlat2.xy, u_xlat26.xy);
    u_xlat7.xy = u_xlat4.xy + (-vec2(u_xlat15));
    u_xlat7 = (uint(u_xlatu0) != uint(0)) ? u_xlat9 : u_xlat7;
    u_xlat0.xy = max(u_xlat20.xy, u_xlat7.xy);
    u_xlat0.xy = min(u_xlat7.zw, u_xlat0.xy);
    u_xlat4.xy = max(u_xlat26.xy, u_xlat7.xy);
    u_xlat8.xy = min(u_xlat7.zw, u_xlat4.xy);
    u_xlat0.z = u_xlat7.x;
    u_xlat8.z = u_xlat7.z;
    {
        uint quo = uint(gl_VertexID) / 6u;
        uint rem = uint(gl_VertexID) % 6u;
        u_xlatu4 = quo;
        u_xlatu9 = rem;
    }
    u_xlatb15.xz = equal(ivec4(u_xlatu4), ivec4(1, 0, 2, 2)).xz;
    u_xlat0.xz = (u_xlatb15.z) ? u_xlat0.zx : u_xlat8.xz;
    u_xlat0.w = u_xlat8.y;
    u_xlat8.xzw = u_xlat7.xzw;
    u_xlat8 = (u_xlatb15.x) ? u_xlat8 : u_xlat0;
    u_xlat7.w = u_xlat0.y;
    u_xlat0 = (uint(u_xlatu4) != uint(0)) ? u_xlat8 : u_xlat7;
    u_xlatb4 = int(u_xlatu9)==3;
    u_xlatu14 = u_xlatu9 + 4294967294u;
    u_xlatu4 = (u_xlatb4) ? 0u : u_xlatu14;
    u_xlatb14 = u_xlatu9<3u;
    u_xlatu4 = (u_xlatb14) ? u_xlatu9 : u_xlatu4;
    u_xlatb15.xz = equal(ivec4(u_xlatu4), ivec4(1, 0, 2, 2)).xz;
    u_xlatb4 = u_xlatu4>=2u;
    u_xlat4.y = (u_xlatb4) ? u_xlat0.w : u_xlat0.y;
    u_xlatb10 = u_xlatb15.z || u_xlatb15.x;
    u_xlat4.x = (u_xlatb10) ? u_xlat0.z : u_xlat0.x;
    u_xlat0.xy = (-u_xlat6.yx) + u_xlat4.yx;
    u_xlat20.xy = (-u_xlat2.xy) + u_xlat4.xy;
    u_xlat2.x = sin(u_xlat5.z);
    u_xlat4.x = cos(u_xlat5.z);
    u_xlat2.xy = u_xlat0.xy * u_xlat2.xx;
    u_xlat7.x = u_xlat0.y * u_xlat4.x + (-u_xlat2.x);
    u_xlat7.y = u_xlat0.x * u_xlat4.x + u_xlat2.y;
    u_xlat0.xy = u_xlat6.xy + u_xlat7.xy;
    u_xlat6 = u_xlat0.yyyy * hlslcc_mtx4x4unity_ObjectToWorld[1];
    u_xlat6 = hlslcc_mtx4x4unity_ObjectToWorld[0] * u_xlat0.xxxx + u_xlat6;
    u_xlat6 = u_xlat6 + hlslcc_mtx4x4unity_ObjectToWorld[3];
    u_xlat7 = u_xlat6.yyyy * hlslcc_mtx4x4unity_MatrixVP[1];
    u_xlat7 = hlslcc_mtx4x4unity_MatrixVP[0] * u_xlat6.xxxx + u_xlat7;
    u_xlat7 = hlslcc_mtx4x4unity_MatrixVP[2] * u_xlat6.zzzz + u_xlat7;
    gl_Position = hlslcc_mtx4x4unity_MatrixVP[3] * u_xlat6.wwww + u_xlat7;
    u_xlatb0 = 0.0<_DsGlobals.x;
    u_xlat0.x = (u_xlatb0) ? _DsGlobals.x : 1.0;
    vs_TEXCOORD0.xy = u_xlat20.xy / u_xlat0.xx;
    vs_TEXCOORD0.zw = vec2(0.0, 0.0);
    vs_TEXCOORD1.zw = u_xlat22.xy / u_xlat0.xx;
    u_xlat10.xy = u_xlat4.zw * vec2(0.5, 0.5);
    vs_TEXCOORD1.xy = u_xlat10.xy / u_xlat0.xx;
    u_xlat2 = u_xlat3.ywzx + u_xlat3.xzyw;
    u_xlat4 = u_xlat4.zzww / u_xlat2;
    u_xlatb2 = lessThan(vec4(0.0, 0.0, 0.0, 0.0), u_xlat2);
    u_xlat10.x = min(u_xlat4.x, 1.0);
    u_xlat10.x = (u_xlatb2.x) ? u_xlat10.x : 1.0;
    u_xlat20.x = min(u_xlat4.y, u_xlat10.x);
    u_xlat10.x = (u_xlatb2.y) ? u_xlat20.x : u_xlat10.x;
    u_xlat20.x = min(u_xlat4.z, u_xlat10.x);
    u_xlat10.x = (u_xlatb2.z) ? u_xlat20.x : u_xlat10.x;
    u_xlat20.x = min(u_xlat4.w, u_xlat10.x);
    u_xlat10.x = (u_xlatb2.w) ? u_xlat20.x : u_xlat10.x;
    u_xlat2 = u_xlat10.xxxx * u_xlat3;
    vs_TEXCOORD2 = u_xlat2 / u_xlat0.xxxx;
    u_xlati0 = int(u_xlatu1.y) << (1 & int(0x1F));
    vs_TEXCOORD4.xzw = u_xlatu1.xzw;
    u_xlat0 = vec4(uintBitsToFloat(_DsStrokes_buf[u_xlati0].value[(0 >> 2) + 0]), uintBitsToFloat(_DsStrokes_buf[u_xlati0].value[(0 >> 2) + 1]), uintBitsToFloat(_DsStrokes_buf[u_xlati0].value[(0 >> 2) + 2]), uintBitsToFloat(_DsStrokes_buf[u_xlati0].value[(0 >> 2) + 3]));
    vs_TEXCOORD3.w = u_xlat5.x * u_xlat0.w;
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
layout(location = 0) in highp  vec4 vs_TEXCOORD0;
layout(location = 1) flat in highp  vec4 vs_TEXCOORD1;
layout(location = 2) flat in highp  vec4 vs_TEXCOORD2;
layout(location = 3) flat in highp  vec4 vs_TEXCOORD3;
layout(location = 0) out highp vec4 SV_Target0;
vec2 u_xlat0;
bvec2 u_xlatb0;
vec2 u_xlat1;
bool u_xlatb1;
vec2 u_xlat2;
vec2 u_xlat4;
bvec2 u_xlatb4;
void main()
{
    u_xlatb0.xy = lessThan(vs_TEXCOORD0.yxyy, vec4(0.0, 0.0, 0.0, 0.0)).xy;
    u_xlat2.xy = (u_xlatb0.y) ? vs_TEXCOORD2.xw : vs_TEXCOORD2.yz;
    u_xlat0.x = (u_xlatb0.x) ? u_xlat2.x : u_xlat2.y;
    u_xlat2.xy = abs(vs_TEXCOORD0.xy) + (-vs_TEXCOORD1.xy);
    u_xlat2.xy = u_xlat0.xx + u_xlat2.xy;
    u_xlat1.xy = max(u_xlat2.xy, vec2(0.0, 0.0));
    u_xlat2.x = max(u_xlat2.y, u_xlat2.x);
    u_xlat2.x = min(u_xlat2.x, 0.0);
    u_xlat4.x = dot(u_xlat1.xy, u_xlat1.xy);
    u_xlat4.x = sqrt(u_xlat4.x);
    u_xlat2.x = u_xlat4.x + u_xlat2.x;
    u_xlat0.x = (-u_xlat0.x) + u_xlat2.x;
    u_xlat0.xy = u_xlat0.xx + (-vs_TEXCOORD1.wz);
    u_xlatb4.xy = greaterThanEqual(vec4(0.0, 0.0, 0.0, 0.0), u_xlat0.xyxy).xy;
    u_xlat4.x = (u_xlatb4.x) ? float(-0.5) : float(0.5);
    u_xlat4.y = (u_xlatb4.y) ? float(-0.5) : float(0.5);
    u_xlatb1 = 0.0<_DsGlobals.x;
    u_xlat0.xy = (bool(u_xlatb1)) ? u_xlat0.xy : u_xlat4.xy;
    u_xlat0.xy = (-u_xlat0.xy) + vec2(0.5, 0.5);
    u_xlat0.xy = clamp(u_xlat0.xy, 0.0, 1.0);
    u_xlat0.x = (-u_xlat0.y) + u_xlat0.x;
    u_xlat0.x = max(u_xlat0.x, 0.0);
    SV_Target0.w = u_xlat0.x * vs_TEXCOORD3.w;
    SV_Target0.xyz = vs_TEXCOORD3.xyz;
    return;
}

#endif
