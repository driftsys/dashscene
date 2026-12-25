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
layout(location = 0) out highp vec2 vs_TEXCOORD0;
highp  vec4 phase0_Output0_1;
layout(location = 1) out highp vec2 vs_TEXCOORD1;
layout(location = 2) flat out highp vec4 vs_TEXCOORD2;
layout(location = 3) flat out highp vec4 vs_TEXCOORD3;
layout(location = 4) flat out highp float vs_TEXCOORD4;
layout(location = 5) flat out highp uvec4 vs_TEXCOORD5;
layout(location = 6) flat out highp vec4 vs_TEXCOORD6;
layout(location = 7) flat out highp vec4 vs_TEXCOORD7;
vec4 u_xlat0;
ivec4 u_xlati0;
uvec4 u_xlatu0;
bool u_xlatb0;
vec4 u_xlat1;
vec4 u_xlat2;
uvec4 u_xlatu3;
vec4 u_xlat4;
ivec2 u_xlati4;
vec4 u_xlat5;
ivec4 u_xlati6;
vec4 u_xlat7;
vec2 u_xlat8;
vec3 u_xlat10;
int u_xlati10;
uint u_xlatu10;
bvec3 u_xlatb10;
vec2 u_xlat18;
ivec2 u_xlati20;
uint u_xlatu24;
bool u_xlatb24;
uint u_xlatu26;
void main()
{
    u_xlati0.x = gl_InstanceID + _DsFirstInstance;
    u_xlat1 = vec4(uintBitsToFloat(_DsInstances_buf[u_xlati0.x].value[(0 >> 2) + 0]), uintBitsToFloat(_DsInstances_buf[u_xlati0.x].value[(0 >> 2) + 1]), uintBitsToFloat(_DsInstances_buf[u_xlati0.x].value[(0 >> 2) + 2]), uintBitsToFloat(_DsInstances_buf[u_xlati0.x].value[(0 >> 2) + 3]));
    vs_TEXCOORD3 = vec4(uintBitsToFloat(_DsInstances_buf[u_xlati0.x].value[(16 >> 2) + 0]), uintBitsToFloat(_DsInstances_buf[u_xlati0.x].value[(16 >> 2) + 1]), uintBitsToFloat(_DsInstances_buf[u_xlati0.x].value[(16 >> 2) + 2]), uintBitsToFloat(_DsInstances_buf[u_xlati0.x].value[(16 >> 2) + 3]));
    u_xlat2 = vec4(uintBitsToFloat(_DsInstances_buf[u_xlati0.x].value[(32 >> 2) + 0]), uintBitsToFloat(_DsInstances_buf[u_xlati0.x].value[(32 >> 2) + 1]), uintBitsToFloat(_DsInstances_buf[u_xlati0.x].value[(32 >> 2) + 2]), uintBitsToFloat(_DsInstances_buf[u_xlati0.x].value[(32 >> 2) + 3]));
    u_xlat8.xy = vec2(uintBitsToFloat(_DsInstances_buf[u_xlati0.x].value[(48 >> 2) + 0]), uintBitsToFloat(_DsInstances_buf[u_xlati0.x].value[(48 >> 2) + 1]));
    u_xlatu3 = uvec4(_DsInstances_buf[u_xlati0.x].value[(64 >> 2) + 0], _DsInstances_buf[u_xlati0.x].value[(64 >> 2) + 1], _DsInstances_buf[u_xlati0.x].value[(64 >> 2) + 2], _DsInstances_buf[u_xlati0.x].value[(64 >> 2) + 3]);
    u_xlatb0 = int(u_xlatu3.x)==2;
    if(u_xlatb0){
        u_xlati0.x = int(u_xlatu3.y) << (1 & int(0x1F));
        vs_TEXCOORD6 = vec4(uintBitsToFloat(_DsStrokes_buf[u_xlati0.x].value[(0 >> 2) + 0]), uintBitsToFloat(_DsStrokes_buf[u_xlati0.x].value[(0 >> 2) + 1]), uintBitsToFloat(_DsStrokes_buf[u_xlati0.x].value[(0 >> 2) + 2]), uintBitsToFloat(_DsStrokes_buf[u_xlati0.x].value[(0 >> 2) + 3]));
        u_xlati0.x = int(bitfieldInsert(1, int(u_xlatu3.y), 1 & int(0x1F), 31));
        vs_TEXCOORD7 = vec4(uintBitsToFloat(_DsStrokes_buf[u_xlati0.x].value[(0 >> 2) + 0]), uintBitsToFloat(_DsStrokes_buf[u_xlati0.x].value[(0 >> 2) + 1]), uintBitsToFloat(_DsStrokes_buf[u_xlati0.x].value[(0 >> 2) + 2]), uintBitsToFloat(_DsStrokes_buf[u_xlati0.x].value[(0 >> 2) + 3]));
    } else {
        u_xlatu0.xw = uvec2(_DsGlobals.yz);
        u_xlati20.x = int(u_xlatu3.y) + int(u_xlatu0.x);
        u_xlatb0 = int(u_xlatu3.x)==1;
        u_xlati4.x = int(u_xlatu3.y) * 12 + int(u_xlatu0.w);
        u_xlati4.y = int(1);
        u_xlati20.y = int(0);
        u_xlati0.xw = (bool(u_xlatb0)) ? u_xlati4.xy : u_xlati20.xy;
        vs_TEXCOORD6 = vec4(uintBitsToFloat(_DsPaints_buf[u_xlati0.x].value[(0 >> 2) + 0]), uintBitsToFloat(_DsPaints_buf[u_xlati0.x].value[(0 >> 2) + 1]), uintBitsToFloat(_DsPaints_buf[u_xlati0.x].value[(0 >> 2) + 2]), uintBitsToFloat(_DsPaints_buf[u_xlati0.x].value[(0 >> 2) + 3]));
        u_xlati0.x = u_xlati0.w + u_xlati0.x;
        vs_TEXCOORD7 = vec4(uintBitsToFloat(_DsPaints_buf[u_xlati0.x].value[(0 >> 2) + 0]), uintBitsToFloat(_DsPaints_buf[u_xlati0.x].value[(0 >> 2) + 1]), uintBitsToFloat(_DsPaints_buf[u_xlati0.x].value[(0 >> 2) + 2]), uintBitsToFloat(_DsPaints_buf[u_xlati0.x].value[(0 >> 2) + 3]));
    }
    u_xlat0.x = u_xlat2.y + _DsGlobals.x;
    u_xlat4.xy = (-u_xlat0.xx) + u_xlat1.xy;
    u_xlat5.xy = u_xlat1.zw + u_xlat1.xy;
    u_xlat4.zw = u_xlat0.xx + u_xlat5.xy;
    u_xlatu24 = uint(u_xlat2.w);
    u_xlatu10 = u_xlatu24 >> (4u & uint(0x1F));
    u_xlati10 = int(u_xlatu10) + int(0xFFFFFFFFu);
    u_xlat5 = vec4(uintBitsToFloat(_DsExtents_buf[u_xlati10].value[(0 >> 2) + 0]), uintBitsToFloat(_DsExtents_buf[u_xlati10].value[(0 >> 2) + 1]), uintBitsToFloat(_DsExtents_buf[u_xlati10].value[(0 >> 2) + 2]), uintBitsToFloat(_DsExtents_buf[u_xlati10].value[(0 >> 2) + 3]));
    u_xlati6 = ivec4(uvec4(u_xlatu24) & uvec4(1u, 2u, 4u, 8u));
    u_xlat10.xz = (-u_xlat0.xx) + u_xlat5.xy;
    u_xlat7.x = (u_xlati6.x != 0) ? u_xlat10.x : u_xlat5.x;
    u_xlat7.y = (u_xlati6.y != 0) ? u_xlat10.z : u_xlat5.y;
    u_xlat10.xz = u_xlat0.xx + u_xlat5.zw;
    u_xlat7.z = (u_xlati6.z != 0) ? u_xlat10.x : u_xlat5.z;
    u_xlat7.w = (u_xlati6.w != 0) ? u_xlat10.z : u_xlat5.w;
    u_xlat4 = (uint(u_xlatu24) != uint(0)) ? u_xlat7 : u_xlat4;
    {
        uint rem = uint(gl_VertexID) % 6u;
        u_xlatu0.x = rem;
    }
    u_xlatb24 = u_xlatu0.x<3u;
    u_xlatb10.x = int(u_xlatu0.x)==3;
    u_xlatu26 = u_xlatu0.x + 4294967294u;
    u_xlatu10 = (u_xlatb10.x) ? 0u : u_xlatu26;
    u_xlatu0.x = (u_xlatb24) ? u_xlatu0.x : u_xlatu10;
    u_xlatb10.xz = equal(ivec4(u_xlatu0.xxxx), ivec4(1, 0, 2, 2)).xz;
    u_xlati0.w = int((uint(u_xlatb10.z) * 0xffffffffu) | (uint(u_xlatb10.x) * 0xffffffffu));
    u_xlati0.x = int((u_xlatu0.x>=2u) ? 0xFFFFFFFFu : uint(0));
    u_xlat5.x = (u_xlati0.w != 0) ? u_xlat4.z : u_xlat4.x;
    u_xlat5.y = (u_xlati0.x != 0) ? u_xlat4.w : u_xlat4.y;
    u_xlat0.x = sin(u_xlat2.z);
    u_xlat4.x = cos(u_xlat2.z);
    u_xlat10.xy = (-u_xlat8.yx) + u_xlat5.yx;
    u_xlat0.xw = u_xlat0.xx * u_xlat10.xy;
    u_xlat18.x = u_xlat10.y * u_xlat4.x + (-u_xlat0.x);
    u_xlat18.y = u_xlat10.x * u_xlat4.x + u_xlat0.w;
    u_xlat5.zw = u_xlat8.xy + u_xlat18.xy;
    u_xlat0 = u_xlat5.wwww * hlslcc_mtx4x4unity_ObjectToWorld[1];
    u_xlat0 = hlslcc_mtx4x4unity_ObjectToWorld[0] * u_xlat5.zzzz + u_xlat0;
    u_xlat0 = u_xlat0 + hlslcc_mtx4x4unity_ObjectToWorld[3];
    u_xlat4 = u_xlat0.yyyy * hlslcc_mtx4x4unity_MatrixVP[1];
    u_xlat4 = hlslcc_mtx4x4unity_MatrixVP[0] * u_xlat0.xxxx + u_xlat4;
    u_xlat4 = hlslcc_mtx4x4unity_MatrixVP[2] * u_xlat0.zzzz + u_xlat4;
    gl_Position = hlslcc_mtx4x4unity_MatrixVP[3] * u_xlat0.wwww + u_xlat4;
    phase0_Output0_1 = u_xlat5;
    vs_TEXCOORD2 = u_xlat1;
    vs_TEXCOORD5 = u_xlatu3;
    vs_TEXCOORD4 = u_xlat2.x;
vs_TEXCOORD0 = phase0_Output0_1.xy;
vs_TEXCOORD1 = phase0_Output0_1.zw;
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
layout(location = 0) in highp  vec2 vs_TEXCOORD0;
layout(location = 1) in highp  vec2 vs_TEXCOORD1;
layout(location = 2) flat in highp  vec4 vs_TEXCOORD2;
layout(location = 3) flat in highp  vec4 vs_TEXCOORD3;
layout(location = 4) flat in highp  float vs_TEXCOORD4;
layout(location = 5) flat in highp  uvec4 vs_TEXCOORD5;
layout(location = 6) flat in highp  vec4 vs_TEXCOORD6;
layout(location = 7) flat in highp  vec4 vs_TEXCOORD7;
layout(location = 0) out highp vec4 SV_Target0;
vec2 u_xlat0;
vec4 u_xlat1;
bool u_xlatb1;
vec4 u_xlat2;
bvec4 u_xlatb2;
vec4 u_xlat3;
vec4 u_xlat4;
bvec4 u_xlatb5;
float u_xlat6;
bvec2 u_xlatb6;
vec2 u_xlat7;
int u_xlati7;
bool u_xlatb7;
vec2 u_xlat12;
uint u_xlatu12;
bvec2 u_xlatb12;
float u_xlat18;
int u_xlati18;
bool u_xlatb18;
float u_xlat19;
void main()
{
    u_xlat0.xy = vs_TEXCOORD2.zw * vec2(0.5, 0.5) + vs_TEXCOORD2.xy;
    u_xlat0.xy = (-u_xlat0.xy) + vs_TEXCOORD0.xy;
    u_xlat1 = vs_TEXCOORD3.ywzx + vs_TEXCOORD3.xzyw;
    u_xlatb2 = lessThan(vec4(0.0, 0.0, 0.0, 0.0), u_xlat1);
    u_xlat1 = vs_TEXCOORD2.zzww / u_xlat1;
    u_xlat12.x = min(u_xlat1.x, 1.0);
    u_xlat12.x = (u_xlatb2.x) ? u_xlat12.x : 1.0;
    u_xlat18 = min(u_xlat1.y, u_xlat12.x);
    u_xlat12.x = (u_xlatb2.y) ? u_xlat18 : u_xlat12.x;
    u_xlat18 = min(u_xlat1.z, u_xlat12.x);
    u_xlat12.x = (u_xlatb2.z) ? u_xlat18 : u_xlat12.x;
    u_xlat18 = min(u_xlat1.w, u_xlat12.x);
    u_xlat12.x = (u_xlatb2.w) ? u_xlat18 : u_xlat12.x;
    u_xlat1 = u_xlat12.xxxx * vs_TEXCOORD3;
    u_xlatb12.xy = lessThan(u_xlat0.yxyx, vec4(0.0, 0.0, 0.0, 0.0)).xy;
    u_xlat1.xy = (u_xlatb12.y) ? u_xlat1.xw : u_xlat1.yz;
    u_xlat12.x = (u_xlatb12.x) ? u_xlat1.x : u_xlat1.y;
    u_xlat0.xy = (-vs_TEXCOORD2.zw) * vec2(0.5, 0.5) + abs(u_xlat0.xy);
    u_xlat0.xy = u_xlat12.xx + u_xlat0.xy;
    u_xlat18 = max(u_xlat0.y, u_xlat0.x);
    u_xlat18 = min(u_xlat18, 0.0);
    u_xlat0.xy = max(u_xlat0.xy, vec2(0.0, 0.0));
    u_xlat0.x = dot(u_xlat0.xy, u_xlat0.xy);
    u_xlat0.x = sqrt(u_xlat0.x);
    u_xlat0.x = u_xlat0.x + u_xlat18;
    u_xlat0.x = (-u_xlat12.x) + u_xlat0.x;
    u_xlatb6.xy = lessThan(vs_TEXCOORD7.yyyy, vec4(0.5, 1.5, 0.0, 0.0)).xy;
    u_xlat1.xy = vs_TEXCOORD7.xx * vec2(-0.5, 0.5);
    u_xlat12.x = (u_xlatb6.y) ? 0.0 : u_xlat1.y;
    u_xlat6 = (u_xlatb6.x) ? u_xlat1.x : u_xlat12.x;
    u_xlat12.x = (-vs_TEXCOORD7.x) * 0.5 + u_xlat6;
    u_xlat6 = vs_TEXCOORD7.x * 0.5 + u_xlat6;
    u_xlat6 = (-u_xlat6) + u_xlat0.x;
    u_xlatb18 = 0.0>=u_xlat6;
    u_xlat12.y = u_xlatb18 ? 1.0 : float(0.0);
    u_xlatb1 = 0.0<_DsGlobals.x;
    u_xlat6 = u_xlat6 / _DsGlobals.x;
    u_xlat0.y = (-u_xlat6) + 0.5;
    u_xlat0.y = clamp(u_xlat0.y, 0.0, 1.0);
    u_xlat0.x = (-u_xlat12.x) + u_xlat0.x;
    u_xlatb12.x = 0.0>=u_xlat0.x;
    u_xlat12.x = u_xlatb12.x ? 1.0 : float(0.0);
    u_xlat0.x = u_xlat0.x / _DsGlobals.x;
    u_xlat0.x = (-u_xlat0.x) + 0.5;
    u_xlat0.x = clamp(u_xlat0.x, 0.0, 1.0);
    u_xlat0.xy = (bool(u_xlatb1)) ? u_xlat0.xy : u_xlat12.xy;
    u_xlat0.x = (-u_xlat0.x) + u_xlat0.y;
    u_xlat0.x = max(u_xlat0.x, 0.0);
    u_xlat6 = float(1.0);
    for(uint u_xlatu_loop_1 = uint(0u) ; u_xlatu_loop_1<vs_TEXCOORD5.w ; u_xlatu_loop_1++)
    {
        u_xlati18 = int(u_xlatu_loop_1) + int(vs_TEXCOORD5.z);
        u_xlati7 = u_xlati18 << (1 & int(0x1F));
        u_xlat2 = vec4(uintBitsToFloat(_DsClipBoxes_buf[u_xlati7].value[(0 >> 2) + 0]), uintBitsToFloat(_DsClipBoxes_buf[u_xlati7].value[(0 >> 2) + 1]), uintBitsToFloat(_DsClipBoxes_buf[u_xlati7].value[(0 >> 2) + 2]), uintBitsToFloat(_DsClipBoxes_buf[u_xlati7].value[(0 >> 2) + 3]));
        u_xlati18 = int(bitfieldInsert(1, u_xlati18, 1 & int(0x1F), 31));
        u_xlat3 = vec4(uintBitsToFloat(_DsClipBoxes_buf[u_xlati18].value[(0 >> 2) + 0]), uintBitsToFloat(_DsClipBoxes_buf[u_xlati18].value[(0 >> 2) + 1]), uintBitsToFloat(_DsClipBoxes_buf[u_xlati18].value[(0 >> 2) + 2]), uintBitsToFloat(_DsClipBoxes_buf[u_xlati18].value[(0 >> 2) + 3]));
        u_xlat7.xy = u_xlat2.zw * vec2(0.5, 0.5) + u_xlat2.xy;
        u_xlat7.xy = (-u_xlat7.xy) + vs_TEXCOORD1.xy;
        u_xlat4 = u_xlat3.ywzx + u_xlat3.xzyw;
        u_xlatb5 = lessThan(vec4(0.0, 0.0, 0.0, 0.0), u_xlat4);
        u_xlat4 = u_xlat2.zzww / u_xlat4;
        u_xlat18 = min(u_xlat4.x, 1.0);
        u_xlat18 = (u_xlatb5.x) ? u_xlat18 : 1.0;
        u_xlat19 = min(u_xlat4.y, u_xlat18);
        u_xlat18 = (u_xlatb5.y) ? u_xlat19 : u_xlat18;
        u_xlat19 = min(u_xlat4.z, u_xlat18);
        u_xlat18 = (u_xlatb5.z) ? u_xlat19 : u_xlat18;
        u_xlat19 = min(u_xlat4.w, u_xlat18);
        u_xlat18 = (u_xlatb5.w) ? u_xlat19 : u_xlat18;
        u_xlat3 = vec4(u_xlat18) * u_xlat3;
        u_xlatb2.xy = lessThan(u_xlat7.yxyy, vec4(0.0, 0.0, 0.0, 0.0)).xy;
        u_xlat3.xy = (u_xlatb2.y) ? u_xlat3.xw : u_xlat3.yz;
        u_xlat18 = (u_xlatb2.x) ? u_xlat3.x : u_xlat3.y;
        u_xlat7.xy = (-u_xlat2.zw) * vec2(0.5, 0.5) + abs(u_xlat7.xy);
        u_xlat7.xy = vec2(u_xlat18) + u_xlat7.xy;
        u_xlat19 = max(u_xlat7.y, u_xlat7.x);
        u_xlat19 = min(u_xlat19, 0.0);
        u_xlat7.xy = max(u_xlat7.xy, vec2(0.0, 0.0));
        u_xlat7.x = dot(u_xlat7.xy, u_xlat7.xy);
        u_xlat7.x = sqrt(u_xlat7.x);
        u_xlat7.x = u_xlat7.x + u_xlat19;
        u_xlat18 = (-u_xlat18) + u_xlat7.x;
        u_xlatb7 = 0.0>=u_xlat18;
        u_xlat7.x = u_xlatb7 ? 1.0 : float(0.0);
        u_xlat18 = u_xlat18 / _DsGlobals.x;
        u_xlat18 = (-u_xlat18) + 0.5;
        u_xlat18 = clamp(u_xlat18, 0.0, 1.0);
        u_xlat18 = (u_xlatb1) ? u_xlat18 : u_xlat7.x;
        u_xlat6 = min(u_xlat18, u_xlat6);
    }
    u_xlat0.x = u_xlat6 * u_xlat0.x;
    u_xlat0.x = u_xlat0.x * vs_TEXCOORD4;
    SV_Target0.w = u_xlat0.x * vs_TEXCOORD6.w;
    SV_Target0.xyz = vs_TEXCOORD6.xyz;
    return;
}

#endif
