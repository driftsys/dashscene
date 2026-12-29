#!/usr/bin/env python3
"""Independent recomputation of the probe-1522b cost windows from raw logs. Reads only; prints to stdout."""
import re, os, statistics as st
from pathlib import Path
O = Path('<worktrees>/dashscene-v021-lanes/probe-1522b'); L = O / 'logs'
P1 = Path('<worktrees>/dashscene-v021-lanes/probe-1522')
TOT = re.compile(r'^\s*([\d.]+)\s+\d+\s+\d+ I Unity\s+: \[probe\] totals (\S+) (\S+) (\S+) (\S+) (\S+) (\S+) (\S+)')
RR = re.compile(r'^\s*([\d.]+)\s+\d+\s+\d+ I DisplayDeviceRepository: Display device changed: .*?modeId (\d+), renderFrameRate ([\d.]+)', re.M)

def stat_fields(line):
    i = line.rindex(')'); rest = line[i + 2:].split()
    return int(line[:line.index('(')].strip()), line[line.index('(') + 1:i], int(rest[11]) + int(rest[12]), int(rest[19])

def snapshot(p):
    lines = p.read_text(errors='replace').splitlines()
    tasks = {}
    for l in lines[2:]:
        try: tid, name, ticks, start = stat_fields(l)
        except Exception: continue
        tasks[(tid, start)] = (name, ticks)
    return float(lines[0]), stat_fields(lines[1]), tasks

def totals(p):
    return [tuple(float(x) for x in m.groups()) for m in map(TOT.match, p.read_text(errors='replace').splitlines()) if m]

def sf(p):
    t = p.read_text(errors='replace')
    head = t[:t.index('layerName = ')] if 'layerName = ' in t else t
    g = lambda k, s: float(re.search(rf'^\s*{k} = ([\d.]+)', s, re.M)[1])
    r = dict(composed=g('totalFrames', head), missed=g('missedFrames', head))
    r['global_buckets'] = sorted(set(re.findall(r'^displayRefreshRate = (\d+) fps\nrenderRate = (\d+) fps', head, re.M)))
    blocks = [b for b in re.split(r'(?=^layerName = )', t, flags=re.M) if b.startswith('layerName = SurfaceView[com.driftsys.dashscene.showcase') and '(BLAST)' in b.split('\n')[0]]
    r['layer_blocks'] = []
    for b in blocks:
        v = re.search(r'SetFrateRate vote for this layer:\nframeRate = ([\d.]+)\nframeRateCompatibility = (\w+)', b)
        rates = re.findall(r'^displayRefreshRate = (\d+) fps\nrenderRate = (\d+) fps', b, re.M)
        r['layer_blocks'].append((v[1] if v else None, v[2] if v else None, g('totalFrames', b), g('averageFPS', b), rates))
    if blocks: r['layer'] = g('totalFrames', blocks[0]); r['layerFPS'] = g('averageFPS', blocks[0])
    eng = re.search(r'averageRenderEngineTiming = ([\d.]+) ms\nrenderEngineTiming histogram is as below:\n([^\n]*)', head)
    if eng: r['engine_ms'] = float(eng[1]) * sum(int(x) for x in re.findall(r'ms=(\d+)', eng[2]))
    return r

def launch(d):
    d = L / d; r = {}
    if not (d / 'start').exists() or not (d / 'end').exists(): return None
    hz = int((d / 'hz').read_text().split()[0])
    t0, p0, k0 = snapshot(d / 'start'); t1, p1, k1 = snapshot(d / 'end')
    assert p0[0] == p1[0] and p0[3] == p1[3], 'pid/starttime changed'
    span = t1 - t0; r['span'] = span
    r['cpu'] = 1000 * (p1[2] - p0[2]) / hz / span
    th = {}
    for key, (name, ticks) in k1.items():
        if key in k0: th[name] = th.get(name, 0.0) + 1000 * (ticks - k0[key][1]) / hz / span
    r['threads'] = th
    tt = totals(d / 'player.log'); w = [x for x in tt if t0 <= x[0] <= t1]
    r['ntotals'] = len(w); r['w'] = w
    if len(w) >= 2:
        a, b = w[0], w[-1]; us = b[1] - a[1]
        r['unitySpan'] = us; r['gpu'] = (b[4] - a[4]) / us; r['render'] = (b[2] - a[2]) / us
        r['samples'] = (b[3] - a[3]) / us; r['updates'] = (b[6] - a[6]) / us
        r['gpu_per_render'] = (b[4] - a[4]) / (b[2] - a[2]) if b[2] > a[2] else float('nan')
        r['intervals'] = sorted(set(x[7] for x in w))
        gaps = [y[1] - x[1] for x, y in zip(w, w[1:])]; r['totals_gap'] = (min(gaps), st.median(gaps), max(gaps))
        fs = [y[6] - x[6] for x, y in zip(w, w[1:])]; r['frame_steps'] = sorted(set(fs))
        rs = [y[2] - x[2] for x, y in zip(w, w[1:])]; r['render_steps'] = sorted(set(rs))
        # rate inside each totals step: frames per second and renders per second
        r['step_rates'] = [((y[6] - x[6]) / (y[1] - x[1]), (y[2] - x[2]) / (y[1] - x[1]), y[1] - x[1]) for x, y in zip(w, w[1:])]
    if (d / 'sf').exists():
        r.update(sf(d / 'sf'))
        if 'layer' in r: r['present'] = r['layer'] / span
        r['display'] = r['composed'] / span
        if 'engine_ms' in r: r['engine'] = r['engine_ms'] / span
    pl = (d / 'player.log').read_text(errors='replace')
    for k, rx in dict(drawable=r'\[showcase\] drawable: (\S+)', interval_arg=r'\[showcase\] interval: (\d+)', renderer=r'\[showcase\] renderer: (\S+)', graphics=r'\[showcase\] graphics: (\w+)', drew=r'\[showcase\] drew ([^:]+):', wake=r'\[probe\] wake (\S+)', target=r'\[probe\] target (\S+)').items():
        r[k] = sorted(set(re.findall(rx, pl)))
    r['errors'] = len(re.findall(r'^\s*[\d.]+\s+\d+\s+\d+ [EF] Unity', pl, re.M)); r['exceptions'] = len(re.findall(r'Unity\s+: .*Exception', pl))
    allrr = [(float(a), float(c)) for a, _, c in RR.findall(pl)]
    r['rr_before'] = [x[1] for x in allrr if x[0] < t0][-1:] ; r['rr_inside'] = [(round(e - t0, 2), x) for e, x in allrr if t0 <= e <= t1]
    r['rotation'] = (d / 'rotation').read_text().strip() if (d / 'rotation').exists() else None
    r['t0'] = t0
    return r

acc = dict(l.split() for l in ((O / 'accepted').read_text() + (O / 'b-accepted').read_text()).splitlines())
theirs = {}
for l in (O / 'tables.txt').read_text().splitlines():
    m = re.match(r'^((?:r\d-painter|b-cost)-\d+) (\{.*?\})', l)
    if m: theirs[m[1]] = eval(m[2])
rows = {}
print('## every launch directory with a start and an end snapshot, in time order')
for d in sorted(os.listdir(L)):
    if not (L / d).is_dir(): continue
    r = launch(d)
    if r: rows[d] = r
SHOW = ['cpu', 'gpu', 'render', 'updates', 'samples', 'span', 'unitySpan', 'ntotals', 'composed', 'missed', 'present', 'display', 'layerFPS', 'engine', 'gpu_per_render', 'intervals', 'frame_steps', 'render_steps', 'totals_gap', 'drawable', 'rotation', 'interval_arg', 'renderer', 'graphics', 'drew', 'wake', 'target', 'errors', 'exceptions', 'global_buckets', 'layer_blocks', 'rr_before', 'rr_inside']
for d, r in sorted(rows.items(), key=lambda x: x[1]['t0']):
    print(d, 'ACCEPTED' if d in acc.values() else 'not accepted')
    print('   ', {k: (round(r[k], 4) if isinstance(r[k], float) else r[k]) for k in SHOW if k in r})
print('\n## accepted launches against tables.txt / session.log dict (mine - theirs), largest absolute difference per field')
keymap = dict(cpu='cpu', gpu='gpu', render='render', composed='composed', missed='missed', present='present', updates='updates', samples='samples', display='display', span='seconds', unitySpan='unitySeconds', layerFPS='averageFPS', engine='engine')
slog = (O / 'session.log').read_text().splitlines()
for i, l in enumerate(slog):   # B rows are only in session.log: the dict line follows the 'end' line
    m = re.search(r"\('(b-cost-\d+)-0', 'end'", l)
    if m: theirs[m[1]] = eval(slog[i + 1].split(' ', 2)[2])
worst = {}
for name, d in acc.items():
    if name not in theirs: continue
    for mk, tk in keymap.items():
        diff = rows[d][mk] - theirs[name][tk]
        if abs(diff) >= abs(worst.get(mk, (0, ''))[0]): worst[mk] = (diff, d)
print('compared launches:', sorted(n for n in acc if n in theirs))
for k, v in worst.items(): print('  ', k, repr(v[0]), v[1])
print('\n## A means over three rounds [min, max]')
arms = {}
for name, d in acc.items():
    m = re.match(r'r(\d)-painter-(\d+)$', name)
    if m: arms.setdefault(int(m[2]), {})[int(m[1])] = rows[d]
means = {}
for iv in sorted(arms):
    rr = arms[iv]; assert sorted(rr) == [1, 2, 3]
    print('interval', iv)
    for k in ['cpu', 'gpu', 'render', 'updates', 'samples', 'composed', 'missed', 'present', 'display', 'gpu_per_render']:
        v = [rr[i][k] for i in (1, 2, 3)]; means[(iv, k)] = st.mean(v)
        print(f'  {k:15s} mean {st.mean(v):.6f} [{min(v):.6f}, {max(v):.6f}]   per round {[round(x, 4) for x in v]}')
    names = set().union(*[set(rr[i]['threads']) for i in (1, 2, 3)])
    for i in (1, 2, 3):
        th = sorted(((rr[i]['threads'].get(n, 0.0), n) for n in names), reverse=True)
        print(f'  round {i} threads ms/s:', [(n, round(v, 1)) for v, n in th if v >= 2])
print('\n## B')
for n in ['b-cost-1', 'b-cost-60']:
    r = rows[acc[n]]
    print(n, {k: round(r[k], 6) for k in ['cpu', 'gpu', 'render', 'updates', 'span', 'unitySpan', 'gpu_per_render', 'present', 'display', 'composed', 'missed']})
    th = sorted(((v, k) for k, v in r['threads'].items()), reverse=True); print('  threads ms/s:', [(k, round(v, 1)) for v, k in th if v >= 2])
print('\n## per-totals-step rates in the accepted cost windows: (Updates/s, renders/s, step seconds); distinct rounded states')
for name, d in acc.items():
    if d not in rows: continue
    r = rows[d]; s = r['step_rates']
    states = {}
    for u, c, dt in s: states.setdefault((round(u), round(c, 1)), []).append(dt)
    print(f"  {d:16s} steps {len(s)}; states (Updates/s, renders/s): count, seconds ->", {k: (len(v), round(sum(v), 2)) for k, v in sorted(states.items())})
print('\n## slow rounds: the sequence of per-step rates in time order (Updates/s, renders/s), and GPU ms per render')
for d in ['r1-painter-4-0', 'r1-painter-6-0', 'r2-painter-12-0', 'r2-painter-60-0', 'r2-painter-60-1', 'r2-painter-4-0', 'r2-painter-6-0']:
    r = rows[d]; w = r['w']
    print(' ', d, 'Updates/s per step:', [round(u, 1) for u, c, dt in r['step_rates']])
    print('     Updates per render per step:', sorted(set(round((y[6] - x[6]) / (y[2] - x[2]), 2) for x, y in zip(w, w[1:]) if y[2] > x[2])), '; seconds per render (step mean) min/max', round(min(dt / (y[2] - x[2]) for (u, c, dt), x, y in zip(r['step_rates'], w, w[1:]) if y[2] > x[2]), 3), round(max(dt / (y[2] - x[2]) for (u, c, dt), x, y in zip(r['step_rates'], w, w[1:]) if y[2] > x[2]), 3), '; frameCount mod interval at totals lines', sorted(set(int(x[6]) % int(x[7]) for x in w)))
print('\n## reproduction of probe 1 (painter arm), my recomputation of both')
import importlib.util
p1acc = dict(l.split() for l in (P1 / 'accepted').read_text().splitlines())
LL = L
def p1launch(d):
    global L
    L = P1 / 'logs'
    try: return launch(d)
    finally: L = LL
for iv in (1, 60):
    old = [p1launch(p1acc[f'r{i}-painter-{iv}']) for i in range(1, 7)]
    for k in ['cpu', 'gpu', 'render', 'updates', 'gpu_per_render']:
        o = [x[k] for x in old]; new = [arms[iv][i][k] for i in (1, 2, 3)]
        m = st.mean(new)
        print(f'  interval {iv} {k:14s} probe1 mean {st.mean(o):.4f} [{min(o):.4f}, {max(o):.4f}] sd {st.stdev(o):.4f}; probe2 mean {m:.4f} [{min(new):.4f}, {max(new):.4f}]; difference {m - st.mean(o):+.4f}; mean inside probe1 range: {min(o) <= m <= max(o)}; rounds inside: {[min(o) <= x <= max(o) for x in new]}')
    names = ['UnityMain', 'UnityGfxDeviceW']
    for n in names:
        o = [x['threads'].get(n, 0) for x in old]; new = [arms[iv][i]['threads'].get(n, 0) for i in (1, 2, 3)]
        print(f'  interval {iv} thread {n:16s} probe1 mean {st.mean(o):.2f} [{min(o):.2f}, {max(o):.2f}]; probe2 mean {st.mean(new):.2f} [{min(new):.2f}, {max(new):.2f}]')
    for label, rs in (('probe1', old), ('probe2', [arms[iv][i] for i in (1, 2, 3)])):
        tot = {}
        for x in rs:
            for n, v in x['threads'].items():
                key = 'binder' if n.startswith('binder') else n
                tot[key] = tot.get(key, 0) + v / len(rs)
        print(f'    {label} threads mean ms/s:', [(n, round(v, 1)) for v, n in sorted(((v, n) for n, v in tot.items()), reverse=True) if v >= 3])
