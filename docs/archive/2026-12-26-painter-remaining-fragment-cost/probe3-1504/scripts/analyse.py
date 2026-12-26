"""Tables from raw/r1/run.log and raw/r2/run.log. usage: analyse.py [round ...]"""
import os, sys
L = os.path.dirname(os.path.dirname(os.path.abspath(__file__))); V = {}; N = {}; W = {}
rounds = sys.argv[1:] or ['1', '2']
for r in rounds:
    for l in open(f'{L}/raw/r{r}/run.log'):
        f = l.rstrip().split('|')
        if len(f) > 8 and f[0] == r:
            assert (f[1], f[2]) not in V or r not in V[f[1], f[2]], l
            V.setdefault((f[1], f[2]), {})[r] = float(f[3]); N[f[1], f[2]] = f[8]; W[f[1], f[2], r] = float(f[5]) - float(f[4])
mean = lambda k: sum(V[k].values()) / len(V[k])
spread = lambda k: max(V[k].values()) - min(V[k].values())
fl = [x for (d, a), v in V.items() if a == 'none' for x in v.values()]
print(f'floor mean {sum(fl) / len(fl):.3f} ms, {len(fl)} readings, {min(fl):.3f}..{max(fl):.3f}')
ARMS = 'p ramp radsel layout textk all port k sq sg w wq wqa canvas none old-xc old-canvas'.split()
for d in 'S1 RR1 G1 A6 surfaces typography layout'.split():
    print(f'\n{d:11}{"rounds":>17} {"mean":>7} {"spread":>7} {"-P":>8} {"-Canvas":>8}  draws and programs')
    for a in ARMS:
        k = (d, a)
        if k not in V: continue
        dp = mean(k) - mean((d, 'p')); dc = mean(k) - mean((d, 'canvas'))
        print(f'{a:11}{" / ".join(f"{V[k][r]:.3f}" for r in rounds if r in V[k]):>17} {mean(k):7.3f} {spread(k):7.3f} {dp:+8.3f} {dc:+8.3f}  {N[k]}')
big = sorted(((spread(k), k) for k in V), reverse=True)[:5]
print('\nlargest spreads', [(round(s, 3), *k) for s, k in big])
print('largest range of windows in one reading', max((x, k) for k, x in W.items()))
