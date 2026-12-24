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
 struct _DsExtents_type {
	uint[4] value;
};

layout(std430, binding = 4) readonly buffer _DsExtents {
	_DsExtents_type _DsExtents_buf[];
};
 struct _DsInstances_type {
	uint[20] value;
};

layout(std430, binding = 3) readonly buffer _DsInstances {
	_DsInstances_type _DsInstances_buf[];
};
layout(location = 0) out highp vec2 vs_TEXCOORD0;
highp  vec4 phase0_Output0_1;
layout(location = 1) out highp vec2 vs_TEXCOORD1;
layout(location = 2) flat out highp uint vs_TEXCOORD2;
vec4 u_xlat0;
ivec2 u_xlati0;
uint u_xlatu0;
bool u_xlatb0;
vec4 u_xlat1;
vec4 u_xlat2;
int u_xlati2;
uint u_xlatu2;
vec4 u_xlat3;
vec4 u_xlat4;
ivec4 u_xlati4;
vec2 u_xlat5;
int u_xlati5;
bvec2 u_xlatb5;
int u_xlati10;
vec2 u_xlat12;
uint u_xlatu15;
void main()
{
    u_xlatb0 = gl_VertexID==3;
    u_xlati5 = gl_VertexID + int(0xFFFFFFFEu);
    u_xlati0.x = (u_xlatb0) ? 0 : u_xlati5;
    u_xlatb5.x = uint(gl_VertexID)<3u;
    u_xlatu0 = (u_xlatb5.x) ? uint(gl_VertexID) : uint(u_xlati0.x);
    u_xlatb5.xy = equal(ivec4(u_xlatu0), ivec4(1, 2, 0, 0)).xy;
    u_xlati0.x = int((u_xlatu0>=2u) ? 0xFFFFFFFFu : uint(0));
    u_xlati0.y = int((uint(u_xlatb5.y) * 0xffffffffu) | (uint(u_xlatb5.x) * 0xffffffffu));
    u_xlati10 = gl_InstanceID + _DsFirstInstance;
    u_xlat1 = vec4(uintBitsToFloat(_DsInstances_buf[u_xlati10].value[(36 >> 2) + 0]), uintBitsToFloat(_DsInstances_buf[u_xlati10].value[(36 >> 2) + 1]), uintBitsToFloat(_DsInstances_buf[u_xlati10].value[(36 >> 2) + 3]), uintBitsToFloat(_DsInstances_buf[u_xlati10].value[(36 >> 2) + 2]));
    u_xlatu15 = uint(u_xlat1.w);
    u_xlatu2 = u_xlatu15 >> (4u & uint(0x1F));
    u_xlati2 = int(u_xlatu2) + int(0xFFFFFFFFu);
    u_xlat2 = vec4(uintBitsToFloat(_DsExtents_buf[u_xlati2].value[(0 >> 2) + 0]), uintBitsToFloat(_DsExtents_buf[u_xlati2].value[(0 >> 2) + 1]), uintBitsToFloat(_DsExtents_buf[u_xlati2].value[(0 >> 2) + 2]), uintBitsToFloat(_DsExtents_buf[u_xlati2].value[(0 >> 2) + 3]));
    u_xlat1.x = u_xlat1.x + _DsGlobals.x;
    u_xlat3.xy = (-u_xlat1.xx) + u_xlat2.xy;
    u_xlati4 = ivec4(uvec4(u_xlatu15) & uvec4(1u, 2u, 4u, 8u));
    {
        vec4 hlslcc_movcTemp = u_xlat3;
        hlslcc_movcTemp.x = (u_xlati4.x != 0) ? u_xlat3.x : u_xlat2.x;
        hlslcc_movcTemp.y = (u_xlati4.y != 0) ? u_xlat3.y : u_xlat2.y;
        u_xlat3 = hlslcc_movcTemp;
    }
    u_xlat2.xy = u_xlat1.xx + u_xlat2.zw;
    u_xlat3.z = (u_xlati4.z != 0) ? u_xlat2.x : u_xlat2.z;
    u_xlat3.w = (u_xlati4.w != 0) ? u_xlat2.y : u_xlat2.w;
    u_xlat2 = vec4(uintBitsToFloat(_DsInstances_buf[u_xlati10].value[(0 >> 2) + 0]), uintBitsToFloat(_DsInstances_buf[u_xlati10].value[(0 >> 2) + 1]), uintBitsToFloat(_DsInstances_buf[u_xlati10].value[(0 >> 2) + 2]), uintBitsToFloat(_DsInstances_buf[u_xlati10].value[(0 >> 2) + 3]));
    u_xlat1.w = uintBitsToFloat(_DsInstances_buf[u_xlati10].value[(52 >> 2) + 0]);
    u_xlat12.xy = u_xlat2.zw + u_xlat2.xy;
    u_xlat4.xy = (-u_xlat1.xx) + u_xlat2.xy;
    u_xlat4.zw = u_xlat1.xx + u_xlat12.xy;
    u_xlat2 = (uint(u_xlatu15) != uint(0)) ? u_xlat3 : u_xlat4;
    u_xlat3.x = (u_xlati0.y != 0) ? u_xlat2.z : u_xlat2.x;
    u_xlat3.y = (u_xlati0.x != 0) ? u_xlat2.w : u_xlat2.y;
    u_xlat0.x = sin(u_xlat1.y);
    u_xlat1.x = cos(u_xlat1.y);
    u_xlat5.xy = (-u_xlat1.wz) + u_xlat3.yx;
    u_xlat0.xw = u_xlat0.xx * u_xlat5.xy;
    u_xlat12.x = u_xlat5.y * u_xlat1.x + (-u_xlat0.x);
    u_xlat12.y = u_xlat5.x * u_xlat1.x + u_xlat0.w;
    u_xlat3.zw = u_xlat1.zw + u_xlat12.xy;
    u_xlat0 = u_xlat3.wwww * hlslcc_mtx4x4unity_ObjectToWorld[1];
    u_xlat0 = hlslcc_mtx4x4unity_ObjectToWorld[0] * u_xlat3.zzzz + u_xlat0;
    phase0_Output0_1 = u_xlat3;
    u_xlat0 = u_xlat0 + hlslcc_mtx4x4unity_ObjectToWorld[3];
    u_xlat1 = u_xlat0.yyyy * hlslcc_mtx4x4unity_MatrixVP[1];
    u_xlat1 = hlslcc_mtx4x4unity_MatrixVP[0] * u_xlat0.xxxx + u_xlat1;
    u_xlat1 = hlslcc_mtx4x4unity_MatrixVP[2] * u_xlat0.zzzz + u_xlat1;
    gl_Position = hlslcc_mtx4x4unity_MatrixVP[3] * u_xlat0.wwww + u_xlat1;
    vs_TEXCOORD2 =  uint(gl_InstanceID);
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
uniform 	int _DsFirstInstance;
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

layout(std430, binding = 0) readonly buffer _DsPaints {
	_DsPaints_type _DsPaints_buf[];
};
 struct _DsClipBoxes_type {
	uint[4] value;
};

layout(std430, binding = 1) readonly buffer _DsClipBoxes {
	_DsClipBoxes_type _DsClipBoxes_buf[];
};
 struct _DsStrokes_type {
	uint[4] value;
};

layout(std430, binding = 2) readonly buffer _DsStrokes {
	_DsStrokes_type _DsStrokes_buf[];
};
UNITY_LOCATION(0) uniform mediump sampler2D _DsGradientStrip;
 struct _DsInstances_type {
	uint[20] value;
};

layout(std430, binding = 3) readonly buffer _DsInstances {
	_DsInstances_type _DsInstances_buf[];
};
layout(location = 0) in highp  vec2 vs_TEXCOORD0;
layout(location = 1) in highp  vec2 vs_TEXCOORD1;
layout(location = 2) flat in highp  uint vs_TEXCOORD2;
layout(location = 0) out highp vec4 SV_Target0;
vec4 u_xlat0;
int u_xlati0;
uint u_xlatu0;
bvec3 u_xlatb0;
vec4 u_xlat1;
int u_xlati1;
uint u_xlatu1;
bool u_xlatb1;
vec4 u_xlat2;
bvec2 u_xlatb2;
float u_xlat3;
uvec4 u_xlatu3;
bvec2 u_xlatb3;
vec2 u_xlat4;
bvec4 u_xlatb4;
mediump vec4 u_xlat16_5;
vec4 u_xlat6;
vec2 u_xlat7;
bvec4 u_xlatb7;
vec2 u_xlat8;
float u_xlat9;
vec2 u_xlat10;
int u_xlati10;
bool u_xlatb10;
float u_xlat12;
vec2 u_xlat18;
int u_xlati18;
bvec2 u_xlatb18;
float u_xlat19;
bool u_xlatb19;
vec2 u_xlat20;
bool u_xlatb20;
bool u_xlatb22;
vec2 u_xlat24;
float u_xlat27;
uint u_xlatu27;
bool u_xlatb27;
float u_xlat28;
bool u_xlatb28;
float u_xlat31;
int u_xlati31;
uint u_xlatu31;
bool u_xlatb31;
bool u_xlatb33;
void main()
{
    u_xlati0 = int(vs_TEXCOORD2) + _DsFirstInstance;
    u_xlat1 = vec4(uintBitsToFloat(_DsInstances_buf[u_xlati0].value[(0 >> 2) + 0]), uintBitsToFloat(_DsInstances_buf[u_xlati0].value[(0 >> 2) + 1]), uintBitsToFloat(_DsInstances_buf[u_xlati0].value[(0 >> 2) + 2]), uintBitsToFloat(_DsInstances_buf[u_xlati0].value[(0 >> 2) + 3]));
    u_xlat2 = vec4(uintBitsToFloat(_DsInstances_buf[u_xlati0].value[(16 >> 2) + 0]), uintBitsToFloat(_DsInstances_buf[u_xlati0].value[(16 >> 2) + 1]), uintBitsToFloat(_DsInstances_buf[u_xlati0].value[(16 >> 2) + 2]), uintBitsToFloat(_DsInstances_buf[u_xlati0].value[(16 >> 2) + 3]));
    u_xlat9 = uintBitsToFloat(_DsInstances_buf[u_xlati0].value[(32 >> 2) + 0]);
    u_xlatu3 = uvec4(_DsInstances_buf[u_xlati0].value[(64 >> 2) + 0], _DsInstances_buf[u_xlati0].value[(64 >> 2) + 1], _DsInstances_buf[u_xlati0].value[(64 >> 2) + 2], _DsInstances_buf[u_xlati0].value[(64 >> 2) + 3]);
    u_xlatb0.xz = equal(ivec4(u_xlatu3.xxwx), ivec4(0, 0, 0, 0)).xz;
    u_xlatb0.x = u_xlatb0.z && u_xlatb0.x;
    u_xlatb4 = equal(u_xlat2, vec4(0.0, 0.0, 0.0, 0.0));
    u_xlatb18.x = u_xlatb4.z && u_xlatb4.x;
    u_xlatb18.y = u_xlatb4.w && u_xlatb4.y;
    u_xlatb18.x = u_xlatb18.y && u_xlatb18.x;
    u_xlatb0.x = u_xlatb18.x && u_xlatb0.x;
    u_xlat18.xy = u_xlat1.wz * vec2(0.5, 0.5) + u_xlat1.yx;
    u_xlat18.xy = (-u_xlat18.xy) + vs_TEXCOORD0.yx;
    u_xlat4.xy = (-u_xlat1.zw) * vec2(0.5, 0.5) + abs(u_xlat18.yx);
    u_xlatb22 = 0.0<_DsGlobals.x;
    u_xlatu31 = uint(_DsGlobals.y);
    u_xlati31 = int(u_xlatu3.y) + int(u_xlatu31);
    u_xlat16_5 = vec4(uintBitsToFloat(_DsPaints_buf[u_xlati31].value[(0 >> 2) + 3]), uintBitsToFloat(_DsPaints_buf[u_xlati31].value[(0 >> 2) + 0]), uintBitsToFloat(_DsPaints_buf[u_xlati31].value[(0 >> 2) + 1]), uintBitsToFloat(_DsPaints_buf[u_xlati31].value[(0 >> 2) + 2]));
    if(!u_xlatb0.x){
        u_xlat6 = u_xlat2.ywzx + u_xlat2.xzyw;
        u_xlatb7 = lessThan(vec4(0.0, 0.0, 0.0, 0.0), u_xlat6);
        u_xlat6 = u_xlat1.zzww / u_xlat6;
        u_xlat0.x = min(u_xlat6.x, 1.0);
        u_xlat0.x = (u_xlatb7.x) ? u_xlat0.x : 1.0;
        u_xlat31 = min(u_xlat6.y, u_xlat0.x);
        u_xlat0.x = (u_xlatb7.y) ? u_xlat31 : u_xlat0.x;
        u_xlat31 = min(u_xlat6.z, u_xlat0.x);
        u_xlat0.x = (u_xlatb7.z) ? u_xlat31 : u_xlat0.x;
        u_xlat31 = min(u_xlat6.w, u_xlat0.x);
        u_xlat0.x = (u_xlatb7.w) ? u_xlat31 : u_xlat0.x;
        u_xlat2 = u_xlat0.xxxx * u_xlat2;
        u_xlatb0.xz = lessThan(u_xlat18.xxyx, vec4(0.0, 0.0, 0.0, 0.0)).xz;
        u_xlat18.xy = (u_xlatb0.z) ? u_xlat2.xw : u_xlat2.yz;
        u_xlat0.x = (u_xlatb0.x) ? u_xlat18.x : u_xlat18.y;
        u_xlat18.xy = u_xlat0.xx + u_xlat4.xy;
        u_xlat2.x = max(u_xlat18.y, u_xlat18.x);
        u_xlat2.x = min(u_xlat2.x, 0.0);
        u_xlat18.xy = max(u_xlat18.xy, vec2(0.0, 0.0));
        u_xlat18.x = dot(u_xlat18.xy, u_xlat18.xy);
        u_xlat18.x = sqrt(u_xlat18.x);
        u_xlat18.x = u_xlat18.x + u_xlat2.x;
        u_xlat0.x = (-u_xlat0.x) + u_xlat18.x;
        u_xlatb18.x = int(u_xlatu3.x)==2;
        if(u_xlatb18.x){
            u_xlati18 = int(u_xlatu3.y) << (1 & int(0x1F));
            u_xlat16_5 = vec4(uintBitsToFloat(_DsStrokes_buf[u_xlati18].value[(0 >> 2) + 3]), uintBitsToFloat(_DsStrokes_buf[u_xlati18].value[(0 >> 2) + 0]), uintBitsToFloat(_DsStrokes_buf[u_xlati18].value[(0 >> 2) + 1]), uintBitsToFloat(_DsStrokes_buf[u_xlati18].value[(0 >> 2) + 2]));
            u_xlati18 = int(bitfieldInsert(1, int(u_xlatu3.y), 1 & int(0x1F), 31));
            u_xlat18.xy = vec2(uintBitsToFloat(_DsStrokes_buf[u_xlati18].value[(0 >> 2) + 0]), uintBitsToFloat(_DsStrokes_buf[u_xlati18].value[(0 >> 2) + 1]));
            u_xlatb2.xy = lessThan(u_xlat18.yyyy, vec4(0.5, 1.5, 0.0, 0.0)).xy;
            u_xlat20.xy = u_xlat18.xx * vec2(-0.5, 0.5);
            u_xlat27 = (u_xlatb2.y) ? 0.0 : u_xlat20.y;
            u_xlat27 = (u_xlatb2.x) ? u_xlat20.x : u_xlat27;
            u_xlat2.x = (-u_xlat18.x) * 0.5 + u_xlat27;
            u_xlat18.x = u_xlat18.x * 0.5 + u_xlat27;
            u_xlat18.x = (-u_xlat18.x) + u_xlat0.x;
            u_xlatb27 = 0.0>=u_xlat18.x;
            u_xlat27 = u_xlatb27 ? 1.0 : float(0.0);
            u_xlat18.x = u_xlat18.x / _DsGlobals.x;
            u_xlat18.x = (-u_xlat18.x) + 0.5;
            u_xlat18.x = clamp(u_xlat18.x, 0.0, 1.0);
            u_xlat18.x = (u_xlatb22) ? u_xlat18.x : u_xlat27;
            u_xlat27 = u_xlat0.x + (-u_xlat2.x);
            u_xlatb2.x = 0.0>=u_xlat27;
            u_xlat2.x = u_xlatb2.x ? 1.0 : float(0.0);
            u_xlat27 = u_xlat27 / _DsGlobals.x;
            u_xlat27 = (-u_xlat27) + 0.5;
            u_xlat27 = clamp(u_xlat27, 0.0, 1.0);
            u_xlat27 = (u_xlatb22) ? u_xlat27 : u_xlat2.x;
            u_xlat18.x = (-u_xlat27) + u_xlat18.x;
            u_xlat18.x = max(u_xlat18.x, 0.0);
            SV_Target0.xyz = u_xlat16_5.yzw;
        } else {
            u_xlatb27 = 0.0>=u_xlat0.x;
            u_xlat27 = u_xlatb27 ? 1.0 : float(0.0);
            u_xlat0.x = u_xlat0.x / _DsGlobals.x;
            u_xlat0.x = (-u_xlat0.x) + 0.5;
            u_xlat0.x = clamp(u_xlat0.x, 0.0, 1.0);
            u_xlat18.x = (u_xlatb22) ? u_xlat0.x : u_xlat27;
            u_xlatb0.x = int(u_xlatu3.x)==1;
            if(u_xlatb0.x){
                u_xlatu0 = uint(_DsGlobals.z);
                u_xlati0 = int(u_xlatu3.y) * 12 + int(u_xlatu0);
                u_xlat2 = vec4(uintBitsToFloat(_DsPaints_buf[u_xlati0].value[(0 >> 2) + 0]), uintBitsToFloat(_DsPaints_buf[u_xlati0].value[(0 >> 2) + 1]), uintBitsToFloat(_DsPaints_buf[u_xlati0].value[(0 >> 2) + 2]), uintBitsToFloat(_DsPaints_buf[u_xlati0].value[(0 >> 2) + 3]));
                u_xlati0 = u_xlati0 + 1;
                u_xlat6.xyz = vec3(uintBitsToFloat(_DsPaints_buf[u_xlati0].value[(0 >> 2) + 0]), uintBitsToFloat(_DsPaints_buf[u_xlati0].value[(0 >> 2) + 1]), uintBitsToFloat(_DsPaints_buf[u_xlati0].value[(0 >> 2) + 2]));
                u_xlat2 = u_xlat2 * u_xlat1.zwzw + u_xlat1.xyxy;
                u_xlat0.xw = u_xlat6.yx * u_xlat1.wz + u_xlat1.yx;
                u_xlatu1 = uint(u_xlat6.z);
                u_xlatb10 = int(u_xlatu1)==1;
                if(u_xlatb10){
                    u_xlat10.xy = (-u_xlat2.xy) + u_xlat2.zw;
                    u_xlat6.xy = (-u_xlat2.yx) + u_xlat0.xw;
                    u_xlat28 = u_xlat10.y * u_xlat6.y;
                    u_xlat28 = u_xlat10.x * u_xlat6.x + (-u_xlat28);
                    u_xlatb3.x = 9.99999968e-21<abs(u_xlat28);
                    u_xlat24.xy = (-u_xlat2.yx) + vs_TEXCOORD0.yx;
                    u_xlat31 = u_xlat6.y * u_xlat24.x;
                    u_xlat6.x = u_xlat24.y * u_xlat6.x + (-u_xlat31);
                    u_xlat19 = u_xlat10.y * u_xlat24.y;
                    u_xlat6.y = u_xlat10.x * u_xlat24.x + (-u_xlat19);
                    u_xlat10.xy = u_xlat6.xy / vec2(u_xlat28);
                    u_xlat10.xy = u_xlatb3.x ? u_xlat10.xy : vec2(0.0, 0.0);
                    u_xlat10.x = dot(u_xlat10.xy, u_xlat10.xy);
                    u_xlat10.x = sqrt(u_xlat10.x);
                    u_xlat6.x = min(u_xlat10.x, 1.0);
                } else {
                    u_xlatb10 = int(u_xlatu1)==2;
                    if(u_xlatb10){
                        u_xlat10.xy = (-u_xlat2.xy) + u_xlat2.zw;
                        u_xlat24.xy = (-u_xlat2.yx) + u_xlat0.xw;
                        u_xlat28 = u_xlat10.y * u_xlat24.y;
                        u_xlat28 = u_xlat10.x * u_xlat24.x + (-u_xlat28);
                        u_xlatb3.x = 9.99999968e-21<abs(u_xlat28);
                        u_xlat7.xy = (-u_xlat2.yx) + vs_TEXCOORD0.yx;
                        u_xlat31 = u_xlat24.y * u_xlat7.x;
                        u_xlat8.y = u_xlat7.y * u_xlat24.x + (-u_xlat31);
                        u_xlat19 = u_xlat10.y * u_xlat7.y;
                        u_xlat8.x = u_xlat10.x * u_xlat7.x + (-u_xlat19);
                        u_xlat10.xy = u_xlat8.xy / vec2(u_xlat28);
                        u_xlat10.xy = u_xlatb3.x ? u_xlat10.xy : vec2(0.0, 0.0);
                        u_xlat28 = dot(u_xlat10.xy, u_xlat10.xy);
                        u_xlatb28 = 0.0<u_xlat28;
                        u_xlat3 = min(abs(u_xlat10.y), abs(u_xlat10.x));
                        u_xlat31 = max(abs(u_xlat10.y), abs(u_xlat10.x));
                        u_xlat31 = float(1.0) / u_xlat31;
                        u_xlat3 = u_xlat3 * u_xlat31;
                        u_xlat31 = u_xlat3 * u_xlat3;
                        u_xlat24.x = u_xlat31 * 0.0208350997 + -0.0851330012;
                        u_xlat24.x = u_xlat31 * u_xlat24.x + 0.180141002;
                        u_xlat24.x = u_xlat31 * u_xlat24.x + -0.330299497;
                        u_xlat31 = u_xlat31 * u_xlat24.x + 0.999866009;
                        u_xlat24.x = u_xlat3 * u_xlat31;
                        u_xlatb33 = abs(u_xlat10.y)<abs(u_xlat10.x);
                        u_xlat24.x = u_xlat24.x * -2.0 + 1.57079637;
                        u_xlat24.x = u_xlatb33 ? u_xlat24.x : float(0.0);
                        u_xlat3 = u_xlat3 * u_xlat31 + u_xlat24.x;
                        u_xlatb31 = u_xlat10.y<(-u_xlat10.y);
                        u_xlat31 = u_xlatb31 ? -3.14159274 : float(0.0);
                        u_xlat3 = u_xlat3 + u_xlat31;
                        u_xlat31 = min(u_xlat10.y, u_xlat10.x);
                        u_xlat10.x = max(u_xlat10.y, u_xlat10.x);
                        u_xlatb19 = u_xlat31<(-u_xlat31);
                        u_xlatb10 = u_xlat10.x>=(-u_xlat10.x);
                        u_xlatb10 = u_xlatb10 && u_xlatb19;
                        u_xlat10.x = (u_xlatb10) ? (-u_xlat3) : u_xlat3;
                        u_xlat10.x = u_xlat10.x * 0.159154937;
                        u_xlat10.x = fract(u_xlat10.x);
                        u_xlat6.x = u_xlatb28 ? u_xlat10.x : float(0.0);
                    } else {
                        u_xlatb1 = int(u_xlatu1)==3;
                        u_xlat10.xy = (-u_xlat2.xy) + u_xlat2.zw;
                        u_xlat0.xw = (-u_xlat2.yx) + u_xlat0.xw;
                        u_xlat28 = u_xlat0.w * u_xlat10.y;
                        u_xlat28 = u_xlat10.x * u_xlat0.x + (-u_xlat28);
                        u_xlatb20 = 9.99999968e-21<abs(u_xlat28);
                        u_xlat2.xy = (-u_xlat2.yx) + vs_TEXCOORD0.yx;
                        u_xlat27 = u_xlat0.w * u_xlat2.x;
                        u_xlat7.x = u_xlat2.y * u_xlat0.x + (-u_xlat27);
                        u_xlat0.x = u_xlat10.y * u_xlat2.y;
                        u_xlat7.y = u_xlat10.x * u_xlat2.x + (-u_xlat0.x);
                        u_xlat0.xw = u_xlat7.xy / vec2(u_xlat28);
                        u_xlat0.xw = bool(u_xlatb20) ? u_xlat0.xw : vec2(0.0, 0.0);
                        u_xlat27 = abs(u_xlat0.w) + abs(u_xlat0.x);
                        u_xlat27 = min(u_xlat27, 1.0);
                        u_xlat0.x = u_xlat0.x;
                        u_xlat0.x = clamp(u_xlat0.x, 0.0, 1.0);
                        u_xlat6.x = (u_xlatb1) ? u_xlat27 : u_xlat0.x;
                    }
                }
                u_xlat0.x = float(u_xlatu3.y);
                u_xlat0.x = u_xlat0.x + 0.5;
                u_xlat6.y = u_xlat0.x / _DsGlobals.w;
                u_xlat16_5 = textureLod(_DsGradientStrip, u_xlat6.xy, 0.0).wxyz;
                SV_Target0.xyz = u_xlat16_5.yzw;
            } else {
                SV_Target0.xyz = u_xlat16_5.yzw;
            }
        }
        u_xlat0.x = float(1.0);
        for(uint u_xlatu_loop_1 = uint(0u) ; u_xlatu_loop_1<u_xlatu3.w ; u_xlatu_loop_1++)
        {
            u_xlati1 = int(u_xlatu_loop_1) + int(u_xlatu3.z);
            u_xlati10 = u_xlati1 << (1 & int(0x1F));
            u_xlat2 = vec4(uintBitsToFloat(_DsClipBoxes_buf[u_xlati10].value[(0 >> 2) + 0]), uintBitsToFloat(_DsClipBoxes_buf[u_xlati10].value[(0 >> 2) + 1]), uintBitsToFloat(_DsClipBoxes_buf[u_xlati10].value[(0 >> 2) + 2]), uintBitsToFloat(_DsClipBoxes_buf[u_xlati10].value[(0 >> 2) + 3]));
            u_xlati1 = int(bitfieldInsert(1, u_xlati1, 1 & int(0x1F), 31));
            u_xlat1 = vec4(uintBitsToFloat(_DsClipBoxes_buf[u_xlati1].value[(0 >> 2) + 0]), uintBitsToFloat(_DsClipBoxes_buf[u_xlati1].value[(0 >> 2) + 1]), uintBitsToFloat(_DsClipBoxes_buf[u_xlati1].value[(0 >> 2) + 2]), uintBitsToFloat(_DsClipBoxes_buf[u_xlati1].value[(0 >> 2) + 3]));
            u_xlat2.xy = u_xlat2.zw * vec2(0.5, 0.5) + u_xlat2.xy;
            u_xlat2.xy = (-u_xlat2.xy) + vs_TEXCOORD1.xy;
            u_xlat6 = u_xlat1.ywzx + u_xlat1.xzyw;
            u_xlatb7 = lessThan(vec4(0.0, 0.0, 0.0, 0.0), u_xlat6);
            u_xlat6 = u_xlat2.zzww / u_xlat6;
            u_xlat3 = min(u_xlat6.x, 1.0);
            u_xlat3 = (u_xlatb7.x) ? u_xlat3 : 1.0;
            u_xlat12 = min(u_xlat6.y, u_xlat3);
            u_xlat3 = (u_xlatb7.y) ? u_xlat12 : u_xlat3;
            u_xlat12 = min(u_xlat6.z, u_xlat3);
            u_xlat3 = (u_xlatb7.z) ? u_xlat12 : u_xlat3;
            u_xlat12 = min(u_xlat6.w, u_xlat3);
            u_xlat3 = (u_xlatb7.w) ? u_xlat12 : u_xlat3;
            u_xlat1 = u_xlat1 * vec4(u_xlat3);
            u_xlatb3.xy = lessThan(u_xlat2.yxyy, vec4(0.0, 0.0, 0.0, 0.0)).xy;
            u_xlat1.xy = (u_xlatb3.y) ? u_xlat1.xw : u_xlat1.yz;
            u_xlat1.x = (u_xlatb3.x) ? u_xlat1.x : u_xlat1.y;
            u_xlat10.xy = (-u_xlat2.zw) * vec2(0.5, 0.5) + abs(u_xlat2.xy);
            u_xlat10.xy = u_xlat1.xx + u_xlat10.xy;
            u_xlat28 = max(u_xlat10.y, u_xlat10.x);
            u_xlat28 = min(u_xlat28, 0.0);
            u_xlat10.xy = max(u_xlat10.xy, vec2(0.0, 0.0));
            u_xlat10.x = dot(u_xlat10.xy, u_xlat10.xy);
            u_xlat10.x = sqrt(u_xlat10.x);
            u_xlat10.x = u_xlat10.x + u_xlat28;
            u_xlat1.x = (-u_xlat1.x) + u_xlat10.x;
            u_xlatb10 = 0.0>=u_xlat1.x;
            u_xlat10.x = u_xlatb10 ? 1.0 : float(0.0);
            u_xlat1.x = u_xlat1.x / _DsGlobals.x;
            u_xlat1.x = (-u_xlat1.x) + 0.5;
            u_xlat1.x = clamp(u_xlat1.x, 0.0, 1.0);
            u_xlat1.x = (u_xlatb22) ? u_xlat1.x : u_xlat10.x;
            u_xlat0.x = min(u_xlat0.x, u_xlat1.x);
        }
        u_xlat0.x = u_xlat0.x * u_xlat18.x;
        u_xlat0.x = u_xlat9 * u_xlat0.x;
        SV_Target0.w = u_xlat0.x * u_xlat16_5.x;
    } else {
        u_xlat0.x = max(u_xlat4.y, u_xlat4.x);
        u_xlat0.x = min(u_xlat0.x, 0.0);
        u_xlat18.xy = max(u_xlat4.xy, vec2(0.0, 0.0));
        u_xlat18.x = dot(u_xlat18.xy, u_xlat18.xy);
        u_xlat18.x = sqrt(u_xlat18.x);
        u_xlat0.x = u_xlat18.x + u_xlat0.x;
        u_xlatb18.x = 0.0>=u_xlat0.x;
        u_xlat18.x = u_xlatb18.x ? 1.0 : float(0.0);
        u_xlat0.x = u_xlat0.x / _DsGlobals.x;
        u_xlat0.x = (-u_xlat0.x) + 0.5;
        u_xlat0.x = clamp(u_xlat0.x, 0.0, 1.0);
        u_xlat0.x = (u_xlatb22) ? u_xlat0.x : u_xlat18.x;
        u_xlat0.x = u_xlat9 * u_xlat0.x;
        SV_Target0.w = u_xlat0.x * u_xlat16_5.x;
        SV_Target0.xyz = u_xlat16_5.yzw;
    }
    return;
}

#endif
