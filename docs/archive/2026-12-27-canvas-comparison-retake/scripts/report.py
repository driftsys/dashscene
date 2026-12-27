"""Every table of RESULTS.md, from logs/r<n>-* and logs/c<n>-*. usage: report.py <rounds, e.g. 1,2,3> > tables.txt"""
import os, re, sys
sys.dont_write_bytecode = True
D = os.path.dirname(os.path.abspath(__file__)); sys.path.insert(0, D); os.chdir(os.path.dirname(D))
import read
from read import SC, mean
N = [int(x) for x in sys.argv[1].split(',')]; ST = ['rest', 'transition']; PC = ['painter', 'canvas']; CN = ['primary', 'layer', 'composed', 'sum', 'player']
A = {}; ARMS = [(s, r) for s in ST for r in PC] + [('rest', 'none')]
for n in N:
    for s, r in ARMS:
        o, why = read.cost(f'logs/r{n}-{s}-{r}', r, s); assert not why, (n, s, r, why)
        for e in SC: A[n, s, r, e] = o[e]
C = {(n, s, r, e): read.cadence(f'logs/c{n}-{s}/{e}-{r}') for n in N for s in ST for r in PC + ['none'] for e in SC}
def spread(v): return max(v) - min(v)
def compare(p, c):
    d, band = mean(p) - mean(c), max(spread(p), spread(c)); return mean(p), mean(c), d, band
def gpu(d, band): return 'at or below' if d <= 0 else 'above by more than the band' if d > band else 'above, no result'
def cpu(d, band): return 'below' if d < -band else 'above' if d > band else 'no result'
def table(title, head, rows):
    print(f'\n## {title}\n\n| ' + ' | '.join(head) + ' |\n|' + ' --- |' * len(head)); [print('| ' + ' | '.join(map(str, r)) + ' |') for r in rows]
rd = [f'r{n}' for n in N]; rows = [(e, s) for e in SC for s in ST]
g = lambda e, s, r: [A[n, s, r, e]['gpu'] for n in N]
c = lambda e, s, r, k='primary': [A[n, s, r, e]['cpu'][k] for n in N]
k = lambda e, s, r: [C[n, s, r, e]['ready'] for n in N]
ok10 = lambda e, s: all(C[n, s, r, e]['panel']['ok'] for n in N for r in PC)
ok25 = lambda e, s: all(A[n, s, r, e]['panel']['ok'] for n in N for r in PC)
out = []
for e, s in rows:
    P, Q, d, b = compare(g(e, s, 'painter'), g(e, s, 'canvas')); x, y, dd, bb = compare(c(e, s, 'painter'), c(e, s, 'canvas'))
    out.append([e, s, f'{P:.3f}', f'{Q:.3f}', f'{d:+.3f}', f'{b:.3f}', gpu(d, b), 'passes' if ok10(e, s) else 'FAILS', 'passes' if ok25(e, s) else 'FAILS', f'{x:.3f}', f'{y:.3f}', f'{dd:+.3f}', f'{bb:.3f}', cpu(dd, bb)])
table('The six rows', 'scene,state,GPU painter,GPU Canvas,difference,band,GPU reads,panel 10 s,panel 25 s,CPU painter,CPU Canvas,difference,band,CPU reads'.split(','), out)
full = [(e, s, r) for e in SC for s in ST for r in PC + (['none'] if s == 'rest' else [])]
table('GPU, each round, ms', ['scene', 'state', 'renderer'] + rd + ['mean', 'spread'], [[e, s, r] + [f'{v:.3f}' for v in g(e, s, r)] + [f'{mean(g(e, s, r)):.3f}', f'{spread(g(e, s, r)):.3f}'] for e, s, r in full])
table('GPU, painter minus Canvas, each round', ['scene', 'state'] + rd, [[e, s] + [f'{a - b:+.3f}' for a, b in zip(g(e, s, 'painter'), g(e, s, 'canvas'))] for e, s in rows])
table('CPU, primary count, each round, ms', ['scene', 'state', 'renderer'] + rd + ['mean', 'spread'], [[e, s, r] + [f'{v:.3f}' for v in c(e, s, r)] + [f'{mean(c(e, s, r)):.3f}', f'{spread(c(e, s, r)):.3f}'] for e, s, r in full])
table('CPU, painter minus Canvas, each round, primary count', ['scene', 'state'] + rd, [[e, s] + [f'{a - b:+.3f}' for a, b in zip(c(e, s, 'painter'), c(e, s, 'canvas'))] for e, s in rows])
o = []
for e, s in rows:
    for q in CN:
        x, y, d, b = compare(c(e, s, 'painter', q), c(e, s, 'canvas', q)); o.append([e, s, q, f'{x:.3f}', f'{y:.3f}', f'{d:+.3f}', f'{b:.3f}', cpu(d, b)])
table('CPU under every count (sum: composed plus missed)', 'scene,state,count,painter,Canvas,difference,band,reads'.split(','), o)
table('Panel rate, 10 s window (D1): share above 17 ms, %, layer (display)', ['scene', 'state', 'renderer'] + rd + ['fps, least', 'dropped', 'test'],
      [[e, s, r] + [f"{C[n, s, r, e]['panel']['share']:.2f} ({C[n, s, r, e]['panel']['dshare']:.2f})" for n in N] + [f"{min(C[n, s, r, e]['dump']['fps'] for n in N):.1f}", sum(C[n, s, r, e]['dump']['dropped'] for n in N), 'passes' if all(C[n, s, r, e]['panel']['ok'] for n in N) else 'FAILS'] for e in SC for s in ST for r in PC + ['none']])
table('Panel rate, 25 s of the timed launches: share above 17 ms, %, layer (display)', ['scene', 'state', 'renderer'] + rd + ['fps, least', 'dropped', 'test'],
      [[e, s, r] + [f"{A[n, s, r, e]['panel']['share']:.2f} ({A[n, s, r, e]['panel']['dshare']:.2f})" for n in N] + [f"{min(A[n, s, r, e]['dump']['fps'] for n in N):.1f}", sum(A[n, s, r, e]['dump']['dropped'] for n in N), 'passes' if all(A[n, s, r, e]['panel']['ok'] for n in N) else 'FAILS'] for e, s, r in full])
o = []
for e, s in rows:
    P, Q, d, b = compare(k(e, s, 'painter'), k(e, s, 'canvas')); o.append([e, s, f'{P:.3f}', f'{Q:.3f}', f'{d:+.3f}', f'{b:.3f}', gpu(d, b), ' '.join(f'{v:.2f}' for v in k(e, s, 'painter')), ' '.join(f'{v:.2f}' for v in k(e, s, 'canvas')), min(C[n, s, r, e]['rows'] for n in N for r in PC)])
table('frameReady cadence, ms (decides only where the 10 s test fails)', 'scene,state,painter,Canvas,difference,band,reads,painter rounds,Canvas rounds,least rows'.split(','), o)
table('Unread GPU frames of the counted ones, each round', ['scene', 'state', 'renderer'] + rd + ['counted a round'], [[e, s, r] + [A[n, s, r, e]['unread'] for n in N] + [A[N[0], s, r, e]['frames']] for e, s, r in full])
o = []
for e, s in rows:
    u = lambda r: [n for n in N if A[n, s, r, e]['unread'] == 0]; p, q = u('painter'), u('canvas'); f = lambda r, w: [A[n, s, r, e]['gpu'] for n in w]; both = [n for n in p if n in q]
    o.append([e, s, p or 'none', q or 'none'] + ([f"{mean(f('painter', p)):.3f}", f"{mean(f('canvas', q)):.3f}", f"{mean(f('painter', p)) - mean(f('canvas', q)):+.3f}"] if p and q else ['none'] * 3) + [both or 'none', f"{mean(f('painter', both)) - mean(f('canvas', both)):+.3f}" if both else 'none'])
table('GPU, only rounds without unread frames', 'scene,state,painter rounds,Canvas rounds,painter,Canvas,difference,rounds where both have none,paired difference'.split(','), o)
o = []
for n in N:
    for s, r in ARMS:
        v = [A[n, s, r, e] for e in SC]
        o.append([f'r{n}-{s}-{r}', v[0]['lines'], 'sum' if v[0]['lines'] else 'layer'] + [f"{x['count']['layer']}/{x['count']['composed']}/{x['dump']['missed']}/{x['count']['player']:.0f}" for x in v] + ['/'.join(str(x['drawn']) for x in v), '/'.join(f"{len(x['windows'])}" for x in v), '/'.join(f"{len(x['refused_windows'])}" for x in v), '/'.join(f"{x['span']:.1f}" for x in v)])
table('Each launch: timeRecords lines, primary count, frames (layer/composed/missed/player), drawn, windows counted and refused, seconds', 'launch,lines,primary,surfaces,typography,layout,drawn,counted,refused,seconds'.split(','), o)
log = open('session.log').read(); b = [float(x) for x in re.findall(r'(?:cost|cadence) [rc]\d.*?battery ([\d.]+) C', log)]
print(f"\nbattery {min(b)} to {max(b)} C over {len(b)} readings; thermal values {sorted(set(re.findall(r'thermal (\d)', log)))}; pauses {log.count('PAUSE')}; refused: {re.findall(r'REFUSED (.*)', log)}")
