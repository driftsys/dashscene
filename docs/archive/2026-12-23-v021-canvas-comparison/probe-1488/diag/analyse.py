#!/usr/bin/env python3
"""Wave 11: the readings table from r*/run.log. Prints arm x renderer, per round."""
import glob, re, collections
T = collections.defaultdict(dict); zeros = tot = 0
for f in sorted(glob.glob(__file__.rsplit('/', 1)[0] + '/r*/run.log')):
    for l in open(f):
        m = re.match(r'r(\d+)\|(\w+)\|(\w+)\|(\w+)\|([\d.]+)\|([\d.]+)\|([\d.]+)\|(\d+) win\|zero (\d+)/(\d+)\|(.*)', l)
        if m:
            r, a, w, e, mean, lo, hi, n, z, fr, d = m.groups()
            T[(e, 'const' if a == 'const' else w)][int(r)] = (float(mean), float(lo), float(hi), int(n), d)
            zeros += int(z); tot += int(fr)
E = 'E0 E1 S1 A1 A6 N400 G1 RR1 surfaces typography layout'.split()
for w in ('painter', 'const', 'canvas', 'none'):
    print('##', w)
    for e in E:
        v = T.get((e, w))
        if v:
            ms = [v[r][0] for r in sorted(v)]
            print(f"{e:10} " + '  '.join(f"r{r} {v[r][0]:.3f} [{v[r][1]:.2f},{v[r][2]:.2f}] n{v[r][3]}" for r in sorted(v))
                  + f"  spread {max(ms)-min(ms):.3f} mean {sum(ms)/len(ms):.3f} | {v[min(v)][4]}")
print('zero frames', zeros, 'of', tot)
