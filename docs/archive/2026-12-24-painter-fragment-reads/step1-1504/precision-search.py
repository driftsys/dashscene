import numpy as np, itertools, math
def rtn(v): return float(np.float16(v))
def rtz(v):
    h=np.float16(v)
    if abs(float(h))>abs(v): h=np.nextafter(h,np.float16(0))
    return float(h)
Q=dict(x=342.0,y=411.696,w=1926.0,h=201.6)
def cov(px,py,modes,ops,r=8.64):
    # ops: subset of steps evaluated at 16 bits
    R=lambda n,v: (modes[n](v) if n in ops else v)
    qx,qy,qw,qh=[R('quad',Q[k]) for k in 'xywh']
    hx,hy=R('half',qw*.5),R('half',qh*.5)
    cx,cy=R('centre',qx+hx),R('centre',qy+hy)
    px,py=R('local',px),R('local',py)
    dx,dy=R('delta',px-cx),R('delta',py-cy)
    ax,ay=R('q',abs(dx)-hx),R('q',abs(dy)-hy)
    rr=R('rad',r)
    ax2,ay2=R('qr',ax+rr),R('qr',ay+rr)
    d=min(max(ax2,ay2),0)+math.hypot(max(ax2,0),max(ay2,0))
    d=R('d',d-rr)
    c=R('cov',0.5-d)
    return min(max(c,0),1)
steps=['quad','half','centre','local','delta','q','rad','qr','d','cov']
e=1e-3
res={}
for mode,name in ((rtn,'nearest'),(rtz,'trunc')):
    m={s:mode for s in steps}
    for n in range(0,len(steps)+1):
        for ops in itertools.combinations(steps,n):
            t=cov(1500.5,411.5,m,ops); b=cov(1500.5,613.5,m,ops)
            r=(cov(2268.5-e,500.5,m,ops),cov(2268.5+e,500.5,m,ops)); l=(cov(341.5,500.5,m,ops),cov(342.5,500.5,m,ops))
            ok_t=abs(t-.357)<.009; ok_b=abs(b-.298)<.009; ok_r=min(r)<.02 and abs(max(r)-.5)<.02; ok_l=l[0]<.02 and l[1]>.98
            res[(name,ops)]=(t,b,r,l,ok_t,ok_b,ok_r,ok_l)
if __name__=="__main__":
    full=[k for k,v in res.items() if all(v[4:])]
    print('all four edges:',len(full)); [print(k,[round(x,4) if not isinstance(x,tuple) else tuple(round(y,3) for y in x) for x in res[k][:4]]) for k in full[:25]]
    print('right only:',sum(v[6] for v in res.values()),'top+bottom:',sum(v[4] and v[5] for v in res.values()))
