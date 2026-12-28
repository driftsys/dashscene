"""The verdict tables of this session. usage: verdict.py <rounds, e.g. 1,2,3,4,5,6> >> tables.txt
A is 1 % of the refresh period; the band is the larger of the two renderers' spreads between rounds."""
import os, re, sys
sys.dont_write_bytecode = True
D = os.path.dirname(os.path.abspath(__file__)); sys.path.insert(0, D); os.chdir(os.path.dirname(D))
import read; from read import SC, mean
N = [int(x) for x in sys.argv[1].split(',')]; ST, PC = ['rest', 'transition'], ['painter', 'canvas']; T = 1000 / 60; A = T / 100
R = {(n, s, r, e): v for n in N for s in ST for r in PC for e, v in read.cost(f'logs/r{n}-{s}-{r}', r, s)[0].items()}
C = {(n, s, r, e): read.cadence(f'logs/c{n}-{s}/{e}-{r}') for n in N for s in ST for r in PC for e in SC}
def num(v, sign=False):
    """Three decimals, and more when three would hide the sign of a value that is not zero."""
    d = 3; v = 0.0 if abs(v) < 1e-7 else v                    # below 1e-7 it is rounding in the arithmetic
    while v and round(v, d) == 0 and d < 9: d += 1
    return f'{v:{"+" if sign else ""}.{d}f}'
def spread(v): return max(v) - min(v)
def new(d, band): return 'met' if d <= A else 'failed' if d > A + band else 'no result'
def old(q, s, d, band):
    """D1 as it is on main at 7c3b399f."""
    if q == 'gpu': return 'met' if d <= 0 else 'failed' if d > band else 'no result'
    if s == 'rest': return 'met' if d <= band else 'failed'
    return 'met' if d < -band else 'failed' if d > band else 'no result'
def value(q, n, s, r, e, count='sum'): return R[n, s, r, e]['gpu'] if q == 'gpu' else R[n, s, r, e]['cpu'][count]
def row(q, e, s, count='sum'):
    p, c = ([value(q, n, s, r, e, count) for n in N] for r in PC); return p, c, mean(p) - mean(c), max(spread(p), spread(c))
def table(title, head, rows):
    print(f'\n## {title}\n\n| ' + ' | '.join(head) + ' |\n|' + ' --- |' * len(head))
    for r in rows: print('| ' + ' | '.join(map(str, r)) + ' |')
last = {}; part = None
for l in open('../../2026-12-27-canvas-comparison-retake/tables.txt'):
    if l.startswith('## '): part = {'GPU, each round, ms': 'gpu', 'CPU, primary count, each round, ms': 'cpu'}.get(l[3:].strip())
    f = [x.strip() for x in l.strip().strip('|').split('|')]
    if part and f[0] in SC: last[part, f[0], f[1], f[2]] = float(f[-2]), float(f[-1])
rows = [(e, s) for e in SC for s in ST]
for q in ('gpu', 'cpu'):
    o = []
    for e, s in rows:
        p, c, d, b = row(q, e, s)
        o.append([e, s, num(mean(p)), num(mean(c)), num(d, True), num(b), new(d, b), old(q, s, d, b)])
        if q == 'gpu': o[-1].append('yes' if mean(p) < T and mean(c) < T else 'NO: the cadence is the comparison')
    table(f'Verdicts, {q.upper()}, ms, A = {A:.3f}', ['scene', 'state', 'painter', 'Canvas', 'difference', 'band', 'new rule', 'D1 as on main'] + (['both means below the refresh period'] if q == 'gpu' else []), o)
o = []
for e, s in rows:
    for k in ('sum', 'composed', 'layer', 'player'):
        p, c, d, b = row('cpu', e, s, k); o.append([e, s, k, num(mean(p)), num(mean(c)), num(d, True), num(b), new(d, b), old('cpu', s, d, b)])
table('Verdicts, CPU under every count, ms (sum: composed plus missed, the count that decides)', 'scene,state,count,painter,Canvas,difference,band,new rule,D1 as on main'.split(','), o)
for q in ('gpu', 'cpu'):
    o = []
    for e, s in rows:
        p, c, d, b = row(q, e, s); (pl, ps), (cl, cs) = last[q, e, s, 'painter'], last[q, e, s, 'canvas']; dp, dc = mean(p) - pl, mean(c) - cl
        o.append([e, s, num(pl), num(mean(p)), num(dp, True), num(max(ps, spread(p))), num(cl), num(mean(c)), num(dc, True), num(max(cs, spread(c))), num(dc - dp, True), num(pl - cl, True), num(d, True)])
    table(f'Against the last session, {q.upper()}, ms', ['scene', 'state', 'painter last', 'painter now', 'painter drift', 'larger painter spread', 'Canvas last', 'Canvas now', 'Canvas movement', 'larger Canvas spread', 'Canvas movement minus painter drift', 'difference last', 'difference now'], o)
o = []
for e, s in rows:
    for r in PC:
        for w, P in (('25 s', R), ('10 s', C)):
            k = [P[n, s, r, e] for n in N]; l = [read.over(x['dump']['hist']) for x in k]; y = [read.over(x['dump']['display']) for x in k]; f = lambda v: f'{sum(a for a, _ in v)} of {sum(n for _, n in v)} ({100 * sum(a for a, _ in v) / sum(n for _, n in v):.2f} %)'
            o.append([e, s, r, w, ' '.join(str(x['dump']['missed']) for x in k), sum(x['dump']['missed'] for x in k), sum(x['dump']['composed'] for x in k), f(l), f(y)])
table('Missed frames, and intervals above 17 ms, all rounds together', 'scene,state,renderer,window,missed by round,missed,composed,layer histogram,display histogram'.split(','), o)
