from collections import Counter
import tables as t
from pathlib import Path
import sys
runs=dict(l.split() for l in t.raw(t.O,'b-accepted').splitlines())
print('\n## APK B\n')
print('Optimized frame pacing off, Vulkan, surfaces, painter. SHA-256 `'+(t.O/'apks/b.sha256').read_text().split()[0]+'`. Only B ran in Part 3. Boost remains closed with no valid result. See [accepted attempts](b-accepted).\n')
print('Values give minimum / median / p90 / maximum under the [frozen rules](RULES.md). Camera measures Update entry to camera begin. Seen measures the preceding wait from deadline to Update.\n')
print('|Interval|Metric|Count|ms|60 Hz periods|\n|---|---|---:|---|---|')
def fmt(v): return ' / '.join(f'{x:.4f}' for x in v)
extra=[]
details=['','APK B','Time values in per-advance rows are seconds. Phase is frame modulo interval. Poll timestamps are epoch seconds. See b-votes.csv for all buckets.']
for key,name in runs.items():
    d=t.O/'logs'/name
    n=int(key.split('-')[-1])
    if 'delay' not in key: continue
    a=t.delay(d,n)
    for m in ['seen','camera','ten','pre','post','settled']:
        x=a[m]
        if isinstance(x,str): print(f'|{n}|{m}|0/20|unobserved|unobserved|')
        else: print(f"|{n}|{m}|{x['count']}{'' if m=='settled' else '/20'}|{fmt(x['ms'])}|{fmt(x['periods'])}|")
    for r in a['rows']: r['scheduledPhase']=r['due']%1
    details.append(f'{name} {a}')
    extra.append(f"- Interval {n} had {len(a['votes'])} polls with maximum spacing {a['maxPollGap']:.4f} s. Frame residues and counts were `{dict(Counter(r['phase'] for r in a['rows']))}`.")
print()
print(*extra,sep='\n')
print('\n[Poll counts](logs/b-vote-counts.txt) include all accumulated buckets. An empty tuple means unavailable. [Every bucket](b-votes.csv) and [scheduled phases](tables.txt) are retained. The settled vote below comes from the cost dump.\n')
print('One window per interval. CPU and Unity GPU in ms/s. Each value is the single observation, so mean, minimum and maximum coincide.\n')
print('|Interval|Vote Hz|CPU|GPU|Camera/s|Updates/s|Wall s|Unity s|\n|---|---|---|---|---|---|---|---|')
for key,name in runs.items():
    if 'cost' not in key: continue
    d=t.O/'logs'/name
    n=int(key.split('-')[-1])
    a=t.cost(d,n,False)
    v=t.vote(t.raw(d,'sf'))
    details.append(f'{name} {a} vote Hz {v}')
    print(f'|{n}|{v}|'+''.join(f'{a[k]:.6f}|' for k in ['cpu','gpu','render','updates','seconds','unitySeconds']))
Path(sys.argv[1]).write_text('\n'.join(details)+'\n')
