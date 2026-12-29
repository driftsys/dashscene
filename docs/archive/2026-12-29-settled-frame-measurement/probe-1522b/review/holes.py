#!/usr/bin/env python3
"""Boost launches: the holes in the per-Update log, and the rates while settled and while drawing. Reads only."""
import sys, statistics as st
sys.argv = sys.argv[:1]
from delay import load
for d in ['delay-boost-60-0', 'delay-boost-60-1', 'delay-boost-60-2']:
    ups, res, tgs, mm = load(d)
    holes = [(a[1], b[1] - a[1] - 1, (b[2] - a[2]) * 1000, a[4], b[4]) for a, b in zip(ups, ups[1:]) if b[1] != a[1] + 1]
    print(d, 'holes (frame before, frames missing, ms across, needsFrame before/after):', [(f, n, round(ms, 2), x, y) for f, n, ms, x, y in holes])
    stimf = [u[1] for u in ups if u[8]]
    print('   nearest hole to any stimulus, frames:', min(abs(f - s) for f, *_ in holes for s in stimf), '; largest time across a hole ms', round(max(h[2] for h in holes), 2))
    # rates by state
    for state in (False, True):
        seg = [(b[2] - a[2], b[1] - a[1]) for a, b in zip(ups, ups[1:]) if a[4] == state]
        T = sum(x[0] for x in seg); F = sum(x[1] for x in seg)
        fr = {u[1]: u for u in ups}
        cams = sum(1 for e, f, t, w in res if f in fr and fr[f][4] == state)
        print(f"   needsFrame {state}: {T:.2f} s, frames/s {F/T:.1f}, camera renders/s {cams/T:.2f}")
    print('   target lines:', len(tgs), '; first six', tgs[:6])
