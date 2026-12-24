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
	float Xhlslcc_UnusedX_DsCutoff;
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

layout(std430, binding = 2) readonly buffer _DsExtents {
	_DsExtents_type _DsExtents_buf[];
};
in highp vec4 in_POSITION0;
layout(location = 0) out highp vec2 vs_TEXCOORD0;
layout(location = 2) out highp vec2 vs_TEXCOORD1;
layout(location = 1) flat out highp uint vs_SV_InstanceID0;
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
	float Xhlslcc_UnusedX_DsCutoff;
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
 struct _DsStrokes_type {
	uint[4] value;
};

layout(std430, binding = 1) readonly buffer _DsStrokes {
	_DsStrokes_type _DsStrokes_buf[];
};
UNITY_LOCATION(0) uniform highp sampler2D _DsGradientStrip;
layout(location = 0) in highp  vec2 vs_TEXCOORD0;
layout(location = 1) flat in highp  uint vs_SV_InstanceID0;
layout(location = 0) out highp vec4 SV_Target0;
vec4 u_xlat0;
ivec2 u_xlati0;
uvec3 u_xlatu0;
mediump vec4 u_xlat16_1;
ivec2 u_xlati1;
uvec4 u_xlatu1;
vec4 u_xlat2;
mediump vec4 u_xlat16_2;
int u_xlati2;
uvec2 u_xlatu2;
bvec3 u_xlatb2;
mediump vec4 u_xlat16_3;
mediump vec4 u_xlat16_4;
mediump vec4 u_xlat16_5;
mediump vec4 u_xlat16_6;
mediump vec4 u_xlat16_7;
mediump vec3 u_xlat16_8;
vec4 u_xlat9;
bvec3 u_xlatb9;
vec3 u_xlat10;
vec4 u_xlat11;
ivec4 u_xlati11;
uvec2 u_xlatu11;
vec4 u_xlat12;
vec4 u_xlat13;
bool u_xlatb13;
vec2 u_xlat14;
float u_xlat17;
int u_xlati17;
bool u_xlatb17;
float u_xlat25;
float u_xlat27;
vec2 u_xlat30;
int u_xlati30;
uint u_xlatu30;
bool u_xlatb30;
vec2 u_xlat32;
ivec2 u_xlati32;
uint u_xlatu32;
vec2 u_xlat40;
bool u_xlatb40;
vec2 u_xlat42;
bool u_xlatb42;
float u_xlat45;
int u_xlati45;
uint u_xlatu45;
int u_xlati47;
bool u_xlatb47;
mediump float u_xlat16_48;
float u_xlat54;
bool u_xlatb54;
float u_xlat55;
int u_xlati55;
bool u_xlatb55;
float u_xlat56;
bool u_xlatb56;
float u_xlat57;
void main()
{
    u_xlati0.xy = ivec2(uvec2(32u, 16u) & unity_DOTSVisibleInstances[0].VisibleData.ww);
    if(unity_DOTSVisibleInstances[0].VisibleData.y != uint(0)) {
        u_xlati30 = int(2147483647u & unity_DOTSVisibleInstances[0].VisibleData.y);
        u_xlatu30 = uint(u_xlati30) + vs_SV_InstanceID0;
        u_xlatu45 = u_xlatu30 >> (2u & uint(0x1F));
        u_xlati1.xy = ivec2(uvec2(u_xlatu30) & uvec2(2u, 1u));
        u_xlat30.xy = (u_xlati1.x != 0) ? unity_DOTSInstancing_IndirectInstanceVisibilityRaw[int(u_xlatu45)].zw : unity_DOTSInstancing_IndirectInstanceVisibilityRaw[int(u_xlatu45)].xy;
        u_xlat30.x = (u_xlati1.y != 0) ? u_xlat30.y : u_xlat30.x;
    } else {
        u_xlatu45 = vs_SV_InstanceID0;
        u_xlat30.x = uintBitsToFloat(unity_DOTSVisibleInstances[int(u_xlatu45)].VisibleData.x);
    }
    u_xlat45 = uintBitsToFloat(uint(floatBitsToUint(u_xlat30.x)) & 16777215u);
    u_xlat0.x = (u_xlati0.x != 0) ? u_xlat45 : u_xlat30.x;
    u_xlati30 = int(unity_DOTSInstancingF128_Metadataunity_SHCoefficients & 2147483648u);
    if(u_xlati30 != 0) {
        u_xlati30 = int(unity_DOTSInstancingF128_Metadataunity_SHCoefficients & 2147483647u);
        u_xlati45 = floatBitsToInt(u_xlat0.x) << (7 & int(0x1F));
        u_xlatu30 = uint(u_xlati45) + uint(u_xlati30);
        u_xlatu45 = u_xlatu30 >> (4u & uint(0x1F));
        u_xlatu1 = uvec4(u_xlatu30) + uvec4(16u, 32u, 48u, 64u);
        u_xlatu1 = u_xlatu1 >> (uvec4(4u, 4u, 4u, 4u) & uint(0x1F));
        u_xlatu2.xy = uvec2(u_xlatu30) + uvec2(80u, 96u);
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
    u_xlati30 = floatBitsToInt(u_xlat0.x) << (4 & int(0x1F));
    u_xlati45 = int(unity_DOTSInstancingU16_Metadata_DsPaint) >> (31 & int(0x1F));
    u_xlati2 = int(unity_DOTSInstancingU16_Metadata_DsPaint & 2147483647u);
    u_xlati45 = int(uint(u_xlati45) & uint(u_xlati30));
    u_xlatu45 = uint(u_xlati45) + uint(u_xlati2);
    u_xlatu45 = u_xlatu45 >> (4u & uint(0x1F));
    u_xlatb2.xyz = equal(ivec4(2, 0, 0, 0), floatBitsToInt(unity_DOTSInstanceDataRaw[int(u_xlatu45)].xxwx)).xyz;
    if(u_xlatb2.x){
        u_xlati47 = floatBitsToInt(unity_DOTSInstanceDataRaw[int(u_xlatu45)].y) << (1 & int(0x1F));
        u_xlat9 = vec4(uintBitsToFloat(_DsStrokes_buf[u_xlati47].value[(0 >> 2) + 0]), uintBitsToFloat(_DsStrokes_buf[u_xlati47].value[(0 >> 2) + 1]), uintBitsToFloat(_DsStrokes_buf[u_xlati47].value[(0 >> 2) + 2]), uintBitsToFloat(_DsStrokes_buf[u_xlati47].value[(0 >> 2) + 3]));
        u_xlati47 = int(bitfieldInsert(1, floatBitsToInt(unity_DOTSInstanceDataRaw[int(u_xlatu45)].y), 1 & int(0x1F), 31));
        u_xlat10.xyz = vec3(uintBitsToFloat(_DsStrokes_buf[u_xlati47].value[(0 >> 2) + 0]), uintBitsToFloat(_DsStrokes_buf[u_xlati47].value[(0 >> 2) + 1]), uintBitsToFloat(_DsStrokes_buf[u_xlati47].value[(0 >> 2) + 2]));
    } else {
        u_xlatb47 = 1==floatBitsToInt(unity_DOTSInstanceDataRaw[int(u_xlatu45)].x);
        u_xlatu11.xy = uvec2(_DsGlobals.zy);
        u_xlati55 = floatBitsToInt(unity_DOTSInstanceDataRaw[int(u_xlatu45)].y) * 12 + int(u_xlatu11.x);
        u_xlat12 = vec4(uintBitsToFloat(_DsPaints_buf[u_xlati55].value[(0 >> 2) + 0]), uintBitsToFloat(_DsPaints_buf[u_xlati55].value[(0 >> 2) + 1]), uintBitsToFloat(_DsPaints_buf[u_xlati55].value[(0 >> 2) + 2]), uintBitsToFloat(_DsPaints_buf[u_xlati55].value[(0 >> 2) + 3]));
        u_xlati55 = u_xlati55 + 1;
        u_xlati11.xzw = ivec3(int(_DsPaints_buf[u_xlati55].value[(0 >> 2) + 0]), int(_DsPaints_buf[u_xlati55].value[(0 >> 2) + 1]), int(_DsPaints_buf[u_xlati55].value[(0 >> 2) + 2]));
        u_xlati55 = int(u_xlatu11.y) + floatBitsToInt(unity_DOTSInstanceDataRaw[int(u_xlatu45)].y);
        u_xlat13 = vec4(uintBitsToFloat(_DsPaints_buf[u_xlati55].value[(0 >> 2) + 0]), uintBitsToFloat(_DsPaints_buf[u_xlati55].value[(0 >> 2) + 1]), uintBitsToFloat(_DsPaints_buf[u_xlati55].value[(0 >> 2) + 2]), uintBitsToFloat(_DsPaints_buf[u_xlati55].value[(0 >> 2) + 3]));
        u_xlat9 = (bool(u_xlatb47)) ? u_xlat12 : u_xlat13;
        u_xlat10.xyz = bool(u_xlatb47) ? intBitsToFloat(u_xlati11.xzw) : vec3(0.0, 0.0, 0.0);
    }
    u_xlatb17 = u_xlatb2.z && u_xlatb2.y;
    u_xlati32.x = int(unity_DOTSInstancingF16_Metadata_DsCorners) >> (31 & int(0x1F));
    u_xlati47 = int(unity_DOTSInstancingF16_Metadata_DsCorners & 2147483647u);
    u_xlati32.x = int(uint(u_xlati30) & uint(u_xlati32.x));
    u_xlatu32 = uint(u_xlati32.x) + uint(u_xlati47);
    u_xlatu32 = u_xlatu32 >> (4u & uint(0x1F));
    u_xlat11 = uintBitsToFloat(uvec4(equal(vec4(0.0, 0.0, 0.0, 0.0), unity_DOTSInstanceDataRaw[int(u_xlatu32)])) * 0xFFFFFFFFu);
    u_xlati32.xy = ivec2(uvec2(floatBitsToUint(u_xlat11.zw)) & uvec2(floatBitsToUint(u_xlat11.xy)));
    u_xlati32.x = int(uint(u_xlati32.y) & uint(u_xlati32.x));
    u_xlati17 = u_xlatb17 ? u_xlati32.x : int(0);
    if(u_xlati17 != 0) {
        u_xlat11.xyz = u_xlat9.xyz;
    }
    if(u_xlati17 == 0) {
        if(u_xlatb2.x){
            u_xlat11.xyz = u_xlat9.xyz;
        } else {
            u_xlatb2.x = 1==floatBitsToInt(unity_DOTSInstanceDataRaw[int(u_xlatu45)].x);
            if(u_xlatb2.x){
                u_xlati2 = int(unity_DOTSInstancingF16_Metadata_DsQuad) >> (31 & int(0x1F));
                u_xlati17 = int(unity_DOTSInstancingF16_Metadata_DsQuad & 2147483647u);
                u_xlati30 = int(uint(u_xlati30) & uint(u_xlati2));
                u_xlatu30 = uint(u_xlati30) + uint(u_xlati17);
                u_xlatu30 = u_xlatu30 >> (4u & uint(0x1F));
                u_xlat2 = u_xlat9 * unity_DOTSInstanceDataRaw[int(u_xlatu30)].zwzw + unity_DOTSInstanceDataRaw[int(u_xlatu30)].xyxy;
                u_xlat10.xy = u_xlat10.yx * unity_DOTSInstanceDataRaw[int(u_xlatu30)].wz + unity_DOTSInstanceDataRaw[int(u_xlatu30)].yx;
                u_xlatu30 = uint(u_xlat10.z);
                u_xlatb54 = int(u_xlatu30)==1;
                if(u_xlatb54){
                    u_xlat40.xy = (-u_xlat2.xy) + u_xlat2.zw;
                    u_xlat12.xy = (-u_xlat2.yx) + u_xlat10.xy;
                    u_xlat54 = u_xlat40.y * u_xlat12.y;
                    u_xlat54 = u_xlat40.x * u_xlat12.x + (-u_xlat54);
                    u_xlatb56 = 9.99999968e-21<abs(u_xlat54);
                    u_xlat42.xy = (-u_xlat2.yx) + vs_TEXCOORD0.yx;
                    u_xlat27 = u_xlat12.y * u_xlat42.x;
                    u_xlat12.x = u_xlat42.y * u_xlat12.x + (-u_xlat27);
                    u_xlat55 = u_xlat40.y * u_xlat42.y;
                    u_xlat12.y = u_xlat40.x * u_xlat42.x + (-u_xlat55);
                    u_xlat40.xy = u_xlat12.xy / vec2(u_xlat54);
                    u_xlat40.xy = bool(u_xlatb56) ? u_xlat40.xy : vec2(0.0, 0.0);
                    u_xlat54 = dot(u_xlat40.xy, u_xlat40.xy);
                    u_xlat54 = sqrt(u_xlat54);
                    u_xlat12.x = min(u_xlat54, 1.0);
                } else {
                    u_xlatb54 = int(u_xlatu30)==2;
                    if(u_xlatb54){
                        u_xlat40.xy = (-u_xlat2.xy) + u_xlat2.zw;
                        u_xlat42.xy = (-u_xlat2.yx) + u_xlat10.xy;
                        u_xlat54 = u_xlat40.y * u_xlat42.y;
                        u_xlat54 = u_xlat40.x * u_xlat42.x + (-u_xlat54);
                        u_xlatb56 = 9.99999968e-21<abs(u_xlat54);
                        u_xlat13.xy = (-u_xlat2.yx) + vs_TEXCOORD0.yx;
                        u_xlat57 = u_xlat42.y * u_xlat13.x;
                        u_xlat14.y = u_xlat13.y * u_xlat42.x + (-u_xlat57);
                        u_xlat55 = u_xlat40.y * u_xlat13.y;
                        u_xlat14.x = u_xlat40.x * u_xlat13.x + (-u_xlat55);
                        u_xlat40.xy = u_xlat14.xy / vec2(u_xlat54);
                        u_xlat40.xy = bool(u_xlatb56) ? u_xlat40.xy : vec2(0.0, 0.0);
                        u_xlat54 = dot(u_xlat40.xy, u_xlat40.xy);
                        u_xlatb54 = 0.0<u_xlat54;
                        u_xlat56 = min(abs(u_xlat40.y), abs(u_xlat40.x));
                        u_xlat42.x = max(abs(u_xlat40.y), abs(u_xlat40.x));
                        u_xlat42.x = float(1.0) / u_xlat42.x;
                        u_xlat56 = u_xlat56 * u_xlat42.x;
                        u_xlat42.x = u_xlat56 * u_xlat56;
                        u_xlat57 = u_xlat42.x * 0.0208350997 + -0.0851330012;
                        u_xlat57 = u_xlat42.x * u_xlat57 + 0.180141002;
                        u_xlat57 = u_xlat42.x * u_xlat57 + -0.330299497;
                        u_xlat42.x = u_xlat42.x * u_xlat57 + 0.999866009;
                        u_xlat57 = u_xlat56 * u_xlat42.x;
                        u_xlatb13 = abs(u_xlat40.y)<abs(u_xlat40.x);
                        u_xlat57 = u_xlat57 * -2.0 + 1.57079637;
                        u_xlat57 = u_xlatb13 ? u_xlat57 : float(0.0);
                        u_xlat56 = u_xlat56 * u_xlat42.x + u_xlat57;
                        u_xlatb42 = u_xlat40.y<(-u_xlat40.y);
                        u_xlat42.x = u_xlatb42 ? -3.14159274 : float(0.0);
                        u_xlat56 = u_xlat56 + u_xlat42.x;
                        u_xlat42.x = min(u_xlat40.y, u_xlat40.x);
                        u_xlat40.x = max(u_xlat40.y, u_xlat40.x);
                        u_xlatb55 = u_xlat42.x<(-u_xlat42.x);
                        u_xlatb40 = u_xlat40.x>=(-u_xlat40.x);
                        u_xlatb40 = u_xlatb40 && u_xlatb55;
                        u_xlat40.x = (u_xlatb40) ? (-u_xlat56) : u_xlat56;
                        u_xlat40.x = u_xlat40.x * 0.159154937;
                        u_xlat40.x = fract(u_xlat40.x);
                        u_xlat12.x = u_xlatb54 ? u_xlat40.x : float(0.0);
                    } else {
                        u_xlatb30 = int(u_xlatu30)==3;
                        u_xlat32.xy = (-u_xlat2.xy) + u_xlat2.zw;
                        u_xlat10.xy = (-u_xlat2.yx) + u_xlat10.xy;
                        u_xlat54 = u_xlat32.y * u_xlat10.y;
                        u_xlat54 = u_xlat32.x * u_xlat10.x + (-u_xlat54);
                        u_xlatb40 = 9.99999968e-21<abs(u_xlat54);
                        u_xlat2.xy = (-u_xlat2.yx) + vs_TEXCOORD0.yx;
                        u_xlat25 = u_xlat10.y * u_xlat2.x;
                        u_xlat10.x = u_xlat2.y * u_xlat10.x + (-u_xlat25);
                        u_xlat17 = u_xlat2.y * u_xlat32.y;
                        u_xlat10.y = u_xlat32.x * u_xlat2.x + (-u_xlat17);
                        u_xlat2.xy = u_xlat10.xy / vec2(u_xlat54);
                        u_xlat2.xy = bool(u_xlatb40) ? u_xlat2.xy : vec2(0.0, 0.0);
                        u_xlat17 = abs(u_xlat2.y) + abs(u_xlat2.x);
                        u_xlat17 = min(u_xlat17, 1.0);
                        u_xlat2.x = u_xlat2.x;
                        u_xlat2.x = clamp(u_xlat2.x, 0.0, 1.0);
                        u_xlat12.x = (u_xlatb30) ? u_xlat17 : u_xlat2.x;
                    }
                }
                u_xlat30.x = float(uint(floatBitsToUint(unity_DOTSInstanceDataRaw[int(u_xlatu45)].y)));
                u_xlat30.x = u_xlat30.x + 0.5;
                u_xlat12.y = u_xlat30.x / _DsGlobals.w;
                u_xlat11.xyz = textureLod(_DsGradientStrip, u_xlat12.xy, 0.0).xyz;
            } else {
                u_xlat11.xyz = u_xlat9.xyz;
            }
        }
    }
    u_xlati30 = int(unity_DOTSInstancingF48_Metadataunity_ObjectToWorld) >> (31 & int(0x1F));
    u_xlati45 = int(unity_DOTSInstancingF48_Metadataunity_ObjectToWorld & 2147483647u);
    u_xlati0.x = floatBitsToInt(u_xlat0.x) * 48;
    u_xlati0.x = int(uint(u_xlati30) & uint(u_xlati0.x));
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
    u_xlat9.xyz = u_xlat2.xyw;
    u_xlat9.w = 1.0;
    u_xlat16_3.x = dot(u_xlat16_3, u_xlat9);
    u_xlat16_3.y = dot(u_xlat16_4, u_xlat9);
    u_xlat16_3.z = dot(u_xlat16_5, u_xlat9);
    u_xlat16_2 = u_xlat2.ywzx * u_xlat2;
    u_xlat16_4.x = dot(u_xlat16_6, u_xlat16_2);
    u_xlat16_4.y = dot(u_xlat16_1, u_xlat16_2);
    u_xlat16_4.z = dot(u_xlat16_7, u_xlat16_2);
    u_xlat16_48 = u_xlat9.y * u_xlat9.y;
    u_xlat16_48 = u_xlat9.x * u_xlat9.x + (-u_xlat16_48);
    u_xlat16_4.xyz = u_xlat16_8.xyz * vec3(u_xlat16_48) + u_xlat16_4.xyz;
    u_xlat16_3.xyz = u_xlat16_3.xyz + u_xlat16_4.xyz;
    u_xlatb9.xyz = greaterThanEqual(vec4(0.00313080009, 0.00313080009, 0.00313080009, 0.0), u_xlat16_3.xyzx).xyz;
    u_xlat16_4.xyz = u_xlat16_3.xyz * vec3(12.9232101, 12.9232101, 12.9232101);
    u_xlat10.xyz = log2(abs(u_xlat16_3.xyz));
    u_xlat10.xyz = u_xlat10.xyz * vec3(0.416666657, 0.416666657, 0.416666657);
    u_xlat10.xyz = exp2(u_xlat10.xyz);
    u_xlat10.xyz = u_xlat10.xyz * vec3(1.05499995, 1.05499995, 1.05499995) + vec3(-0.0549999997, -0.0549999997, -0.0549999997);
    u_xlat9.x = (u_xlatb9.x) ? u_xlat16_4.x : u_xlat10.x;
    u_xlat9.y = (u_xlatb9.y) ? u_xlat16_4.y : u_xlat10.y;
    u_xlat9.z = (u_xlatb9.z) ? u_xlat16_4.z : u_xlat10.z;
    u_xlat0.xyz = u_xlat0.xyz + u_xlat9.xyz;
    SV_Target0.xyz = u_xlat0.xyz * u_xlat11.xyz;
    SV_Target0.w = 1.0;
    return;
}

#endif
