from collections import Counter
import tables as t
import statistics as s
import re
O=t.O
runs=dict(l.split() for l in t.raw(O,'accepted').splitlines())
print('# Pixel 5 wake measurements for #1522\n')
print('Vulkan, painter, surfaces. A uses optimized frame pacing. B disables it. Boost uses A. All times use Unity realtime unless marked epoch. Camera begin measures rendering. No buffer identity links these observations to visible presentation.\n')
print('## Delay distributions\n')
print('Each row gives count and minimum / median / nearest-rank p90 / maximum. Seen measures deadline to Update. Camera and ten measure from that Update to first camera and start of ten nominal 60 Hz renders. Pre and post give the largest Update gap in each three-second window. Settled pools individual idle gaps. See [rules](RULES.md) and [raw tables](tables.txt).\n')
print('|Launch|Metric|Count|ms|60 Hz periods|\n|---|---|---:|---|---|')
def fmt(v): return ' / '.join(f'{x:.4f}' for x in v)
extra=[]
cost={}
for k,d in runs.items():
    path=O/'logs'/d
    n=int(k.split('-')[-1])
    if not k.startswith('delay'):
        cost[k]=t.cost(path,n,False)
        continue
    a=t.delay(path,n)
    for m in ['seen','camera','ten','pre','post','settled']:
        x=a[m]
        if isinstance(x,str): print(f'|{k}|{m}|0/20|unobserved|unobserved|')
        else: print(f"|{k}|{m}|{x['count']}{'' if m=='settled' else '/20'}|{fmt(x['ms'])}|{fmt(x['periods'])}|")
    rows=a['rows']
    votes=Counter(v for _,v in a['votes'])
    phases=Counter(r['phase'] for r in rows)
    extra.append(f"- {k} had {len(a['votes'])} polls, maximum spacing {a['maxPollGap']:.4f} s. First matching bucket only, Hz with counts {dict(votes)} (None means unavailable). Frame modulo interval with counts {dict(phases)}. Scheduled phases in seconds within the Unity second follow in order. "+', '.join(f"{r['due']%1:.4f}" for r in rows))
print('\n## Votes and phase\n')
print('\n'.join(extra))
print('\n## Costs\n\nArithmetic means [range] in ms/s and frames/s. GPU uses summed completed Unity timings with pipeline lag. Boost has one window.\n')
print('|Interval|CPU|GPU|Camera|Updates|\n|---|---|---|---|---|')
refs=[]
for n in [1,2,4,6,12,60,'boost']:
    rows=[v for k,v in cost.items() if (k.startswith('r') and k.endswith('-'+str(n))) or (n=='boost' and k.startswith('cost'))]
    if not rows: continue
    cells=[]
    for field in ['cpu','gpu','render','updates']:
        v=[r[field] for r in rows]
        cells.append(f'{s.mean(v):.6f} [{min(v):.6f}, {max(v):.6f}]')
        if n in [1,60] and field!='updates':
            ref=[r[field] for r in t.baseline(n)]
            refs.append(f'- {n} {field} changed by {s.mean(v)-s.mean(ref):+.8f}, current mean {"inside" if min(ref)<=s.mean(v)<=max(ref) else "outside"} previous range [{min(ref):.8f}, {max(ref):.8f}].')
    print('|',n,'|','|'.join(cells),'|')
print('\n## Comparison with Wave 19\n')
print('\n'.join(refs))
