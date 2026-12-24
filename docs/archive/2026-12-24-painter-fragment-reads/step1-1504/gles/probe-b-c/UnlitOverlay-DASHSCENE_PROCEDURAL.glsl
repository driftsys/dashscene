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

layout(std430, binding = 2) readonly buffer _DsExtents {
	_DsExtents_type _DsExtents_buf[];
};
 struct _DsInstances_type {
	uint[20] value;
};

layout(std430, binding = 1) readonly buffer _DsInstances {
	_DsInstances_type _DsInstances_buf[];
};
layout(location = 0) out highp vec2 vs_TEXCOORD0;
highp  vec4 phase0_Output0_1;
layout(location = 2) out highp vec2 vs_TEXCOORD1;
layout(location = 1) flat out highp uint vs_TEXCOORD2;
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
UNITY_LOCATION(0) uniform mediump sampler2D _DsGradientStrip;
 struct _DsInstances_type {
	uint[20] value;
};

layout(std430, binding = 1) readonly buffer _DsInstances {
	_DsInstances_type _DsInstances_buf[];
};
layout(location = 0) in highp  vec2 vs_TEXCOORD0;
layout(location = 1) flat in highp  uint vs_TEXCOORD2;
layout(location = 0) out highp vec4 SV_Target0;
int u_xlati0;
bool u_xlatb0;
vec2 u_xlat1;
mediump vec4 u_xlat16_1;
vec4 u_xlat2;
vec4 u_xlat3;
bvec4 u_xlatb3;
vec3 u_xlat4;
vec4 u_xlat5;
vec4 u_xlat6;
vec4 u_xlat7;
bool u_xlatb7;
vec2 u_xlat8;
bvec4 u_xlatb8;
float u_xlat9;
float u_xlat10;
vec2 u_xlat11;
bool u_xlatb11;
vec2 u_xlat13;
int u_xlati13;
uint u_xlatu13;
bool u_xlatb13;
float u_xlat18;
int u_xlati18;
uvec2 u_xlatu18;
bool u_xlatb18;
vec2 u_xlat19;
bool u_xlatb19;
vec2 u_xlat20;
bool u_xlatb20;
vec2 u_xlat21;
vec2 u_xlat22;
bool u_xlatb22;
float u_xlat28;
bool u_xlatb28;
float u_xlat29;
bool u_xlatb29;
float u_xlat31;
bool u_xlatb31;
void main()
{
    u_xlati0 = int(vs_TEXCOORD2) + _DsFirstInstance;
    u_xlat16_1 = vec4(uintBitsToFloat(_DsInstances_buf[u_xlati0].value[(0 >> 2) + 0]), uintBitsToFloat(_DsInstances_buf[u_xlati0].value[(0 >> 2) + 1]), uintBitsToFloat(_DsInstances_buf[u_xlati0].value[(0 >> 2) + 2]), uintBitsToFloat(_DsInstances_buf[u_xlati0].value[(0 >> 2) + 3]));
    u_xlat2 = vec4(uintBitsToFloat(_DsInstances_buf[u_xlati0].value[(16 >> 2) + 0]), uintBitsToFloat(_DsInstances_buf[u_xlati0].value[(16 >> 2) + 1]), uintBitsToFloat(_DsInstances_buf[u_xlati0].value[(16 >> 2) + 2]), uintBitsToFloat(_DsInstances_buf[u_xlati0].value[(16 >> 2) + 3]));
    u_xlat9 = uintBitsToFloat(_DsInstances_buf[u_xlati0].value[(32 >> 2) + 0]);
    u_xlatu18.xy = uvec2(_DsInstances_buf[u_xlati0].value[(64 >> 2) + 0], _DsInstances_buf[u_xlati0].value[(64 >> 2) + 1]);
    u_xlati0 = int(_DsInstances_buf[u_xlati0].value[(76 >> 2) + 0]);
    u_xlatb3.x = int(u_xlatu18.x)==0;
    u_xlatb0 = u_xlati0==0;
    u_xlatb0 = u_xlatb0 && u_xlatb3.x;
    u_xlatb3 = equal(u_xlat2, vec4(0.0, 0.0, 0.0, 0.0));
    u_xlatb3.x = u_xlatb3.z && u_xlatb3.x;
    u_xlatb3.y = u_xlatb3.w && u_xlatb3.y;
    u_xlatb3.x = u_xlatb3.y && u_xlatb3.x;
    u_xlatb0 = u_xlatb0 && u_xlatb3.x;
    u_xlat3.xy = u_xlat16_1.wz * vec2(0.5, 0.5) + u_xlat16_1.yx;
    u_xlat3.xy = (-u_xlat3.xy) + vs_TEXCOORD0.yx;
    u_xlat21.xy = (-u_xlat16_1.zw) * vec2(0.5, 0.5) + abs(u_xlat3.yx);
    u_xlat4.x = max(u_xlat21.y, u_xlat21.x);
    u_xlat4.x = min(u_xlat4.x, 0.0);
    u_xlat13.xy = max(u_xlat21.xy, vec2(0.0, 0.0));
    u_xlat13.x = dot(u_xlat13.xy, u_xlat13.xy);
    u_xlat13.x = sqrt(u_xlat13.x);
    u_xlat4.x = u_xlat13.x + u_xlat4.x;
    u_xlatb13 = 0.0>=u_xlat4.x;
    u_xlat13.x = u_xlatb13 ? 1.0 : float(0.0);
    u_xlatb22 = 0.0<_DsGlobals.x;
    u_xlat4.x = u_xlat4.x / _DsGlobals.x;
    u_xlat4.x = (-u_xlat4.x) + 0.5;
    u_xlat4.x = clamp(u_xlat4.x, 0.0, 1.0);
    u_xlat4.x = (u_xlatb22) ? u_xlat4.x : u_xlat13.x;
    u_xlat4.x = u_xlat9 * u_xlat4.x;
    u_xlatu13 = uint(_DsGlobals.y);
    u_xlati13 = int(u_xlatu18.y) + int(u_xlatu13);
    u_xlat5 = vec4(uintBitsToFloat(_DsPaints_buf[u_xlati13].value[(0 >> 2) + 0]), uintBitsToFloat(_DsPaints_buf[u_xlati13].value[(0 >> 2) + 1]), uintBitsToFloat(_DsPaints_buf[u_xlati13].value[(0 >> 2) + 2]), uintBitsToFloat(_DsPaints_buf[u_xlati13].value[(0 >> 2) + 3]));
    u_xlat6.w = u_xlat4.x * u_xlat5.w;
    if(!u_xlatb0){
        u_xlat7 = u_xlat2.ywzx + u_xlat2.xzyw;
        u_xlatb8 = lessThan(vec4(0.0, 0.0, 0.0, 0.0), u_xlat7);
        u_xlat7 = u_xlat16_1.zzww / u_xlat7;
        u_xlat4.x = min(u_xlat7.x, 1.0);
        u_xlat4.x = (u_xlatb8.x) ? u_xlat4.x : 1.0;
        u_xlat13.x = min(u_xlat7.y, u_xlat4.x);
        u_xlat4.x = (u_xlatb8.y) ? u_xlat13.x : u_xlat4.x;
        u_xlat13.x = min(u_xlat7.z, u_xlat4.x);
        u_xlat4.x = (u_xlatb8.z) ? u_xlat13.x : u_xlat4.x;
        u_xlat13.x = min(u_xlat7.w, u_xlat4.x);
        u_xlat4.x = (u_xlatb8.w) ? u_xlat13.x : u_xlat4.x;
        u_xlat2 = u_xlat2 * u_xlat4.xxxx;
        u_xlatb3.xy = lessThan(u_xlat3.xyxx, vec4(0.0, 0.0, 0.0, 0.0)).xy;
        u_xlat2.xy = (u_xlatb3.y) ? u_xlat2.xw : u_xlat2.yz;
        u_xlat2.x = (u_xlatb3.x) ? u_xlat2.x : u_xlat2.y;
        u_xlat11.xy = u_xlat2.xx + u_xlat21.xy;
        u_xlat29 = max(u_xlat11.y, u_xlat11.x);
        u_xlat29 = min(u_xlat29, 0.0);
        u_xlat11.xy = max(u_xlat11.xy, vec2(0.0, 0.0));
        u_xlat11.x = dot(u_xlat11.xy, u_xlat11.xy);
        u_xlat11.x = sqrt(u_xlat11.x);
        u_xlat11.x = u_xlat11.x + u_xlat29;
        u_xlat2.x = (-u_xlat2.x) + u_xlat11.x;
        u_xlatb11 = 0.0>=u_xlat2.x;
        u_xlat11.x = u_xlatb11 ? 1.0 : float(0.0);
        u_xlat2.x = u_xlat2.x / _DsGlobals.x;
        u_xlat2.x = (-u_xlat2.x) + 0.5;
        u_xlat2.x = clamp(u_xlat2.x, 0.0, 1.0);
        u_xlat2.y = (u_xlatb22) ? u_xlat2.x : u_xlat11.x;
        u_xlatb18 = int(u_xlatu18.x)==1;
        if(u_xlatb18){
            u_xlatu18.x = uint(_DsGlobals.z);
            u_xlati18 = int(u_xlatu18.y) * 12 + int(u_xlatu18.x);
            u_xlat3 = vec4(uintBitsToFloat(_DsPaints_buf[u_xlati18].value[(0 >> 2) + 0]), uintBitsToFloat(_DsPaints_buf[u_xlati18].value[(0 >> 2) + 1]), uintBitsToFloat(_DsPaints_buf[u_xlati18].value[(0 >> 2) + 2]), uintBitsToFloat(_DsPaints_buf[u_xlati18].value[(0 >> 2) + 3]));
            u_xlati18 = u_xlati18 + 1;
            u_xlat4.xyz = vec3(uintBitsToFloat(_DsPaints_buf[u_xlati18].value[(0 >> 2) + 0]), uintBitsToFloat(_DsPaints_buf[u_xlati18].value[(0 >> 2) + 1]), uintBitsToFloat(_DsPaints_buf[u_xlati18].value[(0 >> 2) + 2]));
            u_xlat3 = u_xlat3 * u_xlat16_1.zwzw + u_xlat16_1.xyxy;
            u_xlat1.xy = u_xlat4.yx * u_xlat16_1.wz + u_xlat16_1.yx;
            u_xlatu18.x = uint(u_xlat4.z);
            u_xlatb19 = int(u_xlatu18.x)==1;
            if(u_xlatb19){
                u_xlat19.xy = (-u_xlat3.xy) + u_xlat3.zw;
                u_xlat20.xy = (-u_xlat3.yx) + u_xlat1.xy;
                u_xlat4.x = u_xlat19.y * u_xlat20.y;
                u_xlat4.x = u_xlat19.x * u_xlat20.x + (-u_xlat4.x);
                u_xlatb13 = 9.99999968e-21<abs(u_xlat4.x);
                u_xlat22.xy = (-u_xlat3.yx) + vs_TEXCOORD0.yx;
                u_xlat29 = u_xlat20.y * u_xlat22.x;
                u_xlat7.x = u_xlat22.y * u_xlat20.x + (-u_xlat29);
                u_xlat28 = u_xlat19.y * u_xlat22.y;
                u_xlat7.y = u_xlat19.x * u_xlat22.x + (-u_xlat28);
                u_xlat19.xy = u_xlat7.xy / u_xlat4.xx;
                u_xlat19.xy = bool(u_xlatb13) ? u_xlat19.xy : vec2(0.0, 0.0);
                u_xlat19.x = dot(u_xlat19.xy, u_xlat19.xy);
                u_xlat19.x = sqrt(u_xlat19.x);
                u_xlat4.x = min(u_xlat19.x, 1.0);
            } else {
                u_xlatb19 = int(u_xlatu18.x)==2;
                if(u_xlatb19){
                    u_xlat19.xy = (-u_xlat3.xy) + u_xlat3.zw;
                    u_xlat20.xy = (-u_xlat3.yx) + u_xlat1.xy;
                    u_xlat22.x = u_xlat19.y * u_xlat20.y;
                    u_xlat22.x = u_xlat19.x * u_xlat20.x + (-u_xlat22.x);
                    u_xlatb31 = 9.99999968e-21<abs(u_xlat22.x);
                    u_xlat7.xy = (-u_xlat3.yx) + vs_TEXCOORD0.yx;
                    u_xlat29 = u_xlat20.y * u_xlat7.x;
                    u_xlat8.y = u_xlat7.y * u_xlat20.x + (-u_xlat29);
                    u_xlat28 = u_xlat19.y * u_xlat7.y;
                    u_xlat8.x = u_xlat19.x * u_xlat7.x + (-u_xlat28);
                    u_xlat19.xy = u_xlat8.xy / u_xlat22.xx;
                    u_xlat19.xy = bool(u_xlatb31) ? u_xlat19.xy : vec2(0.0, 0.0);
                    u_xlat20.x = dot(u_xlat19.xy, u_xlat19.xy);
                    u_xlatb20 = 0.0<u_xlat20.x;
                    u_xlat29 = min(abs(u_xlat19.y), abs(u_xlat19.x));
                    u_xlat22.x = max(abs(u_xlat19.y), abs(u_xlat19.x));
                    u_xlat22.x = float(1.0) / u_xlat22.x;
                    u_xlat29 = u_xlat29 * u_xlat22.x;
                    u_xlat22.x = u_xlat29 * u_xlat29;
                    u_xlat31 = u_xlat22.x * 0.0208350997 + -0.0851330012;
                    u_xlat31 = u_xlat22.x * u_xlat31 + 0.180141002;
                    u_xlat31 = u_xlat22.x * u_xlat31 + -0.330299497;
                    u_xlat22.x = u_xlat22.x * u_xlat31 + 0.999866009;
                    u_xlat31 = u_xlat29 * u_xlat22.x;
                    u_xlatb7 = abs(u_xlat19.y)<abs(u_xlat19.x);
                    u_xlat31 = u_xlat31 * -2.0 + 1.57079637;
                    u_xlat31 = u_xlatb7 ? u_xlat31 : float(0.0);
                    u_xlat29 = u_xlat29 * u_xlat22.x + u_xlat31;
                    u_xlatb22 = u_xlat19.y<(-u_xlat19.y);
                    u_xlat22.x = u_xlatb22 ? -3.14159274 : float(0.0);
                    u_xlat29 = u_xlat29 + u_xlat22.x;
                    u_xlat22.x = min(u_xlat19.y, u_xlat19.x);
                    u_xlat19.x = max(u_xlat19.y, u_xlat19.x);
                    u_xlatb28 = u_xlat22.x<(-u_xlat22.x);
                    u_xlatb19 = u_xlat19.x>=(-u_xlat19.x);
                    u_xlatb19 = u_xlatb19 && u_xlatb28;
                    u_xlat19.x = (u_xlatb19) ? (-u_xlat29) : u_xlat29;
                    u_xlat19.x = u_xlat19.x * 0.159154937;
                    u_xlat19.x = fract(u_xlat19.x);
                    u_xlat4.x = u_xlatb20 ? u_xlat19.x : float(0.0);
                } else {
                    u_xlatb18 = int(u_xlatu18.x)==3;
                    u_xlat19.xy = (-u_xlat3.xy) + u_xlat3.zw;
                    u_xlat1.xy = (-u_xlat3.yx) + u_xlat1.xy;
                    u_xlat20.x = u_xlat1.y * u_xlat19.y;
                    u_xlat20.x = u_xlat19.x * u_xlat1.x + (-u_xlat20.x);
                    u_xlatb29 = 9.99999968e-21<abs(u_xlat20.x);
                    u_xlat3.xy = (-u_xlat3.yx) + vs_TEXCOORD0.yx;
                    u_xlat10 = u_xlat1.y * u_xlat3.x;
                    u_xlat1.x = u_xlat3.y * u_xlat1.x + (-u_xlat10);
                    u_xlat28 = u_xlat19.y * u_xlat3.y;
                    u_xlat1.y = u_xlat19.x * u_xlat3.x + (-u_xlat28);
                    u_xlat1.xy = u_xlat1.xy / u_xlat20.xx;
                    u_xlat1.xy = bool(u_xlatb29) ? u_xlat1.xy : vec2(0.0, 0.0);
                    u_xlat10 = abs(u_xlat1.y) + abs(u_xlat1.x);
                    u_xlat10 = min(u_xlat10, 1.0);
                    u_xlat1.x = u_xlat1.x;
                    u_xlat1.x = clamp(u_xlat1.x, 0.0, 1.0);
                    u_xlat4.x = (u_xlatb18) ? u_xlat10 : u_xlat1.x;
                }
            }
            u_xlat18 = float(u_xlatu18.y);
            u_xlat18 = u_xlat18 + 0.5;
            u_xlat4.y = u_xlat18 / _DsGlobals.w;
            u_xlat16_1 = textureLod(_DsGradientStrip, u_xlat4.xy, 0.0);
            u_xlat2.x = u_xlat16_1.w;
        } else {
            u_xlat16_1.xyz = u_xlat5.xyz;
            u_xlat2.x = u_xlat5.w;
        }
    }
    u_xlat9 = u_xlat9 * u_xlat2.y;
    u_xlat16_1.w = u_xlat9 * u_xlat2.x;
    u_xlat6.xyz = u_xlat5.xyz;
    SV_Target0 = (bool(u_xlatb0)) ? u_xlat6 : u_xlat16_1;
    return;
}

#endif
