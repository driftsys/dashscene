from tables import O,raw,snapshot
import re,statistics as st
from collections import defaultdict
groups=defaultdict(list)
for l in raw(O,'accepted').splitlines():
    name,k=l.split()
    if name.startswith('delay'): continue
    d=O/'logs'/k
    assert '[showcase] drawable: 2340x1080' in raw(d,'player.log')
    assert all('Permission denied' in raw(d,'system-'+s) for s in ('start','end'))
    times=[]
    for s in ('start','end'):
        t=snapshot(d,s)[0]
        u,r=map(float,re.search(r'Uptime: (\d+) Realtime: (\d+)',raw(d,'system-'+s)).groups())
        times.append(t)
    stamps=sorted(set(int(v[1])/1e9 for line in raw(d,'latency').splitlines() if len(v:=line.split())==3 and v[1].isdigit() and 0<int(v[1])<2**63-1))
    # Use only the late portion to omit the initial animation and warmup.
    recent=[x for x in stamps if x>=stamps[-1]-20]
    rate=(len(recent)-1)/(recent[-1]-recent[0]) if len(recent)>1 else float('nan')
    threads=defaultdict(float)
    for line in raw(d,'threads.txt').splitlines():
        threads[line.split('(',1)[1].rsplit(')',1)[0]]+=float(line.split()[-1])
    rows=[list(map(float,l.split('[probe] totals ')[1].split())) for l in raw(d,'player.log').splitlines() if '[probe] totals ' in l and times[0]<=float(l.split()[0])<=times[1]]
    assert {r[6] for r in rows}=={float(name.split('-')[-1])}
    print(name,'camera, samples, GPU ms',*[rows[-1][i]-rows[0][i] for i in [1,2,3]],'recent presents, Hz',len(recent),rate,'max camera gap s',max(b[4]-a[4] for a,b in zip(rows,rows[1:])))
    groups[name[3:]].append((rate,threads['UnityMain'],threads['UnityGfxDeviceW']))
for key,rows in groups.items():
    print(key,'recent present Hz, UnityMain and UnityGfxDeviceW ms/s (mean, min, max)',[(st.mean(v),min(v),max(v)) for v in zip(*rows)])
