"""GPU frames that the player could not read, for each counted window, and the means with and without them.
usage: unread.py > ../unread.txt; reads raw/r<n>-<arm>/sweep-A.log. The first window of an entry is not counted, nor one after the sixth, as in parse.py's marks."""
import collections, glob, os, re
os.chdir(os.path.dirname(os.path.dirname(os.path.abspath(__file__))))
mean = lambda v: sum(v) / len(v)
W = collections.defaultdict(lambda: collections.defaultdict(list))
for d in sorted(glob.glob('raw/r*-*')):
    t = open(d + '/sweep-A.log', errors='replace').read()
    for e, n, m, u in re.findall(r'\[showcase\] gpu time — \w+ (\S+) at \S+ over (\d+) frames — gpu mean ([\d.]+) .*?unread (\d+)', t): W[d[4:]][e].append((float(m), int(u)))
total = frames = 0; A = collections.defaultdict(dict)
print(f'{"launch":22}{"entry":12}{"unread of 1200":>15}{"%":>7}  each counted window, mean ms (unread)')
for d in W:
    for e, w in W[d].items():
        w = w[1:6]; u = sum(x[1] for x in w); total += u; frames += 240 * len(w)
        n, arm = re.match(r'r(\d+)-(.+)', d).groups(); A[arm, e][int(n)] = (mean([x[0] for x in w]), u / (240 * len(w)))
        print(f'{d:22}{e:12}{u:15}{100*u/(240*len(w)):7.1f}  ' + ' '.join(f'{a:.2f} ({b})' for a, b in w))
print(f'\n{total} of {frames} frames unread, {100*total/frames:.1f} %')
print('\n## the scenes at rest: rounds with more than 5 % unread against the others, GPU ms')
S = {}
for e in ('surfaces', 'typography', 'layout'):
    for arm in ('painter-rest', 'canvas-rest'):
        v = A[arm, e]; hi, lo = {n: x[0] for n, x in v.items() if x[1] > .05}, {n: x[0] for n, x in v.items() if x[1] <= .05}
        S[arm, e] = hi, lo; f = lambda q: f'{mean(list(q.values())):.3f} (rounds {" ".join(map(str, q))})' if q else 'none'
        print(f'  {e:11}{arm:13} with {f(hi):30} without {f(lo)}')
    (ph, pl), (ch, cl) = S['painter-rest', e], S['canvas-rest', e]; g = lambda a, b: f'{mean(list(a.values())) - mean(list(b.values())):+.3f}' if a and b else 'no pair'
    allp = list(ph.values()) + list(pl.values())
    print(f'    painter minus Canvas: both with {g(ph, ch)}, both without {g(pl, cl)}, all painter rounds against the Canvas rounds without ' + (f'{mean(allp) - mean(list(cl.values())):+.3f}' if cl else 'none'))
