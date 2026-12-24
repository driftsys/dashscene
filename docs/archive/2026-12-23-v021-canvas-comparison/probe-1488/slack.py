#!/usr/bin/env python3
"""Per arm and scene, over every round of before-after/: frameReady cadence mean
and the ready-to-present slack (column 2 minus column 3 of each --latency row,
the time a finished frame waited for its present). With every arm at the panel
rate the cadence is capped; a larger slack means the GPU finished earlier."""
import glob, os, sys, statistics as st
root = sys.argv[1]
rows = {}
for f in sorted(glob.glob(os.path.join(root, 'r*-*', '*', 'sf-latency.txt'))):
    arm = os.path.basename(os.path.dirname(os.path.dirname(f))).split('-', 1)[1]
    scene = os.path.basename(os.path.dirname(f))
    r = []
    for line in open(f):
        p = line.split()
        if len(p) == 3 and all(x.isdigit() for x in p):
            a, b, c = map(int, p)
            if 0 < a < 9e18 and 0 < b < 9e18 and 0 < c < 9e18:
                r.append((a, b, c))
    if len(r) < 100:
        print(f"SKIP {f}: {len(r)} rows (<100 is not a reading)"); continue
    ready = [(r[i+1][2]-r[i][2])/1e6 for i in range(len(r)-1)]
    slack = [(b-c)/1e6 for a, b, c in r]
    rows.setdefault((scene, arm), []).append((st.mean(ready), st.median(slack), len(r)))
print(f"{'scene':11} {'arm':8} {'n':>2} {'frameReady mean (per round)':34} {'slack median ms (per round)':30}")
for (scene, arm), v in sorted(rows.items()):
    fr = ' '.join(f"{x[0]:.2f}" for x in v); sl = ' '.join(f"{x[1]:.2f}" for x in v)
    print(f"{scene:11} {arm:8} {len(v):>2} {fr:34} {sl:30}")
