import re, statistics as st, sys
from pathlib import Path
import read
O=Path(__file__).resolve().parents[1]
def raw(d,k):
    return (d/k).read_text(errors='replace')
def snapshot(d,k):
    lines=raw(d,k).splitlines()
    def stat(line):
        a,b=line.rsplit(')',1)
        f=b.split()
        return (a.split()[0],f[19]),(a,int(f[11])+int(f[12]))
    return float(lines[0]),stat(lines[1]),dict(stat(l) for l in lines[2:] if re.match(r'^\d+ \(',l))
def cost(d):
    t,p,a=snapshot(d,'start')
    u,q,b=snapshot(d,'end')
    dt=u-t
    assert p[0]==q[0] and 24.9<=dt<=26
    scale=1000/int(raw(d,'hz'))/dt
    (d/'threads.txt').write_text(''.join(f'{a[k][0]}) {(b[k][1]-a[k][1])*scale:.6f}\n' for k in a.keys()&b.keys()))
    rows=[list(map(float,l.split('[probe] totals ')[1].split())) for l in raw(d,'player.log').splitlines() if '[probe] totals ' in l and t<=float(l.split()[0])<=u]
    x,y=rows[0],rows[-1]
    span=y[0]-x[0]
    assert span>=23.5
    sf=raw(d,'sf')
    def field(name,s=sf):
        m=re.search(r'^'+name+r' = ([\d.]+)',s,re.M)
        return float(m[1]) if m else float('nan')
    layer=next((v for v in sf.split('layerName = ') if read.APP in v.splitlines()[0] and '(BLAST)' in v.splitlines()[0]),'')
    h=re.search(r'renderEngineTiming histogram is as below:\n(.*)',sf)
    engine=field('averageRenderEngineTiming')*sum(read.hist(h[1]).values())/dt if h else float('nan')
    rate=lambda i:(y[i]-x[i])/span
    n,m=field('totalFrames'),field('missedFrames')
    assert n>=0 and m>=0
    return dict(cpu=(q[1][1]-p[1][1])*scale,gpu=rate(3),render=rate(1),composed=n,missed=m,present=field('totalFrames',layer)/dt,averageFPS=field('averageFPS',layer),engine=engine,updates=rate(5),samples=rate(2),display=n/dt,seconds=dt,unitySeconds=span)
def delay(d, diagnostic=False):
    pending=None
    pairs=[]
    for l in raw(d,'player.log').splitlines():
        if '[probe] advance ' in l:
            assert pending is None
            f,t,w,g=l.split('advance ')[1].split()
            assert float(g)>=2
            pending=float(l.split()[0]),int(f),float(t),w
        if '[probe] render ' in l and pending:
            f,t,w=l.split('render ')[1].split()
            e,i,j,p=pending
            pairs.append((e,int(f)-i,1000*(float(t)-j),p,w))
            pending=None
            if len(pairs)==20: break
    assert diagnostic or len(pairs)==20
    offset=0
    if (d/'clock-start').exists():
        offsets=[]
        for k in ['clock-start','clock-end']:
            u,r=map(int,re.search(r'Uptime: (\d+) Realtime: (\d+)',raw(d,k)).groups())
            offsets.append((r-u)/1000)
        assert abs(offsets[0]-offsets[1])<.002
        offset=st.mean(offsets)
    stamps=[]; presents=set()
    for l in raw(d,'latency').splitlines():
        v=l.split()
        if len(v)==4 and v[0]=='clock':
            stamps.append(((float(v[1])+float(v[3]))/2,float(v[2])))
        if len(v)==3 and all(x.isdigit() for x in v) and 0<int(v[1])<2**63-1:
            presents.add(int(v[1])/1e9)
    result=[]
    for e,i,j,p,w in pairs:
        epoch,up=min(stamps,key=lambda a:abs(a[0]-e))
        tick=up-offset+e-epoch
        proxy=min((1000*(v-tick) for v in presents if tick<=v<tick+1),default=float('nan'))
        result.append((i,j,proxy,p,w))
    return result
def report():
    data={}
    for line in raw(O,'accepted').splitlines():
        name,folder=line.split()
        d=O/'logs'/folder
        if name.startswith('delay'): continue
        data[name]=cost(d)
        print(name,data[name])
    def show(label,rows):
        print(label,'mean [min,max]')
        for k in rows[0]:
            a=[r[k] for r in rows]
            print(k,st.mean(a),min(a),max(a))
    for renderer in ['painter','none']:
        a,b=([data[f'r{i}-{renderer}-{n}'] for i in range(1,7)] for n in [1,60])
        show(renderer+' 1',a); show(renderer+' 60',b)
        show(renderer+' difference',[{k:y[k]-x[k] for k in x} for x,y in zip(a,b)])
    if 'delay-60' not in raw(O,'accepted').split():
        print('No accepted delay-60 series. See diagnostics below.')
        return
    dist=[]
    for n in [1,60]:
        d=O/'logs'/dict(l.split() for l in raw(O,'accepted').splitlines())[f'delay-{n}']
        rows=delay(d)
        print(n,rows)
        stats=[[fn(v) for fn in (min,st.median,max)] if all(x==x for x in v) else [float('nan')]*3 for v in list(zip(*rows))[:3]]
        print('frames, camera ms, next present proxy ms',stats)
        dist.append(stats)
    print('60 minus 1 in periods',[[.06*(y-x) for x,y in zip(a,b)] for a,b in zip(dist[0][1:],dist[1][1:])])
if __name__=='__main__': report()
