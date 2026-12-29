#!/usr/bin/env python3
"""After each return to the settled state: the sequence of Update gaps above 33.4 ms (offset from the first settled Update, length), and where the stimulus deadline fell. Reads only."""
import sys
sys.argv = sys.argv[:1]
from delay import load, P
def run(d, interval, maxshow=24):
    ups, res, tgs, mm = load(d)
    print(f'\n=== {d} (interval {interval}) ===')
    i = 0; n = 0; firsts = []; seconds = []; bursts = []
    while i < len(ups):
        if ups[i][4]: i += 1; continue
        j = i
        while j < len(ups) and not ups[j][4]: j += 1
        t0 = ups[i][2]
        seq = [(ups[k][2] - t0, ups[k + 1][2] - ups[k][2], ups[k][1] % interval) for k in range(i, min(j, len(ups) - 1)) if ups[k + 1][2] - ups[k][2] > 2 * P]
        due = ups[j][8] - t0 if j < len(ups) and ups[j][8] else None
        if n < maxshow:
            print(f'  settle at frame {ups[i][1]} t {t0:.3f}; long gaps (offset s, ms, frame mod interval at gap start):', [(round(a, 2), round(b * 1000), m) for a, b, m in seq][:9], '; deadline at offset', None if due is None else round(due, 3), '; Updates in stretch', j - i)
        if seq: firsts.append(seq[0][1])
        if len(seq) > 1: seconds.append(seq[1][1])
        # burst size: Updates between consecutive long gaps
        idx = [k for k in range(i, min(j, len(ups) - 1)) if ups[k + 1][2] - ups[k][2] > 2 * P]
        bursts += [(b - a, ups[b][2] - ups[a + 1][2]) for a, b in zip(idx, idx[1:])]
        n += 1; i = j
    import statistics as st
    if firsts: print(f'  first long gap after settling, ms: n {len(firsts)} min {min(firsts)*1000:.0f} median {st.median(firsts)*1000:.0f} max {max(firsts)*1000:.0f}; second: n {len(seconds)} min {min(seconds)*1000:.0f} median {st.median(seconds)*1000:.0f} max {max(seconds)*1000:.0f}' if seconds else firsts)
    if bursts:
        nb = [b[0] for b in bursts]; tb = [b[1] for b in bursts]
        print(f'  between two long gaps: Updates {sorted(set(nb))[:12]} (median {st.median(nb)}); time those Updates take, ms: median {st.median(tb)*1000:.1f} max {max(tb)*1000:.1f}')
for d, iv in [('delay-a-2-0', 2), ('delay-a-4-0', 4), ('delay-a-6-0', 6), ('delay-a-12-0', 12), ('delay-a-60-1', 60), ('delay-a-60-0', 60), ('b-delay-60-0', 60)]:
    run(d, iv)
