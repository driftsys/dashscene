"""`typography`: every reading of each arm over rounds 1 to 6, and the differences inside each launch."""
import os, re, glob, statistics as st
L = os.path.dirname(os.path.dirname(os.path.abspath(__file__))); V = {}; W = {}
for r in range(1, 7):
    for l in open(f'{L}/raw/r{r}/run.log'):
        f = l.split('|')
        if len(f) > 8 and f[1] == 'typography': V.setdefault(f[2], {})[r] = float(f[3])
    for p in glob.glob(f'{L}/raw/r{r}/typography-[0-9]*.log'):
        for a, m in [(b, float(m)) for m, b in re.findall(r'gpu mean ([\d.]+) p50 \S+ .*?\| arm (\S+), renderer', open(p, errors='replace').read())]:
            if m < 100: W.setdefault(a, []).append(m)
for a in ('p', 'ramp', 'textk', 'port', 'wq', 'canvas'):
    v = V[a]; print(f'{a:7}', ' '.join(f'{v[r]:.3f}' for r in sorted(v)), f' mean {st.mean(v.values()):.3f} range {max(v.values()) - min(v.values()):.3f}; all windows: n {len(W[a])} median {st.median(W[a]):.3f} min {min(W[a]):.2f} max {max(W[a]):.2f}')
for a in ('p', 'ramp', 'textk', 'port', 'wq'):
    d = [V[a][r] - V['canvas'][r] for r in range(1, 7)]; print(f'{a} minus canvas', ' '.join(f'{x:+.3f}' for x in d), f'mean {st.mean(d):+.3f}')
