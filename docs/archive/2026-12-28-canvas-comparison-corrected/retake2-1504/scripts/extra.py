"""Checks beside report.py. usage: extra.py > extra.txt
1 the 10 s windows: intervals the layer's histogram holds, frames composed; which rows would fail by the display's histogram
2 the rows over the rounds in which the 25 s share passes for both renderers
3 the tables of the tool against read.py   4 error lines of all logs"""
import glob, os, re, sys
sys.dont_write_bytecode = True
D = os.path.dirname(os.path.abspath(__file__)); sys.path.insert(0, D); os.chdir(os.path.dirname(D))
import read; from read import SC, mean
N, ST, PC = range(1, 7), ['rest', 'transition'], ['painter', 'canvas']
A = {(n, s, r, e): v for n in N for s in ST for r in PC for e, v in read.cost(f'logs/r{n}-{s}-{r}', r, s)[0].items()}
print('## 10 s windows with a layer or a display share above 0.3 %')
for e in SC:
    for s in ST:
        bad = []
        for n in N:
            for r in PC:
                c = read.cadence(f'logs/c{n}-{s}/{e}-{r}'); k, p = c['dump'], c['panel']
                if p['dshare'] > 1: bad.append(f'r{n} {r}')
                if p['dshare'] > .3 or p['share'] > .3: print(f'  c{n} {s} {e} {r}: layer {p["a"]} of {p["n"]} ({p["share"]:.2f} %), display {read.over(k["display"])} ({p["dshare"]:.2f} %), composed {k["composed"]}, missed {k["missed"]}; latency intervals above 18 ms {sum(v > 18 for v in c["present"])} of {len(c["present"])}')
        print(f'{e} {s}: by the display above 1 %: {bad or "none"}')
print('\n## the rows over the rounds in which both renderers pass in the 25 s')
for e in SC:
    for s in ST:
        w = [n for n in N if all(A[n, s, r, e]['panel']['ok'] for r in PC)]
        for q in ('gpu', 'cpu'):
            f = lambda r: [A[n, s, r, e]['gpu'] if q == 'gpu' else A[n, s, r, e]['cpu']['primary'] for n in w]
            a, b = f('painter'), f('canvas'); band = max(max(a) - min(a), max(b) - min(b))
            print(f'{e:11}{s:11}{q} rounds {w}: {mean(a):.3f} {mean(b):.3f} difference {mean(a) - mean(b):+.3f} band {band:.3f}')
worst = [0, 0]
for (n, s, r, e), v in A.items():
    d = f'logs/r{n}-{s}-{r}'; g = [float(l.split('|')[6]) for l in open(d + '/unity-gpu.md') if l.startswith(f'| A | scene {e} |')][1:6]
    c = [l.split('|') for l in open(d + '/unity-cpu.md') if l.startswith('| A |')][SC.index(e)]
    worst[0] = max(worst[0], abs(mean(g) - v['gpu'])); worst[1] = max(worst[1], abs(float(c[8]) - v['cpu']['layer']))
print('\n## largest difference from the tool\'s own tables: GPU mean %.4f ms, CPU over the layer count %.4f ms' % tuple(worst))
L = [f for f in glob.glob('logs/**/*.log', recursive=True) if re.search(r'(sweep-A|logcat)\.log$', f)]
t = {f: read.text(f) for f in L}
print(f'\n## {len(L)} device logs: "Local keyword" {sum(x.count("Local keyword") for x in t.values())}, shader or pipeline lines {sum(len(read.shader_errors(x)) for x in t.values())}, E Unity lines {sum(len(re.findall(r" E Unity ", x)) for x in t.values())}, player error or exception lines {sum(len(read.player_errors(x)) for x in t.values())}; control, the patched log: {len(read.shader_errors(read.text("../../2026-12-27-canvas-comparison-retake/patched/shots-painter/logcat.log")))}')
