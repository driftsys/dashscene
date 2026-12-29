"""The typography transition row of RULES.md, from the logs. usage: table.py [logs folder of another session with r{n}-transition-{renderer}]"""
import os, statistics as st, sys
sys.dont_write_bytecode = True
D = os.path.dirname(os.path.abspath(__file__)); sys.path.insert(0, D)
import read
LOGS = sys.argv[1] if len(sys.argv) > 1 else os.path.dirname(D) + '/logs'; A = 1000 / 60 / 100; Q = ('GPU', 'CPU', 'SUM'); R = ('painter', 'canvas')
X = {}
for n in range(1, 7):
    for r in R:
        o, why = read.cost(f'{LOGS}/r{n}-transition-{r}', r, 'transition'); k = o['typography']
        X[n, r] = dict(GPU=k['gpu'], CPU=k['cpu']['primary'], SUM=k['gpu'] + k['cpu']['primary'], unread=k['unread'], frames=k['frames'], composed=k['dump']['composed'], missed=k['dump']['missed'])
        if why: print('REFUSED', n, r, why)
print('round renderer  GPU    CPU    SUM    unread/frames composed missed')
for (n, r), k in X.items(): print(f"{n}     {r:8} {k['GPU']:.3f} {k['CPU']:.3f} {k['SUM']:.3f}  {k['unread']}/{k['frames']}  {k['composed']} {k['missed']}")
for q in Q:
    v = {r: [X[n, r][q] for n in range(1, 7)] for r in R}; m = {r: st.mean(v[r]) for r in R}; band = max(max(v[r]) - min(v[r]) for r in R)
    d = [p - c for p, c in zip(v['painter'], v['canvas'])]; x = st.mean(d)
    print(f"{q}: painter {m['painter']:.3f} canvas {m['canvas']:.3f} difference {x:+.3f} band {band:.3f} SE {st.stdev(d) / 6 ** .5:.3f} painter above in {sum(i > 0 for i in d)} of 6: {'met' if x <= A else 'failed' if x > A + band else 'no result'}")
