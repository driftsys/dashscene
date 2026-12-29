#!/usr/bin/env python3
"""Where the long wait sits inside a frame: for every Update gap above 33.4 ms, the time from the Update to the camera line of the same frame
(wait before the camera render) against the time from that camera line to the next Update (wait after it). Reads only."""
import sys, statistics as st
sys.argv = sys.argv[:1]
from delay import load, P
for d, iv in [('delay-a-2-0', 2), ('delay-a-4-0', 4), ('delay-a-6-0', 6), ('delay-a-12-0', 12), ('delay-a-60-1', 60), ('delay-a-60-0', 60), ('b-delay-1-0', 1), ('b-delay-60-0', 60)]:
    ups, res, tgs, mm = load(d)
    rt = {}
    for e, f, t, w in res: rt.setdefault(f, t)
    for state in (False, True):
        c = {'before camera': [], 'after camera': [], 'no camera in the frame': []}
        for a, b in zip(ups, ups[1:]):
            g = b[2] - a[2]
            if a[4] != state or g <= 2 * P or b[1] != a[1] + 1: continue
            r = rt.get(a[1])
            if r is None: c['no camera in the frame'].append(g)
            elif r - a[2] > g / 2: c['before camera'].append(g)
            else: c['after camera'].append(g)
        print(f"{d:14s} needsFrame {str(state):5s} gaps above 33.4 ms:", {k: (len(v), round(st.median(v) * 1000, 1), round(max(v) * 1000, 1)) for k, v in c.items() if v}, '(count, median ms, max ms)')
