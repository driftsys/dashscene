#!/usr/bin/env python3
"""The compositor's side of the delay launches: the layer's setFrameRate vote buckets over time (from the raw `votes` polls),
and the display renderFrameRate changes in logcat, against the app's state. Reads only."""
import re, sys, statistics as st
sys.argv = sys.argv[:1]
from delay import load, L, rank
RR = re.compile(r'^\s*([\d.]+)\s+\d+\s+\d+ I DisplayDeviceRepository: Display device changed: .*?modeId (\d+), renderFrameRate ([\d.]+)')
def polls(d):
    t = (L / d / 'votes').read_text(errors='replace')
    out = []
    for p in t.split('poll ')[1:]:
        e = float(p.split('\n', 1)[0])
        b = {}
        # each layer block is preceded by its displayRefreshRate / renderRate / uid lines
        for m in re.finditer(r'displayRefreshRate = (\d+) fps\nrenderRate = (\d+) fps\nuid = \d+\nlayerName = SurfaceView\[com\.driftsys\.dashscene\.showcase[^\n]*\(BLAST\)[^\n]*\n(.*?)(?=\ndisplayRefreshRate = |\Z)', p, re.S):
            body = m[3]; tf = int(re.search(r'^totalFrames = (\d+)', body, re.M)[1]); v = re.search(r'^frameRate = ([\d.]+)\nframeRateCompatibility = (\w+)', body, re.M)
            b[(m[1], m[2], v[1], v[2])] = tf
        out.append((e, b))
    return out
def run(d, interval):
    ups, res, tgs, mm = load(d)
    pp = polls(d)
    print(f'\n=== {d} (interval {interval}) ===')
    sp = [b[0] - a[0] for a, b in zip(pp, pp[1:])]
    keys = sorted(set(k for _, b in pp for k in b))
    print(f'polls {len(pp)}, spacing max {max(sp):.3f} s; polls with no layer block {sum(1 for _, b in pp if not b)}; buckets (refresh, render, vote, compatibility) and final totalFrames:', {k: max(b.get(k, 0) for _, b in pp) for k in keys})
    # app state per poll interval, by logcat epoch of the Update lines
    import bisect
    ue = [u[0] for u in ups]
    cls = {}
    for (e0, b0), (e1, b1) in zip(pp, pp[1:]):
        i0 = bisect.bisect_left(ue, e0 - 0.05); i1 = bisect.bisect_right(ue, e1 + 0.05)
        if i0 >= i1:
            state = 'no Update (stall)' if 0 < i0 < len(ups) else 'outside'
            if state.startswith('no'): state = 'settled' if not ups[i0 - 1][4] else 'drawing'
        else:
            nf = set(u[4] for u in ups[i0:i1]); state = 'drawing' if nf == {True} else 'settled' if nf == {False} else 'mixed'
        c = cls.setdefault(state, {'s': 0.0})
        c['s'] += e1 - e0
        for k in keys:
            inc = b1.get(k, 0) - b0.get(k, 0)
            if b1 and b0: c[k] = c.get(k, 0) + inc
    for state, c in cls.items():
        print(f'  poll intervals where the app was {state}: {c["s"]:.1f} s; frames added per bucket:', {k: v for k, v in c.items() if k != 's' and v}, '; frames/s', round(sum(v for k, v in c.items() if k != 's') / c['s'], 2))
    # display render rate changes
    rr = []; last = None
    with open(L / d / 'player.log', errors='replace') as f:
        for l in f:
            if 'DisplayDeviceRepository' in l:
                m = RR.match(l)
                if m and m[3] != last: rr.append((float(m[1]), float(m[3]))); last = m[3]
    print('  display renderFrameRate values seen in logcat:', sorted(set(r for _, r in rr)), '; changes', len(rr))
    stim = [u for u in ups if u[8] != 0]
    rt = {}
    for e, f, t, w in res: rt.setdefault(f, (e, t))
    lat = []
    for u in stim:
        cam = min((v for f, v in rt.items() if v[1] >= u[2]), key=lambda v: v[1])
        up60 = [e for e, r in rr if r > 59 and e >= u[0] - 0.02]
        if up60: lat.append((1000 * (up60[0] - u[0]), 1000 * (up60[0] - cam[0]), 1000 * (cam[0] - u[0])))
    if lat and len(set(r for _, r in rr)) > 1:
        a = [x[0] for x in lat]; b = [x[1] for x in lat]
        print(f'  renderFrameRate back to 60 after a stimulus (logcat ms): after the firing Update: min {min(a):.0f} median {st.median(a):.0f} max {max(a):.0f}; after the first camera: min {min(b):.0f} median {st.median(b):.0f} max {max(b):.0f}; before the first camera in {sum(1 for x in b if x < 0)} of {len(b)}')
        print('    per stimulus (Update->rate 60, camera->rate 60, Update->camera):', [(round(x[0]), round(x[1]), round(x[2])) for x in lat])
for d, iv in [('delay-a-1-0', 1), ('delay-a-2-0', 2), ('delay-a-4-0', 4), ('delay-a-6-0', 6), ('delay-a-12-0', 12), ('delay-a-60-1', 60), ('delay-a-60-0', 60), ('b-delay-1-0', 1), ('b-delay-60-0', 60), ('delay-boost-60-0', 60), ('delay-boost-60-1', 60), ('delay-boost-60-2', 60)]:
    run(d, iv)
