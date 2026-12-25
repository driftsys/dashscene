"""Tables from raw/r*/run.log. usage: analyse.py [round ...]"""
import sys,os
L=os.path.dirname(os.path.dirname(os.path.abspath(__file__))); V={}; N={}; P={}
rounds=sys.argv[1:] or ['1','2']
for r in rounds:
    for l in open(f'{L}/raw/r{r}/run.log'):
        f=l.rstrip().split('|')
        if len(f)>6 and f[0]==r: V.setdefault((f[1].split()[1],f[2]),{})[r]=float(f[3]); N[f[1].split()[1],f[2]]=f[8].split(':')[0]; import statistics; P.setdefault((f[1].split()[1],f[2]),[]).extend(map(float,f[9].split()[1:]))
fl=[x for (d,a),v in V.items() if a=='none' for x in v.values()]; F=sum(fl)/len(fl) if fl else .69
print(f'floor {F:.3f} ms, {len(fl)} readings, {min(fl or [0]):.3f}..{max(fl or [0]):.3f}')
A={'S1':1.2312,'RR1':1.2312,'G1':1.2312,'A6':7.3872}; w=(0,)
C=lambda d:sum(V[d,'canvas'].values())/len(V[d,'canvas']) if (d,'canvas') in V else float('nan')
for d in ('S1','RR1','G1','A6','surfaces','typography','layout'):
    for a in 'a a0 d e de dc ec xc xc2 xf xg k kx kg canvas none'.split():
        v=V.get((d,a))
        if not v: continue
        m=sum(v.values())/len(v); s=max(v.values())-min(v.values()); w=max(w,(s,d,a))
        print(f'{d:11}{a:7}',' / '.join(f'{x:.3f}' for x in v.values()),f' mean {m:.3f} median-of-p50 {statistics.median(P[d,a]):.3f} spread {s:.3f} draws {N[d,a]:3}',f'rate {(m-F)/A[d]:.3f}' if d in A else f'to Canvas {m-C(d):+.3f} ms, x{m/C(d):.2f}')
print('largest spread',w)
