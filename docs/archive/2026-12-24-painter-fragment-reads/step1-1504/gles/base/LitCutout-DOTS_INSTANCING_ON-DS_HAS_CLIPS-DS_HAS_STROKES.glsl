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
UNITY_BINDING(2) uniform UnityInstancingDOTS_InstanceVisibility {
	unity_DOTSVisibleInstances_Type                unity_DOTSVisibleInstances[256];
};
UNITY_BINDING(3) uniform unity_DOTSInstancing_IndirectInstanceVisibility {
	vec4                unity_DOTSInstancing_IndirectInstanceVisibilityRaw[1024];
};
UNITY_BINDING(4) uniform UnityDOTSInstancing_BuiltinPropertyMetadata {
	uint                unity_DOTSInstancingF48_Metadataunity_ObjectToWorld;
	uint Xhlslcc_UnusedXunity_DOTSInstancingF48_Metadataunity_WorldToObject;
	uint Xhlslcc_UnusedXunity_DOTSInstancingF16_Metadataunity_SpecCube0_HDR;
	uint Xhlslcc_UnusedXunity_DOTSInstancingF16_Metadataunity_LightmapST;
	uint Xhlslcc_UnusedXunity_DOTSInstancingF16_Metadataunity_LightmapIndex;
	uint Xhlslcc_UnusedXunity_DOTSInstancingF16_Metadataunity_DynamicLightmapST;
	uint Xhlslcc_UnusedXunity_DOTSInstancingF48_Metadataunity_MatrixPreviousM;
	uint Xhlslcc_UnusedXunity_DOTSInstancingF48_Metadataunity_MatrixPreviousMI;
	uint                unity_DOTSInstancingF128_Metadataunity_SHCoefficients;
	uint Xhlslcc_UnusedXunity_DOTSInstancingU8_Metadataunity_EntityId;
	uint Xhlslcc_UnusedXunity_DOTSInstancingU4_Metadataunity_RendererUserValuesPropertyEntry;
};
UNITY_BINDING(5) uniform UnityPerMaterial {
	vec4 Xhlslcc_UnusedX_DsQuad;
	vec4 Xhlslcc_UnusedX_DsCorners;
	vec4 Xhlslcc_UnusedX_DsShade;
	vec4 Xhlslcc_UnusedX_DsPivot;
	uvec4 Xhlslcc_UnusedX_DsPaint;
	vec4                _DsGlobals;
	float                _DsCutoff;
};
UNITY_BINDING(6) uniform UnityDOTSInstancing_MaterialPropertyMetadata {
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
uniform 	vec4 _MainLightPosition;
uniform 	mediump vec4 _MainLightColor;
UNITY_BINDING(0) uniform unity_DOTSInstanceData {
	vec4                unity_DOTSInstanceDataRaw[1024];
};
UNITY_BINDING(1) uniform unity_DOTSInstanceGlobalValues {
	vec4 Xhlslcc_UnusedXunity_DOTS_ProbesOcclusion;
	vec4 Xhlslcc_UnusedXunity_DOTS_SpecCube0_HDR;
	vec4 Xhlslcc_UnusedXunity_DOTS_SpecCube1_HDR;
	vec4                unity_DOTS_SHAr;
	vec4                unity_DOTS_SHAg;
	vec4                unity_DOTS_SHAb;
	vec4                unity_DOTS_SHBr;
	vec4                unity_DOTS_SHBg;
	vec4                unity_DOTS_SHBb;
	vec4                unity_DOTS_SHC;
};
struct unity_DOTSVisibleInstances_Type {
	uvec4 VisibleData;
};
UNITY_BINDING(2) uniform UnityInstancingDOTS_InstanceVisibility {
	unity_DOTSVisibleInstances_Type                unity_DOTSVisibleInstances[256];
};
UNITY_BINDING(3) uniform unity_DOTSInstancing_IndirectInstanceVisibility {
	vec4                unity_DOTSInstancing_IndirectInstanceVisibilityRaw[1024];
};
UNITY_BINDING(4) uniform UnityDOTSInstancing_BuiltinPropertyMetadata {
	uint                unity_DOTSInstancingF48_Metadataunity_ObjectToWorld;
	uint Xhlslcc_UnusedXunity_DOTSInstancingF48_Metadataunity_WorldToObject;
	uint Xhlslcc_UnusedXunity_DOTSInstancingF16_Metadataunity_SpecCube0_HDR;
	uint Xhlslcc_UnusedXunity_DOTSInstancingF16_Metadataunity_LightmapST;
	uint Xhlslcc_UnusedXunity_DOTSInstancingF16_Metadataunity_LightmapIndex;
	uint Xhlslcc_UnusedXunity_DOTSInstancingF16_Metadataunity_DynamicLightmapST;
	uint Xhlslcc_UnusedXunity_DOTSInstancingF48_Metadataunity_MatrixPreviousM;
	uint Xhlslcc_UnusedXunity_DOTSInstancingF48_Metadataunity_MatrixPreviousMI;
	uint                unity_DOTSInstancingF128_Metadataunity_SHCoefficients;
	uint Xhlslcc_UnusedXunity_DOTSInstancingU8_Metadataunity_EntityId;
	uint Xhlslcc_UnusedXunity_DOTSInstancingU4_Metadataunity_RendererUserValuesPropertyEntry;
};
UNITY_BINDING(5) uniform UnityPerMaterial {
	vec4 Xhlslcc_UnusedX_DsQuad;
	vec4 Xhlslcc_UnusedX_DsCorners;
	vec4 Xhlslcc_UnusedX_DsShade;
	vec4 Xhlslcc_UnusedX_DsPivot;
	uvec4 Xhlslcc_UnusedX_DsPaint;
	vec4                _DsGlobals;
	float                _DsCutoff;
};
UNITY_BINDING(6) uniform UnityDOTSInstancing_MaterialPropertyMetadata {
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
vec4 u_xlat0;
ivec2 u_xlati0;
uvec3 u_xlatu0;
mediump vec4 u_xlat16_1;
ivec2 u_xlati1;
uvec4 u_xlatu1;
vec4 u_xlat2;
mediump vec4 u_xlat16_2;
ivec2 u_xlati2;
uvec2 u_xlatu2;
mediump vec4 u_xlat16_3;
mediump vec4 u_xlat16_4;
mediump vec4 u_xlat16_5;
mediump vec4 u_xlat16_6;
mediump vec4 u_xlat16_7;
mediump vec3 u_xlat16_8;
vec2 u_xlat9;
mediump vec4 u_xlat16_9;
int u_xlati9;
uint u_xlatu9;
bool u_xlatb9;
vec4 u_xlat10;
bvec3 u_xlatb10;
vec4 u_xlat11;
bvec2 u_xlatb11;
vec4 u_xlat12;
bvec4 u_xlatb12;
vec4 u_xlat13;
bool u_xlatb13;
vec2 u_xlat14;
bvec4 u_xlatb14;
float u_xlat17;
int u_xlati17;
uint u_xlatu17;
bvec3 u_xlatb17;
int u_xlati24;
bool u_xlatb24;
float u_xlat25;
bvec2 u_xlatb25;
float u_xlat27;
float u_xlat28;
bool u_xlatb28;
vec2 u_xlat30;
ivec2 u_xlati30;
uvec2 u_xlatu30;
bool u_xlatb30;
int u_xlati32;
vec2 u_xlat40;
int u_xlati40;
bvec2 u_xlatb40;
float u_xlat41;
vec2 u_xlat42;
bool u_xlatb42;
vec2 u_xlat43;
bool u_xlatb43;
float u_xlat45;
int u_xlati45;
uint u_xlatu45;
bool u_xlatb45;
float u_xlat47;
mediump float u_xlat16_48;
float u_xlat54;
int u_xlati54;
bool u_xlatb54;
float u_xlat55;
bool u_xlatb55;
bool u_xlatb56;
float u_xlat57;
bool u_xlatb57;
void main()
{
    u_xlati0.xy = ivec2(uvec2(32u, 16u) & unity_DOTSVisibleInstances[0].VisibleData.ww);
    if(unity_DOTSVisibleInstances[0].VisibleData.y != uint(0)) {
        u_xlati30.x = int(2147483647u & unity_DOTSVisibleInstances[0].VisibleData.y);
        u_xlatu30.x = uint(u_xlati30.x) + vs_SV_InstanceID0;
        u_xlatu45 = u_xlatu30.x >> (2u & uint(0x1F));
        u_xlati1.xy = ivec2(u_xlatu30.xx & uvec2(2u, 1u));
        u_xlat30.xy = (u_xlati1.x != 0) ? unity_DOTSInstancing_IndirectInstanceVisibilityRaw[int(u_xlatu45)].zw : unity_DOTSInstancing_IndirectInstanceVisibilityRaw[int(u_xlatu45)].xy;
        u_xlat30.x = (u_xlati1.y != 0) ? u_xlat30.y : u_xlat30.x;
    } else {
        u_xlatu45 = vs_SV_InstanceID0;
        u_xlat30.x = uintBitsToFloat(unity_DOTSVisibleInstances[int(u_xlatu45)].VisibleData.x);
    }
    u_xlat45 = uintBitsToFloat(uint(floatBitsToUint(u_xlat30.x)) & 16777215u);
    u_xlat0.x = (u_xlati0.x != 0) ? u_xlat45 : u_xlat30.x;
    u_xlati30.x = int(unity_DOTSInstancingF128_Metadataunity_SHCoefficients & 2147483648u);
    if(u_xlati30.x != 0) {
        u_xlati30.x = int(unity_DOTSInstancingF128_Metadataunity_SHCoefficients & 2147483647u);
        u_xlati45 = floatBitsToInt(u_xlat0.x) << (7 & int(0x1F));
        u_xlatu30.x = uint(u_xlati45) + uint(u_xlati30.x);
        u_xlatu45 = u_xlatu30.x >> (4u & uint(0x1F));
        u_xlatu1 = u_xlatu30.xxxx + uvec4(16u, 32u, 48u, 64u);
        u_xlatu1 = u_xlatu1 >> (uvec4(4u, 4u, 4u, 4u) & uint(0x1F));
        u_xlatu2.xy = u_xlatu30.xx + uvec2(80u, 96u);
        u_xlatu2.xy = u_xlatu2.xy >> (uvec2(4u, 4u) & uint(0x1F));
        u_xlat16_3 = unity_DOTSInstanceDataRaw[int(u_xlatu45)];
        u_xlat16_4 = unity_DOTSInstanceDataRaw[int(u_xlatu1.x)];
        u_xlat16_5 = unity_DOTSInstanceDataRaw[int(u_xlatu1.y)];
        u_xlat16_6 = unity_DOTSInstanceDataRaw[int(u_xlatu1.z)];
        u_xlat16_1 = unity_DOTSInstanceDataRaw[int(u_xlatu1.w)];
        u_xlat16_7 = unity_DOTSInstanceDataRaw[int(u_xlatu2.x)];
        u_xlat16_8.xyz = unity_DOTSInstanceDataRaw[int(u_xlatu2.y)].xyz;
    } else {
        u_xlat16_3 = unity_DOTS_SHAr;
        u_xlat16_4 = unity_DOTS_SHAg;
        u_xlat16_5 = unity_DOTS_SHAb;
        u_xlat16_6 = unity_DOTS_SHBr;
        u_xlat16_1 = unity_DOTS_SHBg;
        u_xlat16_7 = unity_DOTS_SHBb;
        u_xlat16_8.xyz = unity_DOTS_SHC.xyz;
    }
    u_xlati30.xy = ivec2(uvec2(unity_DOTSInstancingF16_Metadata_DsQuad, unity_DOTSInstancingF16_Metadata_DsCorners)) >> (ivec2(31, 31) & int(0x1F));
    u_xlati2.xy = ivec2(uvec2(unity_DOTSInstancingF16_Metadata_DsQuad, unity_DOTSInstancingF16_Metadata_DsCorners) & uvec2(2147483647u, 2147483647u));
    u_xlati32 = floatBitsToInt(u_xlat0.x) << (4 & int(0x1F));
    u_xlati30.xy = ivec2(uvec2(u_xlati30.xy) & uvec2(u_xlati32));
    u_xlatu30.xy = uvec2(u_xlati30.xy) + uvec2(u_xlati2.xy);
    u_xlati2.x = int(unity_DOTSInstancingU16_Metadata_DsPaint) >> (31 & int(0x1F));
    u_xlati17 = int(unity_DOTSInstancingU16_Metadata_DsPaint & 2147483647u);
    u_xlati2.x = int(uint(u_xlati2.x) & uint(u_xlati32));
    u_xlatu2.x = uint(u_xlati2.x) + uint(u_xlati17);
    u_xlatu2.x = u_xlatu2.x >> (4u & uint(0x1F));
    u_xlatb17.xz = equal(ivec4(0, 0, 0, 0), floatBitsToInt(unity_DOTSInstanceDataRaw[int(u_xlatu2.x)].xxww)).xz;
    u_xlatb17.x = u_xlatb17.z && u_xlatb17.x;
    u_xlatu30.xy = u_xlatu30.xy >> (uvec2(4u, 4u) & uint(0x1F));
    u_xlat16_9 = uintBitsToFloat(uvec4(equal(vec4(0.0, 0.0, 0.0, 0.0), unity_DOTSInstanceDataRaw[int(u_xlatu30.y)])) * 0xFFFFFFFFu);
    u_xlat16_9.xy = uintBitsToFloat(uvec2(floatBitsToUint(u_xlat16_9.zw)) & uvec2(floatBitsToUint(u_xlat16_9.xy)));
    u_xlat47 = uintBitsToFloat(uint(floatBitsToUint(u_xlat16_9.y)) & uint(floatBitsToUint(u_xlat16_9.x)));
    u_xlati17 = u_xlatb17.x ? floatBitsToInt(u_xlat47) : int(0);
    if(u_xlati17 != 0) {
        u_xlat9.xy = unity_DOTSInstanceDataRaw[int(u_xlatu30.x)].zw * vec2(0.5, 0.5) + unity_DOTSInstanceDataRaw[int(u_xlatu30.x)].xy;
        u_xlat9.xy = (-u_xlat9.xy) + vs_TEXCOORD0.xy;
        u_xlat9.xy = (-unity_DOTSInstanceDataRaw[int(u_xlatu30.x)].zw) * vec2(0.5, 0.5) + abs(u_xlat9.xy);
        u_xlat47 = max(u_xlat9.y, u_xlat9.x);
        u_xlat47 = min(u_xlat47, 0.0);
        u_xlat9.xy = max(u_xlat9.xy, vec2(0.0, 0.0));
        u_xlat9.x = dot(u_xlat9.xy, u_xlat9.xy);
        u_xlat9.x = sqrt(u_xlat9.x);
        u_xlat47 = u_xlat47 + u_xlat9.x;
        u_xlatb9 = 0.0>=u_xlat47;
        u_xlat9.x = u_xlatb9 ? 1.0 : float(0.0);
        u_xlatb24 = 0.0<_DsGlobals.x;
        u_xlat47 = u_xlat47 / _DsGlobals.x;
        u_xlat47 = (-u_xlat47) + 0.5;
        u_xlat47 = clamp(u_xlat47, 0.0, 1.0);
        u_xlat47 = (u_xlatb24) ? u_xlat47 : u_xlat9.x;
        u_xlati9 = int(unity_DOTSInstancingF16_Metadata_DsShade) >> (31 & int(0x1F));
        u_xlati24 = int(unity_DOTSInstancingF16_Metadata_DsShade & 2147483647u);
        u_xlati9 = int(uint(u_xlati32) & uint(u_xlati9));
        u_xlatu9 = uint(u_xlati9) + uint(u_xlati24);
        u_xlatu9 = u_xlatu9 >> (4u & uint(0x1F));
        u_xlat47 = u_xlat47 * unity_DOTSInstanceDataRaw[int(u_xlatu9)].x;
        u_xlatu9 = uint(_DsGlobals.y);
        u_xlati9 = int(u_xlatu9) + floatBitsToInt(unity_DOTSInstanceDataRaw[int(u_xlatu2.x)].y);
        u_xlat16_9 = vec4(uintBitsToFloat(_DsPaints_buf[u_xlati9].value[(0 >> 2) + 0]), uintBitsToFloat(_DsPaints_buf[u_xlati9].value[(0 >> 2) + 1]), uintBitsToFloat(_DsPaints_buf[u_xlati9].value[(0 >> 2) + 2]), uintBitsToFloat(_DsPaints_buf[u_xlati9].value[(0 >> 2) + 3]));
        u_xlat47 = u_xlat47 * u_xlat16_9.w;
    }
    if(u_xlati17 == 0) {
        u_xlat10.xy = unity_DOTSInstanceDataRaw[int(u_xlatu30.x)].zw * vec2(0.5, 0.5) + unity_DOTSInstanceDataRaw[int(u_xlatu30.x)].xy;
        u_xlat10.xy = (-u_xlat10.xy) + vs_TEXCOORD0.xy;
        u_xlat11 = unity_DOTSInstanceDataRaw[int(u_xlatu30.y)].ywzx + unity_DOTSInstanceDataRaw[int(u_xlatu30.y)].xzyw;
        u_xlatb12 = lessThan(vec4(0.0, 0.0, 0.0, 0.0), u_xlat11);
        u_xlat11 = unity_DOTSInstanceDataRaw[int(u_xlatu30.x)].zzww / u_xlat11;
        u_xlat17 = min(u_xlat11.x, 1.0);
        u_xlat17 = (u_xlatb12.x) ? u_xlat17 : 1.0;
        u_xlat40.x = min(u_xlat11.y, u_xlat17);
        u_xlat17 = (u_xlatb12.y) ? u_xlat40.x : u_xlat17;
        u_xlat40.x = min(u_xlat11.z, u_xlat17);
        u_xlat17 = (u_xlatb12.z) ? u_xlat40.x : u_xlat17;
        u_xlat40.x = min(u_xlat11.w, u_xlat17);
        u_xlat17 = (u_xlatb12.w) ? u_xlat40.x : u_xlat17;
        u_xlat11 = vec4(u_xlat17) * unity_DOTSInstanceDataRaw[int(u_xlatu30.y)];
        u_xlatb40.xy = lessThan(u_xlat10.yxyx, vec4(0.0, 0.0, 0.0, 0.0)).xy;
        u_xlat11.xy = (u_xlatb40.y) ? u_xlat11.xw : u_xlat11.yz;
        u_xlat45 = (u_xlatb40.x) ? u_xlat11.x : u_xlat11.y;
        u_xlat10.xy = (-unity_DOTSInstanceDataRaw[int(u_xlatu30.x)].zw) * vec2(0.5, 0.5) + abs(u_xlat10.xy);
        u_xlat10.xy = vec2(u_xlat45) + u_xlat10.xy;
        u_xlat17 = max(u_xlat10.y, u_xlat10.x);
        u_xlat17 = min(u_xlat17, 0.0);
        u_xlat10.xy = max(u_xlat10.xy, vec2(0.0, 0.0));
        u_xlat10.x = dot(u_xlat10.xy, u_xlat10.xy);
        u_xlat10.x = sqrt(u_xlat10.x);
        u_xlat17 = u_xlat17 + u_xlat10.x;
        u_xlat45 = (-u_xlat45) + u_xlat17;
        u_xlatb17.x = 2==floatBitsToInt(unity_DOTSInstanceDataRaw[int(u_xlatu2.x)].x);
        if(u_xlatb17.x){
            u_xlati17 = floatBitsToInt(unity_DOTSInstanceDataRaw[int(u_xlatu2.x)].y) << (1 & int(0x1F));
            u_xlat16_9 = vec4(uintBitsToFloat(_DsStrokes_buf[u_xlati17].value[(0 >> 2) + 0]), uintBitsToFloat(_DsStrokes_buf[u_xlati17].value[(0 >> 2) + 1]), uintBitsToFloat(_DsStrokes_buf[u_xlati17].value[(0 >> 2) + 2]), uintBitsToFloat(_DsStrokes_buf[u_xlati17].value[(0 >> 2) + 3]));
            u_xlati17 = int(bitfieldInsert(1, floatBitsToInt(unity_DOTSInstanceDataRaw[int(u_xlatu2.x)].y), 1 & int(0x1F), 31));
            u_xlat10.xy = vec2(uintBitsToFloat(_DsStrokes_buf[u_xlati17].value[(0 >> 2) + 0]), uintBitsToFloat(_DsStrokes_buf[u_xlati17].value[(0 >> 2) + 1]));
            u_xlatb25.xy = lessThan(u_xlat10.yyyy, vec4(0.5, 1.5, 0.0, 0.0)).xy;
            u_xlat11.xy = u_xlat10.xx * vec2(-0.5, 0.5);
            u_xlat17 = (u_xlatb25.y) ? 0.0 : u_xlat11.y;
            u_xlat17 = (u_xlatb25.x) ? u_xlat11.x : u_xlat17;
            u_xlat25 = (-u_xlat10.x) * 0.5 + u_xlat17;
            u_xlat17 = u_xlat10.x * 0.5 + u_xlat17;
            u_xlat17 = u_xlat45 + (-u_xlat17);
            u_xlatb10.x = 0.0>=u_xlat17;
            u_xlat10.x = u_xlatb10.x ? 1.0 : float(0.0);
            u_xlatb40.x = 0.0<_DsGlobals.x;
            u_xlat17 = u_xlat17 / _DsGlobals.x;
            u_xlat17 = (-u_xlat17) + 0.5;
            u_xlat17 = clamp(u_xlat17, 0.0, 1.0);
            u_xlat17 = (u_xlatb40.x) ? u_xlat17 : u_xlat10.x;
            u_xlat10.x = u_xlat45 + (-u_xlat25);
            u_xlatb25.x = 0.0>=u_xlat10.x;
            u_xlat25 = u_xlatb25.x ? 1.0 : float(0.0);
            u_xlat10.x = u_xlat10.x / _DsGlobals.x;
            u_xlat10.x = (-u_xlat10.x) + 0.5;
            u_xlat10.x = clamp(u_xlat10.x, 0.0, 1.0);
            u_xlat10.x = (u_xlatb40.x) ? u_xlat10.x : u_xlat25;
            u_xlat17 = u_xlat17 + (-u_xlat10.x);
            u_xlat25 = max(u_xlat17, 0.0);
            u_xlat10.x = u_xlat16_9.w;
        } else {
            u_xlatb17.x = 0.0>=u_xlat45;
            u_xlat17 = u_xlatb17.x ? 1.0 : float(0.0);
            u_xlatb40.x = 0.0<_DsGlobals.x;
            u_xlat45 = u_xlat45 / _DsGlobals.x;
            u_xlat45 = (-u_xlat45) + 0.5;
            u_xlat45 = clamp(u_xlat45, 0.0, 1.0);
            u_xlat25 = (u_xlatb40.x) ? u_xlat45 : u_xlat17;
            u_xlatb45 = 1==floatBitsToInt(unity_DOTSInstanceDataRaw[int(u_xlatu2.x)].x);
            if(u_xlatb45){
                u_xlatu45 = uint(_DsGlobals.z);
                u_xlati45 = floatBitsToInt(unity_DOTSInstanceDataRaw[int(u_xlatu2.x)].y) * 12 + int(u_xlatu45);
                u_xlat11 = vec4(uintBitsToFloat(_DsPaints_buf[u_xlati45].value[(0 >> 2) + 0]), uintBitsToFloat(_DsPaints_buf[u_xlati45].value[(0 >> 2) + 1]), uintBitsToFloat(_DsPaints_buf[u_xlati45].value[(0 >> 2) + 2]), uintBitsToFloat(_DsPaints_buf[u_xlati45].value[(0 >> 2) + 3]));
                u_xlati45 = u_xlati45 + 1;
                u_xlat12.xyz = vec3(uintBitsToFloat(_DsPaints_buf[u_xlati45].value[(0 >> 2) + 0]), uintBitsToFloat(_DsPaints_buf[u_xlati45].value[(0 >> 2) + 1]), uintBitsToFloat(_DsPaints_buf[u_xlati45].value[(0 >> 2) + 2]));
                u_xlat11 = u_xlat11 * unity_DOTSInstanceDataRaw[int(u_xlatu30.x)].zwzw + unity_DOTSInstanceDataRaw[int(u_xlatu30.x)].xyxy;
                u_xlat30.xy = u_xlat12.yx * unity_DOTSInstanceDataRaw[int(u_xlatu30.x)].wz + unity_DOTSInstanceDataRaw[int(u_xlatu30.x)].yx;
                u_xlatu17 = uint(u_xlat12.z);
                u_xlatb40.x = int(u_xlatu17)==1;
                if(u_xlatb40.x){
                    u_xlat40.xy = (-u_xlat11.xy) + u_xlat11.zw;
                    u_xlat12.xy = (-u_xlat11.yx) + u_xlat30.xy;
                    u_xlat42.x = u_xlat40.y * u_xlat12.y;
                    u_xlat42.x = u_xlat40.x * u_xlat12.x + (-u_xlat42.x);
                    u_xlatb57 = 9.99999968e-21<abs(u_xlat42.x);
                    u_xlat13.xy = (-u_xlat11.yx) + vs_TEXCOORD0.yx;
                    u_xlat27 = u_xlat12.y * u_xlat13.x;
                    u_xlat12.x = u_xlat13.y * u_xlat12.x + (-u_xlat27);
                    u_xlat55 = u_xlat40.y * u_xlat13.y;
                    u_xlat12.y = u_xlat40.x * u_xlat13.x + (-u_xlat55);
                    u_xlat40.xy = u_xlat12.xy / u_xlat42.xx;
                    u_xlat40.xy = bool(u_xlatb57) ? u_xlat40.xy : vec2(0.0, 0.0);
                    u_xlat40.x = dot(u_xlat40.xy, u_xlat40.xy);
                    u_xlat40.x = sqrt(u_xlat40.x);
                    u_xlat12.x = min(u_xlat40.x, 1.0);
                } else {
                    u_xlatb40.x = int(u_xlatu17)==2;
                    if(u_xlatb40.x){
                        u_xlat40.xy = (-u_xlat11.xy) + u_xlat11.zw;
                        u_xlat42.xy = (-u_xlat11.yx) + u_xlat30.xy;
                        u_xlat13.x = u_xlat40.y * u_xlat42.y;
                        u_xlat13.x = u_xlat40.x * u_xlat42.x + (-u_xlat13.x);
                        u_xlatb28 = 9.99999968e-21<abs(u_xlat13.x);
                        u_xlat43.xy = (-u_xlat11.yx) + vs_TEXCOORD0.yx;
                        u_xlat57 = u_xlat42.y * u_xlat43.x;
                        u_xlat14.y = u_xlat43.y * u_xlat42.x + (-u_xlat57);
                        u_xlat55 = u_xlat40.y * u_xlat43.y;
                        u_xlat14.x = u_xlat40.x * u_xlat43.x + (-u_xlat55);
                        u_xlat40.xy = u_xlat14.xy / u_xlat13.xx;
                        u_xlat40.xy = bool(u_xlatb28) ? u_xlat40.xy : vec2(0.0, 0.0);
                        u_xlat42.x = dot(u_xlat40.xy, u_xlat40.xy);
                        u_xlatb42 = 0.0<u_xlat42.x;
                        u_xlat57 = min(abs(u_xlat40.y), abs(u_xlat40.x));
                        u_xlat13.x = max(abs(u_xlat40.y), abs(u_xlat40.x));
                        u_xlat13.x = float(1.0) / u_xlat13.x;
                        u_xlat57 = u_xlat57 * u_xlat13.x;
                        u_xlat13.x = u_xlat57 * u_xlat57;
                        u_xlat28 = u_xlat13.x * 0.0208350997 + -0.0851330012;
                        u_xlat28 = u_xlat13.x * u_xlat28 + 0.180141002;
                        u_xlat28 = u_xlat13.x * u_xlat28 + -0.330299497;
                        u_xlat13.x = u_xlat13.x * u_xlat28 + 0.999866009;
                        u_xlat28 = u_xlat57 * u_xlat13.x;
                        u_xlatb43 = abs(u_xlat40.y)<abs(u_xlat40.x);
                        u_xlat28 = u_xlat28 * -2.0 + 1.57079637;
                        u_xlat28 = u_xlatb43 ? u_xlat28 : float(0.0);
                        u_xlat57 = u_xlat57 * u_xlat13.x + u_xlat28;
                        u_xlatb13 = u_xlat40.y<(-u_xlat40.y);
                        u_xlat13.x = u_xlatb13 ? -3.14159274 : float(0.0);
                        u_xlat57 = u_xlat57 + u_xlat13.x;
                        u_xlat13.x = min(u_xlat40.y, u_xlat40.x);
                        u_xlat40.x = max(u_xlat40.y, u_xlat40.x);
                        u_xlatb55 = u_xlat13.x<(-u_xlat13.x);
                        u_xlatb40.x = u_xlat40.x>=(-u_xlat40.x);
                        u_xlatb40.x = u_xlatb40.x && u_xlatb55;
                        u_xlat40.x = (u_xlatb40.x) ? (-u_xlat57) : u_xlat57;
                        u_xlat40.x = u_xlat40.x * 0.159154937;
                        u_xlat40.x = fract(u_xlat40.x);
                        u_xlat12.x = u_xlatb42 ? u_xlat40.x : float(0.0);
                    } else {
                        u_xlatb17.x = int(u_xlatu17)==3;
                        u_xlat40.xy = (-u_xlat11.xy) + u_xlat11.zw;
                        u_xlat30.xy = (-u_xlat11.yx) + u_xlat30.xy;
                        u_xlat41 = u_xlat30.y * u_xlat40.y;
                        u_xlat41 = u_xlat40.x * u_xlat30.x + (-u_xlat41);
                        u_xlatb56 = 9.99999968e-21<abs(u_xlat41);
                        u_xlat11.xy = (-u_xlat11.yx) + vs_TEXCOORD0.yx;
                        u_xlat45 = u_xlat30.y * u_xlat11.x;
                        u_xlat13.x = u_xlat11.y * u_xlat30.x + (-u_xlat45);
                        u_xlat30.x = u_xlat40.y * u_xlat11.y;
                        u_xlat13.y = u_xlat40.x * u_xlat11.x + (-u_xlat30.x);
                        u_xlat30.xy = u_xlat13.xy / vec2(u_xlat41);
                        u_xlat30.xy = bool(u_xlatb56) ? u_xlat30.xy : vec2(0.0, 0.0);
                        u_xlat45 = abs(u_xlat30.y) + abs(u_xlat30.x);
                        u_xlat45 = min(u_xlat45, 1.0);
                        u_xlat30.x = u_xlat30.x;
                        u_xlat30.x = clamp(u_xlat30.x, 0.0, 1.0);
                        u_xlat12.x = (u_xlatb17.x) ? u_xlat45 : u_xlat30.x;
                    }
                }
                u_xlat30.x = float(uint(floatBitsToUint(unity_DOTSInstanceDataRaw[int(u_xlatu2.x)].y)));
                u_xlat30.x = u_xlat30.x + 0.5;
                u_xlat12.y = u_xlat30.x / _DsGlobals.w;
                u_xlat16_9 = textureLod(_DsGradientStrip, u_xlat12.xy, 0.0);
                u_xlat10.x = u_xlat16_9.w;
            } else {
                u_xlatu30.x = uint(_DsGlobals.y);
                u_xlati30.x = int(u_xlatu30.x) + floatBitsToInt(unity_DOTSInstanceDataRaw[int(u_xlatu2.x)].y);
                u_xlat16_9 = vec4(uintBitsToFloat(_DsPaints_buf[u_xlati30.x].value[(0 >> 2) + 0]), uintBitsToFloat(_DsPaints_buf[u_xlati30.x].value[(0 >> 2) + 1]), uintBitsToFloat(_DsPaints_buf[u_xlati30.x].value[(0 >> 2) + 2]), uintBitsToFloat(_DsPaints_buf[u_xlati30.x].value[(0 >> 2) + 3]));
                u_xlat10.x = u_xlat16_9.w;
            }
        }
        u_xlatb30 = 0.0<_DsGlobals.x;
        u_xlat45 = 1.0;
        for(uint u_xlatu_loop_1 = 0u ; u_xlatu_loop_1<uint(floatBitsToUint(unity_DOTSInstanceDataRaw[int(u_xlatu2.x)].w)) ; u_xlatu_loop_1++)
        {
            u_xlati54 = int(u_xlatu_loop_1) + floatBitsToInt(unity_DOTSInstanceDataRaw[int(u_xlatu2.x)].z);
            u_xlati40 = u_xlati54 << (1 & int(0x1F));
            u_xlat11 = vec4(uintBitsToFloat(_DsClipBoxes_buf[u_xlati40].value[(0 >> 2) + 0]), uintBitsToFloat(_DsClipBoxes_buf[u_xlati40].value[(0 >> 2) + 1]), uintBitsToFloat(_DsClipBoxes_buf[u_xlati40].value[(0 >> 2) + 2]), uintBitsToFloat(_DsClipBoxes_buf[u_xlati40].value[(0 >> 2) + 3]));
            u_xlati54 = int(bitfieldInsert(1, u_xlati54, 1 & int(0x1F), 31));
            u_xlat12 = vec4(uintBitsToFloat(_DsClipBoxes_buf[u_xlati54].value[(0 >> 2) + 0]), uintBitsToFloat(_DsClipBoxes_buf[u_xlati54].value[(0 >> 2) + 1]), uintBitsToFloat(_DsClipBoxes_buf[u_xlati54].value[(0 >> 2) + 2]), uintBitsToFloat(_DsClipBoxes_buf[u_xlati54].value[(0 >> 2) + 3]));
            u_xlat40.xy = u_xlat11.zw * vec2(0.5, 0.5) + u_xlat11.xy;
            u_xlat40.xy = (-u_xlat40.xy) + vs_TEXCOORD1.xy;
            u_xlat13 = u_xlat12.ywzx + u_xlat12.xzyw;
            u_xlatb14 = lessThan(vec4(0.0, 0.0, 0.0, 0.0), u_xlat13);
            u_xlat13 = u_xlat11.zzww / u_xlat13;
            u_xlat54 = min(u_xlat13.x, 1.0);
            u_xlat54 = (u_xlatb14.x) ? u_xlat54 : 1.0;
            u_xlat11.x = min(u_xlat13.y, u_xlat54);
            u_xlat54 = (u_xlatb14.y) ? u_xlat11.x : u_xlat54;
            u_xlat11.x = min(u_xlat13.z, u_xlat54);
            u_xlat54 = (u_xlatb14.z) ? u_xlat11.x : u_xlat54;
            u_xlat11.x = min(u_xlat13.w, u_xlat54);
            u_xlat54 = (u_xlatb14.w) ? u_xlat11.x : u_xlat54;
            u_xlat12 = vec4(u_xlat54) * u_xlat12;
            u_xlatb11.xy = lessThan(u_xlat40.yxyy, vec4(0.0, 0.0, 0.0, 0.0)).xy;
            u_xlat12.xy = (u_xlatb11.y) ? u_xlat12.xw : u_xlat12.yz;
            u_xlat54 = (u_xlatb11.x) ? u_xlat12.x : u_xlat12.y;
            u_xlat40.xy = (-u_xlat11.zw) * vec2(0.5, 0.5) + abs(u_xlat40.xy);
            u_xlat40.xy = vec2(u_xlat54) + u_xlat40.xy;
            u_xlat11.x = max(u_xlat40.y, u_xlat40.x);
            u_xlat11.x = min(u_xlat11.x, 0.0);
            u_xlat40.xy = max(u_xlat40.xy, vec2(0.0, 0.0));
            u_xlat40.x = dot(u_xlat40.xy, u_xlat40.xy);
            u_xlat40.x = sqrt(u_xlat40.x);
            u_xlat40.x = u_xlat40.x + u_xlat11.x;
            u_xlat54 = (-u_xlat54) + u_xlat40.x;
            u_xlatb40.x = 0.0>=u_xlat54;
            u_xlat40.x = u_xlatb40.x ? 1.0 : float(0.0);
            u_xlat54 = u_xlat54 / _DsGlobals.x;
            u_xlat54 = (-u_xlat54) + 0.5;
            u_xlat54 = clamp(u_xlat54, 0.0, 1.0);
            u_xlat54 = (u_xlatb30) ? u_xlat54 : u_xlat40.x;
            u_xlat45 = min(u_xlat45, u_xlat54);
        }
        u_xlat30.x = u_xlat45 * u_xlat25;
        u_xlati45 = int(unity_DOTSInstancingF16_Metadata_DsShade) >> (31 & int(0x1F));
        u_xlati2.x = int(unity_DOTSInstancingF16_Metadata_DsShade & 2147483647u);
        u_xlati45 = int(uint(u_xlati45) & uint(u_xlati32));
        u_xlatu45 = uint(u_xlati45) + uint(u_xlati2.x);
        u_xlatu45 = u_xlatu45 >> (4u & uint(0x1F));
        u_xlat30.x = u_xlat30.x * unity_DOTSInstanceDataRaw[int(u_xlatu45)].x;
        u_xlat47 = u_xlat30.x * u_xlat10.x;
    }
    u_xlat30.x = u_xlat47 + (-_DsCutoff);
    u_xlatb30 = u_xlat30.x<0.0;
    if(u_xlatb30){discard;}
    u_xlati30.x = int(unity_DOTSInstancingF48_Metadataunity_ObjectToWorld) >> (31 & int(0x1F));
    u_xlati45 = int(unity_DOTSInstancingF48_Metadataunity_ObjectToWorld & 2147483647u);
    u_xlati0.x = floatBitsToInt(u_xlat0.x) * 48;
    u_xlati0.x = int(uint(u_xlati30.x) & uint(u_xlati0.x));
    u_xlati0.x = u_xlati0.x + u_xlati45;
    u_xlatu0.xz = uvec2(u_xlati0.xx) + uvec2(16u, 32u);
    u_xlatu0.xz = u_xlatu0.xz >> (uvec2(4u, 4u) & uint(0x1F));
    u_xlat2.xy = (-unity_DOTSInstanceDataRaw[int(u_xlatu0.x)].zw);
    u_xlat2.zw = (-unity_DOTSInstanceDataRaw[int(u_xlatu0.z)].xx);
    u_xlat0.x = dot(u_xlat2.xyw, u_xlat2.xyw);
    u_xlat0.x = max(u_xlat0.x, 1.17549435e-38);
    u_xlat0.x = inversesqrt(u_xlat0.x);
    u_xlat2 = u_xlat0.xxxx * u_xlat2;
    u_xlat0.x = dot(u_xlat2.xyw, u_xlat2.xyw);
    u_xlat0.x = inversesqrt(u_xlat0.x);
    u_xlat2 = u_xlat0.xxxx * u_xlat2;
    u_xlat0.x = dot(u_xlat2.xyw, _MainLightPosition.xyz);
    u_xlat0.x = clamp(u_xlat0.x, 0.0, 1.0);
    u_xlat0.xzw = u_xlat0.xxx * _MainLightColor.xyz;
    u_xlat0.xyz = (u_xlati0.y != 0) ? u_xlat0.xzw : vec3(0.0, 0.0, 0.0);
    u_xlat10.xyz = u_xlat2.xyw;
    u_xlat10.w = 1.0;
    u_xlat16_3.x = dot(u_xlat16_3, u_xlat10);
    u_xlat16_3.y = dot(u_xlat16_4, u_xlat10);
    u_xlat16_3.z = dot(u_xlat16_5, u_xlat10);
    u_xlat16_2 = u_xlat2.ywzx * u_xlat2;
    u_xlat16_4.x = dot(u_xlat16_6, u_xlat16_2);
    u_xlat16_4.y = dot(u_xlat16_1, u_xlat16_2);
    u_xlat16_4.z = dot(u_xlat16_7, u_xlat16_2);
    u_xlat16_48 = u_xlat10.y * u_xlat10.y;
    u_xlat16_48 = u_xlat10.x * u_xlat10.x + (-u_xlat16_48);
    u_xlat16_4.xyz = u_xlat16_8.xyz * vec3(u_xlat16_48) + u_xlat16_4.xyz;
    u_xlat16_3.xyz = u_xlat16_3.xyz + u_xlat16_4.xyz;
    u_xlatb10.xyz = greaterThanEqual(vec4(0.00313080009, 0.00313080009, 0.00313080009, 0.0), u_xlat16_3.xyzx).xyz;
    u_xlat16_4.xyz = u_xlat16_3.xyz * vec3(12.9232101, 12.9232101, 12.9232101);
    u_xlat11.xyz = log2(abs(u_xlat16_3.xyz));
    u_xlat11.xyz = u_xlat11.xyz * vec3(0.416666657, 0.416666657, 0.416666657);
    u_xlat11.xyz = exp2(u_xlat11.xyz);
    u_xlat11.xyz = u_xlat11.xyz * vec3(1.05499995, 1.05499995, 1.05499995) + vec3(-0.0549999997, -0.0549999997, -0.0549999997);
    u_xlat10.x = (u_xlatb10.x) ? u_xlat16_4.x : u_xlat11.x;
    u_xlat10.y = (u_xlatb10.y) ? u_xlat16_4.y : u_xlat11.y;
    u_xlat10.z = (u_xlatb10.z) ? u_xlat16_4.z : u_xlat11.z;
    u_xlat0.xyz = u_xlat0.xyz + u_xlat10.xyz;
    SV_Target0.xyz = u_xlat0.xyz * u_xlat16_9.xyz;
    SV_Target0.w = 1.0;
    return;
}

#endif
