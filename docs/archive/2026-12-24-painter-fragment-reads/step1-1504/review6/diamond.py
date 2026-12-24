import sys; sys.path.insert(0,'docs/archive/2026-12-24-painter-fragment-reads/step1-1504/review6')
from p3 import *; import math
W,H=2340.,1080.;u=min(W/960,H/600);margin=28*u;hh=74*u;gap=16*u;gt=margin+hh+gap;gw=W-2*margin;gh=H-gt-margin
tile=max(1,math.floor(min((gw-gap*5)/6,(gh-gap*2)/3))); x0=margin+4*(tile+gap); print('tile',tile,'x',x0,'y',gt)
A=np.array([.14,.68,.62]);B=np.array([.52,.36,.86])
b,f=rd('before','surfaces'),rd('float','surfaces')
x0f,y0f=x0,gt
strip=np.round((A+(B-A)*((np.arange(256)+.5)/256)[:,None])*255)
def samp(t,trunc=False):
    c=np.clip(t*256-.5,0,255);i=np.floor(c).astype(int);j=np.minimum(i+1,255);w=(c-i)[...,None];v=(strip[i]*(1-w)+strip[j]*w)/255
    if trunc: v=v.astype(np.float32); m,e=np.frexp(v); v=np.ldexp(np.floor(m*2048)/2048,e)
    return v*255
from collections import defaultdict
ys,xs=np.mgrid[int(gt)+3:int(gt+tile)-3,int(x0)+3:int(x0+tile)-3]
t=(np.abs(xs+.5-x0-tile/2)+np.abs(ys+.5-gt-tile/2))/(tile/2)
k=t<.985
print('px',k.sum())
for name,im,tr in (('before',b,False),('before',b,True),('float',f,False),('float',f,True)):
    v=np.floor(samp(t,tr)+.5); e=im[ys,xs]-p3(v); r=np.abs(e)[k]
    print(name,'trunc16' if tr else 'full','max|P3 err|',r.max().round(3),'mean',r.mean().round(4),'frac>.55',(r.max(-1)>.55).mean().round(5))
d=f-b; m=(np.abs(d).max(2)>1); yy,xx=np.nonzero(m)
tt=(np.abs(xx+.5-x0-tile/2)+np.abs(yy+.5-gt-tile/2))/(tile/2)
print('t at 108',tt.min(),tt.max()); 
for z in sorted(set(np.round(tt,6)))[:4]: print(z,'exact sRGB',(A+(B-A)*z)*255,'strip',samp(np.array(z)),'trunc',samp(np.array(z),True))
# colour runs near
T0=tt.mean()
for dt in range(-6,7):
    z=T0+dt/(tile/2); s=k&(np.abs(t-z)<1e-4)
    print(round(z,5),'exact',np.round((A+(B-A)*z)*255,2),'strip',np.round(samp(np.array(z)),3),'before',Counter(map(tuple,b[ys,xs][s].tolist())).most_common(2),'float',Counter(map(tuple,f[ys,xs][s].tolist())).most_common(2))
