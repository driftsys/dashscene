"""Recomputes both sessions from the logs, with none of the sessions' or the review's code.
usage: python3 -I -B recompute.py > recompute.txt
The logs of 2026-12-27 are read from the archive beside this one.

GPU of a launch and scene: mean of the player's `gpu mean` lines inside the entry's window, without the first.
CPU of a launch and scene: utime + stime (10 ms ticks) between the last sample before the start marker and the last one before
the end marker, as a rate, times the length of the window, divided by the display's composed plus missed frames.
Total of a round: its GPU plus its CPU. Band: the larger of the two renderers' spreads (greatest minus least round)."""
import os, re, statistics as st
ROOT = os.path.dirname(os.path.abspath(__file__))
SCENES, A = ['surfaces', 'typography', 'layout'], 1000 / 60 / 100
def read(path):
    with open(path, encoding='utf-8', errors='replace') as f: return f.read().replace('\r', '')
def display(path):
    head = read(path).split('layerName = ')[0]
    return [int(re.search(rf'^{k} = (\d+)$', head, re.M)[1]) for k in ('totalFrames', 'missedFrames')]
def launch(d):
    marks, ticks, gpu = {}, [], []
    for line in read(d + '/sweep-A.log').split('\n'):
        f = line.split(None, 5)
        if len(f) < 6 or not re.fullmatch(r'\d+\.\d+', f[0]): continue
        at, tag, text = float(f[0]), f[4].rstrip(':'), f[5].lstrip(': ')
        if tag == 'dashscene-window':
            m = re.match(r'entry (\d) (start|end) pid=(\d+)', text); marks[int(m[1]), m[2]] = at, m[3]
        elif tag == 'dashscene-cpu':
            pid, rest = text.split(' ', 1); v = rest.rsplit(')', 1)
            if len(v) == 2 and len(v[1].split()) > 12: ticks.append((at, pid, sum(map(int, v[1].split()[11:13]))))
        elif tag == 'Unity':
            m = re.search(r'gpu time — scene (\w+) at 2340x1080 over (\d+) frames — gpu mean ([\d.]+) ', text)
            if m: gpu.append((at, m[1], float(m[3])))
    out = {}
    for i, scene in enumerate(SCENES, 1):
        (a, pid), (b, _) = marks[i, 'start'], marks[i, 'end']
        own = [(t, n) for t, p, n in ticks if p == pid]
        t0, n0 = [x for x in own if x[0] <= a][-1]; t1, n1 = [x for x in own if x[0] <= b][-1]
        w = [g for t, s, g in gpu if s == scene and a <= t <= b + 1.5][1:]
        composed, missed = display(f'{d}/A-entry-{i}-sf-timestats.txt')
        ms = 10 * (n1 - n0) / (t1 - t0) * (b - a); cpu, alone = ms / (composed + missed), ms / composed
        out[scene] = dict(GPU=st.mean(w), CPU=cpu, total=st.mean(w) + cpu, CPU_composed=alone, total_composed=st.mean(w) + alone, windows=len(w), fps=composed / (b - a))
    return out
def verdict(d, band): return 'met' if d <= A else 'failed' if d > A + band else 'no result'
def table(D, rounds, scene, state, q, skip=()):
    v = {r: [D[n, state, r][scene][q] for n in rounds if (n, state, r) not in skip] for r in ('painter', 'canvas')}
    p, c = st.mean(v['painter']), st.mean(v['canvas']); band = max(max(x) - min(x) for x in v.values())
    line = f'{scene:10} {state:10} {q:5} painter {p:.3f} Canvas {c:.3f} difference {p - c:+.3f} band {band:.3f} {verdict(p - c, band)}'
    if len(v['painter']) == len(v['canvas']) and not skip:
        x = [a - b for a, b in zip(*v.values())]; sd = st.stdev(x); se = sd / len(x) ** .5
        line += f' | paired: sd {sd:.4f} se {se:.5f} above {sum(y > 0 for y in x)} of {len(x)}, mean minus A {st.mean(x) - A:+.4f} = {(st.mean(x) - A) / se:+.2f} se'
    print(line)
def slow(D, name):
    for k, o in D.items():
        f = [o[s]['fps'] for s in SCENES]
        if min(f) < 50: print(f'{name} r{k[0]}-{k[1]}-{k[2]}: composed per second', *(f'{x:.1f}' for x in f))
if __name__ == '__main__':
    six = {(n, s, r): launch(f'{ROOT}/retake2-1504/logs/r{n}-{s}-{r}') for n in range(1, 7) for s in ('rest', 'transition') for r in ('painter', 'canvas', 'none') if (s, r) != ('transition', 'none')}
    twelve = {(n, 'rest', r): launch(f'{ROOT}/retake3-1504/logs/r{n}-rest-{r}') for n in range(1, 13) for r in ('painter', 'canvas', 'none')}
    print(f'A = {A:.4f} ms\n\n## Six rounds')
    rows = [(e, s, q) for e in SCENES for s in ('rest', 'transition') for q in ('GPU', 'CPU', 'total')]
    for r in rows: table(six, range(1, 7), *r)
    bad = [k for k, o in six.items() if o['surfaces']['fps'] < 50]
    print('\n## Six rounds, without the launches that composed fewer than 50 frames per second')
    for r in rows: table(six, range(1, 7), *r, skip=bad)
    alone = [(e, s, q) for e in SCENES for s in ('rest', 'transition') for q in ('CPU_composed', 'total_composed')]
    print('\n## Six rounds, the CPU divided by the composed frames alone')
    for r in alone: table(six, range(1, 7), *r)
    print('\n## The same, without the launches that composed fewer than 50 frames per second')
    for r in alone: table(six, range(1, 7), *r, skip=bad)
    print('\n## Twelve rounds, the CPU divided by the composed frames alone')
    for q in ('CPU_composed', 'total_composed'): table(twelve, range(1, 13), 'surfaces', 'rest', q)
    print('\n## Six rounds, without round 4')
    for r in rows: table(six, (1, 2, 3, 5, 6), *r)
    print('\n## Twelve rounds')
    for q in ('GPU', 'CPU', 'total'): table(twelve, range(1, 13), 'surfaces', 'rest', q)
    print('\n## Launches in which the display composed fewer than 50 frames per second'); slow(six, 'six rounds'); slow(twelve, 'twelve rounds')
    f = [o['surfaces']['fps'] for o in twelve.values()]; print(f'twelve rounds, surfaces: {min(f):.1f} to {max(f):.1f} composed per second in {len(f)} launches')
    for d, _, files in sorted(os.walk(f'{ROOT}/retake2-1504/logs')):
        if 'sf-timestats.txt' in files:                          # a window of 10 s, whose length the compositor gives in seconds
            c, m = display(d + '/sf-timestats.txt')
            if m > c / 5: print('window of 10 s', os.path.relpath(d, f'{ROOT}/retake2-1504/logs'), 'composed', c, 'missed', m)
    print('counted GPU windows a launch and scene:', sorted({o[s]['windows'] for D in (six, twelve) for o in D.values() for s in SCENES}))
    last = {k: launch(f'{ROOT}/../2026-12-27-canvas-comparison-retake/logs/r{k[0]}-{k[1]}-{k[2]}') for k in six}
    print('\n## Six rounds of 2026-12-28 minus the six of 2026-12-27, means')
    for e, s, q in rows:
        m = [st.mean(D[n, s, r][e][q] for n in range(1, 7)) for r in ('painter', 'canvas') for D in (six, last)]
        print(f'{e:10} {s:10} {q:5} painter {m[0] - m[1]:+.3f} Canvas {m[2] - m[3]:+.3f}')
    print('\n## Each round (GPU, CPU, total; painter then Canvas)')
    for name, D, N, S in (('six', six, 7, SCENES), ('twelve', twelve, 13, SCENES[:1])):
        for s in ('rest', 'transition'):
            for e in S:
                for n in range(1, N):
                    if (n, s, 'painter') in D: print(name, e, s, n, *(f"{D[n, s, r][e][q]:.4f}" for r in ('painter', 'canvas') for q in ('GPU', 'CPU', 'total')))
