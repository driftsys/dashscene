# Issue #1509, step 5: the four edges of the grid rects in a painter `layout` picture against
# the geometry `build` in corpus/showcase/src/layout.rs gives. usage: mac-edges.py <png>
import sys, math
import numpy as np
from PIL import Image
im=np.asarray(Image.open(sys.argv[1]).convert('RGB')).astype(float); H,W=im.shape[:2]; print(W,'x',H)
unit=min(W/960,H/600); m,g,pg=30*unit,16*unit,10*unit
col=W-2*m; stack=H-2*m-2*g; top=m+stack*.34+g+pg; row=(stack*.5-3*pg)/2; c0=140*unit
f=(col-4*pg-c0)/3; x1=m+pg+c0+pg
R={'wide':(x1,top,col-3*pg-c0,row),'one':(x1,top+row+pg,f,row),'two':(x1+f+pg,top+row+pg,120*unit,40*unit),'tall':(m+pg,top,c0,2*row+pg)}
def tr(v):
    a=abs(v)
    if a==0: return 0.
    s=2.**(math.floor(math.log2(a))-10); return math.floor(a/s)*s
for n,(x,y,w,h) in R.items():
    cx,cy=x+w/2,y+h/2; mx,my=int(cx),int(cy); ins=im[my,mx]
    for e,ax,edge,s in (('top',1,y,-1),('bottom',1,y+h,1),('left',0,x,-1),('right',0,x+w,1)):
        c,hh=((cx,w/2),(cy,h/2))[ax]
        for p in (math.floor(edge)-1,math.floor(edge),math.floor(edge)+1):
            v=p+.5-c; ex=max(0,min(1,.5-(abs(v)-hh))); md=max(0,min(1,.5-(tr(v)-hh))); lo=max(0,min(1,.5-(tr(abs(v)-1e-4)-hh)))
            if ex in (0,1) and md==ex and lo==ex: continue
            got=set()
            for i in range(-20,21):
                q=im[p,mx+i] if ax else im[my+i,p]; o=im[int(math.floor(edge))+4*s,mx+i] if ax else im[my+i,int(math.floor(edge))+4*s]
                k=int(np.argmax(abs(ins-o))); got.add(round((q[k]-o[k])/(ins[k]-o[k]),3))
            print(f'{n:5}{e:7} pixel {p:5} edge {edge:9.3f}  exact {ex:.3f}  model {md:.3f}/{lo:.3f}  picture {sorted(got)}')
