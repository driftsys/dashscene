#!/usr/bin/env python3
"""Independent reading of the probe-1522 delay launches. Reads only; prints to stdout."""
import re, statistics as st
from pathlib import Path
L = Path('<worktrees>/dashscene-v021-lanes/probe-1522/logs')
LINE = re.compile(r'^\s*([\d.]+)\s+\d+\s+\d+ I Unity\s+: (.*)$')

def read(d):
    ev = []
    for l in (L / d / 'player.log').read_text(errors='replace').splitlines():
        m = LINE.match(l)
        if not m: continue
        e, s = float(m[1]), m[2]
        a = re.match(r'\[probe\] advance (\d+) (\S+) (\S+) (\S+)', s)
        r = re.match(r'\[probe\] render (\d+) (\S+) (\S+)', s)
        g = re.match(r'\[showcase\] gpu time — .* over (\d+) frames .* unread (\d+)', s)
        t = re.match(r'\[showcase\] thread cost — .* over (\d+) frames — main mean (\S+) p50 (\S+) p95 (\S+) max (\S+) ms', s)
        f = re.match(r'\[showcase\] frame cost — .* over (\d+) frames — tick (\S+) ms, draw mean (\S+) p50 (\S+) p95 (\S+) max (\S+) ms', s)
        if a: ev.append((e, 'advance', int(a[1]), float(a[2]), a[3], float(a[4])))
        elif r: ev.append((e, 'render', int(r[1]), float(r[2]), r[3]))
        elif g: ev.append((e, 'gpu', int(g[1]), int(g[2])))
        elif t: ev.append((e, 'thread', int(t[1]), float(t[2]), float(t[3]), float(t[4]), float(t[5])))
        elif f: ev.append((e, 'frame', int(f[1]), float(f[2]), float(f[3]), float(f[6])))
    return ev

def presents(d):
    """Union of all finite rows of every --latency poll: (desired, actual present, frame ready) in monotonic ns; and clock samples."""
    rows = set(); clocks = []
    for l in (L / d / 'latency').read_text(errors='replace').splitlines():
        p = l.split()
        if p and p[0] == 'clock' and len(p) >= 4:
            clocks.append((float(p[1]), float(p[2]), float(p[3])))
        elif len(p) == 3 and all(x.isdigit() for x in p):
            v = tuple(int(x) for x in p)
            if all(0 < x < 9e18 for x in v): rows.add(v)
    return sorted(rows, key=lambda v: v[1]), clocks

def suspend_ms(d):
    out = []
    for k in ['clock-start', 'clock-end']:
        m = re.search(r'Uptime: (\d+) Realtime: (\d+)', (L / d / k).read_text(errors='replace'))
        out.append(int(m[2]) - int(m[1]))
    return out

for d in ['delay-1-0', 'delay-60-0', 'delay-60-1', 'delay-60-2']:
    ev = read(d)
    pl = (L / d / 'player.log').read_text(errors='replace')
    print(f'\n===== {d}: interval {sorted(set(re.findall(r"showcase. interval: (\d+)", pl)))} pulse {sorted(set(re.findall(r"showcase. pulse: ([^\r\n]+)", pl)))} drawable {sorted(set(re.findall(r"showcase. drawable: (\S+)", pl)))}')
    rows, clocks = presents(d)
    sus = suspend_ms(d)
    # epoch -> monotonic: /proc/uptime (boottime, s) minus suspended time; the date bracket midpoint is the epoch of that sample
    offs = [((a + c) / 2) - (u - sus[0] / 1000) for a, u, c in clocks]
    off = st.median(offs)
    print(f'gfxinfo Realtime-Uptime at both ends (ms): {sus}; epoch-monotonic offset median {off:.4f}, spread {max(offs) - min(offs):.4f} s over {len(clocks)} clock samples; presents {len(rows)}')
    # unity realtime -> epoch: smallest (logcat epoch - unity now) over the probe lines
    uo = min(e[0] - e[3] for e in ev if e[1] in ('advance', 'render'))
    ps = [r[1] / 1e9 + off - uo for r in rows]   # actual present times on the Unity realtime axis
    gaps = [b - a for a, b in zip(ps, ps[1:])]
    print(f'present-to-present gaps: n {len(gaps)}, share under 25 ms {sum(g < .025 for g in gaps) / len(gaps):.3f}, gaps over 0.5 s: {len([g for g in gaps if g > .5])}, over 1.5 s: {len([g for g in gaps if g > 1.5])}')
    big = sorted(round(g, 2) for g in gaps if g > .5)
    print('  gaps over 0.5 s, sorted:', big)
    print('advance: frame, realtime, willRender (logged after the interval was set), s since last needsFrame | render: frame, realtime | frame delta, delay ms | previous present before advance (s before), first present after advance (ms after), first present after the camera event (ms after)')
    pend = None; pairs = []; over = 0
    for e in ev:
        if e[1] == 'advance':
            if pend is not None: over += 1
            pend = e
        elif e[1] == 'render' and pend is not None:
            a = pend; pend = None
            before = [p for p in ps if p <= a[3]]; after = [p for p in ps if p > a[3]]; afterr = [p for p in ps if p > e[3]]
            pb = a[3] - before[-1] if before else float('nan'); pa = 1000 * (after[0] - a[3]) if after else float('nan'); pr = 1000 * (afterr[0] - e[3]) if afterr else float('nan')
            pairs.append((e[2] - a[2], 1000 * (e[3] - a[3])))
            print(f'  adv {a[2]:5d} (mod 60 = {a[2] % 60:2d}) t {a[3]:9.4f} {a[4]} gap {a[5]:7.3f} | rnd {e[2]:5d} t {e[3]:9.4f} {e[4]} | d {e[2] - a[2]} {1000 * (e[3] - a[3]):9.2f} ms | prev present {pb:6.3f} s before, next present {pa:8.1f} ms after advance, {pr:7.1f} ms after camera')
    dl = [p[1] for p in pairs]
    print(f'pairs {len(pairs)} overwritten advances {over} unanswered {pend is not None}; delay ms min/median/max {min(dl):.2f} / {st.median(dl):.2f} / {max(dl):.2f}; frame deltas {sorted(set(p[0] for p in pairs))}')
    print(f'  first 20 only: {min(dl[:20]):.2f} / {st.median(dl[:20]):.2f} / {max(dl[:20]):.2f}' if len(dl) >= 20 else '  fewer than 20 pairs')
    print(f'  delays over 1000 ms: {sum(x > 1000 for x in dl)} of {len(dl)}; under 200 ms: {sum(x < 200 for x in dl)}')
    # frame rate between consecutive advances, and scaled time
    adv = [e for e in ev if e[1] == 'advance']
    print('between consecutive advances: frames, realtime s, frames/s')
    for a, b in zip(adv, adv[1:]):
        print(f'    {a[2]}->{b[2]}: {b[2] - a[2]} frames in {b[3] - a[3]:.3f} s = {(b[2] - a[2]) / (b[3] - a[3]):.2f} frames/s; pulse period is 4 scaled s, so mean Time.deltaTime {4000 / (b[2] - a[2]):.2f} ms against mean real frame time {1000 * (b[3] - a[3]) / (b[2] - a[2]):.2f} ms')
    # every gpu time line is 240 Updates (one Push per Update)
    g = [e for e in ev if e[1] == 'gpu']
    print('gpu time lines (one per 240 Updates): seconds between consecutive lines, frames read')
    print('   ', [(round(b[0] - a[0], 2), b[2]) for a, b in zip(g, g[1:])])
    for e in ev:
        if e[1] == 'thread': print(f'  thread cost over {e[2]} drawn frames: main mean {e[3]} p50 {e[4]} p95 {e[5]} max {e[6]} ms')
        if e[1] == 'frame': print(f'  frame cost over {e[2]} drawn frames: tick {e[3]} draw mean {e[4]} max {e[5]} ms')
    # inference of the next Update's time after an advance, when a second advance follows before the animation ended
    for a, b in zip(adv, adv[1:]):
        last = b[3] - b[5]
        if last - a[3] < 0.1:
            print(f'  INFERENCE: advance {b[2]} reports last needsFrame at {last:.5f}, {1000 * (last - a[3]):.2f} ms after advance {a[2]} at {a[3]:.5f}: an Update with needsFrame ran then and no later one until frame {b[2]}')

print('\n\n===== present timeline on the Unity realtime axis (runs of presents closer than 25 ms are folded), with probe events')
for d in ['delay-60-0', 'delay-60-1', 'delay-60-2']:
    ev = read(d); rows, clocks = presents(d); sus = suspend_ms(d)
    off = st.median([((a + c) / 2) - (u - sus[0] / 1000) for a, u, c in clocks])
    uo = min(e[0] - e[3] for e in ev if e[1] in ('advance', 'render'))
    items = [(r[1] / 1e9 + off - uo, 'P', (r[1] - r[2]) / 1e6) for r in rows]   # present; ms between frame ready and present
    items += [(e[3], 'ADVANCE ' + str(e[2])) for e in ev if e[1] == 'advance'] + [(e[3], 'CAMERA ' + str(e[2])) for e in ev if e[1] == 'render']
    items += [(e[0] - uo, f'gpu-time line (240 Updates), {e[2]} read') for e in ev if e[1] == 'gpu']
    items.sort()
    print('---', d, '(first 75 s)')
    run = []
    def flush():
        global run
        if not run: return
        if len(run) == 1: print(f'  {run[0][0]:9.3f} present (ready-to-present {run[0][2]:.0f} ms)')
        else: print(f'  {run[0][0]:9.3f} .. {run[-1][0]:9.3f} {len(run)} presents, {(len(run) - 1) / (run[-1][0] - run[0][0]):.1f} per s')
        run = []
    for it in items:
        if it[0] > 75: break
        if it[1] == 'P':
            if run and it[0] - run[-1][0] > .025: flush()
            run.append(it)
        else:
            flush(); print(f'  {it[0]:9.3f} {it[1]}')
    flush()

print('\n\n===== --latency rows held more than 300 ms between frame ready and present: desired present minus frame ready, actual minus desired (ms)')
for d in ['delay-1-0', 'delay-60-0', 'delay-60-1', 'delay-60-2']:
    rows, clocks = presents(d)
    held = [r for r in rows if (r[1] - r[2]) / 1e6 > 300]
    dd = [(r[0] - r[2]) / 1e6 for r in rows]; ad = [(r[1] - r[0]) / 1e6 for r in rows]
    print(d, 'rows', len(rows), 'held', len(held), '| all rows: desired-ready median', round(st.median(dd), 1), 'actual-desired median', round(st.median(ad), 1))
    print('   held rows (desired-ready, actual-desired):', [(round((r[0] - r[2]) / 1e6), round((r[1] - r[0]) / 1e6)) for r in held][:30])
    # gap to the previous present for every row, classified
    prev = None; iso = []
    for r in rows:
        if prev is not None and (r[1] - prev[1]) / 1e9 > .5:
            iso.append(((r[1] - prev[1]) / 1e9, (r[0] - prev[0]) / 1e9, (r[2] - prev[2]) / 1e9))
        prev = r
    print('   presents arriving more than 0.5 s after the previous one: count', len(iso), '; gap in actual present, in desired present, in frame ready (s), first 25:')
    print('   ', [tuple(round(x, 2) for x in i) for i in iso][:25])

print('\n\n===== per advance: camera delay; present of the first buffer whose frame-ready time is after the camera event; start of sustained presentation (3 presents within 110 ms)')
print('(all on the Unity realtime axis; alignment uncertainty about 20 ms; "ready" is the third --latency column)')
for d in ['delay-1-0', 'delay-60-0', 'delay-60-1', 'delay-60-2']:
    ev = read(d); rows, clocks = presents(d); sus = suspend_ms(d)
    off = st.median([((a + c) / 2) - (u - sus[0] / 1000) for a, u, c in clocks])
    uo = min(e[0] - e[3] for e in ev if e[1] in ('advance', 'render'))
    P = [(r[1] / 1e9 + off - uo, r[2] / 1e9 + off - uo) for r in rows]  # (present, ready)
    pend = None; out = []
    for e in ev:
        if e[1] == 'advance': pend = pend or e
        elif e[1] == 'render' and pend:
            a = pend; pend = None
            pre = [p for p in P if p[0] > a[3] and p[1] < a[3] - .02]           # presented after the advance, ready before it
            first = next((p for p in P if p[1] > e[3] - .005), None)            # ready after the camera event
            sus_ = next((P[i][0] for i in range(len(P) - 2) if P[i][0] > a[3] and P[i + 2][0] - P[i][0] < .11), None)
            out.append((a[2], 1000 * (e[3] - a[3]), len(pre), 1000 * (first[0] - a[3]) if first else None, 1000 * (sus_ - a[3]) if sus_ else None))
    for o in out:
        print(f'  {d} adv {o[0]:5d}: camera {o[1]:8.1f} ms; buffers presented after the advance but ready before it: {o[2]}; first post-camera buffer presented {o[3]:8.1f} ms after the advance; sustained presentation starts {o[4]:8.1f} ms after the advance')
    f = [o[3] for o in out]; s = [o[4] for o in out]
    print(f'  {d}: first post-camera buffer presented, ms after advance: min/median/max {min(f):.1f} / {st.median(f):.1f} / {max(f):.1f}; sustained presentation: {min(s):.1f} / {st.median(s):.1f} / {max(s):.1f}')
