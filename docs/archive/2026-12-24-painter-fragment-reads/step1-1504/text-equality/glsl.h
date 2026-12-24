#include <cmath>
#include <cstring>
#include <cstdio>
#include <cstdint>
#include <cstdlib>
#include <random>
#include <type_traits>
#define VT(T,P) typedef T P##vec2 __attribute__((ext_vector_type(2))); typedef T P##vec3 __attribute__((ext_vector_type(3))); typedef T P##vec4 __attribute__((ext_vector_type(4)));
#define uint unsigned
VT(float,)
VT(int,i)
VT(unsigned,u)
typedef ivec2 bvec2; typedef ivec3 bvec3; typedef ivec4 bvec4;
template<class A> struct N{static const int n=1;};
template<> struct N<vec2>{static const int n=2;};template<> struct N<vec3>{static const int n=3;};template<> struct N<vec4>{static const int n=4;};
template<> struct N<ivec2>{static const int n=2;};template<> struct N<ivec3>{static const int n=3;};template<> struct N<ivec4>{static const int n=4;};
template<> struct N<uvec2>{static const int n=2;};template<> struct N<uvec3>{static const int n=3;};template<> struct N<uvec4>{static const int n=4;};
template<class S,class A> void push(S*o,int&k,int mx,A a){ if constexpr(N<A>::n==1){ if(k<mx)o[k++]=(S)a; } else for(int i=0;i<N<A>::n;i++) if(k<mx) o[k++]=(S)a[i]; }
template<class V,class S,class... A> V mk(A... a){ const int n=N<V>::n; S o[4]={}; int k=0; (push<S>(o,k,n,a),...); if(sizeof...(A)==1&&k==1) for(int i=1;i<n;i++)o[i]=o[0]; V v; for(int i=0;i<n;i++)v[i]=o[i]; return v; }
#define vec2(...) mk<vec2,float>(__VA_ARGS__)
#define vec3(...) mk<vec3,float>(__VA_ARGS__)
#define vec4(...) mk<vec4,float>(__VA_ARGS__)
#define ivec2(...) mk<ivec2,int>(__VA_ARGS__)
#define ivec3(...) mk<ivec3,int>(__VA_ARGS__)
#define ivec4(...) mk<ivec4,int>(__VA_ARGS__)
#define uvec2(...) mk<uvec2,unsigned>(__VA_ARGS__)
#define uvec3(...) mk<uvec3,unsigned>(__VA_ARGS__)
#define uvec4(...) mk<uvec4,unsigned>(__VA_ARGS__)
template<class T,class F> T bits(F f){T t; memcpy(&t,&f,4); return t;}
static float uintBitsToFloat(unsigned a){return bits<float>(a);}
static float intBitsToFloat(int a){return bits<float>(a);}
static int floatBitsToInt(float a){return bits<int>(a);}
static unsigned floatBitsToUint(float a){return bits<unsigned>(a);}
static float g_min(float a,float b){return b<a?b:a;}
static float g_max(float a,float b){return a<b?b:a;}
#define EL(n) \
static vec##n intBitsToFloat(ivec##n a){vec##n r;for(int i=0;i<n;i++)r[i]=bits<float>((int)a[i]);return r;} \
static ivec##n floatBitsToInt(vec##n a){ivec##n r;for(int i=0;i<n;i++)r[i]=bits<int>((float)a[i]);return r;} \
static uvec##n floatBitsToUint(vec##n a){uvec##n r;for(int i=0;i<n;i++)r[i]=bits<unsigned>((float)a[i]);return r;} \
static vec##n g_min(vec##n a,vec##n b){for(int i=0;i<n;i++)a[i]=g_min((float)a[i],(float)b[i]);return a;} \
static vec##n g_max(vec##n a,vec##n b){for(int i=0;i<n;i++)a[i]=g_max((float)a[i],(float)b[i]);return a;} \
static vec##n g_abs(vec##n a){for(int i=0;i<n;i++)a[i]=fabsf(a[i]);return a;} \
static float dot(vec##n a,vec##n b){float s=0;for(int i=0;i<n;i++)s+=a[i]*b[i];return s;} \
static vec##n clamp(vec##n a,float l,float h){for(int i=0;i<n;i++)a[i]=g_min(g_max((float)a[i],l),h);return a;} \
static vec##n clamp(vec##n a,vec##n l,vec##n h){return g_min(g_max(a,l),h);} \
static vec##n g_log2(vec##n a){for(int i=0;i<n;i++)a[i]=log2f(a[i]);return a;} \
static vec##n g_exp2(vec##n a){for(int i=0;i<n;i++)a[i]=exp2f(a[i]);return a;}
EL(2) EL(3) EL(4)
static float g_abs(float a){return fabsf(a);}
static float clamp(float a,float l,float h){return g_min(g_max(a,l),h);}
static float g_sqrt(float a){return sqrtf(a);}
static float inversesqrt(float a){return 1.0f/sqrtf(a);}
static float g_sin(float a){return sinf(a);}
static float g_cos(float a){return cosf(a);}
static float fract(float a){return a-floorf(a);}
static float g_log2(float a){return log2f(a);}
static float g_exp2(float a){return exp2f(a);}
#define min g_min
#define max g_max
#define abs g_abs
#define sqrt g_sqrt
#define sin g_sin
#define cos g_cos
#define log2 g_log2
#define exp2 g_exp2
template<class A,class B> ivec4 lessThan(A a,B b){ivec4 r=0;for(int i=0;i<N<A>::n;i++)r[i]=a[i]<b[i];return r;}
template<class A,class B> ivec4 greaterThanEqual(A a,B b){ivec4 r=0;for(int i=0;i<N<A>::n;i++)r[i]=a[i]>=b[i];return r;}
template<class A,class B> ivec4 equal_(A a,B b){ivec4 r=0;for(int i=0;i<N<A>::n;i++)r[i]=a[i]==b[i];return r;}
#define equal equal_
static int bitfieldInsert(int base,int ins,int off,int bitsn){unsigned m=(bitsn>=32?~0u:((1u<<bitsn)-1u))<<off; return (int)(((unsigned)base&~m)|(((unsigned)ins<<off)&m));}
struct Row{unsigned value[4];}; static Row zero_row;
struct Buf{Row r[256];int n=0; Row&operator[](int i){ if(i<0||i>=n){zero_row=Row{};return zero_row;} return r[i];}};
struct Inst{unsigned value[20];}; static Inst _DsInstances_buf[8];
static Buf _DsPaints_buf,_DsStrokes_buf,_DsGlyphs_buf,_DsClipBoxes_buf,_DsExtents_buf;
static vec4 _DsGlobals; static float _DsCutoff; static int _DsFirstInstance;
static vec4 hlslcc_mtx4x4unity_MatrixVP[4],hlslcc_mtx4x4unity_ObjectToWorld[4];
static vec4 unity_DOTSInstanceDataRaw[1024],unity_DOTSInstancing_IndirectInstanceVisibilityRaw[1024];
struct Vis{uvec4 VisibleData;}; static Vis unity_DOTSVisibleInstances[256];
static vec4 _MainLightColor,_MainLightPosition,unity_DOTS_SHAr,unity_DOTS_SHAg,unity_DOTS_SHAb,unity_DOTS_SHBr,unity_DOTS_SHBg,unity_DOTS_SHBb,unity_DOTS_SHC;
static unsigned unity_DOTSInstancingF16_Metadata_DsQuad,unity_DOTSInstancingF16_Metadata_DsCorners,unity_DOTSInstancingF16_Metadata_DsShade,unity_DOTSInstancingF16_Metadata_DsPivot,unity_DOTSInstancingU16_Metadata_DsPaint,unity_DOTSInstancingF48_Metadataunity_ObjectToWorld,unity_DOTSInstancingF128_Metadataunity_SHCoefficients;
static int gl_InstanceID,gl_VertexID; static vec4 gl_Position; static vec4 h_pos,h_other; static vec2 h_vs_TEXCOORD0,h_vs_TEXCOORD1;
static const int _DsGradientStrip=1,_DsAtlas=2;
static vec4 textureLod(int s,vec2 uv,float){ vec4 r; r.x=uv.x*0.7f+0.1f*s+(s==2?0.3f:0.0f); r.y=uv.y*0.9f+uv.x*0.05f+(s==2?0.45f:0.0f); r.z=uv.x*uv.y; r.w=1.0f-uv.x*0.3f; return r;}
static vec4 phase0_Output0_1;
static vec2 uintBitsToFloat(uvec2 a){vec2 r;for(int i=0;i<2;i++)r[i]=bits<float>((unsigned)a[i]);return r;}
static vec3 uintBitsToFloat(uvec3 a){vec3 r;for(int i=0;i<3;i++)r[i]=bits<float>((unsigned)a[i]);return r;}
static vec4 uintBitsToFloat(uvec4 a){vec4 r;for(int i=0;i<4;i++)r[i]=bits<float>((unsigned)a[i]);return r;}
#define discard do{SV_Target0=(vec4)-7.0f;return;}while(0)
