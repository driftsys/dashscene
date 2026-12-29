#!/usr/bin/env python3
"""Smaller checks: GPU per cycle, coverage, RenderEngine estimate, recent present rate, binder sums, poll gaps. Reads only."""
import re, sys, statistics as st, hashlib
from pathlib import Path
sys.path.insert(0, str(Path(__file__).parent))
import cost
O = cost.O; L = cost.L
acc = dict(l.split() for l in (O / 'accepted').read_text().splitlines())
arms = {}
for name, d in acc.items():
    m = re.match(r'r(\d)-(\w+)-(\d+)$', name)
    if not m: continue
    r = cost.launch(d); p = L / d
    t0 = float((p / 'start').read_text().split()[0]); t1 = float((p / 'end').read_text().split()[0])
    w = [x for x in cost.totals(p / 'player.log') if t0 <= x[0] <= t1]
    r['gpu_steps'] = [(b[4] - a[4]) / max(1, b[2] - a[2]) for a, b in zip(w, w[1:]) if b[2] > a[2]]
    r['zero_render_steps'] = sum(1 for a, b in zip(w, w[1:]) if b[2] == a[2])
    r['lag'] = [x[2] - x[3] for x in w] if m[3] == '1' else None
    t = (p / 'sf').read_text(errors='replace'); head = t[:t.index('layerName = ')]
    avg = float(re.search(r'averageRenderEngineTiming = ([\d.]+)', head)[1])
    hist = re.search(r'renderEngineTiming histogram is as below:\n(.*)', head)[1]
    n = sum(int(b) for a, b in re.findall(r'(\d+)ms=(\d+)', hist))
    r['engine'] = n * avg / r['span']; r['engine_n'] = n
    rows = [tuple(int(x) for x in l.split()) for l in (p / 'latency').read_text().splitlines() if len(l.split()) == 3]
    ps = sorted(x[1] for x in rows if all(0 < v < 9e18 for v in x))
    ps = [x for x in ps if x >= ps[-1] - 20e9]
    r['recent'] = (len(ps) - 1) / ((ps[-1] - ps[0]) / 1e9); r['recent_n'] = len(ps)
    r['binder'] = sum(v for k, v in r['threads'].items() if k.startswith('binder'))
    r['gfx'] = r['threads'].get('UnityGfxDeviceW', 0); r['main'] = r['threads'].get('UnityMain', 0)
    r['other'] = r['thread_sum'] - r['binder'] - r['gfx'] - r['main']
    pl = (p / 'player.log').read_text(errors='replace')
    r['gpulog'] = re.findall(r'\[showcase\] gpu time — .*? over (\d+) frames — gpu mean (\S+) .*? unread (\d+)', pl)
    arms.setdefault((m[2], m[3]), {})[int(m[1])] = r
for arm, rr in arms.items():
    print(arm)
    for k in ['engine', 'recent', 'binder', 'main', 'gfx', 'other', 'gpu_per_render']:
        v = [rr[i][k] for i in range(1, 7)]; print(f'  {k:15s} mean {st.mean(v):.4f} [{min(v):.4f}, {max(v):.4f}]')
    steps = [s for i in range(1, 7) for s in rr[i]['gpu_steps']]
    print(f'  GPU ms per camera render, per step between totals lines: n {len(steps)} min {min(steps):.3f} median {st.median(steps):.3f} max {max(steps):.3f}; steps with no render: {[rr[i]["zero_render_steps"] for i in range(1, 7)]}')
    if arm[1] == '1': print('  renders minus samples at each totals line (lag of FrameTiming), min/max over all rounds:', min(min(rr[i]['lag']) for i in range(1, 7)), max(max(rr[i]['lag']) for i in range(1, 7)))
    print('  coverage samples/renders and samples/Updates per round:', [(round(rr[i]['d_samples'] / rr[i]['d_render'], 3), round(rr[i]['d_samples'] / rr[i]['d_frames'], 3)) for i in range(1, 7)])
    if arm[1] == '60':
        v5 = {k: st.mean([rr[i][k] for i in range(1, 6)]) for k in ['cpu', 'gpu', 'render', 'updates', 'composed', 'missed', 'present']}
        print('  mean of rounds 1 to 5 only:', {k: round(v, 4) for k, v in v5.items()})
print('\nr1-painter-60-2 gpu time lines (frames read, mean ms, unread):', arms[('painter', '60')][1]['gpulog'])
print('floor-subtracted painter GPU at interval 1, ms/s and ms per frame:', st.mean([arms[('painter', '1')][i]['gpu'] - arms[('none', '1')][i]['gpu'] for i in range(1, 7)]), st.mean([arms[('painter', '1')][i]['gpu_per_render'] - arms[('none', '1')][i]['gpu_per_render'] for i in range(1, 7)]))
print('UnityMain ms per Update at interval 60 (painter, none):', st.mean([arms[('painter', '60')][i]['main'] / arms[('painter', '60')][i]['updates'] for i in range(1, 7)]), st.mean([arms[('none', '60')][i]['main'] / arms[('none', '60')][i]['updates'] for i in range(1, 7)]))
print('UnityMain ms per Update at interval 1 (painter, none):', st.mean([arms[('painter', '1')][i]['main'] / arms[('painter', '1')][i]['updates'] for i in range(1, 7)]), st.mean([arms[('none', '1')][i]['main'] / arms[('none', '1')][i]['updates'] for i in range(1, 7)]))
for d in ['delay-1-0', 'delay-60-0', 'delay-60-1', 'delay-60-2']:
    c = [l.split() for l in (L / d / 'latency').read_text().splitlines() if l.startswith('clock')]
    t = [float(x[1]) for x in c]; br = [1000 * (float(x[3]) - float(x[1])) for x in c]
    print(d, 'clock samples', len(c), 'max poll gap s', round(max(b - a for a, b in zip(t, t[1:])), 3), 'median bracket ms', round(st.median(br), 2))
for f in ['r1-painter-1-0.png', 'r1-painter-60-2.png', 'r1-painter-60-0.png', 'r1-painter-60-1.png']:
    b = (O / 'pictures' / f).read_bytes(); print(f, len(b), hashlib.sha256(b).hexdigest()[:16], 'IHDR', int.from_bytes(b[16:20], 'big'), 'x', int.from_bytes(b[20:24], 'big'))
