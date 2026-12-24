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
UNITY_BINDING(0) uniform unity_DOTSInstanceData {
	vec4                unity_DOTSInstanceDataRaw[1024];
};
struct unity_DOTSVisibleInstances_Type {
	uvec4 VisibleData;
};
UNITY_BINDING(1) uniform UnityInstancingDOTS_InstanceVisibility {
	unity_DOTSVisibleInstances_Type                unity_DOTSVisibleInstances[256];
};
UNITY_BINDING(2) uniform unity_DOTSInstancing_IndirectInstanceVisibility {
	vec4                unity_DOTSInstancing_IndirectInstanceVisibilityRaw[1024];
};
UNITY_BINDING(5) uniform UnityDOTSInstancing_BuiltinPropertyMetadata {
	uint                unity_DOTSInstancingF48_Metadataunity_ObjectToWorld;
	uint Xhlslcc_UnusedXunity_DOTSInstancingF48_Metadataunity_WorldToObject;
	uint Xhlslcc_UnusedXunity_DOTSInstancingF16_Metadataunity_SpecCube0_HDR;
	uint Xhlslcc_UnusedXunity_DOTSInstancingF16_Metadataunity_LightmapST;
	uint Xhlslcc_UnusedXunity_DOTSInstancingF16_Metadataunity_LightmapIndex;
	uint Xhlslcc_UnusedXunity_DOTSInstancingF16_Metadataunity_DynamicLightmapST;
	uint Xhlslcc_UnusedXunity_DOTSInstancingF48_Metadataunity_MatrixPreviousM;
	uint Xhlslcc_UnusedXunity_DOTSInstancingF48_Metadataunity_MatrixPreviousMI;
	uint Xhlslcc_UnusedXunity_DOTSInstancingF128_Metadataunity_SHCoefficients;
	uint Xhlslcc_UnusedXunity_DOTSInstancingU8_Metadataunity_EntityId;
	uint Xhlslcc_UnusedXunity_DOTSInstancingU4_Metadataunity_RendererUserValuesPropertyEntry;
};
UNITY_BINDING(3) uniform UnityPerMaterial {
	vec4 Xhlslcc_UnusedX_DsQuad;
	vec4 Xhlslcc_UnusedX_DsCorners;
	vec4 Xhlslcc_UnusedX_DsShade;
	vec4 Xhlslcc_UnusedX_DsPivot;
	uvec4 Xhlslcc_UnusedX_DsPaint;
	vec4                _DsGlobals;
	float Xhlslcc_UnusedX_DsCutoff;
};
UNITY_BINDING(4) uniform UnityDOTSInstancing_MaterialPropertyMetadata {
	uint                unity_DOTSInstancingF16_Metadata_DsQuad;
	uint                unity_DOTSInstancingF16_Metadata_DsCorners;
	uint                unity_DOTSInstancingF16_Metadata_DsShade;
	uint                unity_DOTSInstancingF16_Metadata_DsPivot;
	uint                unity_DOTSInstancingU16_Metadata_DsPaint;
};
 struct _DsExtents_type {
	uint[4] value;
};

layout(std430, binding = 3) readonly buffer _DsExtents {
	_DsExtents_type _DsExtents_buf[];
};
in highp vec4 in_POSITION0;
layout(location = 0) out highp vec2 vs_TEXCOORD0;
layout(location = 1) out highp vec2 vs_TEXCOORD1;
layout(location = 2) flat out highp uint vs_SV_InstanceID0;
vec4 u_xlat0;
int u_xlati0;
uvec3 u_xlatu0;
vec4 u_xlat1;
ivec3 u_xlati1;
vec4 u_xlat2;
bvec2 u_xlatb2;
vec4 u_xlat3;
ivec4 u_xlati4;
vec4 u_xlat5;
vec2 u_xlat6;
ivec3 u_xlati6;
uvec3 u_xlatu6;
vec2 u_xlat7;
int u_xlati7;
uint u_xlatu7;
float u_xlat12;
int u_xlati12;
uint u_xlatu12;
vec2 u_xlat13;
float u_xlat18;
int u_xlati19;
void main()
{
    u_xlati0 = int(32u & unity_DOTSVisibleInstances[0].VisibleData.w);
    if(unity_DOTSVisibleInstances[0].VisibleData.y != uint(0)) {
        u_xlati6.x = int(2147483647u & unity_DOTSVisibleInstances[0].VisibleData.y);
        u_xlatu6.x = uint(u_xlati6.x) + uint(gl_InstanceID);
        u_xlatu12 = u_xlatu6.x >> (2u & uint(0x1F));
        u_xlati6.xz = ivec2(u_xlatu6.xx & uvec2(2u, 1u));
        u_xlat6.xy = (u_xlati6.x != 0) ? unity_DOTSInstancing_IndirectInstanceVisibilityRaw[int(u_xlatu12)].zw : unity_DOTSInstancing_IndirectInstanceVisibilityRaw[int(u_xlatu12)].xy;
        u_xlat6.x = (u_xlati6.z != 0) ? u_xlat6.y : u_xlat6.x;
    } else {
        u_xlati12 = gl_InstanceID;
        u_xlat6.x = uintBitsToFloat(unity_DOTSVisibleInstances[u_xlati12].VisibleData.x);
    }
    u_xlat12 = uintBitsToFloat(uint(floatBitsToUint(u_xlat6.x)) & 16777215u);
    u_xlat0.x = (u_xlati0 != 0) ? u_xlat12 : u_xlat6.x;
    u_xlati6.xyz = ivec3(uvec3(unity_DOTSInstancingF16_Metadata_DsQuad, unity_DOTSInstancingF16_Metadata_DsShade, unity_DOTSInstancingF16_Metadata_DsPivot)) >> (ivec3(31, 31, 31) & int(0x1F));
    u_xlati1.xyz = ivec3(uvec3(unity_DOTSInstancingF16_Metadata_DsQuad, unity_DOTSInstancingF16_Metadata_DsShade, unity_DOTSInstancingF16_Metadata_DsPivot) & uvec3(2147483647u, 2147483647u, 2147483647u));
    u_xlati19 = floatBitsToInt(u_xlat0.x) << (4 & int(0x1F));
    u_xlati6.xyz = ivec3(uvec3(u_xlati6.xyz) & uvec3(u_xlati19));
    u_xlatu6.xyz = uvec3(u_xlati6.xyz) + uvec3(u_xlati1.xyz);
    u_xlatu6.xyz = u_xlatu6.xyz >> (uvec3(4u, 4u, 4u) & uint(0x1F));
    u_xlat1.x = _DsGlobals.x + unity_DOTSInstanceDataRaw[int(u_xlatu6.y)].y;
    u_xlat2.xy = (-u_xlat1.xx) + unity_DOTSInstanceDataRaw[int(u_xlatu6.x)].xy;
    u_xlat7.xy = unity_DOTSInstanceDataRaw[int(u_xlatu6.x)].zw + unity_DOTSInstanceDataRaw[int(u_xlatu6.x)].xy;
    u_xlat2.zw = u_xlat1.xx + u_xlat7.xy;
    u_xlatu6.x = uint(unity_DOTSInstanceDataRaw[int(u_xlatu6.y)].w);
    u_xlatu7 = u_xlatu6.x >> (4u & uint(0x1F));
    u_xlati7 = int(u_xlatu7) + int(0xFFFFFFFFu);
    u_xlat3 = vec4(uintBitsToFloat(_DsExtents_buf[u_xlati7].value[(0 >> 2) + 0]), uintBitsToFloat(_DsExtents_buf[u_xlati7].value[(0 >> 2) + 1]), uintBitsToFloat(_DsExtents_buf[u_xlati7].value[(0 >> 2) + 2]), uintBitsToFloat(_DsExtents_buf[u_xlati7].value[(0 >> 2) + 3]));
    u_xlati4 = ivec4(u_xlatu6.xxxx & uvec4(1u, 2u, 4u, 8u));
    u_xlat7.xy = (-u_xlat1.xx) + u_xlat3.xy;
    u_xlat5.x = (u_xlati4.x != 0) ? u_xlat7.x : u_xlat3.x;
    u_xlat5.y = (u_xlati4.y != 0) ? u_xlat7.y : u_xlat3.y;
    u_xlat1.xy = u_xlat1.xx + u_xlat3.zw;
    u_xlat5.z = (u_xlati4.z != 0) ? u_xlat1.x : u_xlat3.z;
    u_xlat5.w = (u_xlati4.w != 0) ? u_xlat1.y : u_xlat3.w;
    u_xlat1 = (u_xlatu6.x != uint(0)) ? u_xlat5 : u_xlat2;
    u_xlatb2.xy = lessThan(vec4(0.5, 0.5, 0.0, 0.0), in_POSITION0.xyxx).xy;
    {
        vec4 hlslcc_movcTemp = u_xlat1;
        hlslcc_movcTemp.x = (u_xlatb2.x) ? u_xlat1.z : u_xlat1.x;
        hlslcc_movcTemp.y = (u_xlatb2.y) ? u_xlat1.w : u_xlat1.y;
        u_xlat1 = hlslcc_movcTemp;
    }
    u_xlat2.x = sin(unity_DOTSInstanceDataRaw[int(u_xlatu6.y)].z);
    u_xlat3.x = cos(unity_DOTSInstanceDataRaw[int(u_xlatu6.y)].z);
    u_xlat6.xy = u_xlat1.yx + (-unity_DOTSInstanceDataRaw[int(u_xlatu6.z)].yx);
    u_xlat13.xy = u_xlat2.xx * u_xlat6.xy;
    u_xlat2.x = u_xlat6.y * u_xlat3.x + (-u_xlat13.x);
    u_xlat2.y = u_xlat6.x * u_xlat3.x + u_xlat13.y;
    u_xlat2.xy = u_xlat2.xy + unity_DOTSInstanceDataRaw[int(u_xlatu6.z)].xy;
    u_xlati6.x = int(unity_DOTSInstancingF48_Metadataunity_ObjectToWorld) >> (31 & int(0x1F));
    u_xlati12 = int(unity_DOTSInstancingF48_Metadataunity_ObjectToWorld & 2147483647u);
    u_xlati0 = floatBitsToInt(u_xlat0.x) * 48;
    u_xlati0 = int(uint(u_xlati6.x) & uint(u_xlati0));
    u_xlatu0.x = uint(u_xlati0) + uint(u_xlati12);
    u_xlatu6.x = u_xlatu0.x >> (4u & uint(0x1F));
    u_xlatu0.xz = u_xlatu0.xx + uvec2(16u, 32u);
    u_xlatu0.xz = u_xlatu0.xz >> (uvec2(4u, 4u) & uint(0x1F));
    u_xlat3.xy = unity_DOTSInstanceDataRaw[int(u_xlatu6.x)].xw;
    u_xlat3.z = unity_DOTSInstanceDataRaw[int(u_xlatu0.z)].y;
    u_xlat2.z = 1.0;
    u_xlat18 = dot(u_xlat3.xyz, u_xlat2.xyz);
    u_xlat3.x = unity_DOTSInstanceDataRaw[int(u_xlatu6.x)].y;
    u_xlat3.y = unity_DOTSInstanceDataRaw[int(u_xlatu0.x)].x;
    u_xlat3.z = unity_DOTSInstanceDataRaw[int(u_xlatu0.z)].z;
    u_xlat13.x = dot(u_xlat3.xyz, u_xlat2.xyz);
    u_xlat3.x = unity_DOTSInstanceDataRaw[int(u_xlatu6.x)].z;
    u_xlat3.y = unity_DOTSInstanceDataRaw[int(u_xlatu0.x)].y;
    u_xlat3.z = unity_DOTSInstanceDataRaw[int(u_xlatu0.z)].w;
    u_xlat0.x = dot(u_xlat3.xyz, u_xlat2.xyz);
    u_xlat3 = u_xlat13.xxxx * hlslcc_mtx4x4unity_MatrixVP[1];
    u_xlat3 = hlslcc_mtx4x4unity_MatrixVP[0] * vec4(u_xlat18) + u_xlat3;
    u_xlat0 = hlslcc_mtx4x4unity_MatrixVP[2] * u_xlat0.xxxx + u_xlat3;
    gl_Position = u_xlat0 + hlslcc_mtx4x4unity_MatrixVP[3];
    vs_TEXCOORD1.xy = u_xlat2.xy;
    vs_TEXCOORD0.xy = u_xlat1.xy;
    vs_SV_InstanceID0 =  uint(gl_InstanceID);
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
UNITY_BINDING(0) uniform unity_DOTSInstanceData {
	vec4                unity_DOTSInstanceDataRaw[1024];
};
struct unity_DOTSVisibleInstances_Type {
	uvec4 VisibleData;
};
UNITY_BINDING(1) uniform UnityInstancingDOTS_InstanceVisibility {
	unity_DOTSVisibleInstances_Type                unity_DOTSVisibleInstances[256];
};
UNITY_BINDING(2) uniform unity_DOTSInstancing_IndirectInstanceVisibility {
	vec4                unity_DOTSInstancing_IndirectInstanceVisibilityRaw[1024];
};
UNITY_BINDING(3) uniform UnityPerMaterial {
	vec4 Xhlslcc_UnusedX_DsQuad;
	vec4 Xhlslcc_UnusedX_DsCorners;
	vec4 Xhlslcc_UnusedX_DsShade;
	vec4 Xhlslcc_UnusedX_DsPivot;
	uvec4 Xhlslcc_UnusedX_DsPaint;
	vec4                _DsGlobals;
	float Xhlslcc_UnusedX_DsCutoff;
};
UNITY_BINDING(4) uniform UnityDOTSInstancing_MaterialPropertyMetadata {
	uint                unity_DOTSInstancingF16_Metadata_DsQuad;
	uint                unity_DOTSInstancingF16_Metadata_DsCorners;
	uint                unity_DOTSInstancingF16_Metadata_DsShade;
	uint                unity_DOTSInstancingF16_Metadata_DsPivot;
	uint                unity_DOTSInstancingU16_Metadata_DsPaint;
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
layout(location = 0) in highp  vec2 vs_TEXCOORD0;
layout(location = 1) in highp  vec2 vs_TEXCOORD1;
layout(location = 2) flat in highp  uint vs_SV_InstanceID0;
layout(location = 0) out highp vec4 SV_Target0;
float u_xlat0;
int u_xlati0;
uint u_xlatu0;
vec2 u_xlat1;
mediump vec4 u_xlat16_1;
ivec2 u_xlati1;
bvec2 u_xlatb1;
vec4 u_xlat2;
int u_xlati2;
bvec4 u_xlatb2;
vec4 u_xlat3;
bvec4 u_xlatb3;
vec4 u_xlat4;
vec4 u_xlat5;
bool u_xlatb5;
vec2 u_xlat6;
bvec4 u_xlatb6;
vec2 u_xlat7;
ivec3 u_xlati7;
uvec3 u_xlatu7;
bool u_xlatb7;
vec2 u_xlat8;
uint u_xlatu8;
bvec2 u_xlatb8;
vec3 u_xlat9;
uint u_xlatu9;
bvec2 u_xlatb9;
float u_xlat11;
float u_xlat12;
bool u_xlatb12;
float u_xlat14;
int u_xlati14;
uint u_xlatu14;
bool u_xlatb14;
vec2 u_xlat15;
int u_xlati15;
uint u_xlatu15;
bvec2 u_xlatb15;
vec2 u_xlat16;
bool u_xlatb16;
float u_xlat17;
vec2 u_xlat18;
bool u_xlatb18;
vec2 u_xlat19;
bool u_xlatb19;
int u_xlati21;
float u_xlat22;
int u_xlati22;
bool u_xlatb22;
float u_xlat23;
bool u_xlatb23;
bool u_xlatb24;
float u_xlat25;
bool u_xlatb25;
void main()
{
    u_xlati0 = int(32u & unity_DOTSVisibleInstances[0].VisibleData.w);
    if(unity_DOTSVisibleInstances[0].VisibleData.y != uint(0)) {
        u_xlati7.x = int(2147483647u & unity_DOTSVisibleInstances[0].VisibleData.y);
        u_xlatu7.x = uint(u_xlati7.x) + vs_SV_InstanceID0;
        u_xlatu14 = u_xlatu7.x >> (2u & uint(0x1F));
        u_xlati7.xz = ivec2(u_xlatu7.xx & uvec2(2u, 1u));
        u_xlat7.xy = (u_xlati7.x != 0) ? unity_DOTSInstancing_IndirectInstanceVisibilityRaw[int(u_xlatu14)].zw : unity_DOTSInstancing_IndirectInstanceVisibilityRaw[int(u_xlatu14)].xy;
        u_xlat7.x = (u_xlati7.z != 0) ? u_xlat7.y : u_xlat7.x;
    } else {
        u_xlatu14 = vs_SV_InstanceID0;
        u_xlat7.x = uintBitsToFloat(unity_DOTSVisibleInstances[int(u_xlatu14)].VisibleData.x);
    }
    u_xlat14 = uintBitsToFloat(uint(floatBitsToUint(u_xlat7.x)) & 16777215u);
    u_xlat0 = (u_xlati0 != 0) ? u_xlat14 : u_xlat7.x;
    u_xlati7.xy = ivec2(uvec2(unity_DOTSInstancingF16_Metadata_DsQuad, unity_DOTSInstancingF16_Metadata_DsCorners)) >> (ivec2(31, 31) & int(0x1F));
    u_xlati1.xy = ivec2(uvec2(unity_DOTSInstancingF16_Metadata_DsQuad, unity_DOTSInstancingF16_Metadata_DsCorners) & uvec2(2147483647u, 2147483647u));
    u_xlati0 = floatBitsToInt(u_xlat0) << (4 & int(0x1F));
    u_xlati7.xy = ivec2(uvec2(u_xlati7.xy) & uvec2(u_xlati0));
    u_xlatu7.xy = uvec2(u_xlati7.xy) + uvec2(u_xlati1.xy);
    u_xlati21 = int(unity_DOTSInstancingU16_Metadata_DsPaint) >> (31 & int(0x1F));
    u_xlati1.x = int(unity_DOTSInstancingU16_Metadata_DsPaint & 2147483647u);
    u_xlati21 = int(uint(u_xlati21) & uint(u_xlati0));
    u_xlatu7.z = uint(u_xlati21) + uint(u_xlati1.x);
    u_xlatu7.xyz = u_xlatu7.xyz >> (uvec3(4u, 4u, 4u) & uint(0x1F));
    u_xlatb1.xy = equal(ivec4(0, 0, 0, 0), floatBitsToInt(unity_DOTSInstanceDataRaw[int(u_xlatu7.z)].xwxx)).xy;
    u_xlatb1.x = u_xlatb1.y && u_xlatb1.x;
    u_xlatb2 = equal(vec4(0.0, 0.0, 0.0, 0.0), unity_DOTSInstanceDataRaw[int(u_xlatu7.y)]);
    u_xlatb8.x = u_xlatb2.z && u_xlatb2.x;
    u_xlatb8.y = u_xlatb2.w && u_xlatb2.y;
    u_xlatb8.x = u_xlatb8.y && u_xlatb8.x;
    u_xlatb1.x = u_xlatb8.x && u_xlatb1.x;
    if(u_xlatb1.x){
        u_xlat8.xy = unity_DOTSInstanceDataRaw[int(u_xlatu7.x)].zw * vec2(0.5, 0.5) + unity_DOTSInstanceDataRaw[int(u_xlatu7.x)].xy;
        u_xlat8.xy = (-u_xlat8.xy) + vs_TEXCOORD0.xy;
        u_xlat8.xy = (-unity_DOTSInstanceDataRaw[int(u_xlatu7.x)].zw) * vec2(0.5, 0.5) + abs(u_xlat8.xy);
        u_xlat22 = max(u_xlat8.y, u_xlat8.x);
        u_xlat22 = min(u_xlat22, 0.0);
        u_xlat8.xy = max(u_xlat8.xy, vec2(0.0, 0.0));
        u_xlat8.x = dot(u_xlat8.xy, u_xlat8.xy);
        u_xlat8.x = sqrt(u_xlat8.x);
        u_xlat8.x = u_xlat8.x + u_xlat22;
        u_xlatb15.x = 0.0>=u_xlat8.x;
        u_xlat15.x = u_xlatb15.x ? 1.0 : float(0.0);
        u_xlatb22 = 0.0<_DsGlobals.x;
        u_xlat8.x = u_xlat8.x / _DsGlobals.x;
        u_xlat8.x = (-u_xlat8.x) + 0.5;
        u_xlat8.x = clamp(u_xlat8.x, 0.0, 1.0);
        u_xlat8.x = (u_xlatb22) ? u_xlat8.x : u_xlat15.x;
        u_xlati15 = int(unity_DOTSInstancingF16_Metadata_DsShade) >> (31 & int(0x1F));
        u_xlati22 = int(unity_DOTSInstancingF16_Metadata_DsShade & 2147483647u);
        u_xlati15 = int(uint(u_xlati0) & uint(u_xlati15));
        u_xlatu15 = uint(u_xlati15) + uint(u_xlati22);
        u_xlatu15 = u_xlatu15 >> (4u & uint(0x1F));
        u_xlat8.x = u_xlat8.x * unity_DOTSInstanceDataRaw[int(u_xlatu15)].x;
        u_xlatu15 = uint(_DsGlobals.y);
        u_xlati15 = int(u_xlatu15) + floatBitsToInt(unity_DOTSInstanceDataRaw[int(u_xlatu7.z)].y);
        u_xlat2 = vec4(uintBitsToFloat(_DsPaints_buf[u_xlati15].value[(0 >> 2) + 0]), uintBitsToFloat(_DsPaints_buf[u_xlati15].value[(0 >> 2) + 1]), uintBitsToFloat(_DsPaints_buf[u_xlati15].value[(0 >> 2) + 2]), uintBitsToFloat(_DsPaints_buf[u_xlati15].value[(0 >> 2) + 3]));
        SV_Target0.w = u_xlat8.x * u_xlat2.w;
        SV_Target0.xyz = u_xlat2.xyz;
    }
    if(!u_xlatb1.x){
        u_xlat1.xy = unity_DOTSInstanceDataRaw[int(u_xlatu7.x)].zw * vec2(0.5, 0.5) + unity_DOTSInstanceDataRaw[int(u_xlatu7.x)].xy;
        u_xlat1.xy = (-u_xlat1.xy) + vs_TEXCOORD0.xy;
        u_xlat2 = unity_DOTSInstanceDataRaw[int(u_xlatu7.y)].ywzx + unity_DOTSInstanceDataRaw[int(u_xlatu7.y)].xzyw;
        u_xlatb3 = lessThan(vec4(0.0, 0.0, 0.0, 0.0), u_xlat2);
        u_xlat2 = unity_DOTSInstanceDataRaw[int(u_xlatu7.x)].zzww / u_xlat2;
        u_xlat15.x = min(u_xlat2.x, 1.0);
        u_xlat15.x = (u_xlatb3.x) ? u_xlat15.x : 1.0;
        u_xlat22 = min(u_xlat2.y, u_xlat15.x);
        u_xlat15.x = (u_xlatb3.y) ? u_xlat22 : u_xlat15.x;
        u_xlat22 = min(u_xlat2.z, u_xlat15.x);
        u_xlat15.x = (u_xlatb3.z) ? u_xlat22 : u_xlat15.x;
        u_xlat22 = min(u_xlat2.w, u_xlat15.x);
        u_xlat15.x = (u_xlatb3.w) ? u_xlat22 : u_xlat15.x;
        u_xlat2 = u_xlat15.xxxx * unity_DOTSInstanceDataRaw[int(u_xlatu7.y)];
        u_xlatb15.xy = lessThan(u_xlat1.yxyx, vec4(0.0, 0.0, 0.0, 0.0)).xy;
        u_xlat2.xy = (u_xlatb15.y) ? u_xlat2.xw : u_xlat2.yz;
        u_xlat14 = (u_xlatb15.x) ? u_xlat2.x : u_xlat2.y;
        u_xlat1.xy = (-unity_DOTSInstanceDataRaw[int(u_xlatu7.x)].zw) * vec2(0.5, 0.5) + abs(u_xlat1.xy);
        u_xlat1.xy = vec2(u_xlat14) + u_xlat1.xy;
        u_xlat15.x = max(u_xlat1.y, u_xlat1.x);
        u_xlat15.x = min(u_xlat15.x, 0.0);
        u_xlat1.xy = max(u_xlat1.xy, vec2(0.0, 0.0));
        u_xlat1.x = dot(u_xlat1.xy, u_xlat1.xy);
        u_xlat1.x = sqrt(u_xlat1.x);
        u_xlat1.x = u_xlat1.x + u_xlat15.x;
        u_xlat14 = (-u_xlat14) + u_xlat1.x;
        u_xlatb1.x = 2==floatBitsToInt(unity_DOTSInstanceDataRaw[int(u_xlatu7.z)].x);
        if(u_xlatb1.x){
            u_xlati1.x = floatBitsToInt(unity_DOTSInstanceDataRaw[int(u_xlatu7.z)].y) << (1 & int(0x1F));
            u_xlat16_1 = vec4(uintBitsToFloat(_DsStrokes_buf[u_xlati1.x].value[(0 >> 2) + 3]), uintBitsToFloat(_DsStrokes_buf[u_xlati1.x].value[(0 >> 2) + 0]), uintBitsToFloat(_DsStrokes_buf[u_xlati1.x].value[(0 >> 2) + 1]), uintBitsToFloat(_DsStrokes_buf[u_xlati1.x].value[(0 >> 2) + 2]));
            u_xlati2 = int(bitfieldInsert(1, floatBitsToInt(unity_DOTSInstanceDataRaw[int(u_xlatu7.z)].y), 1 & int(0x1F), 31));
            u_xlat2.xy = vec2(uintBitsToFloat(_DsStrokes_buf[u_xlati2].value[(0 >> 2) + 0]), uintBitsToFloat(_DsStrokes_buf[u_xlati2].value[(0 >> 2) + 1]));
            u_xlatb9.xy = lessThan(u_xlat2.yyyy, vec4(0.5, 1.5, 0.0, 0.0)).xy;
            u_xlat3.xy = u_xlat2.xx * vec2(-0.5, 0.5);
            u_xlat16.x = (u_xlatb9.y) ? 0.0 : u_xlat3.y;
            u_xlat9.x = (u_xlatb9.x) ? u_xlat3.x : u_xlat16.x;
            u_xlat16.x = (-u_xlat2.x) * 0.5 + u_xlat9.x;
            u_xlat2.x = u_xlat2.x * 0.5 + u_xlat9.x;
            u_xlat2.x = u_xlat14 + (-u_xlat2.x);
            u_xlatb9.x = 0.0>=u_xlat2.x;
            u_xlat9.x = u_xlatb9.x ? 1.0 : float(0.0);
            u_xlatb23 = 0.0<_DsGlobals.x;
            u_xlat2.x = u_xlat2.x / _DsGlobals.x;
            u_xlat2.x = (-u_xlat2.x) + 0.5;
            u_xlat2.x = clamp(u_xlat2.x, 0.0, 1.0);
            u_xlat2.x = (u_xlatb23) ? u_xlat2.x : u_xlat9.x;
            u_xlat9.x = u_xlat14 + (-u_xlat16.x);
            u_xlatb16 = 0.0>=u_xlat9.x;
            u_xlat16.x = u_xlatb16 ? 1.0 : float(0.0);
            u_xlat9.x = u_xlat9.x / _DsGlobals.x;
            u_xlat9.x = (-u_xlat9.x) + 0.5;
            u_xlat9.x = clamp(u_xlat9.x, 0.0, 1.0);
            u_xlat9.x = (u_xlatb23) ? u_xlat9.x : u_xlat16.x;
            u_xlat2.x = (-u_xlat9.x) + u_xlat2.x;
            u_xlat2.x = max(u_xlat2.x, 0.0);
            SV_Target0.xyz = u_xlat16_1.yzw;
        } else {
            u_xlatb9.x = 0.0>=u_xlat14;
            u_xlat9.x = u_xlatb9.x ? 1.0 : float(0.0);
            u_xlatb16 = 0.0<_DsGlobals.x;
            u_xlat14 = u_xlat14 / _DsGlobals.x;
            u_xlat14 = (-u_xlat14) + 0.5;
            u_xlat14 = clamp(u_xlat14, 0.0, 1.0);
            u_xlat2.x = (u_xlatb16) ? u_xlat14 : u_xlat9.x;
            u_xlatb14 = 1==floatBitsToInt(unity_DOTSInstanceDataRaw[int(u_xlatu7.z)].x);
            if(u_xlatb14){
                u_xlatu14 = uint(_DsGlobals.z);
                u_xlati14 = floatBitsToInt(unity_DOTSInstanceDataRaw[int(u_xlatu7.z)].y) * 12 + int(u_xlatu14);
                u_xlat3 = vec4(uintBitsToFloat(_DsPaints_buf[u_xlati14].value[(0 >> 2) + 0]), uintBitsToFloat(_DsPaints_buf[u_xlati14].value[(0 >> 2) + 1]), uintBitsToFloat(_DsPaints_buf[u_xlati14].value[(0 >> 2) + 2]), uintBitsToFloat(_DsPaints_buf[u_xlati14].value[(0 >> 2) + 3]));
                u_xlati14 = u_xlati14 + 1;
                u_xlat9.xyz = vec3(uintBitsToFloat(_DsPaints_buf[u_xlati14].value[(0 >> 2) + 0]), uintBitsToFloat(_DsPaints_buf[u_xlati14].value[(0 >> 2) + 1]), uintBitsToFloat(_DsPaints_buf[u_xlati14].value[(0 >> 2) + 2]));
                u_xlat3 = u_xlat3 * unity_DOTSInstanceDataRaw[int(u_xlatu7.x)].zwzw + unity_DOTSInstanceDataRaw[int(u_xlatu7.x)].xyxy;
                u_xlat7.xy = u_xlat9.yx * unity_DOTSInstanceDataRaw[int(u_xlatu7.x)].wz + unity_DOTSInstanceDataRaw[int(u_xlatu7.x)].yx;
                u_xlatu9 = uint(u_xlat9.z);
                u_xlatb16 = int(u_xlatu9)==1;
                if(u_xlatb16){
                    u_xlat16.xy = (-u_xlat3.xy) + u_xlat3.zw;
                    u_xlat4.xy = (-u_xlat3.yx) + u_xlat7.xy;
                    u_xlat18.x = u_xlat16.y * u_xlat4.y;
                    u_xlat18.x = u_xlat16.x * u_xlat4.x + (-u_xlat18.x);
                    u_xlatb25 = 9.99999968e-21<abs(u_xlat18.x);
                    u_xlat5.xy = (-u_xlat3.yx) + vs_TEXCOORD0.yx;
                    u_xlat11 = u_xlat4.y * u_xlat5.x;
                    u_xlat4.x = u_xlat5.y * u_xlat4.x + (-u_xlat11);
                    u_xlat23 = u_xlat16.y * u_xlat5.y;
                    u_xlat4.y = u_xlat16.x * u_xlat5.x + (-u_xlat23);
                    u_xlat16.xy = u_xlat4.xy / u_xlat18.xx;
                    u_xlat16.xy = bool(u_xlatb25) ? u_xlat16.xy : vec2(0.0, 0.0);
                    u_xlat16.x = dot(u_xlat16.xy, u_xlat16.xy);
                    u_xlat16.x = sqrt(u_xlat16.x);
                    u_xlat4.x = min(u_xlat16.x, 1.0);
                } else {
                    u_xlatb16 = int(u_xlatu9)==2;
                    if(u_xlatb16){
                        u_xlat16.xy = (-u_xlat3.xy) + u_xlat3.zw;
                        u_xlat18.xy = (-u_xlat3.yx) + u_xlat7.xy;
                        u_xlat5.x = u_xlat16.y * u_xlat18.y;
                        u_xlat5.x = u_xlat16.x * u_xlat18.x + (-u_xlat5.x);
                        u_xlatb12 = 9.99999968e-21<abs(u_xlat5.x);
                        u_xlat19.xy = (-u_xlat3.yx) + vs_TEXCOORD0.yx;
                        u_xlat25 = u_xlat18.y * u_xlat19.x;
                        u_xlat6.y = u_xlat19.y * u_xlat18.x + (-u_xlat25);
                        u_xlat23 = u_xlat16.y * u_xlat19.y;
                        u_xlat6.x = u_xlat16.x * u_xlat19.x + (-u_xlat23);
                        u_xlat16.xy = u_xlat6.xy / u_xlat5.xx;
                        u_xlat16.xy = bool(u_xlatb12) ? u_xlat16.xy : vec2(0.0, 0.0);
                        u_xlat18.x = dot(u_xlat16.xy, u_xlat16.xy);
                        u_xlatb18 = 0.0<u_xlat18.x;
                        u_xlat25 = min(abs(u_xlat16.y), abs(u_xlat16.x));
                        u_xlat5.x = max(abs(u_xlat16.y), abs(u_xlat16.x));
                        u_xlat5.x = float(1.0) / u_xlat5.x;
                        u_xlat25 = u_xlat25 * u_xlat5.x;
                        u_xlat5.x = u_xlat25 * u_xlat25;
                        u_xlat12 = u_xlat5.x * 0.0208350997 + -0.0851330012;
                        u_xlat12 = u_xlat5.x * u_xlat12 + 0.180141002;
                        u_xlat12 = u_xlat5.x * u_xlat12 + -0.330299497;
                        u_xlat5.x = u_xlat5.x * u_xlat12 + 0.999866009;
                        u_xlat12 = u_xlat25 * u_xlat5.x;
                        u_xlatb19 = abs(u_xlat16.y)<abs(u_xlat16.x);
                        u_xlat12 = u_xlat12 * -2.0 + 1.57079637;
                        u_xlat12 = u_xlatb19 ? u_xlat12 : float(0.0);
                        u_xlat25 = u_xlat25 * u_xlat5.x + u_xlat12;
                        u_xlatb5 = u_xlat16.y<(-u_xlat16.y);
                        u_xlat5.x = u_xlatb5 ? -3.14159274 : float(0.0);
                        u_xlat25 = u_xlat25 + u_xlat5.x;
                        u_xlat5.x = min(u_xlat16.y, u_xlat16.x);
                        u_xlat16.x = max(u_xlat16.y, u_xlat16.x);
                        u_xlatb23 = u_xlat5.x<(-u_xlat5.x);
                        u_xlatb16 = u_xlat16.x>=(-u_xlat16.x);
                        u_xlatb16 = u_xlatb16 && u_xlatb23;
                        u_xlat16.x = (u_xlatb16) ? (-u_xlat25) : u_xlat25;
                        u_xlat16.x = u_xlat16.x * 0.159154937;
                        u_xlat16.x = fract(u_xlat16.x);
                        u_xlat4.x = u_xlatb18 ? u_xlat16.x : float(0.0);
                    } else {
                        u_xlatb9.x = int(u_xlatu9)==3;
                        u_xlat16.xy = (-u_xlat3.xy) + u_xlat3.zw;
                        u_xlat7.xy = (-u_xlat3.yx) + u_xlat7.xy;
                        u_xlat17 = u_xlat7.y * u_xlat16.y;
                        u_xlat17 = u_xlat16.x * u_xlat7.x + (-u_xlat17);
                        u_xlatb24 = 9.99999968e-21<abs(u_xlat17);
                        u_xlat3.xy = (-u_xlat3.yx) + vs_TEXCOORD0.yx;
                        u_xlat14 = u_xlat7.y * u_xlat3.x;
                        u_xlat5.x = u_xlat3.y * u_xlat7.x + (-u_xlat14);
                        u_xlat7.x = u_xlat16.y * u_xlat3.y;
                        u_xlat5.y = u_xlat16.x * u_xlat3.x + (-u_xlat7.x);
                        u_xlat7.xy = u_xlat5.xy / vec2(u_xlat17);
                        u_xlat7.xy = bool(u_xlatb24) ? u_xlat7.xy : vec2(0.0, 0.0);
                        u_xlat14 = abs(u_xlat7.y) + abs(u_xlat7.x);
                        u_xlat14 = min(u_xlat14, 1.0);
                        u_xlat7.x = u_xlat7.x;
                        u_xlat7.x = clamp(u_xlat7.x, 0.0, 1.0);
                        u_xlat4.x = (u_xlatb9.x) ? u_xlat14 : u_xlat7.x;
                    }
                }
                u_xlat7.x = float(uint(floatBitsToUint(unity_DOTSInstanceDataRaw[int(u_xlatu7.z)].y)));
                u_xlat7.x = u_xlat7.x + 0.5;
                u_xlat4.y = u_xlat7.x / _DsGlobals.w;
                u_xlat16_1 = textureLod(_DsGradientStrip, u_xlat4.xy, 0.0).wxyz;
                SV_Target0.xyz = u_xlat16_1.yzw;
            } else {
                u_xlatu7.x = uint(_DsGlobals.y);
                u_xlati7.x = int(u_xlatu7.x) + floatBitsToInt(unity_DOTSInstanceDataRaw[int(u_xlatu7.z)].y);
                u_xlat16_1 = vec4(uintBitsToFloat(_DsPaints_buf[u_xlati7.x].value[(0 >> 2) + 3]), uintBitsToFloat(_DsPaints_buf[u_xlati7.x].value[(0 >> 2) + 0]), uintBitsToFloat(_DsPaints_buf[u_xlati7.x].value[(0 >> 2) + 1]), uintBitsToFloat(_DsPaints_buf[u_xlati7.x].value[(0 >> 2) + 2]));
                SV_Target0.xyz = u_xlat16_1.yzw;
            }
        }
        u_xlatb7 = 0.0<_DsGlobals.x;
        u_xlat14 = 1.0;
        for(uint u_xlatu_loop_1 = 0u ; u_xlatu_loop_1<uint(floatBitsToUint(unity_DOTSInstanceDataRaw[int(u_xlatu7.z)].w)) ; u_xlatu_loop_1++)
        {
            u_xlati15 = int(u_xlatu_loop_1) + floatBitsToInt(unity_DOTSInstanceDataRaw[int(u_xlatu7.z)].z);
            u_xlati22 = u_xlati15 << (1 & int(0x1F));
            u_xlat3 = vec4(uintBitsToFloat(_DsClipBoxes_buf[u_xlati22].value[(0 >> 2) + 0]), uintBitsToFloat(_DsClipBoxes_buf[u_xlati22].value[(0 >> 2) + 1]), uintBitsToFloat(_DsClipBoxes_buf[u_xlati22].value[(0 >> 2) + 2]), uintBitsToFloat(_DsClipBoxes_buf[u_xlati22].value[(0 >> 2) + 3]));
            u_xlati15 = int(bitfieldInsert(1, u_xlati15, 1 & int(0x1F), 31));
            u_xlat4 = vec4(uintBitsToFloat(_DsClipBoxes_buf[u_xlati15].value[(0 >> 2) + 0]), uintBitsToFloat(_DsClipBoxes_buf[u_xlati15].value[(0 >> 2) + 1]), uintBitsToFloat(_DsClipBoxes_buf[u_xlati15].value[(0 >> 2) + 2]), uintBitsToFloat(_DsClipBoxes_buf[u_xlati15].value[(0 >> 2) + 3]));
            u_xlat15.xy = u_xlat3.zw * vec2(0.5, 0.5) + u_xlat3.xy;
            u_xlat15.xy = (-u_xlat15.xy) + vs_TEXCOORD1.xy;
            u_xlat5 = u_xlat4.ywzx + u_xlat4.xzyw;
            u_xlatb6 = lessThan(vec4(0.0, 0.0, 0.0, 0.0), u_xlat5);
            u_xlat5 = u_xlat3.zzww / u_xlat5;
            u_xlat9.x = min(u_xlat5.x, 1.0);
            u_xlat9.x = (u_xlatb6.x) ? u_xlat9.x : 1.0;
            u_xlat16.x = min(u_xlat5.y, u_xlat9.x);
            u_xlat9.x = (u_xlatb6.y) ? u_xlat16.x : u_xlat9.x;
            u_xlat16.x = min(u_xlat5.z, u_xlat9.x);
            u_xlat9.x = (u_xlatb6.z) ? u_xlat16.x : u_xlat9.x;
            u_xlat16.x = min(u_xlat5.w, u_xlat9.x);
            u_xlat9.x = (u_xlatb6.w) ? u_xlat16.x : u_xlat9.x;
            u_xlat4 = u_xlat9.xxxx * u_xlat4;
            u_xlatb9.xy = lessThan(u_xlat15.yxyy, vec4(0.0, 0.0, 0.0, 0.0)).xy;
            u_xlat16.xy = (u_xlatb9.y) ? u_xlat4.xw : u_xlat4.yz;
            u_xlat9.x = (u_xlatb9.x) ? u_xlat16.x : u_xlat16.y;
            u_xlat15.xy = (-u_xlat3.zw) * vec2(0.5, 0.5) + abs(u_xlat15.xy);
            u_xlat15.xy = u_xlat9.xx + u_xlat15.xy;
            u_xlat16.x = max(u_xlat15.y, u_xlat15.x);
            u_xlat16.x = min(u_xlat16.x, 0.0);
            u_xlat15.xy = max(u_xlat15.xy, vec2(0.0, 0.0));
            u_xlat15.x = dot(u_xlat15.xy, u_xlat15.xy);
            u_xlat15.x = sqrt(u_xlat15.x);
            u_xlat15.x = u_xlat15.x + u_xlat16.x;
            u_xlat15.x = (-u_xlat9.x) + u_xlat15.x;
            u_xlatb22 = 0.0>=u_xlat15.x;
            u_xlat22 = u_xlatb22 ? 1.0 : float(0.0);
            u_xlat15.x = u_xlat15.x / _DsGlobals.x;
            u_xlat15.x = (-u_xlat15.x) + 0.5;
            u_xlat15.x = clamp(u_xlat15.x, 0.0, 1.0);
            u_xlat15.x = (u_xlatb7) ? u_xlat15.x : u_xlat22;
            u_xlat14 = min(u_xlat14, u_xlat15.x);
        }
        u_xlat7.x = u_xlat14 * u_xlat2.x;
        u_xlati14 = int(unity_DOTSInstancingF16_Metadata_DsShade) >> (31 & int(0x1F));
        u_xlati21 = int(unity_DOTSInstancingF16_Metadata_DsShade & 2147483647u);
        u_xlati0 = int(uint(u_xlati14) & uint(u_xlati0));
        u_xlatu0 = uint(u_xlati0) + uint(u_xlati21);
        u_xlatu0 = u_xlatu0 >> (4u & uint(0x1F));
        u_xlat0 = u_xlat7.x * unity_DOTSInstanceDataRaw[int(u_xlatu0)].x;
        SV_Target0.w = u_xlat0 * u_xlat16_1.x;
    }
    return;
}

#endif
