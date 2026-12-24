"""Runs analyse.py on this session and on the earlier one, prints the differences, then
the compositor's frame rate of each window of this session."""
import glob, os, re, subprocess as sp, sys
os.chdir(os.path.dirname(os.path.dirname(os.path.abspath(__file__))))
E = 'surfaces typography layout S1 RR1 G1 A6'.split()
V = {}
for s, base, painter in (('new', '.', 'painter'), ('old', '../session', 'after-float')):
    args = []
    for r in ('r1', 'r2'):
        for a in ('painter', 'canvas', 'none'):
            path = f'{base}/{r}-{painter if a == "painter" else a}/sweep-A.log'
            args.append(f'{a}-{r}=' + (path if os.path.exists(path) else path + '.gz'))
    p = sp.run([sys.executable, 'scripts/analyse.py', *args], capture_output=True, text=True)
    print('this session' if s == 'new' else 'earlier session, painter = after-float', '- exit', p.returncode)
    print(p.stdout + p.stderr)
    for l in p.stdout.splitlines()[1:]:
        V.setdefault((s, l.split('-')[0]), []).append([float(x) for x in l.split()[1:8]])
print('ms, mean of two rounds; spread = difference of the two rounds; diff = this session minus the earlier one')
for r in ('painter', 'canvas', 'none'):
    for i, e in enumerate(E):
        a, b = ([x[i] for x in V[s, r]] for s in ('new', 'old'))
        ma, mb = sum(a) / 2, sum(b) / 2
        print(f'{r:8}{e:11} new {ma:7.4f} spread {abs(a[0]-a[1]):.3f}   old {mb:7.4f} spread {abs(b[0]-b[1]):.3f}'
              f'   diff {ma-mb:+.4f}  {100*(ma/mb-1):+.2f} %')
print()
n = 0
for f in sorted(glob.glob('r[12]-*/A-entry-*-sf-timestats.txt')):
    for part in open(f).read().split('layerName = ')[1:]:
        if 'com.driftsys.dashscene.showcase' not in part.split('\n')[0]: continue
        if int(re.search(r'totalFrames = (\d+)', part)[1]) < 100: continue
        fps = float(re.search(r'averageFPS = ([\d.]+)', part)[1])
        dropped = int(re.search(r'droppedFrames = (\d+)', part)[1])
        n += 1
        if fps < 59 or dropped: print('below 59 fps or dropped:', f, fps, dropped)
print(n, 'compositor windows')
