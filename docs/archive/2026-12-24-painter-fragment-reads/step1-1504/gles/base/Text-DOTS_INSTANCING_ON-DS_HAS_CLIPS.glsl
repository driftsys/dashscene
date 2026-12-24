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
UNITY_LOCATION(0) uniform mediump sampler2D _DsGradientStrip;
 struct _DsGlyphs_type {
	uint[4] value;
};

layout(std430, binding = 2) readonly buffer _DsGlyphs {
	_DsGlyphs_type _DsGlyphs_buf[];
};
UNITY_LOCATION(1) uniform mediump sampler2D _DsAtlas;
layout(location = 0) in highp  vec2 vs_TEXCOORD0;
layout(location = 1) in highp  vec2 vs_TEXCOORD1;
layout(location = 2) flat in highp  uint vs_SV_InstanceID0;
layout(location = 0) out highp vec4 SV_Target0;
float u_xlat0;
int u_xlati0;
uint u_xlatu0;
mediump vec4 u_xlat16_1;
vec4 u_xlat2;
mediump vec4 u_xlat16_2;
vec4 u_xlat3;
int u_xlati3;
bool u_xlatb3;
vec4 u_xlat4;
int u_xlati4;
uint u_xlatu4;
bvec4 u_xlatb4;
vec4 u_xlat5;
bvec2 u_xlatb5;
vec2 u_xlat6;
bvec4 u_xlatb6;
vec2 u_xlat7;
bool u_xlatb7;
vec2 u_xlat8;
ivec3 u_xlati8;
uvec2 u_xlatu8;
bool u_xlatb8;
float u_xlat10;
vec2 u_xlat11;
float u_xlat12;
int u_xlati12;
float u_xlat13;
float u_xlat14;
bool u_xlatb14;
float u_xlat16;
int u_xlati16;
uint u_xlatu16;
vec2 u_xlat18;
int u_xlati18;
uint u_xlatu18;
bvec2 u_xlatb18;
float u_xlat19;
vec2 u_xlat20;
vec2 u_xlat21;
bool u_xlatb21;
vec2 u_xlat22;
bool u_xlatb22;
float u_xlat24;
int u_xlati24;
uint u_xlatu24;
bool u_xlatb24;
float u_xlat26;
int u_xlati26;
uint u_xlatu26;
bool u_xlatb26;
float u_xlat29;
bool u_xlatb29;
float u_xlat30;
bool u_xlatb30;
void main()
{
    u_xlati0 = int(32u & unity_DOTSVisibleInstances[0].VisibleData.w);
    if(unity_DOTSVisibleInstances[0].VisibleData.y != uint(0)) {
        u_xlati8.x = int(2147483647u & unity_DOTSVisibleInstances[0].VisibleData.y);
        u_xlatu8.x = uint(u_xlati8.x) + vs_SV_InstanceID0;
        u_xlatu16 = u_xlatu8.x >> (2u & uint(0x1F));
        u_xlati8.xz = ivec2(u_xlatu8.xx & uvec2(2u, 1u));
        u_xlat8.xy = (u_xlati8.x != 0) ? unity_DOTSInstancing_IndirectInstanceVisibilityRaw[int(u_xlatu16)].zw : unity_DOTSInstancing_IndirectInstanceVisibilityRaw[int(u_xlatu16)].xy;
        u_xlat8.x = (u_xlati8.z != 0) ? u_xlat8.y : u_xlat8.x;
    } else {
        u_xlatu16 = vs_SV_InstanceID0;
        u_xlat8.x = uintBitsToFloat(unity_DOTSVisibleInstances[int(u_xlatu16)].VisibleData.x);
    }
    u_xlat16 = uintBitsToFloat(uint(floatBitsToUint(u_xlat8.x)) & 16777215u);
    u_xlat0 = (u_xlati0 != 0) ? u_xlat16 : u_xlat8.x;
    u_xlati8.x = int(unity_DOTSInstancingF16_Metadata_DsQuad) >> (31 & int(0x1F));
    u_xlati16 = int(unity_DOTSInstancingF16_Metadata_DsQuad & 2147483647u);
    u_xlati0 = floatBitsToInt(u_xlat0) << (4 & int(0x1F));
    u_xlati8.x = int(uint(u_xlati8.x) & uint(u_xlati0));
    u_xlatu8.x = uint(u_xlati8.x) + uint(u_xlati16);
    u_xlati16 = int(unity_DOTSInstancingU16_Metadata_DsPaint) >> (31 & int(0x1F));
    u_xlati24 = int(unity_DOTSInstancingU16_Metadata_DsPaint & 2147483647u);
    u_xlati16 = int(uint(u_xlati16) & uint(u_xlati0));
    u_xlatu8.y = uint(u_xlati16) + uint(u_xlati24);
    u_xlatu8.xy = u_xlatu8.xy >> (uvec2(4u, 4u) & uint(0x1F));
    u_xlatb24 = 3==floatBitsToInt(unity_DOTSInstanceDataRaw[int(u_xlatu8.y)].x);
    if(u_xlatb24){
        u_xlati24 = floatBitsToInt(unity_DOTSInstanceDataRaw[int(u_xlatu8.y)].y) << (1 & int(0x1F));
        u_xlat16_1 = vec4(uintBitsToFloat(_DsGlyphs_buf[u_xlati24].value[(0 >> 2) + 0]), uintBitsToFloat(_DsGlyphs_buf[u_xlati24].value[(0 >> 2) + 1]), uintBitsToFloat(_DsGlyphs_buf[u_xlati24].value[(0 >> 2) + 2]), uintBitsToFloat(_DsGlyphs_buf[u_xlati24].value[(0 >> 2) + 3]));
        u_xlati24 = int(bitfieldInsert(1, floatBitsToInt(unity_DOTSInstanceDataRaw[int(u_xlatu8.y)].y), 1 & int(0x1F), 31));
        u_xlat2 = vec4(uintBitsToFloat(_DsGlyphs_buf[u_xlati24].value[(0 >> 2) + 0]), uintBitsToFloat(_DsGlyphs_buf[u_xlati24].value[(0 >> 2) + 1]), uintBitsToFloat(_DsGlyphs_buf[u_xlati24].value[(0 >> 2) + 2]), uintBitsToFloat(_DsGlyphs_buf[u_xlati24].value[(0 >> 2) + 3]));
        u_xlatb24 = u_xlat2.w!=0.0;
        if(u_xlatb24){
            u_xlati24 = int(unity_DOTSInstancingF16_Metadata_DsCorners) >> (31 & int(0x1F));
            u_xlati26 = int(unity_DOTSInstancingF16_Metadata_DsCorners & 2147483647u);
            u_xlati24 = int(uint(u_xlati24) & uint(u_xlati0));
            u_xlatu24 = uint(u_xlati24) + uint(u_xlati26);
            u_xlatu24 = u_xlatu24 >> (4u & uint(0x1F));
            u_xlat3 = u_xlat2.xyxy * unity_DOTSInstanceDataRaw[int(u_xlatu24)];
            u_xlat4.xy = u_xlat2.xy * vec2(0.5, 0.5);
            u_xlat20.xy = vs_TEXCOORD0.xy + (-unity_DOTSInstanceDataRaw[int(u_xlatu8.x)].xy);
            u_xlat20.xy = u_xlat20.xy / unity_DOTSInstanceDataRaw[int(u_xlatu8.x)].zw;
            u_xlat26 = u_xlat3.z * u_xlat20.x;
            u_xlat5.x = unity_DOTSInstanceDataRaw[int(u_xlatu24)].x * u_xlat2.x + u_xlat26;
            u_xlat3.xyz = u_xlat3.wzw + u_xlat3.yxy;
            u_xlat5.y = (-u_xlat20.y) * u_xlat3.w + u_xlat3.x;
            u_xlat3.xw = unity_DOTSInstanceDataRaw[int(u_xlatu24)].xy * u_xlat2.xy + u_xlat4.xy;
            u_xlat2.xy = (-u_xlat2.xy) * vec2(0.5, 0.5) + u_xlat3.yz;
            u_xlat11.xy = min(u_xlat2.xy, u_xlat3.xw);
            u_xlat2.xy = max(u_xlat2.xy, u_xlat3.xw);
            u_xlat3.xy = max(u_xlat11.xy, u_xlat5.xy);
            u_xlat2.xy = min(u_xlat2.xy, u_xlat3.xy);
            u_xlat16_2.xyw = textureLod(_DsAtlas, u_xlat2.xy, 0.0).xyz;
            u_xlat24 = min(u_xlat16_2.y, u_xlat16_2.x);
            u_xlat2.x = max(u_xlat16_2.y, u_xlat16_2.x);
            u_xlat2.x = min(u_xlat16_2.w, u_xlat2.x);
            u_xlat24 = max(u_xlat24, u_xlat2.x);
            u_xlat24 = u_xlat24 + -0.5;
            u_xlat10 = u_xlat24 * u_xlat2.z + 0.5;
            u_xlat10 = clamp(u_xlat10, 0.0, 1.0);
        } else {
            u_xlat10 = 0.0;
        }
        u_xlat2.x = u_xlat16_1.w;
        u_xlati24 = 0;
    } else {
        u_xlatb18.xy = equal(ivec4(0, 0, 0, 0), floatBitsToInt(unity_DOTSInstanceDataRaw[int(u_xlatu8.y)].xwxw)).xy;
        u_xlatb18.x = u_xlatb18.y && u_xlatb18.x;
        u_xlati26 = int(unity_DOTSInstancingF16_Metadata_DsCorners) >> (31 & int(0x1F));
        u_xlati4 = int(unity_DOTSInstancingF16_Metadata_DsCorners & 2147483647u);
        u_xlati26 = int(uint(u_xlati0) & uint(u_xlati26));
        u_xlatu26 = uint(u_xlati26) + uint(u_xlati4);
        u_xlatu26 = u_xlatu26 >> (4u & uint(0x1F));
        u_xlatb4 = equal(vec4(0.0, 0.0, 0.0, 0.0), unity_DOTSInstanceDataRaw[int(u_xlatu26)]);
        u_xlatb4.x = u_xlatb4.z && u_xlatb4.x;
        u_xlatb4.y = u_xlatb4.w && u_xlatb4.y;
        u_xlatb26 = u_xlatb4.y && u_xlatb4.x;
        u_xlati24 = int((uint(u_xlatb26) * 0xffffffffu) & (uint(u_xlatb18.x) * 0xffffffffu));
        if(u_xlati24 != 0) {
            u_xlat18.xy = unity_DOTSInstanceDataRaw[int(u_xlatu8.x)].zw * vec2(0.5, 0.5) + unity_DOTSInstanceDataRaw[int(u_xlatu8.x)].xy;
            u_xlat18.xy = (-u_xlat18.xy) + vs_TEXCOORD0.xy;
            u_xlat18.xy = (-unity_DOTSInstanceDataRaw[int(u_xlatu8.x)].zw) * vec2(0.5, 0.5) + abs(u_xlat18.xy);
            u_xlat4.x = max(u_xlat18.y, u_xlat18.x);
            u_xlat4.x = min(u_xlat4.x, 0.0);
            u_xlat18.xy = max(u_xlat18.xy, vec2(0.0, 0.0));
            u_xlat18.x = dot(u_xlat18.xy, u_xlat18.xy);
            u_xlat18.x = sqrt(u_xlat18.x);
            u_xlat18.x = u_xlat18.x + u_xlat4.x;
            u_xlatb26 = 0.0>=u_xlat18.x;
            u_xlat26 = u_xlatb26 ? 1.0 : float(0.0);
            u_xlatb4.x = 0.0<_DsGlobals.x;
            u_xlat18.x = u_xlat18.x / _DsGlobals.x;
            u_xlat18.x = (-u_xlat18.x) + 0.5;
            u_xlat18.x = clamp(u_xlat18.x, 0.0, 1.0);
            u_xlat18.x = (u_xlatb4.x) ? u_xlat18.x : u_xlat26;
            u_xlati26 = int(unity_DOTSInstancingF16_Metadata_DsShade) >> (31 & int(0x1F));
            u_xlati4 = int(unity_DOTSInstancingF16_Metadata_DsShade & 2147483647u);
            u_xlati26 = int(uint(u_xlati0) & uint(u_xlati26));
            u_xlatu26 = uint(u_xlati26) + uint(u_xlati4);
            u_xlatu26 = u_xlatu26 >> (4u & uint(0x1F));
            u_xlat18.x = u_xlat18.x * unity_DOTSInstanceDataRaw[int(u_xlatu26)].x;
            u_xlatu26 = uint(_DsGlobals.y);
            u_xlati26 = int(u_xlatu26) + floatBitsToInt(unity_DOTSInstanceDataRaw[int(u_xlatu8.y)].y);
            u_xlat4 = vec4(uintBitsToFloat(_DsPaints_buf[u_xlati26].value[(0 >> 2) + 0]), uintBitsToFloat(_DsPaints_buf[u_xlati26].value[(0 >> 2) + 1]), uintBitsToFloat(_DsPaints_buf[u_xlati26].value[(0 >> 2) + 2]), uintBitsToFloat(_DsPaints_buf[u_xlati26].value[(0 >> 2) + 3]));
            SV_Target0.w = u_xlat18.x * u_xlat4.w;
            SV_Target0.xyz = u_xlat4.xyz;
        }
        if(u_xlati24 == 0) {
            u_xlat18.xy = unity_DOTSInstanceDataRaw[int(u_xlatu8.x)].zw * vec2(0.5, 0.5) + unity_DOTSInstanceDataRaw[int(u_xlatu8.x)].xy;
            u_xlat18.xy = (-u_xlat18.xy) + vs_TEXCOORD0.xy;
            u_xlati4 = int(unity_DOTSInstancingF16_Metadata_DsCorners) >> (31 & int(0x1F));
            u_xlati12 = int(unity_DOTSInstancingF16_Metadata_DsCorners & 2147483647u);
            u_xlati4 = int(uint(u_xlati0) & uint(u_xlati4));
            u_xlatu4 = uint(u_xlati4) + uint(u_xlati12);
            u_xlatu4 = u_xlatu4 >> (4u & uint(0x1F));
            u_xlat5 = unity_DOTSInstanceDataRaw[int(u_xlatu4)].ywzx + unity_DOTSInstanceDataRaw[int(u_xlatu4)].xzyw;
            u_xlatb6 = lessThan(vec4(0.0, 0.0, 0.0, 0.0), u_xlat5);
            u_xlat5 = unity_DOTSInstanceDataRaw[int(u_xlatu8.x)].zzww / u_xlat5;
            u_xlat12 = min(u_xlat5.x, 1.0);
            u_xlat12 = (u_xlatb6.x) ? u_xlat12 : 1.0;
            u_xlat20.x = min(u_xlat5.y, u_xlat12);
            u_xlat12 = (u_xlatb6.y) ? u_xlat20.x : u_xlat12;
            u_xlat20.x = min(u_xlat5.z, u_xlat12);
            u_xlat12 = (u_xlatb6.z) ? u_xlat20.x : u_xlat12;
            u_xlat20.x = min(u_xlat5.w, u_xlat12);
            u_xlat12 = (u_xlatb6.w) ? u_xlat20.x : u_xlat12;
            u_xlat4 = vec4(u_xlat12) * unity_DOTSInstanceDataRaw[int(u_xlatu4)];
            u_xlatb5.xy = lessThan(u_xlat18.yxyy, vec4(0.0, 0.0, 0.0, 0.0)).xy;
            u_xlat4.xy = (u_xlatb5.y) ? u_xlat4.xw : u_xlat4.yz;
            u_xlat4.x = (u_xlatb5.x) ? u_xlat4.x : u_xlat4.y;
            u_xlat18.xy = (-unity_DOTSInstanceDataRaw[int(u_xlatu8.x)].zw) * vec2(0.5, 0.5) + abs(u_xlat18.xy);
            u_xlat18.xy = u_xlat4.xx + u_xlat18.xy;
            u_xlat12 = max(u_xlat18.y, u_xlat18.x);
            u_xlat12 = min(u_xlat12, 0.0);
            u_xlat18.xy = max(u_xlat18.xy, vec2(0.0, 0.0));
            u_xlat18.x = dot(u_xlat18.xy, u_xlat18.xy);
            u_xlat18.x = sqrt(u_xlat18.x);
            u_xlat18.x = u_xlat18.x + u_xlat12;
            u_xlat18.x = (-u_xlat4.x) + u_xlat18.x;
            u_xlatb26 = 0.0>=u_xlat18.x;
            u_xlat26 = u_xlatb26 ? 1.0 : float(0.0);
            u_xlatb4.x = 0.0<_DsGlobals.x;
            u_xlat18.x = u_xlat18.x / _DsGlobals.x;
            u_xlat18.x = (-u_xlat18.x) + 0.5;
            u_xlat18.x = clamp(u_xlat18.x, 0.0, 1.0);
            u_xlat10 = (u_xlatb4.x) ? u_xlat18.x : u_xlat26;
            u_xlatb18.x = 1==floatBitsToInt(unity_DOTSInstanceDataRaw[int(u_xlatu8.y)].x);
            if(u_xlatb18.x){
                u_xlatu18 = uint(_DsGlobals.z);
                u_xlati18 = floatBitsToInt(unity_DOTSInstanceDataRaw[int(u_xlatu8.y)].y) * 12 + int(u_xlatu18);
                u_xlat4 = vec4(uintBitsToFloat(_DsPaints_buf[u_xlati18].value[(0 >> 2) + 0]), uintBitsToFloat(_DsPaints_buf[u_xlati18].value[(0 >> 2) + 1]), uintBitsToFloat(_DsPaints_buf[u_xlati18].value[(0 >> 2) + 2]), uintBitsToFloat(_DsPaints_buf[u_xlati18].value[(0 >> 2) + 3]));
                u_xlati18 = u_xlati18 + 1;
                u_xlat5.xyz = vec3(uintBitsToFloat(_DsPaints_buf[u_xlati18].value[(0 >> 2) + 0]), uintBitsToFloat(_DsPaints_buf[u_xlati18].value[(0 >> 2) + 1]), uintBitsToFloat(_DsPaints_buf[u_xlati18].value[(0 >> 2) + 2]));
                u_xlat4 = u_xlat4 * unity_DOTSInstanceDataRaw[int(u_xlatu8.x)].zwzw + unity_DOTSInstanceDataRaw[int(u_xlatu8.x)].xyxy;
                u_xlat18.xy = u_xlat5.yx * unity_DOTSInstanceDataRaw[int(u_xlatu8.x)].wz + unity_DOTSInstanceDataRaw[int(u_xlatu8.x)].yx;
                u_xlatu8.x = uint(u_xlat5.z);
                u_xlatb5.x = int(u_xlatu8.x)==1;
                if(u_xlatb5.x){
                    u_xlat5.xy = (-u_xlat4.xy) + u_xlat4.zw;
                    u_xlat21.xy = (-u_xlat4.yx) + u_xlat18.xy;
                    u_xlat6.x = u_xlat21.y * u_xlat5.y;
                    u_xlat6.x = u_xlat5.x * u_xlat21.x + (-u_xlat6.x);
                    u_xlatb14 = 9.99999968e-21<abs(u_xlat6.x);
                    u_xlat22.xy = (-u_xlat4.yx) + vs_TEXCOORD0.yx;
                    u_xlat29 = u_xlat21.y * u_xlat22.x;
                    u_xlat7.x = u_xlat22.y * u_xlat21.x + (-u_xlat29);
                    u_xlat13 = u_xlat5.y * u_xlat22.y;
                    u_xlat7.y = u_xlat5.x * u_xlat22.x + (-u_xlat13);
                    u_xlat5.xy = u_xlat7.xy / u_xlat6.xx;
                    u_xlat5.xy = bool(u_xlatb14) ? u_xlat5.xy : vec2(0.0, 0.0);
                    u_xlat5.x = dot(u_xlat5.xy, u_xlat5.xy);
                    u_xlat5.x = sqrt(u_xlat5.x);
                    u_xlat5.x = min(u_xlat5.x, 1.0);
                } else {
                    u_xlatb21 = int(u_xlatu8.x)==2;
                    if(u_xlatb21){
                        u_xlat21.xy = (-u_xlat4.xy) + u_xlat4.zw;
                        u_xlat6.xy = (-u_xlat4.yx) + u_xlat18.xy;
                        u_xlat22.x = u_xlat21.y * u_xlat6.y;
                        u_xlat22.x = u_xlat21.x * u_xlat6.x + (-u_xlat22.x);
                        u_xlatb30 = 9.99999968e-21<abs(u_xlat22.x);
                        u_xlat7.xy = (-u_xlat4.yx) + vs_TEXCOORD0.yx;
                        u_xlat14 = u_xlat6.y * u_xlat7.x;
                        u_xlat6.y = u_xlat7.y * u_xlat6.x + (-u_xlat14);
                        u_xlat29 = u_xlat21.y * u_xlat7.y;
                        u_xlat6.x = u_xlat21.x * u_xlat7.x + (-u_xlat29);
                        u_xlat21.xy = u_xlat6.xy / u_xlat22.xx;
                        u_xlat21.xy = bool(u_xlatb30) ? u_xlat21.xy : vec2(0.0, 0.0);
                        u_xlat6.x = dot(u_xlat21.xy, u_xlat21.xy);
                        u_xlatb6.x = 0.0<u_xlat6.x;
                        u_xlat14 = min(abs(u_xlat21.y), abs(u_xlat21.x));
                        u_xlat22.x = max(abs(u_xlat21.y), abs(u_xlat21.x));
                        u_xlat22.x = float(1.0) / u_xlat22.x;
                        u_xlat14 = u_xlat22.x * u_xlat14;
                        u_xlat22.x = u_xlat14 * u_xlat14;
                        u_xlat30 = u_xlat22.x * 0.0208350997 + -0.0851330012;
                        u_xlat30 = u_xlat22.x * u_xlat30 + 0.180141002;
                        u_xlat30 = u_xlat22.x * u_xlat30 + -0.330299497;
                        u_xlat22.x = u_xlat22.x * u_xlat30 + 0.999866009;
                        u_xlat30 = u_xlat22.x * u_xlat14;
                        u_xlatb7 = abs(u_xlat21.y)<abs(u_xlat21.x);
                        u_xlat30 = u_xlat30 * -2.0 + 1.57079637;
                        u_xlat30 = u_xlatb7 ? u_xlat30 : float(0.0);
                        u_xlat14 = u_xlat14 * u_xlat22.x + u_xlat30;
                        u_xlatb22 = u_xlat21.y<(-u_xlat21.y);
                        u_xlat22.x = u_xlatb22 ? -3.14159274 : float(0.0);
                        u_xlat14 = u_xlat22.x + u_xlat14;
                        u_xlat22.x = min(u_xlat21.y, u_xlat21.x);
                        u_xlat21.x = max(u_xlat21.y, u_xlat21.x);
                        u_xlatb29 = u_xlat22.x<(-u_xlat22.x);
                        u_xlatb21 = u_xlat21.x>=(-u_xlat21.x);
                        u_xlatb21 = u_xlatb21 && u_xlatb29;
                        u_xlat21.x = (u_xlatb21) ? (-u_xlat14) : u_xlat14;
                        u_xlat21.x = u_xlat21.x * 0.159154937;
                        u_xlat21.x = fract(u_xlat21.x);
                        u_xlat5.x = u_xlatb6.x ? u_xlat21.x : float(0.0);
                    } else {
                        u_xlatb8 = int(u_xlatu8.x)==3;
                        u_xlat20.xy = (-u_xlat4.xy) + u_xlat4.zw;
                        u_xlat18.xy = (-u_xlat4.yx) + u_xlat18.xy;
                        u_xlat21.x = u_xlat18.y * u_xlat20.y;
                        u_xlat21.x = u_xlat20.x * u_xlat18.x + (-u_xlat21.x);
                        u_xlatb29 = 9.99999968e-21<abs(u_xlat21.x);
                        u_xlat4.xy = (-u_xlat4.yx) + vs_TEXCOORD0.yx;
                        u_xlat26 = u_xlat18.y * u_xlat4.x;
                        u_xlat6.x = u_xlat4.y * u_xlat18.x + (-u_xlat26);
                        u_xlat18.x = u_xlat4.y * u_xlat20.y;
                        u_xlat6.y = u_xlat20.x * u_xlat4.x + (-u_xlat18.x);
                        u_xlat18.xy = u_xlat6.xy / u_xlat21.xx;
                        u_xlat18.xy = bool(u_xlatb29) ? u_xlat18.xy : vec2(0.0, 0.0);
                        u_xlat26 = abs(u_xlat18.y) + abs(u_xlat18.x);
                        u_xlat26 = min(u_xlat26, 1.0);
                        u_xlat18.x = u_xlat18.x;
                        u_xlat18.x = clamp(u_xlat18.x, 0.0, 1.0);
                        u_xlat5.x = (u_xlatb8) ? u_xlat26 : u_xlat18.x;
                    }
                }
                u_xlat8.x = float(uint(floatBitsToUint(unity_DOTSInstanceDataRaw[int(u_xlatu8.y)].y)));
                u_xlat8.x = u_xlat8.x + 0.5;
                u_xlat5.y = u_xlat8.x / _DsGlobals.w;
                u_xlat16_1 = textureLod(_DsGradientStrip, u_xlat5.xy, 0.0);
                u_xlat2.x = u_xlat16_1.w;
            } else {
                u_xlatu8.x = uint(_DsGlobals.y);
                u_xlati8.x = int(u_xlatu8.x) + floatBitsToInt(unity_DOTSInstanceDataRaw[int(u_xlatu8.y)].y);
                u_xlat16_1 = vec4(uintBitsToFloat(_DsPaints_buf[u_xlati8.x].value[(0 >> 2) + 0]), uintBitsToFloat(_DsPaints_buf[u_xlati8.x].value[(0 >> 2) + 1]), uintBitsToFloat(_DsPaints_buf[u_xlati8.x].value[(0 >> 2) + 2]), uintBitsToFloat(_DsPaints_buf[u_xlati8.x].value[(0 >> 2) + 3]));
                u_xlat2.x = u_xlat16_1.w;
            }
        }
    }
    if(u_xlati24 == 0) {
        u_xlatb8 = 0.0<_DsGlobals.x;
        u_xlat24 = 1.0;
        for(uint u_xlatu_loop_1 = 0u ; u_xlatu_loop_1<uint(floatBitsToUint(unity_DOTSInstanceDataRaw[int(u_xlatu8.y)].w)) ; u_xlatu_loop_1++)
        {
            u_xlati26 = int(u_xlatu_loop_1) + floatBitsToInt(unity_DOTSInstanceDataRaw[int(u_xlatu8.y)].z);
            u_xlati3 = u_xlati26 << (1 & int(0x1F));
            u_xlat3 = vec4(uintBitsToFloat(_DsClipBoxes_buf[u_xlati3].value[(0 >> 2) + 0]), uintBitsToFloat(_DsClipBoxes_buf[u_xlati3].value[(0 >> 2) + 1]), uintBitsToFloat(_DsClipBoxes_buf[u_xlati3].value[(0 >> 2) + 2]), uintBitsToFloat(_DsClipBoxes_buf[u_xlati3].value[(0 >> 2) + 3]));
            u_xlati26 = int(bitfieldInsert(1, u_xlati26, 1 & int(0x1F), 31));
            u_xlat4 = vec4(uintBitsToFloat(_DsClipBoxes_buf[u_xlati26].value[(0 >> 2) + 0]), uintBitsToFloat(_DsClipBoxes_buf[u_xlati26].value[(0 >> 2) + 1]), uintBitsToFloat(_DsClipBoxes_buf[u_xlati26].value[(0 >> 2) + 2]), uintBitsToFloat(_DsClipBoxes_buf[u_xlati26].value[(0 >> 2) + 3]));
            u_xlat3.xy = u_xlat3.zw * vec2(0.5, 0.5) + u_xlat3.xy;
            u_xlat3.xy = (-u_xlat3.xy) + vs_TEXCOORD1.xy;
            u_xlat5 = u_xlat4.ywzx + u_xlat4.xzyw;
            u_xlatb6 = lessThan(vec4(0.0, 0.0, 0.0, 0.0), u_xlat5);
            u_xlat5 = u_xlat3.zzww / u_xlat5;
            u_xlat26 = min(u_xlat5.x, 1.0);
            u_xlat26 = (u_xlatb6.x) ? u_xlat26 : 1.0;
            u_xlat5.x = min(u_xlat5.y, u_xlat26);
            u_xlat26 = (u_xlatb6.y) ? u_xlat5.x : u_xlat26;
            u_xlat5.x = min(u_xlat5.z, u_xlat26);
            u_xlat26 = (u_xlatb6.z) ? u_xlat5.x : u_xlat26;
            u_xlat5.x = min(u_xlat5.w, u_xlat26);
            u_xlat26 = (u_xlatb6.w) ? u_xlat5.x : u_xlat26;
            u_xlat4 = vec4(u_xlat26) * u_xlat4;
            u_xlatb5.xy = lessThan(u_xlat3.yxyy, vec4(0.0, 0.0, 0.0, 0.0)).xy;
            u_xlat4.xy = (u_xlatb5.y) ? u_xlat4.xw : u_xlat4.yz;
            u_xlat26 = (u_xlatb5.x) ? u_xlat4.x : u_xlat4.y;
            u_xlat3.xy = (-u_xlat3.zw) * vec2(0.5, 0.5) + abs(u_xlat3.xy);
            u_xlat3.xy = vec2(u_xlat26) + u_xlat3.xy;
            u_xlat19 = max(u_xlat3.y, u_xlat3.x);
            u_xlat19 = min(u_xlat19, 0.0);
            u_xlat3.xy = max(u_xlat3.xy, vec2(0.0, 0.0));
            u_xlat3.x = dot(u_xlat3.xy, u_xlat3.xy);
            u_xlat3.x = sqrt(u_xlat3.x);
            u_xlat3.x = u_xlat3.x + u_xlat19;
            u_xlat26 = (-u_xlat26) + u_xlat3.x;
            u_xlatb3 = 0.0>=u_xlat26;
            u_xlat3.x = u_xlatb3 ? 1.0 : float(0.0);
            u_xlat26 = u_xlat26 / _DsGlobals.x;
            u_xlat26 = (-u_xlat26) + 0.5;
            u_xlat26 = clamp(u_xlat26, 0.0, 1.0);
            u_xlat26 = (u_xlatb8) ? u_xlat26 : u_xlat3.x;
            u_xlat24 = min(u_xlat24, u_xlat26);
        }
        u_xlat8.x = u_xlat24 * u_xlat10;
        u_xlati16 = int(unity_DOTSInstancingF16_Metadata_DsShade) >> (31 & int(0x1F));
        u_xlati24 = int(unity_DOTSInstancingF16_Metadata_DsShade & 2147483647u);
        u_xlati0 = int(uint(u_xlati16) & uint(u_xlati0));
        u_xlatu0 = uint(u_xlati0) + uint(u_xlati24);
        u_xlatu0 = u_xlatu0 >> (4u & uint(0x1F));
        u_xlat0 = u_xlat8.x * unity_DOTSInstanceDataRaw[int(u_xlatu0)].x;
        u_xlat16_1.w = u_xlat0 * u_xlat2.x;
        SV_Target0 = u_xlat16_1;
    }
    return;
}

#endif
