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
UNITY_BINDING(0) uniform UnityPerDraw {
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
UNITY_BINDING(1) uniform UnityPerMaterial {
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
layout(location = 7) flat out highp uvec4 vs_TEXCOORD4;
layout(location = 4) out highp vec2 vs_TEXCOORD5;
layout(location = 5) flat out highp vec2 vs_TEXCOORD6;
layout(location = 6) flat out highp vec4 vs_TEXCOORD7;
vec4 u_xlat0;
ivec3 u_xlati0;
uvec2 u_xlatu0;
bvec4 u_xlatb0;
vec4 u_xlat1;
uint u_xlatu1;
vec4 u_xlat2;
vec4 u_xlat3;
uvec4 u_xlatu3;
bvec4 u_xlatb3;
vec4 u_xlat4;
vec4 u_xlat5;
vec2 u_xlat6;
vec4 u_xlat7;
vec4 u_xlat8;
vec4 u_xlat9;
ivec4 u_xlati10;
vec4 u_xlat11;
vec3 u_xlat12;
uint u_xlatu12;
bool u_xlatb12;
vec3 u_xlat14;
ivec2 u_xlati14;
bool u_xlatb14;
vec3 u_xlat19;
vec2 u_xlat24;
ivec2 u_xlati24;
uint u_xlatu24;
bvec2 u_xlatb24;
float u_xlat26;
bvec2 u_xlatb26;
vec2 u_xlat30;
int u_xlati36;
uint u_xlatu36;
float u_xlat38;
int u_xlati38;
uint u_xlatu38;
void main()
{
    {
        uint quo = uint(gl_VertexID) / 6u;
        uint rem = uint(gl_VertexID) % 6u;
        u_xlatu0.x = quo;
        u_xlatu1 = rem;
    }
    u_xlatb12 = int(u_xlatu1)==3;
    u_xlatu24 = u_xlatu1 + 4294967294u;
    u_xlatu12 = (u_xlatb12) ? 0u : u_xlatu24;
    u_xlatb24.x = u_xlatu1<3u;
    u_xlatu0.y = (u_xlatb24.x) ? u_xlatu1 : u_xlatu12;
    u_xlatb24.xy = equal(ivec4(u_xlatu0.yyyy), ivec4(1, 2, 1, 2)).xy;
    u_xlatb24.x = u_xlatb24.y || u_xlatb24.x;
    u_xlati24.x = u_xlatb24.x ? 1 : int(0);
    u_xlati0.x = u_xlati24.x + int(u_xlatu0.x);
    u_xlatu0.x = uint(u_xlati0.x) & 3u;
    u_xlatb24.xy = equal(ivec4(u_xlatu0.xxxx), ivec4(1, 2, 1, 2)).xy;
    u_xlati0.xy = ivec2(uvec2(greaterThanEqual(u_xlatu0.xyxx, uvec4(2u, 2u, 0u, 0u)).xy) * 0xFFFFFFFFu);
    u_xlati0.z = int((uint(u_xlatb24.y) * 0xffffffffu) | (uint(u_xlatb24.x) * 0xffffffffu));
    u_xlati36 = gl_InstanceID + _DsFirstInstance;
    u_xlat1 = vec4(uintBitsToFloat(_DsInstances_buf[u_xlati36].value[(16 >> 2) + 0]), uintBitsToFloat(_DsInstances_buf[u_xlati36].value[(16 >> 2) + 1]), uintBitsToFloat(_DsInstances_buf[u_xlati36].value[(16 >> 2) + 2]), uintBitsToFloat(_DsInstances_buf[u_xlati36].value[(16 >> 2) + 3]));
    u_xlat2 = u_xlat1.ywzx + u_xlat1.xzyw;
    u_xlatb3 = lessThan(vec4(0.0, 0.0, 0.0, 0.0), u_xlat2);
    u_xlat4 = vec4(uintBitsToFloat(_DsInstances_buf[u_xlati36].value[(0 >> 2) + 0]), uintBitsToFloat(_DsInstances_buf[u_xlati36].value[(0 >> 2) + 1]), uintBitsToFloat(_DsInstances_buf[u_xlati36].value[(0 >> 2) + 2]), uintBitsToFloat(_DsInstances_buf[u_xlati36].value[(0 >> 2) + 3]));
    u_xlat2 = u_xlat4.zzww / u_xlat2;
    u_xlat2.x = min(u_xlat2.x, 1.0);
    u_xlat2.x = (u_xlatb3.x) ? u_xlat2.x : 1.0;
    u_xlat14.x = min(u_xlat2.y, u_xlat2.x);
    u_xlat2.x = (u_xlatb3.y) ? u_xlat14.x : u_xlat2.x;
    u_xlat14.x = min(u_xlat2.z, u_xlat2.x);
    u_xlat2.x = (u_xlatb3.z) ? u_xlat14.x : u_xlat2.x;
    u_xlat14.x = min(u_xlat2.w, u_xlat2.x);
    u_xlat2.x = (u_xlatb3.w) ? u_xlat14.x : u_xlat2.x;
    u_xlat1 = u_xlat1 * u_xlat2.xxxx;
    u_xlat2.xy = max(u_xlat1.yw, u_xlat1.xz);
    u_xlat2.x = max(u_xlat2.y, u_xlat2.x);
    u_xlatu3 = uvec4(_DsInstances_buf[u_xlati36].value[(64 >> 2) + 0], _DsInstances_buf[u_xlati36].value[(64 >> 2) + 1], _DsInstances_buf[u_xlati36].value[(64 >> 2) + 2], _DsInstances_buf[u_xlati36].value[(64 >> 2) + 3]);
    u_xlati14.xy = ivec2(bitfieldInsert(int(1), int(u_xlatu3.y), int(1) & int(0x1F), int(31)), bitfieldInsert(int(1), int(u_xlatu3.z), int(1) & int(0x1F), int(31)));
    u_xlat14.xz = vec2(uintBitsToFloat(_DsStrokes_buf[u_xlati14.x].value[(0 >> 2) + 0]), uintBitsToFloat(_DsStrokes_buf[u_xlati14.x].value[(0 >> 2) + 1]));
    u_xlat5 = vec4(uintBitsToFloat(_DsClipBoxes_buf[u_xlati14.y].value[(0 >> 2) + 0]), uintBitsToFloat(_DsClipBoxes_buf[u_xlati14.y].value[(0 >> 2) + 1]), uintBitsToFloat(_DsClipBoxes_buf[u_xlati14.y].value[(0 >> 2) + 2]), uintBitsToFloat(_DsClipBoxes_buf[u_xlati14.y].value[(0 >> 2) + 3]));
    u_xlatb26.xy = lessThan(u_xlat14.zzzz, vec4(0.5, 1.5, 0.5, 1.5)).xy;
    u_xlat6.xy = u_xlat14.xx * vec2(-0.5, 0.5);
    u_xlat38 = (u_xlatb26.y) ? 0.0 : u_xlat6.y;
    u_xlat26 = (u_xlatb26.x) ? u_xlat6.x : u_xlat38;
    u_xlat30.x = (-u_xlat14.x) * 0.5 + u_xlat26;
    u_xlat30.y = u_xlat14.x * 0.5 + u_xlat26;
    u_xlat14.x = max((-u_xlat30.x), 0.0);
    u_xlat2.x = u_xlat2.x + u_xlat14.x;
    u_xlat2.x = u_xlat2.x + _DsGlobals.x;
    u_xlat14.xy = u_xlat2.xx + u_xlat4.xy;
    u_xlat6.xy = u_xlat4.zw * vec2(0.5, 0.5) + u_xlat4.xy;
    u_xlat14.xy = min(u_xlat14.xy, u_xlat6.xy);
    u_xlat7 = vec4(uintBitsToFloat(_DsInstances_buf[u_xlati36].value[(32 >> 2) + 0]), uintBitsToFloat(_DsInstances_buf[u_xlati36].value[(32 >> 2) + 1]), uintBitsToFloat(_DsInstances_buf[u_xlati36].value[(32 >> 2) + 2]), uintBitsToFloat(_DsInstances_buf[u_xlati36].value[(32 >> 2) + 3]));
    u_xlat8.xy = vec2(uintBitsToFloat(_DsInstances_buf[u_xlati36].value[(48 >> 2) + 0]), uintBitsToFloat(_DsInstances_buf[u_xlati36].value[(48 >> 2) + 1]));
    u_xlatu36 = uint(u_xlat7.w);
    u_xlatu38 = u_xlatu36 >> (4u & uint(0x1F));
    u_xlati38 = int(u_xlatu38) + int(0xFFFFFFFFu);
    u_xlat9 = vec4(uintBitsToFloat(_DsExtents_buf[u_xlati38].value[(0 >> 2) + 0]), uintBitsToFloat(_DsExtents_buf[u_xlati38].value[(0 >> 2) + 1]), uintBitsToFloat(_DsExtents_buf[u_xlati38].value[(0 >> 2) + 2]), uintBitsToFloat(_DsExtents_buf[u_xlati38].value[(0 >> 2) + 3]));
    u_xlat38 = u_xlat7.y + _DsGlobals.x;
    u_xlat19.xz = (-vec2(u_xlat38)) + u_xlat9.xy;
    u_xlati10 = ivec4(uvec4(u_xlatu36) & uvec4(1u, 2u, 4u, 8u));
    u_xlat11.x = (u_xlati10.x != 0) ? u_xlat19.x : u_xlat9.x;
    u_xlat11.y = (u_xlati10.y != 0) ? u_xlat19.z : u_xlat9.y;
    u_xlat19.xz = vec2(u_xlat38) + u_xlat9.zw;
    u_xlat11.z = (u_xlati10.z != 0) ? u_xlat19.x : u_xlat9.z;
    u_xlat11.w = (u_xlati10.w != 0) ? u_xlat19.z : u_xlat9.w;
    u_xlat19.xz = u_xlat4.zw + u_xlat4.xy;
    u_xlat9.zw = vec2(u_xlat38) + u_xlat19.xz;
    u_xlat19.xz = (-u_xlat2.xx) + u_xlat19.xz;
    u_xlat19.xz = max(u_xlat6.xy, u_xlat19.xz);
    u_xlat9.xy = (-vec2(u_xlat38)) + u_xlat4.xy;
    u_xlat2.xw = u_xlat4.zw * vec2(0.5, 0.5);
    u_xlat4 = (uint(u_xlatu36) != uint(0)) ? u_xlat11 : u_xlat9;
    u_xlat14.xy = max(u_xlat14.xy, u_xlat4.xy);
    u_xlat14.xy = min(u_xlat4.zw, u_xlat14.xy);
    u_xlat14.xy = (u_xlati0.y != 0) ? u_xlat14.xy : u_xlat4.xy;
    u_xlat4.xy = max(u_xlat4.xy, u_xlat19.xz);
    u_xlat4.xy = min(u_xlat4.zw, u_xlat4.xy);
    u_xlat12.xz = (u_xlati0.y != 0) ? u_xlat4.xy : u_xlat4.zw;
    u_xlat4.x = (u_xlati0.z != 0) ? u_xlat12.x : u_xlat14.x;
    u_xlat4.y = (u_xlati0.x != 0) ? u_xlat12.z : u_xlat14.y;
    u_xlat0.xy = (-u_xlat8.yx) + u_xlat4.yx;
    u_xlat24.xy = (-u_xlat6.xy) + u_xlat4.xy;
    u_xlat4.x = sin(u_xlat7.z);
    u_xlat6.x = cos(u_xlat7.z);
    u_xlat14.xy = u_xlat0.xy * u_xlat4.xx;
    u_xlat4.x = u_xlat0.y * u_xlat6.x + (-u_xlat14.x);
    u_xlat4.y = u_xlat0.x * u_xlat6.x + u_xlat14.y;
    u_xlat0.xy = u_xlat4.xy + u_xlat8.xy;
    u_xlat4 = u_xlat0.yyyy * hlslcc_mtx4x4unity_ObjectToWorld[1];
    u_xlat4 = hlslcc_mtx4x4unity_ObjectToWorld[0] * u_xlat0.xxxx + u_xlat4;
    u_xlat4 = u_xlat4 + hlslcc_mtx4x4unity_ObjectToWorld[3];
    u_xlat8 = u_xlat4.yyyy * hlslcc_mtx4x4unity_MatrixVP[1];
    u_xlat8 = hlslcc_mtx4x4unity_MatrixVP[0] * u_xlat4.xxxx + u_xlat8;
    u_xlat8 = hlslcc_mtx4x4unity_MatrixVP[2] * u_xlat4.zzzz + u_xlat8;
    gl_Position = hlslcc_mtx4x4unity_MatrixVP[3] * u_xlat4.wwww + u_xlat8;
    u_xlatb14 = 0.0<_DsGlobals.x;
    u_xlat14.x = (u_xlatb14) ? _DsGlobals.x : 1.0;
    vs_TEXCOORD0.xy = u_xlat24.xy / u_xlat14.xx;
    vs_TEXCOORD0.zw = vec2(0.0, 0.0);
    vs_TEXCOORD1.zw = u_xlat30.xy / u_xlat14.xx;
    vs_TEXCOORD1.xy = u_xlat2.xw / u_xlat14.xx;
    vs_TEXCOORD2 = u_xlat1 / u_xlat14.xxxx;
    u_xlati24.xy = ivec2(u_xlatu3.yz) << (ivec2(1, 1) & int(0x1F));
    vs_TEXCOORD4.xzw = u_xlatu3.xzw;
    u_xlat1 = vec4(uintBitsToFloat(_DsStrokes_buf[u_xlati24.x].value[(0 >> 2) + 0]), uintBitsToFloat(_DsStrokes_buf[u_xlati24.x].value[(0 >> 2) + 1]), uintBitsToFloat(_DsStrokes_buf[u_xlati24.x].value[(0 >> 2) + 2]), uintBitsToFloat(_DsStrokes_buf[u_xlati24.x].value[(0 >> 2) + 3]));
    u_xlat3 = vec4(uintBitsToFloat(_DsClipBoxes_buf[u_xlati24.y].value[(0 >> 2) + 0]), uintBitsToFloat(_DsClipBoxes_buf[u_xlati24.y].value[(0 >> 2) + 1]), uintBitsToFloat(_DsClipBoxes_buf[u_xlati24.y].value[(0 >> 2) + 2]), uintBitsToFloat(_DsClipBoxes_buf[u_xlati24.y].value[(0 >> 2) + 3]));
    vs_TEXCOORD3.w = u_xlat7.x * u_xlat1.w;
    vs_TEXCOORD3.xyz = u_xlat1.xyz;
    vs_TEXCOORD4.y = 0u;
    u_xlat24.xy = u_xlat3.zw * vec2(0.5, 0.5) + u_xlat3.xy;
    u_xlat0.xy = (-u_xlat24.xy) + u_xlat0.xy;
    vs_TEXCOORD5.xy = u_xlat0.xy / u_xlat14.xx;
    u_xlat0.xy = u_xlat3.zw * vec2(0.5, 0.5);
    vs_TEXCOORD6.xy = u_xlat0.xy / u_xlat14.xx;
    u_xlat0 = u_xlat5.ywzx + u_xlat5.xzyw;
    u_xlat1 = u_xlat3.zzww / u_xlat0;
    u_xlatb0 = lessThan(vec4(0.0, 0.0, 0.0, 0.0), u_xlat0);
    u_xlat1.x = min(u_xlat1.x, 1.0);
    u_xlat0.x = (u_xlatb0.x) ? u_xlat1.x : 1.0;
    u_xlat1.x = min(u_xlat1.y, u_xlat0.x);
    u_xlat0.x = (u_xlatb0.y) ? u_xlat1.x : u_xlat0.x;
    u_xlat12.x = min(u_xlat1.z, u_xlat0.x);
    u_xlat0.x = (u_xlatb0.z) ? u_xlat12.x : u_xlat0.x;
    u_xlat12.x = min(u_xlat1.w, u_xlat0.x);
    u_xlat0.x = (u_xlatb0.w) ? u_xlat12.x : u_xlat0.x;
    u_xlat0 = u_xlat0.xxxx * u_xlat5;
    vs_TEXCOORD7 = u_xlat0 / u_xlat14.xxxx;
    return;
}

#endif
#ifdef FRAGMENT
#version 310 es

precision highp float;
precision highp int;
layout(location = 0) in highp  vec4 vs_TEXCOORD0;
layout(location = 1) flat in highp  vec4 vs_TEXCOORD1;
layout(location = 2) flat in highp  vec4 vs_TEXCOORD2;
layout(location = 3) flat in highp  vec4 vs_TEXCOORD3;
layout(location = 4) in highp  vec2 vs_TEXCOORD5;
layout(location = 5) flat in highp  vec2 vs_TEXCOORD6;
layout(location = 6) flat in highp  vec4 vs_TEXCOORD7;
layout(location = 0) out highp vec4 SV_Target0;
vec2 u_xlat0;
bvec2 u_xlatb0;
vec2 u_xlat1;
vec2 u_xlat2;
bvec2 u_xlatb2;
vec2 u_xlat4;
float u_xlat6;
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
    u_xlat0.xy = (-u_xlat0.xy) + vec2(0.5, 0.5);
    u_xlat0.xy = clamp(u_xlat0.xy, 0.0, 1.0);
    u_xlat0.x = (-u_xlat0.y) + u_xlat0.x;
    u_xlat0.x = max(u_xlat0.x, 0.0);
    u_xlatb2.xy = lessThan(vs_TEXCOORD5.yxyy, vec4(0.0, 0.0, 0.0, 0.0)).xy;
    u_xlat4.xy = (u_xlatb2.y) ? vs_TEXCOORD7.xw : vs_TEXCOORD7.yz;
    u_xlat2.x = (u_xlatb2.x) ? u_xlat4.x : u_xlat4.y;
    u_xlat4.xy = abs(vs_TEXCOORD5.xy) + (-vs_TEXCOORD6.xy);
    u_xlat4.xy = u_xlat2.xx + u_xlat4.xy;
    u_xlat1.xy = max(u_xlat4.xy, vec2(0.0, 0.0));
    u_xlat4.x = max(u_xlat4.y, u_xlat4.x);
    u_xlat4.x = min(u_xlat4.x, 0.0);
    u_xlat6 = dot(u_xlat1.xy, u_xlat1.xy);
    u_xlat6 = sqrt(u_xlat6);
    u_xlat4.x = u_xlat6 + u_xlat4.x;
    u_xlat2.x = (-u_xlat2.x) + u_xlat4.x;
    u_xlat2.x = (-u_xlat2.x) + 0.5;
    u_xlat2.x = clamp(u_xlat2.x, 0.0, 1.0);
    u_xlat0.x = u_xlat2.x * u_xlat0.x;
    SV_Target0.w = u_xlat0.x * vs_TEXCOORD3.w;
    SV_Target0.xyz = vs_TEXCOORD3.xyz;
    return;
}

#endif
