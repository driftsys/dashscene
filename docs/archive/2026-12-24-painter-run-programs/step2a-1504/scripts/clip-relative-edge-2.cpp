// Float32 port of DrawRouting.ClipStateOf with the relative edge rule, against
// DsVertex's placement and DsClipCoverage. Counts inputs the test calls "none"
// that have clip coverage below 1 at a point of the quad. Second version: the
// pivot counts in `largest` (unless built with -DNO_PIVOT), half of the inputs
// are occlusion pieces with random grow bits, and an input has 1 to 3 clip boxes.
// usage: clip-relative-edge-2 <millions per case> <pivot: own|far> <log2 factor, 0 = edge > 0 only>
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
struct Box { F box[4], rad[4]; };
// q is the whole rect (x, y, w, h); p the piece's (left, top, right, bottom).
struct In { F q[4], p[4], out, piv[2], e; bool piece; int bits, n; Box b[3]; };
static F factor;
static bool none(const In&i){
  if(!(i.out>=0 && i.e>0)) return false;
  F l=i.q[0],t=i.q[1],r=l+i.q[2],b=t+i.q[3];
  if(i.piece){l=i.p[0];t=i.p[1];r=i.p[2];b=i.p[3];}
  F g=i.out+i.e; l-=g;t-=g;r+=g;b+=g;
  if(!(l<=r&&t<=b)) return false;
  for(int k=0;k<i.n;k++){ const Box&B=i.b[k];
    F bl=B.box[0],bt=B.box[1],br=bl+B.box[2],bb=bt+B.box[3];
    F big=max({fabsf(l),fabsf(t),fabsf(r),fabsf(b),fabsf(bl),fabsf(bt),fabsf(br),fabsf(bb)});
#ifndef NO_PIVOT
    big=max({big,fabsf(i.piv[0]),fabsf(i.piv[1])});
#endif
    if(!(i.e>big*factor)) return false;
    F rad=max({B.rad[0],B.rad[1],B.rad[2],B.rad[3]});
    bool in=l>=bl+i.e&&t>=bt+i.e&&r<=br-i.e&&b<=bb-i.e;
    bool clear=(l>=bl+rad&&r<=br-rad)||(t>=bt+rad&&b<=bb-rad);
    if(!(in&&clear)) return false; }
  return true;
}
static F cover1(const Box&i,F e,F px,F py){
  F hx=i.box[2]*.5f,hy=i.box[3]*.5f,cx=i.box[0]+hx,cy=i.box[1]+hy;
  F f=1,w=2*hx,h=2*hy; const F*R=i.rad;
  F top=R[0]+R[1],right=R[1]+R[2],bot=R[2]+R[3],left=R[3]+R[0];
  if(top>0)f=min(f,w/top); if(bot>0)f=min(f,w/bot); if(right>0)f=min(f,h/right); if(left>0)f=min(f,h/left);
  f=min(f,1.f); F x=px-cx,y=py-cy; bool T=y<0,L=x<0;
  F r=(T?(L?R[0]:R[1]):(L?R[3]:R[2]))*f;
  F qx=fabsf(x)-hx+r,qy=fabsf(y)-hy+r,mx=max(qx,0.f),my=max(qy,0.f);
  F d=min(max(qx,qy),0.f)+sqrtf(MADD(mx,mx,my*my))-r;
  return min(max(.5f-d/e,0.f),1.f);
}
static F cover(const In&i,F px,F py){F c=1;for(int k=0;k<i.n;k++)c=min(c,cover1(i.b[k],i.e,px,py));return c;}
int main(int c,char**v){
  long N=atof(v[1])*1e6; bool far_=!strcmp(v[2],"far"); int lg=atoi(v[3]); factor=lg?ldexpf(1,-lg):0;
  mt19937_64 g(20251225); auto U=[&](double a,double b){return a+(b-a)*(g()>>11)*0x1p-53;};
  auto step=[&](F x){int k=(int)U(-3,4);while(k>0){x=nextafterf(x,INFINITY);k--;}while(k<0){x=nextafterf(x,-INFINITY);k++;}return x;};
  long totN=0,totBad=0,shown=0,totP=0,totM=0;
  auto S2=[&]{return U(0,1)<.5?-1.:1.;};
  for(double scale: {1.,10.,100.,1300.,1e4,1e5}) {
    long nn=0,bad=0,small=0,np=0,nm=0; F worst=1; double worstRatio=0;
    for(long k=0;k<N;k++){ In i; i.n=1; Box&A=i.b[0];
      double W=scale*pow(10,U(-3,0)),H=scale*pow(10,U(-3,0));
      A.box[0]=S2()*U(0,scale); A.box[1]=S2()*U(0,scale); A.box[2]=W; A.box[3]=H;
      double P[2]; if(far_) for(double&p:P) p=S2()*1e5*pow(10,U(-3,0));
      double big=max<double>({fabs(A.box[0]),fabs(A.box[1]),fabs(A.box[0]+W),fabs(A.box[1]+H)});
#ifndef NO_PIVOT
      if(far_) big=max({big,fabs(P[0]),fabs(P[1])});
#endif
      // Edge widths from the limit to 2^14 times it, one third in the first octave.
      double lim=big*(double)(factor?factor:0x1p-16F);
      i.e=lim*(U(0,1)<.33?U(1,2):pow(2,U(0,14))); if(U(0,1)<.05) i.e=nextafterf((F)lim,INFINITY);
      // Small enough for the box to hold a quad; the test refuses it if that is below the limit.
      if(far_&&i.e>min(W,H)*.2) i.e=min(W,H)*U(.001,.2);
      i.out=U(0,1)<.4?0:U(0,1)<.5?i.e*U(0,4):W*U(0,.2);
      auto radii=[&](Box&B){double mr=min(B.box[2],B.box[3])*.5; int rk=U(0,4),one=U(0,4); for(int j=0;j<4;j++) B.rad[j]=rk==0?0:rk==1?(F)(mr*U(0,1.3)):rk==2?(j==one?(F)mr:0):(F)(mr*.5);};
      radii(A); F rad=max({A.rad[0],A.rad[1],A.rad[2],A.rad[3]});
      F gr=i.out+i.e; double L=A.box[0]+i.e+gr,T=A.box[1]+i.e+gr,R=A.box[0]+W-i.e-gr,B=A.box[1]+H-i.e-gr;
      if(U(0,1)<.5){L=max(L,(double)A.box[0]+rad+gr);R=min(R,(double)A.box[0]+W-rad-gr);} else {T=max(T,(double)A.box[1]+rad+gr);B=min(B,(double)A.box[1]+H-rad-gr);}
      if(!(R>L&&B>T)) continue;
      auto span=[&](double a,double b,F&x,F&y){double p=U(0,1)<.6?0:U(0,1),q=U(0,1)<.6?1:U(p,1); x=step(a+(b-a)*p); y=step(a+(b-a)*max(p,q));};
      span(L,R,i.p[0],i.p[2]); span(T,B,i.p[1],i.p[3]);
      i.piece=U(0,1)<.5; i.bits=(int)U(0,16);
      for(int a=0;a<2;a++){ F x0=i.p[a],x1=i.p[a+2];
        if(i.piece){ // the whole rect reaches past the piece, up to 100 times its size, on each edge that is cut
          double d=(double)x1-x0; if(!(i.bits>>a&1)) x0-=d*pow(10,U(-2,2)); if(!(i.bits>>(a+2)&1)) x1+=d*pow(10,U(-2,2)); }
        i.q[a]=x0; i.q[a+2]=x1-x0; i.piv[a]=far_?(F)P[a]:(F)(i.q[a]+i.q[a+2]*(U(0,1)<.3?0.:U(0,1))); }
      // Further boxes hug the grown quad, each edge within 3 floats of the test's limit or some way out.
      F l=i.piece?i.p[0]:i.q[0],t=i.piece?i.p[1]:i.q[1],r=i.piece?i.p[2]:i.q[0]+i.q[2],b=i.piece?i.p[3]:i.q[1]+i.q[3];
      int more=(int)U(0,3); for(int m=0;m<more;m++){ Box&C=i.b[i.n++];
        auto o=[&](double s){return U(0,1)<.6?0.:s*U(0,1);};
        double x0=l-gr-i.e-o(W),y0=t-gr-i.e-o(H),x1=r+gr+i.e+o(W),y1=b+gr+i.e+o(H);
        C.box[0]=step(x0);C.box[1]=step(y0);C.box[2]=step((F)(x1-C.box[0]));C.box[3]=step((F)(y1-C.box[1]));
        radii(C); if(U(0,1)<.5) for(F&q:C.rad) q=0; }
      if(!none(i)) continue; nn++; if(i.e<2*lim) small++; np+=i.piece; nm+=i.n>1;
      F mg=i.out+i.e, lo[2]={i.q[0]-mg,i.q[1]-mg},hi[2]={i.q[0]+i.q[2]+mg,i.q[1]+i.q[3]+mg};
      if(i.piece) for(int a=0;a<2;a++){ lo[a]=(i.bits>>a&1)?i.p[a]-mg:i.p[a]; hi[a]=(i.bits>>(a+2)&1)?i.p[a+2]+mg:i.p[a+2]; }
      F X[2]={i.piv[0]+(lo[0]-i.piv[0]),i.piv[0]+(hi[0]-i.piv[0])},Y[2]={i.piv[1]+(lo[1]-i.piv[1]),i.piv[1]+(hi[1]-i.piv[1])};
      F tx[4]={0,1,(F)U(0,1),(F)U(0,1)},ty[4]={0,1,(F)U(0,1),(F)U(0,1)}; F low=1;
      for(int a=0;a<4;a++)for(int c2=0;c2<4;c2++){
        F px=a<2?X[a]:MADD(X[1]-X[0],tx[a],X[0]),py=c2<2?Y[c2]:MADD(Y[1]-Y[0],ty[c2],Y[0]);
        low=min(low,cover(i,px,py)); }
      if(low<1){bad++; worst=min(worst,low); worstRatio=max(worstRatio,(double)i.e/big);
        if(shown++<4){ printf("  FAIL quad (%.9g, %.9g, %.9g, %.9g) piece %d bits %d (%.9g, %.9g, %.9g, %.9g) outset %.9g pivot (%.9g, %.9g) edge %.9g coverage %.6g",i.q[0],i.q[1],i.q[2],i.q[3],i.piece,i.bits,i.p[0],i.p[1],i.p[2],i.p[3],i.out,i.piv[0],i.piv[1],i.e,low);
          for(int m=0;m<i.n;m++) printf(" box (%.9g, %.9g, %.9g, %.9g) radii (%.9g, %.9g, %.9g, %.9g)",i.b[m].box[0],i.b[m].box[1],i.b[m].box[2],i.b[m].box[3],i.b[m].rad[0],i.b[m].rad[1],i.b[m].rad[2],i.b[m].rad[3]); puts(""); }}
    }
    printf("coordinates to %g (x2 with the box size): none %ld (pieces %ld, 2 or 3 boxes %ld, edge below twice the limit %ld), coverage below 1: %ld, lowest %.6g, largest failing edge/coordinate %.3g\n",scale,nn,np,nm,small,bad,worst,worstRatio); fflush(stdout);
    totN+=nn; totBad+=bad; totP+=np; totM+=nm;
  }
  printf("total none %ld (pieces %ld, 2 or 3 boxes %ld), failing %ld\n",totN,totP,totM,totBad);
}
