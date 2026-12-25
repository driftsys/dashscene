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
layout(location = 0) out highp vec2 vs_TEXCOORD0;
highp  vec4 phase0_Output0_1;
layout(location = 1) out highp vec2 vs_TEXCOORD1;
layout(location = 2) flat out highp vec4 vs_TEXCOORD2;
layout(location = 3) flat out highp vec4 vs_TEXCOORD3;
layout(location = 4) flat out highp float vs_TEXCOORD4;
layout(location = 5) flat out highp uvec4 vs_TEXCOORD5;
layout(location = 6) flat out highp vec4 vs_TEXCOORD6;
layout(location = 7) out highp vec4 vs_TEXCOORD7;
vec2 u_xlat0;
ivec2 u_xlati0;
uvec4 u_xlatu0;
bool u_xlatb0;
vec4 u_xlat1;
ivec2 u_xlati1;
vec4 u_xlat2;
vec4 u_xlat3;
vec4 u_xlat4;
ivec4 u_xlati4;
uint u_xlatu5;
bvec2 u_xlatb5;
vec3 u_xlat6;
int u_xlati10;
uvec2 u_xlatu10;
bool u_xlatb10;
ivec2 u_xlati11;
vec2 u_xlat12;
uint u_xlatu15;
int u_xlati16;
uint u_xlatu16;
void main()
{
    {
        uint rem = uint(gl_VertexID) % 6u;
        u_xlatu0.x = rem;
    }
    u_xlatb5.x = int(u_xlatu0.x)==3;
    u_xlatu10.x = u_xlatu0.x + 4294967294u;
    u_xlatu5 = (u_xlatb5.x) ? 0u : u_xlatu10.x;
    u_xlatb10 = u_xlatu0.x<3u;
    u_xlatu0.x = (u_xlatb10) ? u_xlatu0.x : u_xlatu5;
    u_xlatb5.xy = equal(ivec4(u_xlatu0.xxxx), ivec4(1, 2, 0, 0)).xy;
    u_xlati0.x = int((u_xlatu0.x>=2u) ? 0xFFFFFFFFu : uint(0));
    u_xlati0.y = int((uint(u_xlatb5.y) * 0xffffffffu) | (uint(u_xlatb5.x) * 0xffffffffu));
    u_xlati10 = gl_InstanceID + _DsFirstInstance;
    u_xlat1 = vec4(uintBitsToFloat(_DsInstances_buf[u_xlati10].value[(32 >> 2) + 0]), uintBitsToFloat(_DsInstances_buf[u_xlati10].value[(32 >> 2) + 1]), uintBitsToFloat(_DsInstances_buf[u_xlati10].value[(32 >> 2) + 2]), uintBitsToFloat(_DsInstances_buf[u_xlati10].value[(32 >> 2) + 3]));
    u_xlatu15 = uint(u_xlat1.w);
    u_xlatu16 = u_xlatu15 >> (4u & uint(0x1F));
    u_xlati16 = int(u_xlatu16) + int(0xFFFFFFFFu);
    u_xlat2 = vec4(uintBitsToFloat(_DsExtents_buf[u_xlati16].value[(0 >> 2) + 0]), uintBitsToFloat(_DsExtents_buf[u_xlati16].value[(0 >> 2) + 1]), uintBitsToFloat(_DsExtents_buf[u_xlati16].value[(0 >> 2) + 2]), uintBitsToFloat(_DsExtents_buf[u_xlati16].value[(0 >> 2) + 3]));
    u_xlat6.x = u_xlat1.y + _DsGlobals.x;
    u_xlat3.xy = (-u_xlat6.xx) + u_xlat2.xy;
    u_xlati4 = ivec4(uvec4(u_xlatu15) & uvec4(1u, 2u, 4u, 8u));
    {
        vec4 hlslcc_movcTemp = u_xlat3;
        hlslcc_movcTemp.x = (u_xlati4.x != 0) ? u_xlat3.x : u_xlat2.x;
        hlslcc_movcTemp.y = (u_xlati4.y != 0) ? u_xlat3.y : u_xlat2.y;
        u_xlat3 = hlslcc_movcTemp;
    }
    u_xlat2.xy = u_xlat6.xx + u_xlat2.zw;
    u_xlat3.z = (u_xlati4.z != 0) ? u_xlat2.x : u_xlat2.z;
    u_xlat3.w = (u_xlati4.w != 0) ? u_xlat2.y : u_xlat2.w;
    u_xlat2 = vec4(uintBitsToFloat(_DsInstances_buf[u_xlati10].value[(0 >> 2) + 0]), uintBitsToFloat(_DsInstances_buf[u_xlati10].value[(0 >> 2) + 1]), uintBitsToFloat(_DsInstances_buf[u_xlati10].value[(0 >> 2) + 2]), uintBitsToFloat(_DsInstances_buf[u_xlati10].value[(0 >> 2) + 3]));
    u_xlat4.xy = u_xlat2.zw + u_xlat2.xy;
    u_xlat4.zw = u_xlat6.xx + u_xlat4.xy;
    u_xlat4.xy = (-u_xlat6.xx) + u_xlat2.xy;
    vs_TEXCOORD2 = u_xlat2;
    u_xlat2 = (uint(u_xlatu15) != uint(0)) ? u_xlat3 : u_xlat4;
    u_xlat3.x = (u_xlati0.y != 0) ? u_xlat2.z : u_xlat2.x;
    u_xlat3.y = (u_xlati0.x != 0) ? u_xlat2.w : u_xlat2.y;
    u_xlat0.xy = vec2(uintBitsToFloat(_DsInstances_buf[u_xlati10].value[(48 >> 2) + 0]), uintBitsToFloat(_DsInstances_buf[u_xlati10].value[(48 >> 2) + 1]));
    u_xlat6.xz = (-u_xlat0.yx) + u_xlat3.yx;
    u_xlat2.x = sin(u_xlat1.z);
    u_xlat4.x = cos(u_xlat1.z);
    vs_TEXCOORD4 = u_xlat1.x;
    u_xlat1.xz = u_xlat6.xz * u_xlat2.xx;
    u_xlat12.x = u_xlat6.z * u_xlat4.x + (-u_xlat1.x);
    u_xlat12.y = u_xlat6.x * u_xlat4.x + u_xlat1.z;
    u_xlat3.zw = u_xlat0.xy + u_xlat12.xy;
    u_xlat1 = u_xlat3.wwww * hlslcc_mtx4x4unity_ObjectToWorld[1];
    u_xlat1 = hlslcc_mtx4x4unity_ObjectToWorld[0] * u_xlat3.zzzz + u_xlat1;
    phase0_Output0_1 = u_xlat3;
    u_xlat1 = u_xlat1 + hlslcc_mtx4x4unity_ObjectToWorld[3];
    u_xlat2 = u_xlat1.yyyy * hlslcc_mtx4x4unity_MatrixVP[1];
    u_xlat2 = hlslcc_mtx4x4unity_MatrixVP[0] * u_xlat1.xxxx + u_xlat2;
    u_xlat2 = hlslcc_mtx4x4unity_MatrixVP[2] * u_xlat1.zzzz + u_xlat2;
    gl_Position = hlslcc_mtx4x4unity_MatrixVP[3] * u_xlat1.wwww + u_xlat2;
    vs_TEXCOORD3 = vec4(uintBitsToFloat(_DsInstances_buf[u_xlati10].value[(16 >> 2) + 0]), uintBitsToFloat(_DsInstances_buf[u_xlati10].value[(16 >> 2) + 1]), uintBitsToFloat(_DsInstances_buf[u_xlati10].value[(16 >> 2) + 2]), uintBitsToFloat(_DsInstances_buf[u_xlati10].value[(16 >> 2) + 3]));
    u_xlatu0 = uvec4(_DsInstances_buf[u_xlati10].value[(64 >> 2) + 0], _DsInstances_buf[u_xlati10].value[(64 >> 2) + 1], _DsInstances_buf[u_xlati10].value[(64 >> 2) + 2], _DsInstances_buf[u_xlati10].value[(64 >> 2) + 3]);
    vs_TEXCOORD5 = u_xlatu0;
    u_xlatb0 = int(u_xlatu0.x)==1;
    u_xlati1.y = int(1);
    u_xlati11.y = int(0);
    u_xlatu10.xy = uvec2(_DsGlobals.yz);
    u_xlati11.x = int(u_xlatu0.y) + int(u_xlatu10.x);
    u_xlati1.x = int(u_xlatu0.y) * 12 + int(u_xlatu10.y);
    u_xlati0.xy = (bool(u_xlatb0)) ? u_xlati1.xy : u_xlati11.xy;
    vs_TEXCOORD6 = vec4(uintBitsToFloat(_DsPaints_buf[u_xlati0.x].value[(0 >> 2) + 0]), uintBitsToFloat(_DsPaints_buf[u_xlati0.x].value[(0 >> 2) + 1]), uintBitsToFloat(_DsPaints_buf[u_xlati0.x].value[(0 >> 2) + 2]), uintBitsToFloat(_DsPaints_buf[u_xlati0.x].value[(0 >> 2) + 3]));
    u_xlati0.x = u_xlati0.y + u_xlati0.x;
    vs_TEXCOORD7 = vec4(uintBitsToFloat(_DsPaints_buf[u_xlati0.x].value[(0 >> 2) + 0]), uintBitsToFloat(_DsPaints_buf[u_xlati0.x].value[(0 >> 2) + 1]), uintBitsToFloat(_DsPaints_buf[u_xlati0.x].value[(0 >> 2) + 2]), uintBitsToFloat(_DsPaints_buf[u_xlati0.x].value[(0 >> 2) + 3]));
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
layout(location = 0) out highp vec4 SV_Target0;
float u_xlat0;
bvec2 u_xlatb0;
vec2 u_xlat1;
bvec4 u_xlatb1;
vec4 u_xlat2;
bvec2 u_xlatb2;
vec4 u_xlat3;
bvec4 u_xlatb3;
vec4 u_xlat4;
bvec4 u_xlatb5;
vec2 u_xlat6;
bvec2 u_xlatb6;
float u_xlat8;
uint u_xlatu12;
vec2 u_xlat13;
int u_xlati13;
bool u_xlatb13;
bool u_xlatb18;
float u_xlat19;
int u_xlati19;
bool u_xlatb19;
void main()
{
    u_xlatb0.x = int(vs_TEXCOORD5.w)==0;
    u_xlatb1 = equal(vs_TEXCOORD3, vec4(0.0, 0.0, 0.0, 0.0));
    u_xlatb6.x = u_xlatb1.z && u_xlatb1.x;
    u_xlatb6.y = u_xlatb1.w && u_xlatb1.y;
    u_xlatb6.x = u_xlatb6.y && u_xlatb6.x;
    u_xlatb0.x = u_xlatb6.x && u_xlatb0.x;
    u_xlat6.xy = vs_TEXCOORD2.wz * vec2(0.5, 0.5) + vs_TEXCOORD2.yx;
    u_xlat6.xy = (-u_xlat6.xy) + vs_TEXCOORD0.yx;
    u_xlat1.xy = (-vs_TEXCOORD2.zw) * vec2(0.5, 0.5) + abs(u_xlat6.yx);
    u_xlatb18 = 0.0<_DsGlobals.x;
    if(!u_xlatb0.x){
        u_xlat2 = vs_TEXCOORD3.ywzx + vs_TEXCOORD3.xzyw;
        u_xlatb3 = lessThan(vec4(0.0, 0.0, 0.0, 0.0), u_xlat2);
        u_xlat2 = vs_TEXCOORD2.zzww / u_xlat2;
        u_xlat0 = min(u_xlat2.x, 1.0);
        u_xlat0 = (u_xlatb3.x) ? u_xlat0 : 1.0;
        u_xlat13.x = min(u_xlat2.y, u_xlat0);
        u_xlat0 = (u_xlatb3.y) ? u_xlat13.x : u_xlat0;
        u_xlat13.x = min(u_xlat2.z, u_xlat0);
        u_xlat0 = (u_xlatb3.z) ? u_xlat13.x : u_xlat0;
        u_xlat13.x = min(u_xlat2.w, u_xlat0);
        u_xlat0 = (u_xlatb3.w) ? u_xlat13.x : u_xlat0;
        u_xlat2 = vec4(u_xlat0) * vs_TEXCOORD3;
        u_xlatb0.xy = lessThan(u_xlat6.xyxx, vec4(0.0, 0.0, 0.0, 0.0)).xy;
        u_xlat6.xy = (u_xlatb0.y) ? u_xlat2.xw : u_xlat2.yz;
        u_xlat0 = (u_xlatb0.x) ? u_xlat6.x : u_xlat6.y;
        u_xlat6.xy = vec2(u_xlat0) + u_xlat1.xy;
        u_xlat13.x = max(u_xlat6.y, u_xlat6.x);
        u_xlat13.x = min(u_xlat13.x, 0.0);
        u_xlat6.xy = max(u_xlat6.xy, vec2(0.0, 0.0));
        u_xlat6.x = dot(u_xlat6.xy, u_xlat6.xy);
        u_xlat6.x = sqrt(u_xlat6.x);
        u_xlat6.x = u_xlat6.x + u_xlat13.x;
        u_xlat0 = (-u_xlat0) + u_xlat6.x;
        u_xlatb6.x = 0.0>=u_xlat0;
        u_xlat6.x = u_xlatb6.x ? 1.0 : float(0.0);
        u_xlat0 = u_xlat0 / _DsGlobals.x;
        u_xlat0 = (-u_xlat0) + 0.5;
        u_xlat0 = clamp(u_xlat0, 0.0, 1.0);
        u_xlat0 = (u_xlatb18) ? u_xlat0 : u_xlat6.x;
        u_xlat6.x = float(1.0);
        for(uint u_xlatu_loop_1 = uint(0u) ; u_xlatu_loop_1<vs_TEXCOORD5.w ; u_xlatu_loop_1++)
        {
            u_xlati13 = int(u_xlatu_loop_1) + int(vs_TEXCOORD5.z);
            u_xlati19 = u_xlati13 << (1 & int(0x1F));
            u_xlat2 = vec4(uintBitsToFloat(_DsClipBoxes_buf[u_xlati19].value[(0 >> 2) + 0]), uintBitsToFloat(_DsClipBoxes_buf[u_xlati19].value[(0 >> 2) + 1]), uintBitsToFloat(_DsClipBoxes_buf[u_xlati19].value[(0 >> 2) + 2]), uintBitsToFloat(_DsClipBoxes_buf[u_xlati19].value[(0 >> 2) + 3]));
            u_xlati13 = int(bitfieldInsert(1, u_xlati13, 1 & int(0x1F), 31));
            u_xlat3 = vec4(uintBitsToFloat(_DsClipBoxes_buf[u_xlati13].value[(0 >> 2) + 0]), uintBitsToFloat(_DsClipBoxes_buf[u_xlati13].value[(0 >> 2) + 1]), uintBitsToFloat(_DsClipBoxes_buf[u_xlati13].value[(0 >> 2) + 2]), uintBitsToFloat(_DsClipBoxes_buf[u_xlati13].value[(0 >> 2) + 3]));
            u_xlat13.xy = u_xlat2.zw * vec2(0.5, 0.5) + u_xlat2.xy;
            u_xlat13.xy = (-u_xlat13.xy) + vs_TEXCOORD1.xy;
            u_xlat4 = u_xlat3.ywzx + u_xlat3.xzyw;
            u_xlatb5 = lessThan(vec4(0.0, 0.0, 0.0, 0.0), u_xlat4);
            u_xlat4 = u_xlat2.zzww / u_xlat4;
            u_xlat2.x = min(u_xlat4.x, 1.0);
            u_xlat2.x = (u_xlatb5.x) ? u_xlat2.x : 1.0;
            u_xlat8 = min(u_xlat4.y, u_xlat2.x);
            u_xlat2.x = (u_xlatb5.y) ? u_xlat8 : u_xlat2.x;
            u_xlat8 = min(u_xlat4.z, u_xlat2.x);
            u_xlat2.x = (u_xlatb5.z) ? u_xlat8 : u_xlat2.x;
            u_xlat8 = min(u_xlat4.w, u_xlat2.x);
            u_xlat2.x = (u_xlatb5.w) ? u_xlat8 : u_xlat2.x;
            u_xlat3 = u_xlat2.xxxx * u_xlat3;
            u_xlatb2.xy = lessThan(u_xlat13.yxyy, vec4(0.0, 0.0, 0.0, 0.0)).xy;
            u_xlat3.xy = (u_xlatb2.y) ? u_xlat3.xw : u_xlat3.yz;
            u_xlat2.x = (u_xlatb2.x) ? u_xlat3.x : u_xlat3.y;
            u_xlat13.xy = (-u_xlat2.zw) * vec2(0.5, 0.5) + abs(u_xlat13.xy);
            u_xlat13.xy = u_xlat2.xx + u_xlat13.xy;
            u_xlat8 = max(u_xlat13.y, u_xlat13.x);
            u_xlat8 = min(u_xlat8, 0.0);
            u_xlat13.xy = max(u_xlat13.xy, vec2(0.0, 0.0));
            u_xlat13.x = dot(u_xlat13.xy, u_xlat13.xy);
            u_xlat13.x = sqrt(u_xlat13.x);
            u_xlat13.x = u_xlat13.x + u_xlat8;
            u_xlat13.x = (-u_xlat2.x) + u_xlat13.x;
            u_xlatb19 = 0.0>=u_xlat13.x;
            u_xlat19 = u_xlatb19 ? 1.0 : float(0.0);
            u_xlat13.x = u_xlat13.x / _DsGlobals.x;
            u_xlat13.x = (-u_xlat13.x) + 0.5;
            u_xlat13.x = clamp(u_xlat13.x, 0.0, 1.0);
            u_xlat13.x = (u_xlatb18) ? u_xlat13.x : u_xlat19;
            u_xlat6.x = min(u_xlat6.x, u_xlat13.x);
        }
        u_xlat0 = u_xlat6.x * u_xlat0;
        u_xlat0 = u_xlat0 * vs_TEXCOORD4;
        u_xlat2.x = u_xlat0 * vs_TEXCOORD6.w;
    } else {
        u_xlat0 = max(u_xlat1.y, u_xlat1.x);
        u_xlat0 = min(u_xlat0, 0.0);
        u_xlat6.xy = max(u_xlat1.xy, vec2(0.0, 0.0));
        u_xlat6.x = dot(u_xlat6.xy, u_xlat6.xy);
        u_xlat6.x = sqrt(u_xlat6.x);
        u_xlat0 = u_xlat6.x + u_xlat0;
        u_xlatb6.x = 0.0>=u_xlat0;
        u_xlat6.x = u_xlatb6.x ? 1.0 : float(0.0);
        u_xlat0 = u_xlat0 / _DsGlobals.x;
        u_xlat0 = (-u_xlat0) + 0.5;
        u_xlat0 = clamp(u_xlat0, 0.0, 1.0);
        u_xlat0 = (u_xlatb18) ? u_xlat0 : u_xlat6.x;
        u_xlat0 = u_xlat0 * vs_TEXCOORD4;
        u_xlat2.x = u_xlat0 * vs_TEXCOORD6.w;
    }
    u_xlat2.yzw = vs_TEXCOORD6.xyz;
    SV_Target0 = u_xlat2.yzwx;
    return;
}

#endif
