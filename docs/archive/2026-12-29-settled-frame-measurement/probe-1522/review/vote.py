#!/usr/bin/env python3
"""The compositor's side: the setFrameRate vote on the player's layer and the display render-rate changes. Reads only."""
import re, os, statistics as st
from pathlib import Path
O = Path('<worktrees>/dashscene-v021-lanes/probe-1522'); L = O / 'logs'
acc = dict(l.split() for l in (O / 'accepted').read_text().splitlines())
RR = re.compile(r'^\s*([\d.]+)\s+\d+\s+\d+ I DisplayDeviceRepository: Display device changed: .*?modeId (\d+), renderFrameRate ([\d.]+)', re.M)
print('## cost launches: vote on the SurfaceView layer in the timestats dump, and display renderFrameRate changes logged inside the window')
for name, d in acc.items():
    p = L / d
    if not (p / 'sf').exists(): continue
    t = (p / 'sf').read_text(errors='replace')
    b = [x for x in re.split(r'(?=^layerName = )', t, flags=re.M) if x.startswith('layerName = SurfaceView[com.driftsys')]
    vote = re.search(r'SetFrateRate vote for this layer:\nframeRate = ([\d.]+)\nframeRateCompatibility = (\w+)', b[0]) if b else None
    glob_rates = re.findall(r'^displayRefreshRate = (\d+) fps\nrenderRate = (\d+) fps', t[:t.index('layerName = ')] if 'layerName = ' in t else t, re.M)
    t0 = float((p / 'start').read_text().split()[0]); t1 = float((p / 'end').read_text().split()[0])
    pl = (p / 'player.log').read_text(errors='replace')
    allrr = [(float(a), float(c)) for a, b_, c in RR.findall(pl)]
    before = [r for e, r in allrr if e < t0]; inside = [(round(e - t0, 2), r) for e, r in allrr if t0 <= e <= t1]
    print(f'  {d:17s} vote {vote[1] if vote else None} {vote[2] if vote else ""}; global (refresh, render) buckets {sorted(set(glob_rates))}; render rate entering the window {before[-1] if before else None}; changes inside {inside}')
print('\n## delay launches: display renderFrameRate changes against advance and camera events (epoch seconds, last 3 integer digits kept)')
EV = re.compile(r'^\s*([\d.]+)\s+\d+\s+\d+ I Unity\s+: \[probe\] (advance|render) (\d+) (\S+)', re.M)
for d in ['delay-1-0', 'delay-60-0', 'delay-60-1', 'delay-60-2']:
    pl = (L / d / 'player.log').read_text(errors='replace')
    items = [(float(e), f'{k.upper()} frame {f}') for e, k, f, _ in EV.findall(pl)]
    rr = []; last = None
    for e, m, r in RR.findall(pl):
        if r != last: rr.append((float(e), f'display renderFrameRate -> {float(r):.0f}')); last = r
    items += rr; items.sort()
    print('---', d)
    lastadv = lastcam = None; lat = []
    for e, s in items:
        extra = ''
        if s.startswith('ADVANCE'): lastadv = e
        if s.startswith('RENDER'): lastcam = e
        if '-> 60' in s and lastadv:
            extra = f'   ({1000 * (e - lastadv):.0f} ms after the last advance, {1000 * (e - lastcam):.0f} ms after the last camera event)' if lastcam else ''
            if lastcam and lastcam >= lastadv: lat.append((1000 * (e - lastadv), 1000 * (e - lastcam)))
        if '-> 20' in s and lastcam: extra = f'   ({e - lastcam:.2f} s after the last logged camera event)'
        print(f'  {e % 1000:8.3f} {s}{extra}')
    if lat: print('  render rate back to 60: ms after the camera event, min/median/max', round(min(x[1] for x in lat)), round(st.median([x[1] for x in lat])), round(max(x[1] for x in lat)), '; never before the camera event:', all(x[1] > 0 for x in lat))
