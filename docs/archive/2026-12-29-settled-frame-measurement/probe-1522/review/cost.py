#!/usr/bin/env python3
"""Independent recomputation of the probe-1522 cost table from raw logs. Reads only; prints to stdout."""
import re, sys, os, statistics as st
from pathlib import Path
O = Path('<worktrees>/dashscene-v021-lanes/probe-1522')
L = O / 'logs'
TOT = re.compile(r'^\s*([\d.]+)\s+\d+\s+\d+ I Unity\s+: \[probe\] totals (\S+) (\S+) (\S+) (\S+) (\S+) (\S+) (\S+)')

def stat_fields(line):
    # parse through the final ')'
    i = line.rindex(')')
    name = line[line.index('(') + 1:i]
    rest = line[i + 2:].split()
    # rest[0] is field 3 (state); utime = field 14 -> rest[11], stime = field 15 -> rest[12], starttime = field 22 -> rest[19]
    return int(line[:line.index('(')].strip()), name, int(rest[11]) + int(rest[12]), int(rest[19])

def snapshot(p):
    lines = p.read_text(errors='replace').splitlines()
    t = float(lines[0])
    proc = stat_fields(lines[1])
    tasks = {}
    for l in lines[2:]:
        if ')' not in l or '(' not in l: continue
        try:
            tid, name, ticks, start = stat_fields(l)
        except Exception: continue
        tasks[(tid, start)] = (name, ticks)
    return t, proc, tasks

def totals(p):
    out = []
    for l in p.read_text(errors='replace').splitlines():
        m = TOT.match(l)
        if m:
            out.append(tuple(float(x) for x in m.groups()))
    return out  # epoch, now, renders, samples, gpuMs, lastRender, frameCount, interval

def sf(p):
    t = p.read_text(errors='replace')
    head = t[:t.index('layerName = ')] if 'layerName = ' in t else t
    g = lambda k, s: float(re.search(rf'^\s*{k} = ([\d.]+)', s, re.M)[1])
    r = dict(composed=g('totalFrames', head), missed=g('missedFrames', head), start=g('statsStart', head), end=g('statsEnd', head))
    blocks = [b for b in re.split(r'(?=^layerName = )', t, flags=re.M) if b.startswith('layerName = SurfaceView[com.driftsys.dashscene.showcase') and '(BLAST)' in b.split('\n')[0]]
    r['nlayers'] = len(blocks)
    if blocks:
        r['layer'] = g('totalFrames', blocks[0]); r['layerDropped'] = g('droppedFrames', blocks[0]); r['layerFPS'] = g('averageFPS', blocks[0])
    return r

def launch(d):
    d = L / d
    r = {}
    if not (d / 'start').exists() or not (d / 'end').exists():
        return None
    hz = int((d / 'hz').read_text().split()[0])
    t0, p0, k0 = snapshot(d / 'start'); t1, p1, k1 = snapshot(d / 'end')
    assert p0[0] == p1[0] and p0[3] == p1[3], 'pid/starttime changed'
    span = t1 - t0
    r['span'] = span; r['hz'] = hz
    r['cpu'] = 1000 * (p1[2] - p0[2]) / hz / span
    th = {}
    for key, (name, ticks) in k1.items():
        if key in k0:
            th.setdefault(name, 0.0)
            th[name] += 1000 * (ticks - k0[key][1]) / hz / span
    r['threads'] = th
    r['threads_new'] = sum(1 for k in k1 if k not in k0); r['threads_gone'] = sum(1 for k in k0 if k not in k1)
    r['thread_sum'] = sum(th.values())
    tt = totals(d / 'player.log'); r['ntotals_all'] = len(tt)
    w = [x for x in tt if t0 <= x[0] <= t1]
    r['ntotals'] = len(w)
    if len(w) >= 2:
        a, b = w[0], w[-1]
        us = b[1] - a[1]
        r['unitySpan'] = us
        r['gpu'] = (b[4] - a[4]) / us
        r['render'] = (b[2] - a[2]) / us
        r['samples'] = (b[3] - a[3]) / us
        r['updates'] = (b[6] - a[6]) / us
        r['d_render'] = b[2] - a[2]; r['d_samples'] = b[3] - a[3]; r['d_gpu'] = b[4] - a[4]; r['d_frames'] = b[6] - a[6]
        r['gpu_per_render'] = (b[4] - a[4]) / (b[2] - a[2]) if b[2] > a[2] else float('nan')
        r['intervals'] = sorted(set(x[7] for x in w))
        gaps = [y[1] - x[1] for x, y in zip(w, w[1:])]
        r['totals_gap'] = (min(gaps), st.median(gaps), max(gaps))
        fsteps = [y[6] - x[6] for x, y in zip(w, w[1:])]
        r['frame_steps'] = (min(fsteps), st.median(fsteps), max(fsteps))
        # age of the last camera render at each totals line, and frames per totals step
        ages = [x[1] - x[5] for x in w]
        r['age'] = (min(ages), st.median(ages), max(ages))
        r['fc_mod'] = sorted(set(int(x[6]) % 60 for x in w))[:8]
        # epoch minus unity clock drift
        offs = [x[0] - x[1] for x in w]; r['clock_off_range'] = max(offs) - min(offs)
    if (d / 'sf').exists():
        r.update(sf(d / 'sf'))
        if 'layer' in r: r['present'] = r['layer'] / span
        r['display'] = r['composed'] / span
    pl = (d / 'player.log').read_text(errors='replace')
    r['drawable'] = sorted(set(re.findall(r'\[showcase\] drawable: (\S+)', pl)))
    r['interval_arg'] = sorted(set(re.findall(r'\[showcase\] interval: (\d+)', pl)))
    r['pulse'] = sorted(set(re.findall(r'\[showcase\] pulse: ([^\n\r]+?)\s*$', pl, re.M)))
    r['renderer'] = sorted(set(re.findall(r'\[showcase\] renderer: (\S+)', pl)))
    r['graphics'] = sorted(set(re.findall(r'\[showcase\] graphics: (\w+)', pl)))
    r['drew'] = sorted(set(re.findall(r'\[showcase\] drew ([^:]+):', pl)))
    r['errors'] = len(re.findall(r'^\s*[\d.]+\s+\d+\s+\d+ [EF] Unity', pl, re.M))
    r['exceptions'] = len(re.findall(r'Unity\s+: .*Exception', pl))
    r['rotation'] = (d / 'rotation').read_text().strip() if (d / 'rotation').exists() else None
    return r

if __name__ == '__main__':
    acc = dict(l.split() for l in (O / 'accepted').read_text().splitlines())
    theirs = {}
    for l in (O / 'tables.txt').read_text().splitlines():
        m = re.match(r'^(r\d-\w+-\d+) (\{.*\})$', l)
        if m: theirs[m[1]] = eval(m[2])
    rows = {}
    print('## every launch directory with a start and end snapshot')
    for d in sorted(os.listdir(L)):
        if not re.match(r'r\d-', d): continue
        r = launch(d)
        if r is None:
            pl = (L / d / 'player.log').read_text(errors='replace') if (L / d / 'player.log').exists() else ''
            print(d, 'NO WINDOW; files', sorted(os.listdir(L / d)), 'drawable', sorted(set(re.findall(r'\[showcase\] drawable: (\S+)', pl)))); continue
        rows[d] = r
        print(d, 'accepted' if d in acc.values() else 'NOT accepted', {k: (round(v, 4) if isinstance(v, float) else v) for k, v in r.items() if k != 'threads'})
    print('\n## accepted launches against tables.txt (mine - theirs)')
    keymap = dict(cpu='cpu', gpu='gpu', render='render', composed='composed', missed='missed', present='present', updates='updates', samples='samples', display='display', span='seconds', unitySpan='unitySeconds', layerFPS='averageFPS')
    worst = {}
    for name, d in acc.items():
        if name not in theirs: continue
        for mk, tk in keymap.items():
            diff = rows[d][mk] - theirs[name][tk]
            if abs(diff) > abs(worst.get(mk, (0, ''))[0]): worst[mk] = (diff, d)
    for k, v in worst.items(): print('largest difference', k, repr(v[0]), v[1])
    if not worst: print('no difference in any compared field')
    for mk in keymap:
        worst.setdefault(mk, (0.0, '-'))
    print({k: v for k, v in worst.items()})
    print('\n## arm means over six rounds [min, max]')
    arms = {}
    for name, d in acc.items():
        m = re.match(r'r(\d)-(\w+)-(\d+)$', name)
        if m: arms.setdefault((m[2], m[3]), {})[int(m[1])] = rows[d]
    for arm, rr in arms.items():
        assert sorted(rr) == [1, 2, 3, 4, 5, 6], (arm, sorted(rr))
        print(arm)
        for k in ['cpu', 'gpu', 'render', 'updates', 'samples', 'composed', 'missed', 'present', 'layer', 'gpu_per_render', 'thread_sum', 'd_render', 'd_samples', 'd_frames', 'unitySpan', 'span']:
            v = [rr[i][k] for i in range(1, 7)]
            print(f'  {k:15s} mean {st.mean(v):.4f} [{min(v):.4f}, {max(v):.4f}]')
        print('  totals gap s (min, median, max) per round', [tuple(round(x, 3) for x in rr[i]['totals_gap']) for i in range(1, 7)])
        print('  frameCount step between totals lines', [rr[i]['frame_steps'] for i in range(1, 7)])
        print('  age of last camera render at totals line', [tuple(round(x, 3) for x in rr[i]['age']) for i in range(1, 7)])
        print('  frameCount mod 60 at totals lines', [rr[i]['fc_mod'] for i in range(1, 7)])
        names = set().union(*[set(rr[i]['threads']) for i in range(1, 7)])
        th = sorted(((st.mean([rr[i]['threads'].get(n, 0.0) for i in range(1, 7)]), n) for n in names), reverse=True)
        print('  threads ms/s (mean of six, same TID and starttime at both ends, summed by name):', [(n, round(v, 2)) for v, n in th if v >= 0.5])
    print('\n## paired differences 60 minus 1, mean over rounds [min, max]')
    for r_ in ['painter', 'none']:
        for k in ['cpu', 'gpu', 'render', 'updates', 'composed', 'missed', 'present']:
            v = [arms[(r_, '60')][i][k] - arms[(r_, '1')][i][k] for i in range(1, 7)]
            print(f'  {r_} {k:9s} {st.mean(v):+.4f} [{min(v):+.4f}, {max(v):+.4f}]')
    for k in ['cpu', 'gpu']:
        v = [(arms[('painter', '60')][i][k] - arms[('painter', '1')][i][k]) - (arms[('none', '60')][i][k] - arms[('none', '1')][i][k]) for i in range(1, 7)]
        print(f'  painter minus none reduction {k} {st.mean(v):+.4f} [{min(v):+.4f}, {max(v):+.4f}]')
    print('\n## order of launches by first snapshot time, with cost, to check selection')
    for d, r in sorted(rows.items(), key=lambda x: (L / x[0] / 'start').read_text().split()[0]):
        print(f"  {d:18s} {'ACC' if d in acc.values() else 'rej'} cpu {r['cpu']:8.2f} gpu {r.get('gpu', float('nan')):8.3f} span {r['span']:.3f} ntotals {r['ntotals']} unitySpan {r.get('unitySpan', float('nan')):.3f} drawable {r['drawable']} display {r.get('display', float('nan')):.2f}")
