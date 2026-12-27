"""D1's test of the panel rate, for each launch: the share of the presented intervals above 17 ms.
usage: panel-rate.py <directory of launches>...; reads <launch>/A-entry-<n>-sf-timestats.txt and the entries from sweep-A.log.
layer: `present2present` of the player's layer. display: the global `presentToPresent` of the same dump. The buckets have
the name of their lower bound, so the 17ms bucket and those after it are above 17 ms. `>=18` leaves the 17ms bucket out:
its intervals are longer than 17 ms by less than 1 ms, and no refresh is lost in them. `lost`: the layer's own frames that
the log line `E TimeStats: ... timeRecords is at its maximum size[64]` accounts for, at 64 a line, in the whole launch.
gpu comp.: frames composed by the GPU of the phone. The last columns are means of the compositor's own times."""
import collections, glob, os, re, sys
def hist(line): return {int(a): int(b) for a, b in re.findall(r'(\d+)ms=(\d+)', line)}
def share(h, least=17): n = sum(h.values()); a = sum(v for k, v in h.items() if k >= least); return a, n, 100 * a / n if n else float('nan')
G = collections.defaultdict(list); short, full = collections.Counter(), {}
print(f'{"launch":26}{"entry":12}{"layer >17 / all":>18}{"%":>7}{">=18, %":>9}{"display >17 / all":>19}{"%":>7}{"missed":>8}{"layer frames":>14}{"composed":>10}{"gpu comp.":>10}{"frame ms":>10}{"render ms":>10}')
for top in sys.argv[1:]:
    for d in sorted(glob.glob(top + '/r[0-9]*-*')):
        try: log = open(d + '/sweep-A.log', errors='replace').read()
        except FileNotFoundError: continue
        names = list(dict.fromkeys(re.findall(r'\[showcase\] gpu time — \w+ (\S+)', log)))
        for i, e in enumerate(names, 1):
            f = f'{d}/A-entry-{i}-sf-timestats.txt'
            if not os.path.exists(f): continue
            t = open(f).read(); at = t.find('layerName = SurfaceView')
            if at < 0: print(d, e, 'no layer'); continue
            g = lambda k, s=t: float(re.search(k + r' = ([\d.]+)', s)[1])
            H = hist(re.search(r'present2present histogram is as below:\n(.*)', t[at:])[1]); L, L18 = share(H), share(H, 18); D = share(hist(re.search(r'presentToPresent histogram is as below:\n(.*)', t)[1]))
            n = d.split('/')[-1]
            print(f'{n:26}{e:12}{L[0]:8}/{L[1]:<9}{L[2]:7.2f}{L18[2]:9.2f}{D[0]:9}/{D[1]:<9}{D[2]:7.2f}{g("missedFrames"):8.0f}{g("totalFrames", t[at:]):14.0f}{g("totalFrames"):10.0f}{g("clientCompositionFrames"):10.0f}{g("averageFrameDuration"):10.2f}{g("averageRenderEngineTiming"):10.2f}')
            G[re.sub(r'^r\d+-', '', n), e].append((n.split('-')[0], L[2], D[2], L18[2])); short[n] += int(g('totalFrames')) - int(g('totalFrames', t[at:])); full[n] = log.count('timeRecords is at its maximum size')
print('\n## of each arm: the largest share of a round, and the rounds above 1 %')
for (a, e), v in G.items():
    print(f'{a:20}{e:12}layer: largest {max(x[1] for x in v):5.2f} % in {max(v, key=lambda x: x[1])[0]}, above 1 %: {" ".join(x[0] for x in v if x[1] > 1) or "none":18}display: largest {max(x[2] for x in v):5.2f} %, above 1 %: {" ".join(x[0] for x in v if x[2] > 1) or "none"}')
print('\n## frames missing from the layer\'s count, and the lines "timeRecords is at its maximum size[64]" of the launch')
for n in short: print(f'{n:26}{short[n]:6} missing, {full[n]:3} lines' + (f', {short[n] / full[n]:6.1f} a line' if full[n] else ''))
a, b = sum(short[n] for n in short if full[n]), sum(full.values())
print(f'launches with a line: {a} missing over {b} lines, {a / b:.1f} a line')
print('largest share of one entry: 17ms bucket counted', max(x[1] for v in G.values() for x in v), 'and left out', max(x[3] for v in G.values() for x in v))
sc = [x for (a, e), v in G.items() if a.split('-')[-1] in ('rest', 'pulse') and e in ('surfaces', 'typography', 'layout') for x in v]
print('the same on the three scenes, arms *-rest and *-pulse:', max(x[1] for x in sc), 'and', max(x[3] for x in sc))
