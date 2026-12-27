"""The six rows by D1 as amended on 2026-12-27, and the missed frames of the floor. Written with the records, after the session.
usage: amended.py > amended.txt"""
import os, sys
sys.dont_write_bytecode = True
D = os.path.dirname(os.path.abspath(__file__)); sys.path.insert(0, D); os.chdir(os.path.dirname(D))
import read; from read import SC, mean
N, ST, PC, REFRESH = range(1, 7), ['rest', 'transition'], ['painter', 'canvas'], 1000 / 60
A = {(n, s, r, e): v for n in N for s in ST for r in PC + ['none'] if (s, r) != ('transition', 'none') for e, v in read.cost(f'logs/r{n}-{s}-{r}', r, s)[0].items()}
C = {(n, s, r, e): read.cadence(f'logs/c{n}-{s}/{e}-{r}') for n in N for s in ST for r in PC + ['none'] for e in SC}
spread = lambda v: max(v) - min(v)
def compare(p, c): return mean(p), mean(c), mean(p) - mean(c), max(spread(p), spread(c))
def gpu(d, b): return 'met' if d <= 0 else 'not met' if d > b else 'no result'
def cpu(s, d, b):
    if s == 'rest': return 'met' if d <= b else 'not met'
    return 'met' if d < -b else 'not met' if d > b else 'no result'
print('## GPU: the gpuFrameTime mean, where both means are below the refresh period of %.2f ms' % REFRESH)
for e in SC:
    for s in ST:
        v = [[A[n, s, r, e]['gpu'] for n in N] for r in PC]; p, c, d, b = compare(*v)
        assert max(p, c) < REFRESH, 'the frameReady cadence is the comparison'
        print(f'{e:11}{s:11} painter {p:.3f} canvas {c:.3f} difference {d:+.3f} band {b:.3f} {gpu(d, b)}; painter lower in {sum(x < y for x, y in zip(*v))} of {len(N)} rounds')
print('\n## CPU, ms per refresh period (sum: composed plus missed), and over the composed frames and the layer\'s count')
for q in ('sum', 'composed', 'layer'):
    for e in SC:
        for s in ST:
            p, c, d, b = compare(*[[A[n, s, r, e]['cpu'][q] for n in N] for r in PC]); print(f'{q:9}{e:11}{s:11} painter {p:.3f} canvas {c:.3f} difference {d:+.3f} band {b:.3f} {cpu(s, d, b)}')
print('\n## share of the presented intervals above 17 ms, %, least and most of the rounds of both renderers')
f = lambda L, k: f'{min(x[k] for x in L):.2f} to {max(x[k] for x in L):.2f}'
for e in SC:
    for s in ST:
        a, b = ([X[n, s, r, e]['panel'] for n in N for r in PC] for X in (C, A))
        print(f'{e:11}{s:11} 10 s: layer {f(a, "share")}, display {f(a, "dshare")}; 25 s: layer {f(b, "share")}, display {f(b, "dshare")}')
print('\n## missed frames and intervals above 17 ms, by renderer; none is the player that draws nothing')
for name, X, k in (('10 s', C, None), ('25 s, at rest', A, 'rest'), ('25 s, transition', A, 'transition')):
    for r in PC + ['none']:
        v = [(q[0], x) for q, x in X.items() if q[2] == r and k in (None, q[1])]
        if not v: continue
        print(f'{name:17}{r:8} {len(v)} windows; with missed frames {sum(x["dump"]["missed"] > 0 for _, x in v)}, missed by round {[sum(x["dump"]["missed"] for n, x in v if n == m) for m in N]}; '
              f'with an interval above 17 ms: layer {sum(x["panel"]["a"] > 0 for _, x in v)}, display {sum(x["panel"]["dshare"] > 0 for _, x in v)}; largest share: layer {max(x["panel"]["share"] for _, x in v):.2f} %, display {max(x["panel"]["dshare"] for _, x in v):.2f} %')
print('\n## counts of the 30 timed launches, three scenes each')
print('composed plus missed, a second of the marker window: %.2f to %.2f' % (min(v := [x['count']['sum'] / x['span'] for x in A.values()]), max(v)))
print('composed plus missed minus the layer\'s count: %d to %d' % (min(v := [x['count']['sum'] - x['count']['layer'] for x in A.values()]), max(v)))
print('unread GPU frames: painter %d, canvas %d, of %d each' % (*[sum(x['unread'] for q, x in A.items() if q[2] == r) for r in PC], sum(x['frames'] for q, x in A.items() if q[2] == 'painter')))
print('launches without the timeRecords line:', sum(x['lines'] == 0 for x in A.values()))
