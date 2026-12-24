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
uint u_xlatu0;
bool u_xlatb0;
vec4 u_xlat1;
vec4 u_xlat2;
uvec4 u_xlatu3;
vec4 u_xlat4;
uvec2 u_xlatu4;
vec4 u_xlat5;
ivec4 u_xlati6;
vec4 u_xlat7;
vec2 u_xlat8;
vec3 u_xlat10;
int u_xlati10;
uint u_xlatu10;
bvec3 u_xlatb10;
vec2 u_xlat18;
int u_xlati24;
uint u_xlatu24;
bool u_xlatb24;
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
        u_xlatb0 = int(u_xlatu3.x)==1;
        u_xlatu4.xy = uvec2(_DsGlobals.zy);
        u_xlati24 = int(u_xlatu3.y) * 12 + int(u_xlatu4.x);
        u_xlat5 = vec4(uintBitsToFloat(_DsPaints_buf[u_xlati24].value[(0 >> 2) + 0]), uintBitsToFloat(_DsPaints_buf[u_xlati24].value[(0 >> 2) + 1]), uintBitsToFloat(_DsPaints_buf[u_xlati24].value[(0 >> 2) + 2]), uintBitsToFloat(_DsPaints_buf[u_xlati24].value[(0 >> 2) + 3]));
        u_xlati24 = u_xlati24 + 1;
        u_xlati6 = ivec4(int(_DsPaints_buf[u_xlati24].value[(0 >> 2) + 0]), int(_DsPaints_buf[u_xlati24].value[(0 >> 2) + 1]), int(_DsPaints_buf[u_xlati24].value[(0 >> 2) + 2]), int(_DsPaints_buf[u_xlati24].value[(0 >> 2) + 3]));
        u_xlati24 = int(u_xlatu3.y) + int(u_xlatu4.y);
        u_xlat4 = vec4(uintBitsToFloat(_DsPaints_buf[u_xlati24].value[(0 >> 2) + 0]), uintBitsToFloat(_DsPaints_buf[u_xlati24].value[(0 >> 2) + 1]), uintBitsToFloat(_DsPaints_buf[u_xlati24].value[(0 >> 2) + 2]), uintBitsToFloat(_DsPaints_buf[u_xlati24].value[(0 >> 2) + 3]));
        vs_TEXCOORD6 = (bool(u_xlatb0)) ? u_xlat5 : u_xlat4;
        vs_TEXCOORD7 = bool(u_xlatb0) ? intBitsToFloat(u_xlati6) : vec4(0.0, 0.0, 0.0, 0.0);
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
    u_xlatb0 = uint(gl_VertexID)<3u;
    u_xlatb24 = gl_VertexID==3;
    u_xlati10 = gl_VertexID + int(0xFFFFFFFEu);
    u_xlati24 = (u_xlatb24) ? 0 : u_xlati10;
    u_xlatu0 = (u_xlatb0) ? uint(gl_VertexID) : uint(u_xlati24);
    u_xlatb10.xz = equal(ivec4(u_xlatu0), ivec4(1, 0, 2, 2)).xz;
    u_xlati0.w = int((uint(u_xlatb10.z) * 0xffffffffu) | (uint(u_xlatb10.x) * 0xffffffffu));
    u_xlati0.x = int((u_xlatu0>=2u) ? 0xFFFFFFFFu : uint(0));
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
layout(location = 0) in highp  vec2 vs_TEXCOORD0;
layout(location = 1) in highp  vec2 vs_TEXCOORD1;
layout(location = 2) flat in highp  vec4 vs_TEXCOORD2;
layout(location = 3) flat in highp  vec4 vs_TEXCOORD3;
layout(location = 4) flat in highp  float vs_TEXCOORD4;
layout(location = 5) flat in highp  uvec4 vs_TEXCOORD5;
layout(location = 6) flat in highp  vec4 vs_TEXCOORD6;
layout(location = 7) flat in highp  vec4 vs_TEXCOORD7;
layout(location = 0) out highp vec4 SV_Target0;
vec3 u_xlat0;
bvec2 u_xlatb0;
vec2 u_xlat1;
bvec4 u_xlatb1;
vec4 u_xlat2;
vec4 u_xlat3;
bvec4 u_xlatb3;
vec4 u_xlat4;
vec4 u_xlat5;
bool u_xlatb5;
vec2 u_xlat6;
bvec4 u_xlatb6;
vec2 u_xlat7;
bvec2 u_xlatb7;
float u_xlat9;
bvec2 u_xlatb9;
float u_xlat11;
vec2 u_xlat12;
bool u_xlatb12;
float u_xlat14;
uint u_xlatu14;
bool u_xlatb14;
vec2 u_xlat15;
int u_xlati15;
uint u_xlatu15;
bool u_xlatb15;
vec2 u_xlat16;
vec2 u_xlat17;
vec2 u_xlat18;
bool u_xlatb18;
float u_xlat19;
bool u_xlatb19;
bool u_xlatb21;
float u_xlat22;
int u_xlati22;
bool u_xlatb22;
float u_xlat25;
bool u_xlatb25;
bool u_xlatb26;
void main()
{
    u_xlatb0.xy = equal(ivec4(vs_TEXCOORD5.xwxx), ivec4(0, 0, 0, 0)).xy;
    u_xlatb0.x = u_xlatb0.y && u_xlatb0.x;
    u_xlatb1 = equal(vs_TEXCOORD3, vec4(0.0, 0.0, 0.0, 0.0));
    u_xlatb7.x = u_xlatb1.z && u_xlatb1.x;
    u_xlatb7.y = u_xlatb1.w && u_xlatb1.y;
    u_xlatb7.x = u_xlatb7.y && u_xlatb7.x;
    u_xlatb0.x = u_xlatb7.x && u_xlatb0.x;
    u_xlat7.xy = vs_TEXCOORD2.wz * vec2(0.5, 0.5) + vs_TEXCOORD2.yx;
    u_xlat7.xy = (-u_xlat7.xy) + vs_TEXCOORD0.yx;
    u_xlat1.xy = (-vs_TEXCOORD2.zw) * vec2(0.5, 0.5) + abs(u_xlat7.yx);
    u_xlatb21 = 0.0<_DsGlobals.x;
    if(!u_xlatb0.x){
        u_xlat2 = vs_TEXCOORD3.ywzx + vs_TEXCOORD3.xzyw;
        u_xlatb3 = lessThan(vec4(0.0, 0.0, 0.0, 0.0), u_xlat2);
        u_xlat2 = vs_TEXCOORD2.zzww / u_xlat2;
        u_xlat0.x = min(u_xlat2.x, 1.0);
        u_xlat0.x = (u_xlatb3.x) ? u_xlat0.x : 1.0;
        u_xlat15.x = min(u_xlat2.y, u_xlat0.x);
        u_xlat0.x = (u_xlatb3.y) ? u_xlat15.x : u_xlat0.x;
        u_xlat15.x = min(u_xlat2.z, u_xlat0.x);
        u_xlat0.x = (u_xlatb3.z) ? u_xlat15.x : u_xlat0.x;
        u_xlat15.x = min(u_xlat2.w, u_xlat0.x);
        u_xlat0.x = (u_xlatb3.w) ? u_xlat15.x : u_xlat0.x;
        u_xlat2 = u_xlat0.xxxx * vs_TEXCOORD3;
        u_xlatb0.xy = lessThan(u_xlat7.xyxx, vec4(0.0, 0.0, 0.0, 0.0)).xy;
        u_xlat7.xy = (u_xlatb0.y) ? u_xlat2.xw : u_xlat2.yz;
        u_xlat0.x = (u_xlatb0.x) ? u_xlat7.x : u_xlat7.y;
        u_xlat7.xy = u_xlat0.xx + u_xlat1.xy;
        u_xlat15.x = max(u_xlat7.y, u_xlat7.x);
        u_xlat15.x = min(u_xlat15.x, 0.0);
        u_xlat7.xy = max(u_xlat7.xy, vec2(0.0, 0.0));
        u_xlat7.x = dot(u_xlat7.xy, u_xlat7.xy);
        u_xlat7.x = sqrt(u_xlat7.x);
        u_xlat7.x = u_xlat7.x + u_xlat15.x;
        u_xlat0.x = (-u_xlat0.x) + u_xlat7.x;
        u_xlatb7.x = int(vs_TEXCOORD5.x)==2;
        if(u_xlatb7.x){
            u_xlatb7.xy = lessThan(vs_TEXCOORD7.yyyy, vec4(0.5, 1.5, 0.0, 0.0)).xy;
            u_xlat15.xy = vs_TEXCOORD7.xx * vec2(-0.5, 0.5);
            u_xlat14 = (u_xlatb7.y) ? 0.0 : u_xlat15.y;
            u_xlat7.x = (u_xlatb7.x) ? u_xlat15.x : u_xlat14;
            u_xlat7.y = (-vs_TEXCOORD7.x) * 0.5 + u_xlat7.x;
            u_xlat7.x = vs_TEXCOORD7.x * 0.5 + u_xlat7.x;
            u_xlat7.xy = (-u_xlat7.xy) + u_xlat0.xx;
            u_xlatb15 = 0.0>=u_xlat7.x;
            u_xlat15.x = u_xlatb15 ? 1.0 : float(0.0);
            u_xlat7.x = u_xlat7.x / _DsGlobals.x;
            u_xlat7.x = (-u_xlat7.x) + 0.5;
            u_xlat7.x = clamp(u_xlat7.x, 0.0, 1.0);
            u_xlat7.x = (u_xlatb21) ? u_xlat7.x : u_xlat15.x;
            u_xlatb15 = 0.0>=u_xlat7.y;
            u_xlat15.x = u_xlatb15 ? 1.0 : float(0.0);
            u_xlat14 = u_xlat7.y / _DsGlobals.x;
            u_xlat14 = (-u_xlat14) + 0.5;
            u_xlat14 = clamp(u_xlat14, 0.0, 1.0);
            u_xlat14 = (u_xlatb21) ? u_xlat14 : u_xlat15.x;
            u_xlat7.x = (-u_xlat14) + u_xlat7.x;
            u_xlat7.x = max(u_xlat7.x, 0.0);
            SV_Target0.xyz = vs_TEXCOORD6.xyz;
            u_xlat2.x = vs_TEXCOORD6.w;
        } else {
            u_xlatb14 = 0.0>=u_xlat0.x;
            u_xlat14 = u_xlatb14 ? 1.0 : float(0.0);
            u_xlat0.x = u_xlat0.x / _DsGlobals.x;
            u_xlat0.x = (-u_xlat0.x) + 0.5;
            u_xlat0.x = clamp(u_xlat0.x, 0.0, 1.0);
            u_xlat7.x = (u_xlatb21) ? u_xlat0.x : u_xlat14;
            u_xlatb0.x = int(vs_TEXCOORD5.x)==1;
            if(u_xlatb0.x){
                u_xlat3 = vs_TEXCOORD6 * vs_TEXCOORD2.zwzw + vs_TEXCOORD2.xyxy;
                u_xlat0.xz = vs_TEXCOORD7.yx * vs_TEXCOORD2.wz + vs_TEXCOORD2.yx;
                u_xlatu15 = uint(vs_TEXCOORD7.z);
                u_xlatb22 = int(u_xlatu15)==1;
                if(u_xlatb22){
                    u_xlat4.xy = (-u_xlat3.xy) + u_xlat3.zw;
                    u_xlat18.xy = (-u_xlat3.yx) + u_xlat0.xz;
                    u_xlat22 = u_xlat18.y * u_xlat4.y;
                    u_xlat22 = u_xlat4.x * u_xlat18.x + (-u_xlat22);
                    u_xlatb5 = 9.99999968e-21<abs(u_xlat22);
                    u_xlat12.xy = (-u_xlat3.yx) + vs_TEXCOORD0.yx;
                    u_xlat25 = u_xlat18.y * u_xlat12.x;
                    u_xlat6.x = u_xlat12.y * u_xlat18.x + (-u_xlat25);
                    u_xlat11 = u_xlat4.y * u_xlat12.y;
                    u_xlat6.y = u_xlat4.x * u_xlat12.x + (-u_xlat11);
                    u_xlat4.xy = u_xlat6.xy / vec2(u_xlat22);
                    u_xlat4.xy = bool(u_xlatb5) ? u_xlat4.xy : vec2(0.0, 0.0);
                    u_xlat22 = dot(u_xlat4.xy, u_xlat4.xy);
                    u_xlat22 = sqrt(u_xlat22);
                    u_xlat4.x = min(u_xlat22, 1.0);
                } else {
                    u_xlatb22 = int(u_xlatu15)==2;
                    if(u_xlatb22){
                        u_xlat18.xy = (-u_xlat3.xy) + u_xlat3.zw;
                        u_xlat5.xy = (-u_xlat3.yx) + u_xlat0.xz;
                        u_xlat22 = u_xlat18.y * u_xlat5.y;
                        u_xlat22 = u_xlat18.x * u_xlat5.x + (-u_xlat22);
                        u_xlatb19 = 9.99999968e-21<abs(u_xlat22);
                        u_xlat6.xy = (-u_xlat3.yx) + vs_TEXCOORD0.yx;
                        u_xlat12.x = u_xlat5.y * u_xlat6.x;
                        u_xlat5.y = u_xlat6.y * u_xlat5.x + (-u_xlat12.x);
                        u_xlat25 = u_xlat18.y * u_xlat6.y;
                        u_xlat5.x = u_xlat18.x * u_xlat6.x + (-u_xlat25);
                        u_xlat18.xy = u_xlat5.xy / vec2(u_xlat22);
                        u_xlat18.xy = bool(u_xlatb19) ? u_xlat18.xy : vec2(0.0, 0.0);
                        u_xlat22 = dot(u_xlat18.xy, u_xlat18.xy);
                        u_xlatb22 = 0.0<u_xlat22;
                        u_xlat5.x = min(abs(u_xlat18.y), abs(u_xlat18.x));
                        u_xlat12.x = max(abs(u_xlat18.y), abs(u_xlat18.x));
                        u_xlat12.x = float(1.0) / u_xlat12.x;
                        u_xlat5.x = u_xlat12.x * u_xlat5.x;
                        u_xlat12.x = u_xlat5.x * u_xlat5.x;
                        u_xlat19 = u_xlat12.x * 0.0208350997 + -0.0851330012;
                        u_xlat19 = u_xlat12.x * u_xlat19 + 0.180141002;
                        u_xlat19 = u_xlat12.x * u_xlat19 + -0.330299497;
                        u_xlat12.x = u_xlat12.x * u_xlat19 + 0.999866009;
                        u_xlat19 = u_xlat12.x * u_xlat5.x;
                        u_xlatb26 = abs(u_xlat18.y)<abs(u_xlat18.x);
                        u_xlat19 = u_xlat19 * -2.0 + 1.57079637;
                        u_xlat19 = u_xlatb26 ? u_xlat19 : float(0.0);
                        u_xlat5.x = u_xlat5.x * u_xlat12.x + u_xlat19;
                        u_xlatb12 = u_xlat18.y<(-u_xlat18.y);
                        u_xlat12.x = u_xlatb12 ? -3.14159274 : float(0.0);
                        u_xlat5.x = u_xlat12.x + u_xlat5.x;
                        u_xlat12.x = min(u_xlat18.y, u_xlat18.x);
                        u_xlat18.x = max(u_xlat18.y, u_xlat18.x);
                        u_xlatb25 = u_xlat12.x<(-u_xlat12.x);
                        u_xlatb18 = u_xlat18.x>=(-u_xlat18.x);
                        u_xlatb18 = u_xlatb18 && u_xlatb25;
                        u_xlat18.x = (u_xlatb18) ? (-u_xlat5.x) : u_xlat5.x;
                        u_xlat18.x = u_xlat18.x * 0.159154937;
                        u_xlat18.x = fract(u_xlat18.x);
                        u_xlat4.x = u_xlatb22 ? u_xlat18.x : float(0.0);
                    } else {
                        u_xlatb15 = int(u_xlatu15)==3;
                        u_xlat17.xy = (-u_xlat3.xy) + u_xlat3.zw;
                        u_xlat0.xz = (-u_xlat3.yx) + u_xlat0.xz;
                        u_xlat22 = u_xlat0.z * u_xlat17.y;
                        u_xlat22 = u_xlat17.x * u_xlat0.x + (-u_xlat22);
                        u_xlatb18 = 9.99999968e-21<abs(u_xlat22);
                        u_xlat3.xy = (-u_xlat3.yx) + vs_TEXCOORD0.yx;
                        u_xlat14 = u_xlat0.z * u_xlat3.x;
                        u_xlat5.x = u_xlat3.y * u_xlat0.x + (-u_xlat14);
                        u_xlat0.x = u_xlat3.y * u_xlat17.y;
                        u_xlat5.y = u_xlat17.x * u_xlat3.x + (-u_xlat0.x);
                        u_xlat0.xz = u_xlat5.xy / vec2(u_xlat22);
                        u_xlat0.xz = bool(u_xlatb18) ? u_xlat0.xz : vec2(0.0, 0.0);
                        u_xlat14 = abs(u_xlat0.z) + abs(u_xlat0.x);
                        u_xlat14 = min(u_xlat14, 1.0);
                        u_xlat0.x = u_xlat0.x;
                        u_xlat0.x = clamp(u_xlat0.x, 0.0, 1.0);
                        u_xlat4.x = (u_xlatb15) ? u_xlat14 : u_xlat0.x;
                    }
                }
                u_xlat0.x = float(vs_TEXCOORD5.y);
                u_xlat0.x = u_xlat0.x + 0.5;
                u_xlat4.y = u_xlat0.x / _DsGlobals.w;
                u_xlat2 = textureLod(_DsGradientStrip, u_xlat4.xy, 0.0).wxyz;
                SV_Target0.xyz = u_xlat2.yzw;
            } else {
                SV_Target0.xyz = vs_TEXCOORD6.xyz;
                u_xlat2.x = vs_TEXCOORD6.w;
            }
        }
        u_xlat0.x = float(1.0);
        for(uint u_xlatu_loop_1 = uint(0u) ; u_xlatu_loop_1<vs_TEXCOORD5.w ; u_xlatu_loop_1++)
        {
            u_xlati15 = int(u_xlatu_loop_1) + int(vs_TEXCOORD5.z);
            u_xlati22 = u_xlati15 << (1 & int(0x1F));
            u_xlat3 = vec4(uintBitsToFloat(_DsClipBoxes_buf[u_xlati22].value[(0 >> 2) + 0]), uintBitsToFloat(_DsClipBoxes_buf[u_xlati22].value[(0 >> 2) + 1]), uintBitsToFloat(_DsClipBoxes_buf[u_xlati22].value[(0 >> 2) + 2]), uintBitsToFloat(_DsClipBoxes_buf[u_xlati22].value[(0 >> 2) + 3]));
            u_xlati15 = int(bitfieldInsert(1, u_xlati15, 1 & int(0x1F), 31));
            u_xlat4 = vec4(uintBitsToFloat(_DsClipBoxes_buf[u_xlati15].value[(0 >> 2) + 0]), uintBitsToFloat(_DsClipBoxes_buf[u_xlati15].value[(0 >> 2) + 1]), uintBitsToFloat(_DsClipBoxes_buf[u_xlati15].value[(0 >> 2) + 2]), uintBitsToFloat(_DsClipBoxes_buf[u_xlati15].value[(0 >> 2) + 3]));
            u_xlat15.xy = u_xlat3.zw * vec2(0.5, 0.5) + u_xlat3.xy;
            u_xlat15.xy = (-u_xlat15.xy) + vs_TEXCOORD1.xy;
            u_xlat5 = u_xlat4.ywzx + u_xlat4.xzyw;
            u_xlatb6 = lessThan(vec4(0.0, 0.0, 0.0, 0.0), u_xlat5);
            u_xlat5 = u_xlat3.zzww / u_xlat5;
            u_xlat9 = min(u_xlat5.x, 1.0);
            u_xlat9 = (u_xlatb6.x) ? u_xlat9 : 1.0;
            u_xlat16.x = min(u_xlat5.y, u_xlat9);
            u_xlat9 = (u_xlatb6.y) ? u_xlat16.x : u_xlat9;
            u_xlat16.x = min(u_xlat5.z, u_xlat9);
            u_xlat9 = (u_xlatb6.z) ? u_xlat16.x : u_xlat9;
            u_xlat16.x = min(u_xlat5.w, u_xlat9);
            u_xlat9 = (u_xlatb6.w) ? u_xlat16.x : u_xlat9;
            u_xlat4 = vec4(u_xlat9) * u_xlat4;
            u_xlatb9.xy = lessThan(u_xlat15.yxyy, vec4(0.0, 0.0, 0.0, 0.0)).xy;
            u_xlat16.xy = (u_xlatb9.y) ? u_xlat4.xw : u_xlat4.yz;
            u_xlat9 = (u_xlatb9.x) ? u_xlat16.x : u_xlat16.y;
            u_xlat15.xy = (-u_xlat3.zw) * vec2(0.5, 0.5) + abs(u_xlat15.xy);
            u_xlat15.xy = vec2(u_xlat9) + u_xlat15.xy;
            u_xlat16.x = max(u_xlat15.y, u_xlat15.x);
            u_xlat16.x = min(u_xlat16.x, 0.0);
            u_xlat15.xy = max(u_xlat15.xy, vec2(0.0, 0.0));
            u_xlat15.x = dot(u_xlat15.xy, u_xlat15.xy);
            u_xlat15.x = sqrt(u_xlat15.x);
            u_xlat15.x = u_xlat15.x + u_xlat16.x;
            u_xlat15.x = (-u_xlat9) + u_xlat15.x;
            u_xlatb22 = 0.0>=u_xlat15.x;
            u_xlat22 = u_xlatb22 ? 1.0 : float(0.0);
            u_xlat15.x = u_xlat15.x / _DsGlobals.x;
            u_xlat15.x = (-u_xlat15.x) + 0.5;
            u_xlat15.x = clamp(u_xlat15.x, 0.0, 1.0);
            u_xlat15.x = (u_xlatb21) ? u_xlat15.x : u_xlat22;
            u_xlat0.x = min(u_xlat0.x, u_xlat15.x);
        }
        u_xlat0.x = u_xlat0.x * u_xlat7.x;
        u_xlat0.x = u_xlat0.x * vs_TEXCOORD4;
        SV_Target0.w = u_xlat0.x * u_xlat2.x;
    } else {
        u_xlat0.x = max(u_xlat1.y, u_xlat1.x);
        u_xlat0.x = min(u_xlat0.x, 0.0);
        u_xlat7.xy = max(u_xlat1.xy, vec2(0.0, 0.0));
        u_xlat7.x = dot(u_xlat7.xy, u_xlat7.xy);
        u_xlat7.x = sqrt(u_xlat7.x);
        u_xlat0.x = u_xlat7.x + u_xlat0.x;
        u_xlatb7.x = 0.0>=u_xlat0.x;
        u_xlat7.x = u_xlatb7.x ? 1.0 : float(0.0);
        u_xlat0.x = u_xlat0.x / _DsGlobals.x;
        u_xlat0.x = (-u_xlat0.x) + 0.5;
        u_xlat0.x = clamp(u_xlat0.x, 0.0, 1.0);
        u_xlat0.x = (u_xlatb21) ? u_xlat0.x : u_xlat7.x;
        u_xlat0.x = u_xlat0.x * vs_TEXCOORD4;
        SV_Target0.w = u_xlat0.x * vs_TEXCOORD6.w;
        SV_Target0.xyz = vs_TEXCOORD6.xyz;
    }
    return;
}

#endif
