"""Numbers added after the independent review. usage: review.py > review.txt"""
import collections, glob, os, re, sys
sys.dont_write_bytecode = True
D = os.path.dirname(os.path.abspath(__file__)); sys.path.insert(0, D); os.chdir(os.path.dirname(D))
import read; from read import SC
N, ST, PC = range(1, 7), ['rest', 'transition'], ['painter', 'canvas']
W = []; over = []
for n in N:
    for s in ST:
        for e in SC:
            for r in PC:
                c = read.cadence(f'logs/c{n}-{s}/{e}-{r}'); k = c['dump']; dn = sum(k['display'].values()); lost = k['composed'] - k['layer']
                W.append((lost, k['missed'], dn - c['panel']['n']))
                if c['panel']['dshare'] > 1: over.append((e, s, r, n, c['panel']['a'], c['panel']['n'], *read.over(k['display'])))
print('10 s windows', len(W)); print('composed minus layer count, without a missed frame:', collections.Counter(a for a, m, _ in W if not m)); print('with one:', collections.Counter(a for a, m, _ in W if m))
L = [w for w in W if w[0] > 10]; print('lost records:', len(L), 'of them with missed frames', sum(w[1] > 0 for w in L), '; windows with missed frames', sum(w[1] > 0 for w in W), '; lost in all', sum(w[0] for w in L))
lines = sum(read.text(f'logs/c{n}-{s}/logcat.log').count('timeRecords is at its maximum size') for n in N for s in ST); print('timeRecords lines in the cadence logs (floor windows and the gaps included)', lines)
print('display above 1 %:', *over, sep='\n  ')
m, cm = collections.Counter(), collections.Counter()
for n in N:
    for s in ST:
        for r in PC:
            o = read.cost(f'logs/r{n}-{s}-{r}', r, s)[0]; m[r, n] += sum(o[e]['dump']['missed'] for e in SC)
            cm[r, n] += sum(read.cadence(f'logs/c{n}-{s}/{e}-{r}')['dump']['missed'] for e in SC)
for r in PC: print(r, 'missed by round, timed', [m[r, n] for n in N], '10 s', [cm[r, n] for n in N])
print('25 s, rows by the display, launches above 1 %:')
for e in SC:
    for s in ST:
        A = {(n, r): read.cost(f'logs/r{n}-{s}-{r}', r, s)[0][e]['panel'] for n in N for r in PC}
        print(' ', e, s, [f'r{n} {r} {p["dshare"]:.2f}' for (n, r), p in A.items() if p['dshare'] > 1], '| layer:', [f'r{n} {r} {p["share"]:.2f}' for (n, r), p in A.items() if p['share'] > 1])
