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
layout(location = 0) out highp vec2 vs_TEXCOORD0;
highp  vec4 phase0_Output0_1;
layout(location = 1) out highp vec2 vs_TEXCOORD1;
layout(location = 2) flat out highp vec4 vs_TEXCOORD2;
layout(location = 3) flat out highp vec4 vs_TEXCOORD3;
layout(location = 4) flat out highp vec4 vs_TEXCOORD4;
layout(location = 8) out highp vec4 vs_TEXCOORD5;
layout(location = 5) flat out highp uvec4 vs_TEXCOORD6;
layout(location = 6) flat out highp vec4 vs_TEXCOORD7;
layout(location = 7) flat out highp vec4 vs_TEXCOORD8;
vec2 u_xlat0;
ivec2 u_xlati0;
uvec4 u_xlatu0;
bvec3 u_xlatb0;
vec4 u_xlat1;
vec4 u_xlat2;
int u_xlati2;
uint u_xlatu2;
vec4 u_xlat3;
vec4 u_xlat4;
ivec4 u_xlati4;
vec4 u_xlat5;
int u_xlati6;
bvec2 u_xlatb6;
vec2 u_xlat9;
int u_xlati12;
uvec2 u_xlatu12;
vec2 u_xlat13;
int u_xlati18;
uint u_xlatu18;
void main()
{
    u_xlatb0.x = gl_VertexID==3;
    u_xlati6 = gl_VertexID + int(0xFFFFFFFEu);
    u_xlati0.x = (u_xlatb0.x) ? 0 : u_xlati6;
    u_xlatb6.x = uint(gl_VertexID)<3u;
    u_xlatu0.x = (u_xlatb6.x) ? uint(gl_VertexID) : uint(u_xlati0.x);
    u_xlatb6.xy = equal(ivec4(u_xlatu0.xxxx), ivec4(1, 2, 0, 0)).xy;
    u_xlati0.x = int((u_xlatu0.x>=2u) ? 0xFFFFFFFFu : uint(0));
    u_xlati0.y = int((uint(u_xlatb6.y) * 0xffffffffu) | (uint(u_xlatb6.x) * 0xffffffffu));
    u_xlati12 = gl_InstanceID + _DsFirstInstance;
    u_xlat1 = vec4(uintBitsToFloat(_DsInstances_buf[u_xlati12].value[(32 >> 2) + 0]), uintBitsToFloat(_DsInstances_buf[u_xlati12].value[(32 >> 2) + 1]), uintBitsToFloat(_DsInstances_buf[u_xlati12].value[(32 >> 2) + 2]), uintBitsToFloat(_DsInstances_buf[u_xlati12].value[(32 >> 2) + 3]));
    u_xlatu18 = uint(u_xlat1.w);
    u_xlatu2 = u_xlatu18 >> (4u & uint(0x1F));
    u_xlati2 = int(u_xlatu2) + int(0xFFFFFFFFu);
    u_xlat2 = vec4(uintBitsToFloat(_DsExtents_buf[u_xlati2].value[(0 >> 2) + 0]), uintBitsToFloat(_DsExtents_buf[u_xlati2].value[(0 >> 2) + 1]), uintBitsToFloat(_DsExtents_buf[u_xlati2].value[(0 >> 2) + 2]), uintBitsToFloat(_DsExtents_buf[u_xlati2].value[(0 >> 2) + 3]));
    u_xlat3.x = u_xlat1.y + _DsGlobals.x;
    u_xlat9.xy = u_xlat2.xy + (-u_xlat3.xx);
    u_xlati4 = ivec4(uvec4(u_xlatu18) & uvec4(1u, 2u, 4u, 8u));
    u_xlat5.x = (u_xlati4.x != 0) ? u_xlat9.x : u_xlat2.x;
    u_xlat5.y = (u_xlati4.y != 0) ? u_xlat9.y : u_xlat2.y;
    u_xlat2.xy = u_xlat2.zw + u_xlat3.xx;
    u_xlat5.z = (u_xlati4.z != 0) ? u_xlat2.x : u_xlat2.z;
    u_xlat5.w = (u_xlati4.w != 0) ? u_xlat2.y : u_xlat2.w;
    u_xlat2 = vec4(uintBitsToFloat(_DsInstances_buf[u_xlati12].value[(0 >> 2) + 0]), uintBitsToFloat(_DsInstances_buf[u_xlati12].value[(0 >> 2) + 1]), uintBitsToFloat(_DsInstances_buf[u_xlati12].value[(0 >> 2) + 2]), uintBitsToFloat(_DsInstances_buf[u_xlati12].value[(0 >> 2) + 3]));
    u_xlat9.xy = u_xlat2.zw + u_xlat2.xy;
    u_xlat4.zw = u_xlat3.xx + u_xlat9.xy;
    u_xlat4.xy = (-u_xlat3.xx) + u_xlat2.xy;
    vs_TEXCOORD2 = u_xlat2;
    u_xlat2 = (uint(u_xlatu18) != uint(0)) ? u_xlat5 : u_xlat4;
    u_xlat3.x = (u_xlati0.y != 0) ? u_xlat2.z : u_xlat2.x;
    u_xlat3.y = (u_xlati0.x != 0) ? u_xlat2.w : u_xlat2.y;
    u_xlat2 = vec4(uintBitsToFloat(_DsInstances_buf[u_xlati12].value[(48 >> 2) + 0]), uintBitsToFloat(_DsInstances_buf[u_xlati12].value[(48 >> 2) + 1]), uintBitsToFloat(_DsInstances_buf[u_xlati12].value[(48 >> 2) + 2]), uintBitsToFloat(_DsInstances_buf[u_xlati12].value[(48 >> 2) + 3]));
    u_xlat0.xy = (-u_xlat2.yx) + u_xlat3.yx;
    u_xlat4.x = sin(u_xlat1.z);
    u_xlat5.x = cos(u_xlat1.z);
    vs_TEXCOORD4 = u_xlat1;
    u_xlat1.xy = u_xlat0.xy * u_xlat4.xx;
    u_xlat13.x = u_xlat0.y * u_xlat5.x + (-u_xlat1.x);
    u_xlat13.y = u_xlat0.x * u_xlat5.x + u_xlat1.y;
    u_xlat3.zw = u_xlat13.xy + u_xlat2.xy;
    vs_TEXCOORD5 = u_xlat2;
    u_xlat1 = u_xlat3.wwww * hlslcc_mtx4x4unity_ObjectToWorld[1];
    u_xlat1 = hlslcc_mtx4x4unity_ObjectToWorld[0] * u_xlat3.zzzz + u_xlat1;
    phase0_Output0_1 = u_xlat3;
    u_xlat1 = u_xlat1 + hlslcc_mtx4x4unity_ObjectToWorld[3];
    u_xlat2 = u_xlat1.yyyy * hlslcc_mtx4x4unity_MatrixVP[1];
    u_xlat2 = hlslcc_mtx4x4unity_MatrixVP[0] * u_xlat1.xxxx + u_xlat2;
    u_xlat2 = hlslcc_mtx4x4unity_MatrixVP[2] * u_xlat1.zzzz + u_xlat2;
    gl_Position = hlslcc_mtx4x4unity_MatrixVP[3] * u_xlat1.wwww + u_xlat2;
    vs_TEXCOORD3 = vec4(uintBitsToFloat(_DsInstances_buf[u_xlati12].value[(16 >> 2) + 0]), uintBitsToFloat(_DsInstances_buf[u_xlati12].value[(16 >> 2) + 1]), uintBitsToFloat(_DsInstances_buf[u_xlati12].value[(16 >> 2) + 2]), uintBitsToFloat(_DsInstances_buf[u_xlati12].value[(16 >> 2) + 3]));
    u_xlatu0 = uvec4(_DsInstances_buf[u_xlati12].value[(64 >> 2) + 0], _DsInstances_buf[u_xlati12].value[(64 >> 2) + 1], _DsInstances_buf[u_xlati12].value[(64 >> 2) + 2], _DsInstances_buf[u_xlati12].value[(64 >> 2) + 3]);
    vs_TEXCOORD6 = u_xlatu0;
    u_xlatu12.xy = uvec2(_DsGlobals.zy);
    u_xlati18 = int(u_xlatu0.y) + int(u_xlatu12.y);
    u_xlati12 = int(u_xlatu0.y) * 12 + int(u_xlatu12.x);
    u_xlat1 = vec4(uintBitsToFloat(_DsPaints_buf[u_xlati18].value[(0 >> 2) + 0]), uintBitsToFloat(_DsPaints_buf[u_xlati18].value[(0 >> 2) + 1]), uintBitsToFloat(_DsPaints_buf[u_xlati18].value[(0 >> 2) + 2]), uintBitsToFloat(_DsPaints_buf[u_xlati18].value[(0 >> 2) + 3]));
    u_xlat2 = vec4(uintBitsToFloat(_DsPaints_buf[u_xlati12].value[(0 >> 2) + 0]), uintBitsToFloat(_DsPaints_buf[u_xlati12].value[(0 >> 2) + 1]), uintBitsToFloat(_DsPaints_buf[u_xlati12].value[(0 >> 2) + 2]), uintBitsToFloat(_DsPaints_buf[u_xlati12].value[(0 >> 2) + 3]));
    u_xlati12 = u_xlati12 + 1;
    u_xlat3 = vec4(uintBitsToFloat(_DsPaints_buf[u_xlati12].value[(0 >> 2) + 0]), uintBitsToFloat(_DsPaints_buf[u_xlati12].value[(0 >> 2) + 1]), uintBitsToFloat(_DsPaints_buf[u_xlati12].value[(0 >> 2) + 2]), uintBitsToFloat(_DsPaints_buf[u_xlati12].value[(0 >> 2) + 3]));
    u_xlatb0.xz = equal(ivec4(u_xlatu0.xxxx), ivec4(3, 0, 1, 0)).xz;
    u_xlat1 = (u_xlatb0.z) ? u_xlat2 : u_xlat1;
    u_xlati18 = int(u_xlatu0.y) << (1 & int(0x1F));
    u_xlati6 = int(bitfieldInsert(1, int(u_xlatu0.y), 1 & int(0x1F), 31));
    u_xlat2 = vec4(uintBitsToFloat(_DsGlyphs_buf[u_xlati6].value[(0 >> 2) + 0]), uintBitsToFloat(_DsGlyphs_buf[u_xlati6].value[(0 >> 2) + 1]), uintBitsToFloat(_DsGlyphs_buf[u_xlati6].value[(0 >> 2) + 2]), uintBitsToFloat(_DsGlyphs_buf[u_xlati6].value[(0 >> 2) + 3]));
    u_xlat4 = vec4(uintBitsToFloat(_DsGlyphs_buf[u_xlati18].value[(0 >> 2) + 0]), uintBitsToFloat(_DsGlyphs_buf[u_xlati18].value[(0 >> 2) + 1]), uintBitsToFloat(_DsGlyphs_buf[u_xlati18].value[(0 >> 2) + 2]), uintBitsToFloat(_DsGlyphs_buf[u_xlati18].value[(0 >> 2) + 3]));
    vs_TEXCOORD7 = (u_xlatb0.x) ? u_xlat4 : u_xlat1;
    u_xlat1 = u_xlatb0.x ? u_xlat2 : vec4(0.0, 0.0, 0.0, 0.0);
    u_xlat1 = (u_xlatb0.z) ? u_xlat3 : u_xlat1;
    vs_TEXCOORD8 = (u_xlatb0.x) ? u_xlat2 : u_xlat1;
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
UNITY_LOCATION(0) uniform mediump sampler2D _DsGradientStrip;
UNITY_LOCATION(1) uniform mediump sampler2D _DsAtlas;
layout(location = 0) in highp  vec2 vs_TEXCOORD0;
layout(location = 1) in highp  vec2 vs_TEXCOORD1;
layout(location = 2) flat in highp  vec4 vs_TEXCOORD2;
layout(location = 3) flat in highp  vec4 vs_TEXCOORD3;
layout(location = 4) flat in highp  vec4 vs_TEXCOORD4;
layout(location = 5) flat in highp  uvec4 vs_TEXCOORD6;
layout(location = 6) flat in highp  vec4 vs_TEXCOORD7;
layout(location = 7) flat in highp  vec4 vs_TEXCOORD8;
layout(location = 0) out highp vec4 SV_Target0;
vec4 u_xlat0;
mediump vec3 u_xlat16_0;
bool u_xlatb0;
vec2 u_xlat1;
uint u_xlatu1;
vec2 u_xlat2;
mediump vec4 u_xlat16_2;
vec4 u_xlat3;
bvec4 u_xlatb3;
vec4 u_xlat4;
bool u_xlatb4;
vec4 u_xlat5;
vec2 u_xlat6;
bvec4 u_xlatb6;
vec2 u_xlat7;
vec2 u_xlat8;
vec2 u_xlat9;
int u_xlati9;
bool u_xlatb9;
float u_xlat11;
float u_xlat12;
bool u_xlatb12;
float u_xlat13;
float u_xlat14;
bool u_xlatb14;
vec2 u_xlat16;
int u_xlati16;
bool u_xlatb16;
vec2 u_xlat17;
int u_xlati17;
bool u_xlatb17;
vec2 u_xlat19;
vec2 u_xlat20;
bool u_xlatb20;
vec2 u_xlat21;
bool u_xlatb21;
vec2 u_xlat22;
bool u_xlatb22;
float u_xlat24;
uint u_xlatu24;
bool u_xlatb24;
float u_xlat25;
float u_xlat28;
bool u_xlatb28;
float u_xlat29;
bool u_xlatb29;
void main()
{
    u_xlat0.x = uintBitsToFloat((int(vs_TEXCOORD6.x)==3) ? 0xFFFFFFFFu : uint(0));
    if(uint(floatBitsToUint(u_xlat0.x)) != uint(0)) {
        u_xlatb0 = vs_TEXCOORD8.w!=0.0;
        if(u_xlatb0){
            u_xlat0 = vs_TEXCOORD3 * vs_TEXCOORD8.xyxy;
            u_xlat1.xy = vs_TEXCOORD8.xy * vec2(0.5, 0.5);
            u_xlat17.xy = vs_TEXCOORD0.xy + (-vs_TEXCOORD2.xy);
            u_xlat17.xy = u_xlat17.xy / vs_TEXCOORD2.zw;
            u_xlat17.x = u_xlat0.z * u_xlat17.x;
            u_xlat2.x = vs_TEXCOORD3.x * vs_TEXCOORD8.x + u_xlat17.x;
            u_xlat0.xyz = u_xlat0.wzw + u_xlat0.yxy;
            u_xlat2.y = (-u_xlat17.y) * u_xlat0.w + u_xlat0.x;
            u_xlat0.xw = vs_TEXCOORD3.xy * vs_TEXCOORD8.xy + u_xlat1.xy;
            u_xlat8.xy = (-vs_TEXCOORD8.xy) * vec2(0.5, 0.5) + u_xlat0.yz;
            u_xlat1.xy = min(u_xlat8.xy, u_xlat0.xw);
            u_xlat0.xy = max(u_xlat8.xy, u_xlat0.xw);
            u_xlat16.xy = max(u_xlat1.xy, u_xlat2.xy);
            u_xlat0.xy = min(u_xlat0.xy, u_xlat16.xy);
            u_xlat16_0.xyz = textureLod(_DsAtlas, u_xlat0.xy, 0.0).xyz;
            u_xlat24 = min(u_xlat16_0.y, u_xlat16_0.x);
            u_xlat0.x = max(u_xlat16_0.y, u_xlat16_0.x);
            u_xlat0.x = min(u_xlat16_0.z, u_xlat0.x);
            u_xlat0.x = max(u_xlat0.x, u_xlat24);
            u_xlat0.x = u_xlat0.x + -0.5;
            u_xlat8.x = u_xlat0.x * vs_TEXCOORD8.z + 0.5;
            u_xlat8.x = clamp(u_xlat8.x, 0.0, 1.0);
        } else {
            u_xlat8.x = 0.0;
        }
        u_xlat16_2.xyz = vs_TEXCOORD7.xyz;
        u_xlat0.x = vs_TEXCOORD7.w;
        u_xlati16 = 0;
    } else {
        u_xlatb3.xy = equal(ivec4(vs_TEXCOORD6.xwxx), ivec4(0, 0, 0, 0)).xy;
        u_xlatb24 = u_xlatb3.y && u_xlatb3.x;
        u_xlatb3 = equal(vs_TEXCOORD3, vec4(0.0, 0.0, 0.0, 0.0));
        u_xlatb3.x = u_xlatb3.z && u_xlatb3.x;
        u_xlatb3.y = u_xlatb3.w && u_xlatb3.y;
        u_xlatb3.x = u_xlatb3.y && u_xlatb3.x;
        u_xlati16 = int((uint(u_xlatb24) * 0xffffffffu) & (uint(u_xlatb3.x) * 0xffffffffu));
        u_xlat3.xy = vs_TEXCOORD2.wz * vec2(0.5, 0.5) + vs_TEXCOORD2.yx;
        u_xlat3.xy = (-u_xlat3.xy) + vs_TEXCOORD0.yx;
        u_xlat19.xy = (-vs_TEXCOORD2.zw) * vec2(0.5, 0.5) + abs(u_xlat3.yx);
        u_xlat24 = max(u_xlat19.y, u_xlat19.x);
        u_xlat24 = min(u_xlat24, 0.0);
        u_xlat4.xy = max(u_xlat19.xy, vec2(0.0, 0.0));
        u_xlat4.x = dot(u_xlat4.xy, u_xlat4.xy);
        u_xlat4.x = sqrt(u_xlat4.x);
        u_xlat24 = u_xlat24 + u_xlat4.x;
        u_xlatb4 = 0.0>=u_xlat24;
        u_xlat4.x = u_xlatb4 ? 1.0 : float(0.0);
        u_xlatb12 = 0.0<_DsGlobals.x;
        u_xlat24 = u_xlat24 / _DsGlobals.x;
        u_xlat24 = (-u_xlat24) + 0.5;
        u_xlat24 = clamp(u_xlat24, 0.0, 1.0);
        u_xlat24 = (u_xlatb12) ? u_xlat24 : u_xlat4.x;
        u_xlat24 = u_xlat24 * vs_TEXCOORD4.x;
        SV_Target0.w = u_xlat24 * vs_TEXCOORD7.w;
        if(u_xlati16 == 0) {
            u_xlat5 = vs_TEXCOORD3.ywzx + vs_TEXCOORD3.xzyw;
            u_xlatb6 = lessThan(vec4(0.0, 0.0, 0.0, 0.0), u_xlat5);
            u_xlat5 = vs_TEXCOORD2.zzww / u_xlat5;
            u_xlat24 = min(u_xlat5.x, 1.0);
            u_xlat24 = (u_xlatb6.x) ? u_xlat24 : 1.0;
            u_xlat4.x = min(u_xlat5.y, u_xlat24);
            u_xlat24 = (u_xlatb6.y) ? u_xlat4.x : u_xlat24;
            u_xlat4.x = min(u_xlat5.z, u_xlat24);
            u_xlat24 = (u_xlatb6.z) ? u_xlat4.x : u_xlat24;
            u_xlat4.x = min(u_xlat5.w, u_xlat24);
            u_xlat24 = (u_xlatb6.w) ? u_xlat4.x : u_xlat24;
            u_xlat5 = vec4(u_xlat24) * vs_TEXCOORD3;
            u_xlatb3.xy = lessThan(u_xlat3.xyxx, vec4(0.0, 0.0, 0.0, 0.0)).xy;
            u_xlat4.xz = (u_xlatb3.y) ? u_xlat5.xw : u_xlat5.yz;
            u_xlat24 = (u_xlatb3.x) ? u_xlat4.x : u_xlat4.z;
            u_xlat3.xy = vec2(u_xlat24) + u_xlat19.xy;
            u_xlat19.x = max(u_xlat3.y, u_xlat3.x);
            u_xlat19.x = min(u_xlat19.x, 0.0);
            u_xlat3.xy = max(u_xlat3.xy, vec2(0.0, 0.0));
            u_xlat3.x = dot(u_xlat3.xy, u_xlat3.xy);
            u_xlat3.x = sqrt(u_xlat3.x);
            u_xlat3.x = u_xlat3.x + u_xlat19.x;
            u_xlat24 = (-u_xlat24) + u_xlat3.x;
            u_xlatb3.x = 0.0>=u_xlat24;
            u_xlat3.x = u_xlatb3.x ? 1.0 : float(0.0);
            u_xlat24 = u_xlat24 / _DsGlobals.x;
            u_xlat24 = (-u_xlat24) + 0.5;
            u_xlat24 = clamp(u_xlat24, 0.0, 1.0);
            u_xlat8.x = (u_xlatb12) ? u_xlat24 : u_xlat3.x;
            u_xlatb24 = int(vs_TEXCOORD6.x)==1;
            if(u_xlatb24){
                u_xlat3 = vs_TEXCOORD7 * vs_TEXCOORD2.zwzw + vs_TEXCOORD2.xyxy;
                u_xlat4.xy = vs_TEXCOORD8.yx * vs_TEXCOORD2.wz + vs_TEXCOORD2.yx;
                u_xlatu24 = uint(vs_TEXCOORD8.z);
                u_xlatb20 = int(u_xlatu24)==1;
                if(u_xlatb20){
                    u_xlat20.xy = (-u_xlat3.xy) + u_xlat3.zw;
                    u_xlat5.xy = (-u_xlat3.yx) + u_xlat4.xy;
                    u_xlat21.x = u_xlat20.y * u_xlat5.y;
                    u_xlat21.x = u_xlat20.x * u_xlat5.x + (-u_xlat21.x);
                    u_xlatb29 = 9.99999968e-21<abs(u_xlat21.x);
                    u_xlat6.xy = (-u_xlat3.yx) + vs_TEXCOORD0.yx;
                    u_xlat13 = u_xlat5.y * u_xlat6.x;
                    u_xlat5.x = u_xlat6.y * u_xlat5.x + (-u_xlat13);
                    u_xlat28 = u_xlat20.y * u_xlat6.y;
                    u_xlat5.y = u_xlat20.x * u_xlat6.x + (-u_xlat28);
                    u_xlat20.xy = u_xlat5.xy / u_xlat21.xx;
                    u_xlat20.xy = bool(u_xlatb29) ? u_xlat20.xy : vec2(0.0, 0.0);
                    u_xlat20.x = dot(u_xlat20.xy, u_xlat20.xy);
                    u_xlat20.x = sqrt(u_xlat20.x);
                    u_xlat5.x = min(u_xlat20.x, 1.0);
                } else {
                    u_xlatb20 = int(u_xlatu24)==2;
                    if(u_xlatb20){
                        u_xlat20.xy = (-u_xlat3.xy) + u_xlat3.zw;
                        u_xlat21.xy = (-u_xlat3.yx) + u_xlat4.xy;
                        u_xlat6.x = u_xlat20.y * u_xlat21.y;
                        u_xlat6.x = u_xlat20.x * u_xlat21.x + (-u_xlat6.x);
                        u_xlatb14 = 9.99999968e-21<abs(u_xlat6.x);
                        u_xlat22.xy = (-u_xlat3.yx) + vs_TEXCOORD0.yx;
                        u_xlat29 = u_xlat21.y * u_xlat22.x;
                        u_xlat7.y = u_xlat22.y * u_xlat21.x + (-u_xlat29);
                        u_xlat28 = u_xlat20.y * u_xlat22.y;
                        u_xlat7.x = u_xlat20.x * u_xlat22.x + (-u_xlat28);
                        u_xlat20.xy = u_xlat7.xy / u_xlat6.xx;
                        u_xlat20.xy = bool(u_xlatb14) ? u_xlat20.xy : vec2(0.0, 0.0);
                        u_xlat21.x = dot(u_xlat20.xy, u_xlat20.xy);
                        u_xlatb21 = 0.0<u_xlat21.x;
                        u_xlat29 = min(abs(u_xlat20.y), abs(u_xlat20.x));
                        u_xlat6.x = max(abs(u_xlat20.y), abs(u_xlat20.x));
                        u_xlat6.x = float(1.0) / u_xlat6.x;
                        u_xlat29 = u_xlat29 * u_xlat6.x;
                        u_xlat6.x = u_xlat29 * u_xlat29;
                        u_xlat14 = u_xlat6.x * 0.0208350997 + -0.0851330012;
                        u_xlat14 = u_xlat6.x * u_xlat14 + 0.180141002;
                        u_xlat14 = u_xlat6.x * u_xlat14 + -0.330299497;
                        u_xlat6.x = u_xlat6.x * u_xlat14 + 0.999866009;
                        u_xlat14 = u_xlat29 * u_xlat6.x;
                        u_xlatb22 = abs(u_xlat20.y)<abs(u_xlat20.x);
                        u_xlat14 = u_xlat14 * -2.0 + 1.57079637;
                        u_xlat14 = u_xlatb22 ? u_xlat14 : float(0.0);
                        u_xlat29 = u_xlat29 * u_xlat6.x + u_xlat14;
                        u_xlatb6.x = u_xlat20.y<(-u_xlat20.y);
                        u_xlat6.x = u_xlatb6.x ? -3.14159274 : float(0.0);
                        u_xlat29 = u_xlat29 + u_xlat6.x;
                        u_xlat6.x = min(u_xlat20.y, u_xlat20.x);
                        u_xlat20.x = max(u_xlat20.y, u_xlat20.x);
                        u_xlatb28 = u_xlat6.x<(-u_xlat6.x);
                        u_xlatb20 = u_xlat20.x>=(-u_xlat20.x);
                        u_xlatb20 = u_xlatb20 && u_xlatb28;
                        u_xlat20.x = (u_xlatb20) ? (-u_xlat29) : u_xlat29;
                        u_xlat20.x = u_xlat20.x * 0.159154937;
                        u_xlat20.x = fract(u_xlat20.x);
                        u_xlat5.x = u_xlatb21 ? u_xlat20.x : float(0.0);
                    } else {
                        u_xlatb24 = int(u_xlatu24)==3;
                        u_xlat19.xy = (-u_xlat3.xy) + u_xlat3.zw;
                        u_xlat4.xy = (-u_xlat3.yx) + u_xlat4.xy;
                        u_xlat20.x = u_xlat19.y * u_xlat4.y;
                        u_xlat20.x = u_xlat19.x * u_xlat4.x + (-u_xlat20.x);
                        u_xlatb28 = 9.99999968e-21<abs(u_xlat20.x);
                        u_xlat3.xy = (-u_xlat3.yx) + vs_TEXCOORD0.yx;
                        u_xlat12 = u_xlat4.y * u_xlat3.x;
                        u_xlat4.x = u_xlat3.y * u_xlat4.x + (-u_xlat12);
                        u_xlat11 = u_xlat3.y * u_xlat19.y;
                        u_xlat4.y = u_xlat19.x * u_xlat3.x + (-u_xlat11);
                        u_xlat3.xy = u_xlat4.xy / u_xlat20.xx;
                        u_xlat3.xy = bool(u_xlatb28) ? u_xlat3.xy : vec2(0.0, 0.0);
                        u_xlat11 = abs(u_xlat3.y) + abs(u_xlat3.x);
                        u_xlat11 = min(u_xlat11, 1.0);
                        u_xlat3.x = u_xlat3.x;
                        u_xlat3.x = clamp(u_xlat3.x, 0.0, 1.0);
                        u_xlat5.x = (u_xlatb24) ? u_xlat11 : u_xlat3.x;
                    }
                }
                u_xlat24 = float(vs_TEXCOORD6.y);
                u_xlat24 = u_xlat24 + 0.5;
                u_xlat5.y = u_xlat24 / _DsGlobals.w;
                u_xlat16_2 = textureLod(_DsGradientStrip, u_xlat5.xy, 0.0);
                u_xlat0.x = u_xlat16_2.w;
            } else {
                u_xlat16_2.xyz = vs_TEXCOORD7.xyz;
                u_xlat0.x = vs_TEXCOORD7.w;
            }
        }
        SV_Target0.xyz = vs_TEXCOORD7.xyz;
    }
    if(u_xlati16 == 0) {
        u_xlatb16 = 0.0<_DsGlobals.x;
        u_xlat24 = 1.0;
        for(uint u_xlatu_loop_1 = 0u ; u_xlatu_loop_1<vs_TEXCOORD6.w ; u_xlatu_loop_1++)
        {
            u_xlati9 = int(u_xlatu_loop_1) + int(vs_TEXCOORD6.z);
            u_xlati17 = u_xlati9 << (1 & int(0x1F));
            u_xlat3 = vec4(uintBitsToFloat(_DsClipBoxes_buf[u_xlati17].value[(0 >> 2) + 0]), uintBitsToFloat(_DsClipBoxes_buf[u_xlati17].value[(0 >> 2) + 1]), uintBitsToFloat(_DsClipBoxes_buf[u_xlati17].value[(0 >> 2) + 2]), uintBitsToFloat(_DsClipBoxes_buf[u_xlati17].value[(0 >> 2) + 3]));
            u_xlati9 = int(bitfieldInsert(1, u_xlati9, 1 & int(0x1F), 31));
            u_xlat4 = vec4(uintBitsToFloat(_DsClipBoxes_buf[u_xlati9].value[(0 >> 2) + 0]), uintBitsToFloat(_DsClipBoxes_buf[u_xlati9].value[(0 >> 2) + 1]), uintBitsToFloat(_DsClipBoxes_buf[u_xlati9].value[(0 >> 2) + 2]), uintBitsToFloat(_DsClipBoxes_buf[u_xlati9].value[(0 >> 2) + 3]));
            u_xlat9.xy = u_xlat3.zw * vec2(0.5, 0.5) + u_xlat3.xy;
            u_xlat9.xy = (-u_xlat9.xy) + vs_TEXCOORD1.xy;
            u_xlat5 = u_xlat4.ywzx + u_xlat4.xzyw;
            u_xlatb6 = lessThan(vec4(0.0, 0.0, 0.0, 0.0), u_xlat5);
            u_xlat5 = u_xlat3.zzww / u_xlat5;
            u_xlat25 = min(u_xlat5.x, 1.0);
            u_xlat25 = (u_xlatb6.x) ? u_xlat25 : 1.0;
            u_xlat3.x = min(u_xlat5.y, u_xlat25);
            u_xlat25 = (u_xlatb6.y) ? u_xlat3.x : u_xlat25;
            u_xlat3.x = min(u_xlat5.z, u_xlat25);
            u_xlat25 = (u_xlatb6.z) ? u_xlat3.x : u_xlat25;
            u_xlat3.x = min(u_xlat5.w, u_xlat25);
            u_xlat25 = (u_xlatb6.w) ? u_xlat3.x : u_xlat25;
            u_xlat4 = vec4(u_xlat25) * u_xlat4;
            u_xlatb3.xy = lessThan(u_xlat9.yxyy, vec4(0.0, 0.0, 0.0, 0.0)).xy;
            u_xlat4.xy = (u_xlatb3.y) ? u_xlat4.xw : u_xlat4.yz;
            u_xlat25 = (u_xlatb3.x) ? u_xlat4.x : u_xlat4.y;
            u_xlat9.xy = (-u_xlat3.zw) * vec2(0.5, 0.5) + abs(u_xlat9.xy);
            u_xlat9.xy = vec2(u_xlat25) + u_xlat9.xy;
            u_xlat3.x = max(u_xlat9.y, u_xlat9.x);
            u_xlat3.x = min(u_xlat3.x, 0.0);
            u_xlat9.xy = max(u_xlat9.xy, vec2(0.0, 0.0));
            u_xlat9.x = dot(u_xlat9.xy, u_xlat9.xy);
            u_xlat9.x = sqrt(u_xlat9.x);
            u_xlat9.x = u_xlat9.x + u_xlat3.x;
            u_xlat9.x = (-u_xlat25) + u_xlat9.x;
            u_xlatb17 = 0.0>=u_xlat9.x;
            u_xlat17.x = u_xlatb17 ? 1.0 : float(0.0);
            u_xlat9.x = u_xlat9.x / _DsGlobals.x;
            u_xlat9.x = (-u_xlat9.x) + 0.5;
            u_xlat9.x = clamp(u_xlat9.x, 0.0, 1.0);
            u_xlat9.x = (u_xlatb16) ? u_xlat9.x : u_xlat17.x;
            u_xlat24 = min(u_xlat24, u_xlat9.x);
        }
        u_xlat8.x = u_xlat24 * u_xlat8.x;
        u_xlat8.x = u_xlat8.x * vs_TEXCOORD4.x;
        u_xlat16_2.w = u_xlat8.x * u_xlat0.x;
        SV_Target0 = u_xlat16_2;
    }
    return;
}

#endif
