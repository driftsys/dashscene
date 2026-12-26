"""D1's CPU clause under four counts of frames, from framecount.txt and raw/*/unity-cpu.md. usage: cpu-counts.py > ../cpu-counts.txt
composed: the compositor's composed frames. sum: composed plus missed, the count of the report.
player: the frames the player itself drew in the interval.
layer: the count for the player's layer, by which unity-cpu.md divides. It loses about 65 frames at a time (panel-rate.txt)."""
import collections, os, re
os.chdir(os.path.dirname(os.path.dirname(os.path.abspath(__file__))))
T, F = collections.defaultdict(dict), collections.defaultdict(list)
for l in open('framecount.txt'):
    m = re.match(r'r(\d)-(painter|canvas)-(rest|pulse) +(surfaces|typography|layout) .* ([\d.]+) +([\d.]+) +([\d.]+)$', l.rstrip())
    if m and not re.match(r'r\d-\S+-\d', l):
        for k, v in zip(('composed', 'sum', 'player'), m.groups()[4:]): T[m[3], m[4], k, m[2]][int(m[1])] = float(v)
for (st, e, r) in {(k[0], k[1], k[3]) for k in list(T)}:
    for n in T[st, e, 'sum', r]:
        d = f'raw/r{n}-{r}-{st}'; at = open(d + '/args.txt').read().split('-entries ')[1].strip().split(',').index(e)
        row = [x.strip() for x in [l for l in open(d + '/unity-cpu.md') if l.startswith('| A')][at].split('|')]
        T[st, e, 'layer', r][n] = float(row[8]); F[st, e, r].append(int(row[5]))
mean = lambda v: sum(v) / len(v)
for (st, e, k, r), a in sorted(T.items()):
    if r != 'painter': continue
    b = T[st, e, k, 'canvas']; x, y = list(a.values()), list(b.values()); d = mean(x) - mean(y); band = max(max(x) - min(x), max(y) - min(y))
    p = [a[i] - b[i] for i in sorted(a)]
    print(f'{st:6}{e:11}{k:9} n={len(x)}/{len(y)} painter {mean(x):.3f} Canvas {mean(y):.3f} difference {d:+.3f} band {band:.3f} '
          + ('no result' if abs(d) <= band else 'below' if d < 0 else 'ABOVE') + '; rounds ' + ' '.join(f'{v:+.3f}' for v in p))
print('frames in the layer\'s count:', min(min(v) for v in F.values()), 'to', max(max(v) for v in F.values()))
