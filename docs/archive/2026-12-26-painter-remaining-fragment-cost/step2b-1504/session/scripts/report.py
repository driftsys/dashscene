"""Every table of the session, from raw/r<n>-<arm>/. usage: report.py > ../tables.txt
A value is the mean over the launches; the spread is the largest launch minus the smallest one. The band of
a difference is the larger spread of its two sides. A difference of the band or less is "no result",
except on the GPU (three decimals) with the first side at or below the second: D1 needs no band there, so it is "below, inside the band"."""
import glob, os, re, sys
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import parse
os.chdir(os.path.dirname(os.path.dirname(os.path.abspath(__file__))))
SC = ['surfaces', 'typography', 'layout']; mean = parse.mean; spr = lambda v: max(v) - min(v)
R = {}
for d in sorted(glob.glob('raw/r*-*')):
    n, arm = re.match(r'raw/r(\d+)-(.+)', d).groups(); res, why = parse.read(d, open(d + '/args.txt').read().strip())
    bad = why + [f'{e}: {x}' for e, v in res.items() for x in v['why']]
    if bad: print('REFUSED', d, bad); continue
    R.setdefault(arm, {})[int(n)] = res
def val(arm, e, k): return {n: r[e][k] for n, r in sorted(R.get(arm, {}).items()) if e in r and r[e][k] is not None}
def show(v, n=3): return f'{mean(list(v.values())):.{n}f}  spread {spr(list(v.values())):.{n}f}  rounds ' + ' '.join(f'r{k}={x:.{n}f}' for k, x in v.items())
def diff(a, b, n, name):
    x, y = list(a.values()), list(b.values()); d = mean(x) - mean(y); band = max(spr(x), spr(y))
    print(f'    {name}: {d:+.{n}f}, band {band:.{n}f}, ' + (('below, inside the band' if n == 3 and d <= 0 else 'no result') if abs(d) <= band + 1e-9 else 'below by more than the band' if d < 0 else 'ABOVE by more than the band')
          + '; of each round ' + ' '.join(f'r{k}={a[k]-b[k]:+.{n}f}' for k in a if k in b))
    p = [a[k] - b[k] for k in a if k in b]; print(f'      paired: mean {mean(p):+.{n}f}, smallest {min(p):+.{n}f}, largest {max(p):+.{n}f}, range {spr(p):.{n}f}')
for state in ('rest', 'pulse'):
    for k, n in (('gpu', 3), ('cpu', 2)):
        print(f'\n## {k}, {state}, ms')
        for e in SC:
            print(e)
            for r in ('painter', 'canvas', 'none'):
                v = val(f'{r}-{state}', e, k)
                if v: print(f'  {r:8}{show(v, n)}')
            diff(val('painter-' + state, e, k), val('canvas-' + state, e, k), n, 'painter minus Canvas')
print('\n## CPU over the layer\'s own count (unity-cpu.md), only the readings whose count is not short; ms')
for state in ('rest', 'pulse'):
    for e in SC:
        for r in ('painter', 'canvas', 'none'):
            if f'{r}-{state}' in R:
                v = val(f'{r}-{state}', e, 'cpu_layer'); print(f'  {state:6}{e:11}{r:8}' + (show(v, 2) if v else 'none'))
print('\n## CPU over the composed frames only; ms')
for state in ('rest', 'pulse'):
    for e in SC:
        for r in ('painter', 'canvas', 'none'):
            if f'{r}-{state}' in R: print(f'  {state:6}{e:11}{r:8}' + show(val(f'{r}-{state}', e, 'cpu_composed'), 3))
print('\n## frames the compositor missed in the 25 s of an entry, each round')
for arm in R:
    print(f'  {arm:15}' + '; '.join(f'{e} ' + ' '.join(str(x) for x in val(arm, e, 'missed').values()) for e in next(iter(R[arm].values()))))
print('\n## G1 and A6 at rest')
for k, n in (('gpu', 3), ('cpu', 2)):
    for e in ('G1', 'A6'):
        for r in ('painter', 'canvas'): print(f'  {k} {e} {r:8}{show(val(r + "-docs", e, k), n)}')
        diff(val('painter-docs', e, k), val('canvas-docs', e, k), n, 'painter minus Canvas')
print('\n## the two documents of large strokes, GPU ms')
S = {(a, e): val('strokes-' + a, e, 'gpu') for a in ('hollow', 'full') for e in ('thin', 'thick')}
for k, v in S.items(): print(f'  {k[1]:6}{k[0]:7}{show(v)}')
diff(S['hollow', 'thin'], S['full', 'thin'], 3, 'thin: hollow minus full-quad'); diff(S['hollow', 'thin'], S['hollow', 'thick'], 3, 'hollow: thin minus thick')
diff(S['hollow', 'thick'], S['full', 'thick'], 3, 'thick: hollow minus full-quad'); diff(S['full', 'thin'], S['full', 'thick'], 3, 'full-quad: thin minus thick')
print('\n## 33 rows, product and General')
for k, n in (('gpu', 3), ('cpu', 2)):
    for a in ('product', 'general'): print(f'  {k} {a:9}{show(val("rows-" + a, "rows33", k), n)}')
    diff(val('rows-product', 'rows33', k), val('rows-general', 'rows33', k), n, 'product minus General')
print('\n## time of the cut per call, us; the mean of the windows of 240 drawn frames after the first')
for arm in ('every', 'painter-pulse'):
    for e in SC + (['rows33', 'K400'] if arm == 'every' else []):
        c = val(arm, e, 'cuts')
        for name, i in (('DrawRouting.CutRuns', 1), ('BrgPainter.CutRuns', 3)):
            v = {n: mean([x[i] for x in w]) for n, w in c.items()}; m = {n: max(x[i + 1] for x in w) for n, w in c.items()}
            print(f'  {arm:14}{e:11}{name:20} mean {show(v, 1)}; largest call {" ".join(f"r{k}={x:.1f}" for k, x in m.items())}; windows {[len(w) for w in c.values()]}')
        v = val(arm, e, 'draw'); print(f'  {arm:14}{e:11}{"BrgPainter.Draw, ms":20} {show(v)}')
print('\n## draws and runs read back, every launch')
seen = {}
for arm, rs in R.items():
    for n, r in rs.items():
        for e, v in r.items():
            for x in v['runs']: seen.setdefault((e, tuple(v['draws']), x, tuple(v['edge'])), []).append(f'r{n}-{arm}')
for (e, d, x, w), ds in sorted(seen.items()): print(f'{e} draws {list(d)} edge {w}: {x}\n      in {len(ds)}: {" ".join(ds)}')
print('\n## windows')
allw = [(x, v['max'], v['unread']) for rs in R.values() for r in rs.values() for v in r.values() for x in v['windows']]
ref = [(f'r{n}-{a}', e, v['refused_windows']) for a, rs in R.items() for n, r in rs.items() for e, v in r.items() if v['refused_windows']]
cnt = [len(v['windows']) for rs in R.values() for r in rs.values() for v in r.values()]
print(f'{len(allw)} counted windows in {sum(len(rs) for rs in R.values())} launches, {min(cnt)} to {max(cnt)} a reading; means {min(x[0] for x in allw)} to {max(x[0] for x in allw)} ms, largest frame {max(x[1] for x in allw)} ms, unread frames {sum(v["unread"] for rs in R.values() for r in rs.values() for v in r.values())}; refused windows {ref}')
print('\n## cores of the sampled thread')
for a, rs in R.items():
    for n, r in rs.items(): print(f'r{n}-{a}: ' + '; '.join(f'{e} {v["cores"]}' for e, v in r.items()))
print('\n## windows of each GPU reading on the scenes at rest')
for a in ('painter-rest', 'canvas-rest'):
    for e in SC:
        for n, w in val(a, e, 'windows').items(): print(f'{e:11}{a:13} r{n} {w}')
