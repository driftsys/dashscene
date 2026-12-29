#!/usr/bin/env python3
"""Independent reading of the probe-1522b delay launches from the per-Update and camera lines. Reads only; prints to stdout."""
import re, sys, math, statistics as st
from pathlib import Path
O = Path('<worktrees>/dashscene-v021-lanes/probe-1522b'); L = O / 'logs'
UP = re.compile(r'^\s*([\d.]+)\s+\d+\s+\d+ I Unity\s+: \[probe\] update (\d+) (\S+) (True|False) (True|False) (\d+) (True|False) (True|False) (\S+)')
RE = re.compile(r'^\s*([\d.]+)\s+\d+\s+\d+ I Unity\s+: \[probe\] render (\d+) (\S+) (True|False)')
TG = re.compile(r'^\s*([\d.]+)\s+\d+\s+\d+ I Unity\s+: \[probe\] target (\S+)')
MAINMAX = re.compile(r'\[showcase\] thread cost .*? over (\d+) frames .*?main mean (\S+) p50 (\S+) p95 (\S+) max (\S+) ms')
P = 1 / 60.0
def rank(v, q):
    s = sorted(v); return s[max(0, math.ceil(q * len(s)) - 1)]
def med(v):
    return st.median(v)
def summ(v, unit=1000.0):
    if not v: return 'none'
    return f'n {len(v)} min {min(v)*unit:.2f} median {med(v)*unit:.2f} p90 {rank(v,.9)*unit:.2f} max {max(v)*unit:.2f}'
def load(d):
    ups, res, tgs, mm = [], [], [], []
    with open(L / d / 'player.log', errors='replace') as f:
        for l in f:
            if '[probe] update' in l:
                m = UP.match(l)
                if m: ups.append((float(m[1]), int(m[2]), float(m[3]), m[4] == 'True', m[5] == 'True', int(m[6]), m[7] == 'True', m[8] == 'True', float(m[9])))
            elif '[probe] render' in l:
                m = RE.match(l)
                if m: res.append((float(m[1]), int(m[2]), float(m[3]), m[4] == 'True'))
            elif '[probe] target' in l:
                m = TG.match(l)
                if m: tgs.append((float(m[1]), m[2]))
            elif 'thread cost' in l:
                m = MAINMAX.search(l)
                if m: mm.append(m.groups())
    return ups, res, tgs, mm
def weighted_wait(gaps):
    """An input that arrives at a uniformly random instant inside the settled time waits for the end of the gap it falls in.
    Returns mean, and the quantile function of that wait, computed from the measured gaps."""
    tot = sum(gaps); mean = sum(g * g for g in gaps) / (2 * tot)
    s = sorted(gaps)
    def frac_above(x): return sum(g - x for g in s if g > x) / tot
    def q(p):
        lo, hi = 0.0, s[-1]
        for _ in range(60):
            mid = (lo + hi) / 2
            if frac_above(mid) > 1 - p: lo = mid
            else: hi = mid
        return hi
    return mean, q
def analyse(d, interval, verbose=True):
    ups, res, tgs, mm = load(d)
    print(f'\n=== {d} (interval {interval}) ===')
    fr = [u[1] for u in ups]
    disc = [(a, b) for a, b in zip(fr, fr[1:]) if b != a + 1]
    span = ups[-1][2] - ups[0][2]
    print(f'Updates logged {len(ups)}, frames {fr[0]}..{fr[-1]}, missing frame numbers {sum(b - a - 1 for a, b in disc)} in {len(disc)} places, Unity span {span:.2f} s, logged Updates/s {len(ups)/span:.2f}, frames/s by frameCount {(fr[-1]-fr[0])/span:.2f}; camera lines {len(res)} ({len(res)/span:.3f}/s)')
    backwards = sum(1 for a, b in zip(ups, ups[1:]) if b[2] < a[2])
    if backwards: print('  Update times going backwards:', backwards)
    if tgs: print('  target readbacks:', {v: sum(1 for _, x in tgs if x == v) for v in sorted(set(x for _, x in tgs))})
    rt = {}
    for e, f, t, w in res: rt.setdefault(f, (t, w))
    rlist = sorted((t, f, w) for f, (t, w) in rt.items())
    ut = {u[1]: u for u in ups}
    stim = [i for i, u in enumerate(ups) if u[8] != 0]
    print(f'stimuli (Update lines with a fired deadline): {len(stim)}; advanced and needsFrame both True on all: {all(ups[i][3] and ups[i][4] for i in stim)}')
    # settled gaps: gap from an Update with needsFrame False to the next Update
    gaps = [(ups[i + 1][2] - ups[i][2], i) for i in range(len(ups) - 1) if not ups[i][4] and ups[i + 1][1] == ups[i][1] + 1]
    g = [x[0] for x in gaps]
    rows = []
    for k, i in enumerate(stim):
        u = ups[i]; t = u[2]; due = u[8]
        nxt = ups[stim[k + 1]][2] if k + 1 < len(stim) else float('inf')
        cams = [(rtm, f) for rtm, f, w in rlist if rtm >= t and rtm < nxt]
        cam = cams[0] if cams else None
        ten = None
        for j in range(len(cams) - 9):
            ds = [cams[j + m + 1][0] - cams[j + m][0] for m in range(9)]
            if all(0.008 <= x <= 0.025 for x in ds) and abs(sum(ds) - 0.150) <= 0.010: ten = cams[j]; break
        prev_gap = t - ups[i - 1][2]
        # Updates in [t-3, t) and [t, t+3)
        pre = [ups[j + 1][2] - ups[j][2] for j in range(len(ups) - 1) if t - 3 <= ups[j][2] < t]
        post = [ups[j + 1][2] - ups[j][2] for j in range(len(ups) - 1) if t <= ups[j][2] < t + 3]
        # settle time before: last needsFrame True before the stimulus
        j = i - 1
        while j >= 0 and not ups[j][4]: j -= 1
        settled_for = due - ups[j + 1][2] if j + 1 < i else float('nan')
        # blocks after the advance: in-frame waits (Update to camera of the same frame) and frame-to-frame Update gaps above 2 periods, until the ten-run starts
        end = ten[0] if ten else t + 3
        blocks = []
        for j in range(i, len(ups) - 1):
            if ups[j][2] > end: break
            gp = ups[j + 1][2] - ups[j][2]
            if gp > 2 * P:
                f = ups[j][1]; r = rt.get(f)
                where = 'no camera in frame' if r is None else ('before camera' if r[0] - ups[j][2] > gp / 2 else 'after camera')
                blocks.append((f, round(gp * 1000, 1), where))
        rows.append(dict(frame=u[1], mod=u[1] % interval, before=u[6], due=due, seen=t - due, prev_gap=prev_gap, cam=(cam[0] - t) if cam else None, camframe=(cam[1] - u[1]) if cam else None,
                         ten=(ten[0] - t) if ten else None, pre=max(pre) if pre else None, post=max(post) if post else None, settled_for=settled_for, blocks=blocks, epoch=u[0]))
    if verbose:
        print('  frame  mod before  due-phase  seen(due->Update)  gap-before  Update->camera (frames)  Update->ten  due->camera  due->ten  settled-for  blocks after the advance (frame, ms, where)')
        for r in rows:
            f = lambda x: f'{x*1000:9.2f}' if x is not None else '        -'
            print(f"  {r['frame']:6d} {r['mod']:3d} {str(r['before']):5s} {r['due']%1:8.4f} {f(r['seen'])} {f(r['prev_gap'])} {f(r['cam'])} ({r['camframe']}) {f(r['ten'])} {f(r['seen']+r['cam'] if r['cam'] is not None else None)} {f(r['seen']+r['ten'] if r['ten'] is not None else None)} {r['settled_for']:6.2f}s {r['blocks']}")
    R = {}
    if rows:
        seen = [r['seen'] for r in rows]; cam = [r['cam'] for r in rows if r['cam'] is not None]; ten = [r['ten'] for r in rows if r['ten'] is not None]
        dc = [r['seen'] + r['cam'] for r in rows if r['cam'] is not None]; dt = [r['seen'] + r['ten'] for r in rows if r['ten'] is not None]
        print('  seen (due -> firing Update), ms:        ', summ(seen))
        print('  camera (firing Update -> camera), ms:   ', summ(cam))
        print('  ten (firing Update -> ten-run), ms:     ', summ(ten), f'; found {len(ten)}/{len(rows)}')
        print('  due -> first camera, ms:                ', summ(dc))
        print('  due -> ten-run, ms:                     ', summ(dt))
        print('  pre max gap, ms:                        ', summ([r['pre'] for r in rows if r['pre'] is not None]), '; windows without a gap start:', sum(1 for r in rows if r['pre'] is None))
        print('  post max gap, ms:                       ', summ([r['post'] for r in rows if r['post'] is not None]))
        print('  seen <= gap before the firing Update in all:', all(r['seen'] <= r['prev_gap'] + 1e-9 for r in rows), '; frame mod interval counts:', {m: sum(1 for r in rows if r['mod'] == m) for m in sorted(set(r['mod'] for r in rows))}, '; camera frame delta counts:', {m: sum(1 for r in rows if r['camframe'] == m) for m in sorted(set(r['camframe'] for r in rows if r['camframe'] is not None))})
        nb = [len(r['blocks']) for r in rows]
        print('  number of Update gaps above 33.4 ms between the advance and the ten-run, per stimulus:', nb, '; where:', {w: sum(1 for r in rows for b in r['blocks'] if b[2] == w) for w in ['before camera', 'after camera', 'no camera in frame']})
        R.update(seen=seen, cam=cam, ten=ten, dc=dc, dt=dt)
    if g:
        tot = sum(g); long_ = [x for x in g if x > 2 * P]
        mean, q = weighted_wait(g)
        print(f'  settled gaps: n {len(g)} min {min(g)*1000:.4f} median {med(g)*1000:.4f} p90 {rank(g,.9)*1000:.4f} p99 {rank(g,.99)*1000:.4f} max {max(g)*1000:.4f} ms; settled wall time {tot:.2f} s; gaps above 33.4 ms: {len(long_)} holding {100*sum(long_)/tot:.2f} % of the settled wall time; Updates per settled second {len(g)/tot:.2f}')
        print(f'  wait of an input arriving at a uniformly random settled instant until the next Update (computed from the gaps): mean {mean*1000:.2f} median {q(.5)*1000:.2f} p90 {q(.9)*1000:.2f} p99 {q(.99)*1000:.2f} max {max(g)*1000:.2f} ms')
        R.update(g=g, wmean=mean, wq=(q(.5), q(.9), q(.99)), share=sum(long_) / tot)
        # settled camera renders: period, frame mod interval, where the wait sits
        sres = [(t, f, w) for t, f, w in rlist if f in ut and not ut[f][4] and ut[f][5] == interval]
        if interval > 1 and sres:
            per = [b[0] - a[0] for a, b in zip(sres, sres[1:]) if b[1] - a[1] == interval]
            mods = {}
            for t, f, w in sres: mods[(f % interval, w)] = mods.get((f % interval, w), 0) + 1
            b4 = [t - ut[f][2] for t, f, w in sres]; af = [ut[f + 1][2] - t for t, f, w in sres if f + 1 in ut]
            print(f'  settled camera renders {len(sres)}: (frame mod interval, willCurrentFrameRender in the camera line) counts {mods}')
            if per: print(f'    period between settled renders one interval apart, ms: n {len(per)} min {min(per)*1000:.1f} median {med(per)*1000:.1f} p90 {rank(per,.9)*1000:.1f} max {max(per)*1000:.1f}; nominal {interval*P*1000:.1f}')
            print(f'    Update -> camera inside the rendering frame, ms: median {med(b4)*1000:.2f} p90 {rank(b4,.9)*1000:.2f} max {max(b4)*1000:.2f}; camera -> next Update, ms: median {med(af)*1000:.2f} p90 {rank(af,.9)*1000:.2f} max {max(af)*1000:.2f}')
            # trend of the render period inside each settled stretch
            stretches = []; cur = []
            for a, b in zip(sres, sres[1:]):
                if b[1] - a[1] == interval: cur.append((a[0], b[0] - a[0]))
                else:
                    if cur: stretches.append(cur)
                    cur = []
            if cur: stretches.append(cur)
            tr = [(len(s_), round(s_[0][1] * 1000, 1), round(med([x[1] for x in s_]) * 1000, 1), round(s_[-1][1] * 1000, 1)) for s_ in stretches if len(s_) >= 3]
            print('    per settled stretch (renders, first period, median, last period, ms):', tr)
            R['periods'] = per
    if mm: print('  player thread-cost lines (frames, main mean, p50, p95, max ms):', mm)
    R['rows'] = rows; R['ups'] = ups; R['rlist'] = rlist
    return R
if __name__ == '__main__':
    arms = [('delay-a-1-0', 1), ('delay-a-2-0', 2), ('delay-a-4-0', 4), ('delay-a-6-0', 6), ('delay-a-12-0', 12), ('delay-a-60-1', 60), ('delay-a-60-0', 60), ('b-delay-1-0', 1), ('b-delay-60-0', 60)]
    if len(sys.argv) > 1 and sys.argv[1] == 'boost': arms = [('delay-boost-60-0', 60), ('delay-boost-60-1', 60), ('delay-boost-60-2', 60)]
    out = {}
    for d, iv in arms: out[d] = analyse(d, iv)
    print('\n\n## summary table (ms). seen, camera, due->camera: 20 measured stimuli. wait: computed from all settled gaps for an input at a uniformly random instant.')
    print('launch | settled gap median / p90 / p99 / max | share of settled time in gaps > 33.4 ms | wait mean / median / p90 / p99 | seen median / p90 / max | camera median / p90 / max | due->camera median / p90 / max | due->ten median / p90 / max | bound: max gap + max camera')
    for d, iv in arms:
        r = out[d]
        if 'g' not in r or 'seen' not in r: continue
        g = r['g']; f = lambda v: f'{med(v)*1000:.1f} / {rank(v,.9)*1000:.1f} / {max(v)*1000:.1f}'
        print(f"{d} | {med(g)*1000:.2f} / {rank(g,.9)*1000:.2f} / {rank(g,.99)*1000:.2f} / {max(g)*1000:.2f} | {100*r['share']:.1f} % | {r['wmean']*1000:.1f} / {r['wq'][0]*1000:.1f} / {r['wq'][1]*1000:.1f} / {r['wq'][2]*1000:.1f} | {f(r['seen'])} | {f(r['cam'])} | {f(r['dc'])} | {f(r['dt']) if r['dt'] else '-'} | {(max(g)+max(r['cam']))*1000:.1f}")
