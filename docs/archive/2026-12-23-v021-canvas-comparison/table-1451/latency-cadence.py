#!/usr/bin/env python3
"""Interval histograms from a `dumpsys SurfaceFlinger --latency` dump.

Columns per frame row: desired present, actual present, frame ready
(nanoseconds). The present cadence is column 2's consecutive differences;
the frameReady cadence — D2's GPU-frame instrument — is column 3's.
Rows with a zero or a sentinel (INT64_MAX) timestamp are skipped.
"""
import sys
from collections import Counter

def rows(path):
    out = []
    with open(path) as f:
        for line in f:
            parts = line.split()
            if len(parts) == 3 and all(p.isdigit() for p in parts):
                a, b, c = (int(p) for p in parts)
                if 0 < a < 9e18 and 0 < b < 9e18 and 0 < c < 9e18:
                    out.append((a, b, c))
    return out

def hist(values, name):
    ms = [round(v / 1e6) for v in values]
    c = Counter(ms)
    n = len(ms)
    if n == 0:
        print(f"  {name}: no intervals")
        return
    mean = sum(values) / n / 1e6
    srt = sorted(v / 1e6 for v in values)
    med = srt[n // 2]
    over17 = sum(1 for v in srt if v > 17.0)
    print(f"  {name}: {n} intervals, mean {mean:.1f} ms, median {med:.1f} ms, "
          f">17 ms: {over17} ({100.0*over17/n:.1f} %)")
    for k in sorted(c):
        print(f"    {k:3d} ms: {c[k]:3d}")

for path in sys.argv[1:]:
    r = rows(path)
    print(f"{path}: {len(r)} frame rows")
    if len(r) < 2:
        continue
    present = [r[i+1][1] - r[i][1] for i in range(len(r)-1)]
    ready = [r[i+1][2] - r[i][2] for i in range(len(r)-1)]
    hist(ready, "frameReady cadence (col 3)")
    hist(present, "present cadence (col 2)")
