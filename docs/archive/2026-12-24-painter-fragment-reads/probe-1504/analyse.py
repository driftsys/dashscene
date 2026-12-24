"""Tables from raw/r*/run.log. usage: analyse.py [round ...]"""
import sys,os,glob
L=os.path.dirname(os.path.abspath(__file__)); V={}
rounds=sys.argv[1:] or ['1','2']
for r in rounds:
    for l in open(f'{L}/raw/r{r}/run.log'):
        f=l.rstrip().split('|')
        if len(f)>6 and f[0]==r: V.setdefault((f[1].split()[1],f[2]),{})[r]=float(f[3])
floors=[x for (d,a),v in V.items() if a=='none' for x in v.values()]; F=sum(floors)/len(floors)
print(f'floor {F:.3f} ms, {len(floors)} readings, {min(floors):.3f}..{max(floors):.3f}')
arms=[a for a in 'a b c d h e f r k canvas'.split() if any(k[1]==a for k in V)]
A={'S1':1.2335,'RR1':1.2335,'G1':1.2335,'A6':7.401}
print('above floor, per round and mean; arms also ms/Mpx'); worst=(0,)
for d in ('S1','RR1','G1','A6','surfaces','typography','layout'):
    for a in arms:
        v=V.get((d,a))
        if not v: continue
        m=sum(v.values())/len(v)-F; sp=max(v.values())-min(v.values()); worst=max(worst,(sp,d,a))
        print(f'{d:11}{a:7}',' / '.join(f'{x-F:.2f}' for x in v.values()),f'mean {m:.2f} abs {m+F:.2f} spread {sp:.3f}',f'rate {m/(A[d]*(0.9981 if a=="canvas" else 1)):.2f}' if d in A else '')
print('largest spread',worst)
