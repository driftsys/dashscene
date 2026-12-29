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
def cost(d,interval=None,write=True):
    t,p,a=snapshot(d,'start')
    u,q,b=snapshot(d,'end')
    dt=u-t
    assert p[0]==q[0] and 24.9<=dt<=26
    scale=1000/int(raw(d,'hz'))/dt
    if write: (d/'threads.txt').write_text(''.join(f'{a[k][0]}) {(b[k][1]-a[k][1])*scale:.6f}\n' for k in a.keys()&b.keys()))
    rows=[list(map(float,l.split('[probe] totals ')[1].split())) for l in raw(d,'player.log').splitlines() if '[probe] totals ' in l and t<=float(l.split()[0])<=u]
    assert interval is None or all(row[6]==interval for row in rows)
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
    head=sf.split('layerName = ')[0]
    n,m=field('totalFrames',head),field('missedFrames',head)
    assert n>=0 and m>=0
    return dict(cpu=(q[1][1]-p[1][1])*scale,gpu=rate(3),render=rate(1),composed=n,missed=m,present=field('totalFrames',layer)/dt,averageFPS=field('averageFPS',layer),engine=engine,updates=rate(5),samples=rate(2),display=n/dt,seconds=dt,unitySeconds=span)

def vote(sf):
    for block in sf.split('layerName = ')[1:]:
        if block.startswith('SurfaceView['+read.APP) and '(BLAST)' in block.splitlines()[0]:
            m=re.search(r'^frameRate = ([\d.]+)',block,re.M)
            if m: return float(m[1])

def summary(v):
    if not v: return 'unobserved'
    ms=[1000*x for x in (min(v),st.median(v),sorted(v)[(9*len(v)-1)//10],max(v))]
    return dict(count=len(v),ms=ms,periods=[x*.06 for x in ms])

def sustained(ts):
    for i in range(len(ts)-9):
        run=ts[i:i+10]
        if all(.008<=b-a<=.025 for a,b in zip(run,run[1:])) and abs(run[-1]-run[0]-.15)<=.010:
            return run[0]

def delay(d,n):
    log=raw(d,'player.log')
    assert '[probe] complete' in log,'timeout'
    polls=[]
    for block in re.split(r'^poll ',raw(d,'votes'),flags=re.M)[1:]:
        polls.append((float(block.split()[0]),vote(block)))
    assert len(polls)>1 and any(x is not None for t,x in polls),'missing votes'
    gap=max(b[0]-a[0] for a,b in zip(polls,polls[1:]))
    assert gap<=1,('poll gap',gap)
    u=[]; cameras=[]; starts=[]; settled=[]
    for line in log.splitlines():
        if '[probe] update ' in line:
            f,t,a,h,k,b,c,due=line.split('[probe] update ')[1].split()
            f,t,due=int(f),float(t),float(due)
            assert all(x in ('True','False') for x in (a,h,b,c))
            assert int(k)==(1 if h=='True' else n)
            if u:
                assert f==u[-1][0]+1 and t>=u[-1][1],'Update discontinuity'
                if not u[-1][2]: settled.append(t-u[-1][1])
            if due:
                assert a==h=='True' and due<=t and u and not u[-1][2]
                assert due-u[idle][1]>=2 and u[-1][1]<due
                starts.append((f,t,due,b,c,float(line.split()[0])))
            if h=='False' and (not u or u[-1][2]): idle=len(u)
            u.append((f,t,h=='True'))
        if '[probe] render ' in line:
            f,t,w=line.split('[probe] render ')[1].split()
            assert u and int(f)==u[-1][0] and float(t)>=u[-1][1]
            cameras.append(float(t))
    assert len(starts)==20 and settled
    rows=[]
    for i,(f,t,due,b,c,epoch) in enumerate(starts):
        end=starts[i+1][1] if i+1<len(starts) else u[-1][1]
        assert u[0][1]<=t-3 and end>=t+3 and polls[0][0]<=epoch<=polls[-1][0]
        cams=[x for x in cameras if t<=x<end]
        assert cams,'missing camera'
        ten=sustained(cams)
        def longest(lo,hi):
            return max(y[1]-x[1] for x,y in zip(u,u[1:]) if lo<=x[1]<hi)
        rows.append(dict(frame=f,phase=f%n,due=due,time=t,before=b,after=c,
                         seen=t-due,camera=cams[0]-t,pre=longest(t-3,t),
                         post=longest(t,t+3),ten=None if ten is None else ten-t))
    return dict(rows=rows,settled=summary(settled),maxPollGap=gap,votes=polls,
                **{k:summary([r[k] for r in rows if r[k]!=None]) for k in ('seen','camera','pre','post','ten')})

def baseline(n):
    old=O.parent/'probe-1522'
    folders=dict(l.split() for l in raw(old,'accepted').splitlines())
    return [cost(old/'logs'/folders[f'r{i}-painter-{n}'],n,False) for i in range(1,7)]

if __name__=='__main__':
    data={}
    for line in raw(O,'accepted').splitlines():
        key,folder=line.split()
        d=O/'logs'/folder
        n=int(key.split('-')[-1])
        if key.startswith('delay'): print(key,delay(d,n))
        else:
            data[key]=cost(d,n)
            print(key,data[key],vote(raw(d,'sf')))
    for n in (1,2,4,6,12,60):
        rows=[data[f'r{i}-painter-{n}'] for i in range(1,4)]
        old=baseline(n) if n in (1,60) else []
        for k in rows[0]:
            v=[r[k] for r in rows]
            print(n,k,st.mean(v),min(v),max(v))
            if old and k in ('cpu','gpu','render'):
                ref=[r[k] for r in old]
                print('reference',min(ref),max(ref),'within',min(ref)<=st.mean(v)<=max(ref),'delta',st.mean(v)-st.mean(ref))
