"""Tables over the cost readings of the session. usage: report.py six | clip | draws
Mean of the rounds; spread = largest minus smallest round. Every value comes from
analyse.read() over r<n>-<arm>/, so from sweep-A.log and unity-cpu.md there."""
import glob, os, sys
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import analyse as A
os.chdir(os.path.dirname(os.path.dirname(os.path.abspath(__file__))))
SC = A.ENTRIES[:3]; K = 'diag K400'
def arm(name):
    got = [(d, A.read(d)) for d in sorted(glob.glob(f'r[0-9]-{name}'))]
    for d, r in got:
        for e in A.ENTRIES:
            if e not in r or r[e]['why']: print(f'REFUSED {d} {e}: {r[e]["why"] if e in r else "not in the log"}')
            elif 'cpu_refused' in r[e]: print(f'CPU REFUSED {d} {e}: {r[e]["cpu_refused"]}')
    return [r for _, r in got]
def val(rs, e, k): return [r[e][k] for r in rs if e in r and not r[e]['why'] and r[e][k] is not None]
def ms(v, n=3): return f'{sum(v)/len(v):.{n}f} ({" / ".join(f"{x:.{n}f}" for x in v)}; spread {max(v)-min(v):.{n}f}; {len(v)} r)' if v else '-'
def mean(v): return sum(v) / len(v)
def spr(v): return max(v) - min(v)
mode = sys.argv[1]
if mode == 'six':
    R = {a: arm(a) for a in ('painter-rest', 'canvas-rest', 'none-rest', 'painter-pulse', 'canvas-pulse')}
    for k, n in (('gpu', 3), ('cpu', 2)):
        print(f'\n## {k}, ms')
        for e in A.ENTRIES:
            for a, rs in R.items(): print(f'{e:17}{a:14}', ms(val(rs, e, k), n))
        for state in ('rest', 'pulse'):
            for e in SC:
                p, c = val(R['painter-' + state], e, k), val(R['canvas-' + state], e, k)
                band = max(spr(p), spr(c)); d = mean(p) - mean(c)
                print(f'{state:6}{e:17} painter minus canvas {d:+.{n}f}, ratio {mean(p)/mean(c):.2f}, band {band:.{n}f}'
                      + (' INSIDE THE BAND, no result' if abs(d) <= band + 1e-9 else ''))
    print('\n## first window, dropped frames of the whole entry (compositor)')
    for a in ('painter-pulse', 'canvas-pulse'):
        for e in A.ENTRIES:
            for i, r in enumerate(R[a]): print(f'{a:14}{e:17} r{i+1} dropped {r[e]["dropped"]}; {r[e]["first"]}')
    print('\n## runs')
    for e in A.ENTRIES:
        for i, r in enumerate(R['painter-rest'] + R['painter-pulse']): print(e, r[e]['run_variants'], r[e]['runs'])
if mode == 'clip':
    R = {a: arm(a) for a in ('clip-product', 'clip-oneloop', 'clip-noneloop')}
    for k, n in (('gpu', 3), ('cpu', 2)):
        for e in A.ENTRIES:
            p = val(R['clip-product'], e, k)
            for a, rs in R.items():
                v = val(rs, e, k); print(f'{k} {e:17}{a:14} {ms(v, n)}' + (f'  minus product {mean(v)-mean(p):+.{n}f}' if v and p else ''))
if mode == 'draws':
    R = {a: arm(a) for a in ('rest-bound0', 'rest-unbounded', 'every-bound0', 'every-unbounded', 'every-product')}
    for e in SC + [K]:
        print('\n##', e)
        for a, rs in R.items():
            print(f'  {a:16} runs {sorted({x for r in rs for x in r[e]["run_variants"]})}  cpu {ms(val(rs, e, "cpu"), 2)}  gpu {ms(val(rs, e, "gpu"))}')
            if a.startswith('every'):
                print(f'  {"":16} routing us {ms(val(rs, e, "routing"), 2)}\n  {"":16} with materials us {ms(val(rs, e, "cut"), 2)}\n  {"":16} Draw ms {ms(val(rs, e, "draw"))}')
                for r in rs: print(f'  {"":16} thread cost: {r[e]["thread"]}; main-thread cores {r[e]["cores"]}')
    print('\n## CPU per draw, K400: unbounded minus bound 0, 400 - 1 = 399 draws')
    for s in ('rest', 'every'):
        a, b = val(R[s + '-unbounded'], K, 'cpu'), val(R[s + '-bound0'], K, 'cpu')
        d = [(x - y) * 1000 / 399 for x, y in zip(a, b)]
        lo, hi = (min(a) - max(b)) * 1000 / 399, (max(a) - min(b)) * 1000 / 399
        c = (mean(a) - mean(b)) * 1000 / 399
        print(f'{s}: {c:.2f} us a draw; per round {[round(x, 2) for x in d]}; extremes {lo:.2f} to {hi:.2f}; '
              + ', '.join(f'{n} draws {n*c/1000:.2f} ms' for n in (64, 128, 256)))
