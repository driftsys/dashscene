// Float32 port of DrawRouting.ClipStateOf with the relative edge rule, against
// DsVertex's placement and DsClipCoverage. Counts inputs the test calls "none"
// that have clip coverage below 1 at a point of the quad.
// usage: clip-relative-edge <millions per case> <pivot: own|far> <log2 factor, 0 = edge > 0 only>
#include <cmath>
#include <cstdio>
#include <cstdlib>
#include <cstring>
#include <random>
#include <algorithm>
using namespace std; typedef float F;
#ifdef FUSED
#define MADD(a,b,c) fmaf(a,b,c)
#else
#define MADD(a,b,c) ((a)*(b)+(c))
#endif
struct In { F q[4], out, piv[2], box[4], rad[4], e; bool piece; int bits; };
static F factor;
static bool none(const In&i){
  if(!(i.out>=0 && i.e>0)) return false;
  F l=i.q[0],t=i.q[1],r=l+i.q[2],b=t+i.q[3];
  F g=i.out+i.e; l-=g;t-=g;r+=g;b+=g;
  if(!(l<=r&&t<=b)) return false;
  F bl=i.box[0],bt=i.box[1],br=bl+i.box[2],bb=bt+i.box[3];
  F big=max({fabsf(l),fabsf(t),fabsf(r),fabsf(b),fabsf(bl),fabsf(bt),fabsf(br),fabsf(bb)});
  if(!(i.e>big*factor)) return false;
  F rad=max({i.rad[0],i.rad[1],i.rad[2],i.rad[3]});
  bool in=l>=bl+i.e&&t>=bt+i.e&&r<=br-i.e&&b<=bb-i.e;
  bool clear=(l>=bl+rad&&r<=br-rad)||(t>=bt+rad&&b<=bb-rad);
  return in&&clear;
}
static F cover(const In&i,F px,F py){
  F hx=i.box[2]*.5f,hy=i.box[3]*.5f,cx=i.box[0]+hx,cy=i.box[1]+hy;
  F f=1,w=2*hx,h=2*hy; const F*R=i.rad;
  F top=R[0]+R[1],right=R[1]+R[2],bot=R[2]+R[3],left=R[3]+R[0];
  if(top>0)f=min(f,w/top); if(bot>0)f=min(f,w/bot); if(right>0)f=min(f,h/right); if(left>0)f=min(f,h/left);
  f=min(f,1.f); F x=px-cx,y=py-cy; bool T=y<0,L=x<0;
  F r=(T?(L?R[0]:R[1]):(L?R[3]:R[2]))*f;
  F qx=fabsf(x)-hx+r,qy=fabsf(y)-hy+r,mx=max(qx,0.f),my=max(qy,0.f);
  F d=min(max(qx,qy),0.f)+sqrtf(MADD(mx,mx,my*my))-r;
  return min(max(.5f-d/i.e,0.f),1.f);
}
int main(int c,char**v){
  long N=atof(v[1])*1e6; bool far_=!strcmp(v[2],"far"); int lg=atoi(v[3]); factor=lg?ldexpf(1,-lg):0;
  mt19937_64 g(20251225); auto U=[&](double a,double b){return a+(b-a)*(g()>>11)*0x1p-53;};
  auto step=[&](F x){int k=(int)U(-3,4);while(k>0){x=nextafterf(x,INFINITY);k--;}while(k<0){x=nextafterf(x,-INFINITY);k++;}return x;};
  long totN=0,totBad=0,shown=0;
  for(double scale: {1.,10.,100.,1300.,1e4,1e5}) {
    long nn=0,bad=0,small=0; F worst=1; double worstRatio=0;
    for(long k=0;k<N;k++){ In i;
      double sx=U(0,1)<.5?-1:1, sy=U(0,1)<.5?-1:1;
      double W=scale*pow(10,U(-3,0)),H=scale*pow(10,U(-3,0));
      i.box[0]=sx*U(0,scale)-(sx>0?0:0); i.box[1]=sy*U(0,scale); i.box[2]=W; i.box[3]=H;
      F big=max({fabsf(i.box[0]),fabsf(i.box[1]),fabsf(i.box[0]+i.box[2]),fabsf(i.box[1]+i.box[3])});
      // Edge widths from just above the limit to 2^14 times it, log uniform; one third in the first octave.
      double lim=big*(lg?(double)factor:0x1p-16);
      i.e=lim*(U(0,1)<.33?U(1,2):pow(2,U(0,14))); if(U(0,1)<.05) i.e=nextafterf((F)lim,INFINITY);
      i.out=U(0,1)<.4?0:U(0,1)<.5?i.e*U(0,4):W*U(0,.2);
      double mr=min(W,H)*.5; int rk=U(0,4); for(int j=0;j<4;j++) i.rad[j]=rk==0?0:rk==1?(F)(mr*U(0,1.3)):rk==2?(j==(int)U(0,4)?(F)mr:0):(F)(mr*.5);
      F rad=max({i.rad[0],i.rad[1],i.rad[2],i.rad[3]});
      F gr=i.out+i.e; double L=i.box[0]+i.e+gr,T=i.box[1]+i.e+gr,Rr=i.box[0]+W-i.e-gr,B=i.box[1]+H-i.e-gr;
      // One axis clear of the corner squares, the other on the box's limits; each edge often within 3 floats of its limit.
      if(U(0,1)<.5){L=max(L,(double)i.box[0]+rad+gr);Rr=min(Rr,(double)i.box[0]+W-rad-gr);} else {T=max(T,(double)i.box[1]+rad+gr);B=min(B,(double)i.box[1]+H-rad-gr);}
      auto span=[&](double a,double b,F&x,F&w){double p=U(0,1)<.6?0:U(0,1),q=U(0,1)<.6?1:U(p,1); if(q<p)q=p; x=step(a+(b-a)*p); w=step((F)(a+(b-a)*q)-x);};
      if(!(Rr>L&&B>T)) continue;
      span(L,Rr,i.q[0],i.q[2]); span(T,B,i.q[1],i.q[3]);
      if(far_){i.piv[0]=(U(0,1)<.5?-1:1)*1e5*pow(10,U(-3,0));i.piv[1]=(U(0,1)<.5?-1:1)*1e5*pow(10,U(-3,0));}
      else {i.piv[0]=i.q[0]+i.q[2]*U(0,1);i.piv[1]=i.q[1]+i.q[3]*U(0,1);}
      if(!none(i)) continue; nn++; if(i.e<2*lim) small++;
      F m=i.out+i.e, lo[2]={i.q[0]-m,i.q[1]-m},hi[2]={i.q[0]+i.q[2]+m,i.q[1]+i.q[3]+m};
      F X[2]={i.piv[0]+(lo[0]-i.piv[0]),i.piv[0]+(hi[0]-i.piv[0])},Y[2]={i.piv[1]+(lo[1]-i.piv[1]),i.piv[1]+(hi[1]-i.piv[1])};
      F tx[4]={0,1,(F)U(0,1),(F)U(0,1)},ty[4]={0,1,(F)U(0,1),(F)U(0,1)}; F low=1;
      for(int a=0;a<4;a++)for(int b=0;b<4;b++){ // corners exactly; interior points by float interpolation
        F px=a<2?X[a]:MADD(X[1]-X[0],tx[a],X[0]),py=b<2?Y[b]:MADD(Y[1]-Y[0],ty[b],Y[0]);
        low=min(low,cover(i,px,py)); }
      if(low<1){bad++; if(low<worst)worst=low; worstRatio=max(worstRatio,(double)i.e/big);
        if(shown++<4) printf("  FAIL quad (%.9g, %.9g, %.9g, %.9g) outset %.9g pivot (%.9g, %.9g) box (%.9g, %.9g, %.9g, %.9g) radii (%.9g, %.9g, %.9g, %.9g) edge %.9g coverage %.6g\n",i.q[0],i.q[1],i.q[2],i.q[3],i.out,i.piv[0],i.piv[1],i.box[0],i.box[1],i.box[2],i.box[3],i.rad[0],i.rad[1],i.rad[2],i.rad[3],i.e,low);}
    }
    printf("coordinates to %g (x2 with the box size): none %ld (edge below twice the limit: %ld), coverage below 1: %ld, lowest %.6g, largest failing edge/coordinate %.3g\n",scale,nn,small,bad,worst,worstRatio); fflush(stdout);
    totN+=nn; totBad+=bad;
  }
  printf("total none %ld, failing %ld\n",totN,totBad);
}
