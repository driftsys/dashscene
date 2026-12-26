"""usage: rounds.py <round> <fwd|back> [entry,entry,...]. One launch per entry, plus a launch of probe 2's
player 2 on three entries, next to that entry's own launch. A launch that ends with code 3 is repeated."""
import os, subprocess as sp, sys
D = os.path.dirname(os.path.abspath(__file__)); r, way = sys.argv[1], sys.argv[2]
Q1 = 'p ramp radsel layout textk all port k sq sg w wq wqa canvas none'.split()
Q2 = 'p k sq sg w wq wqa canvas none'.split()
E = sys.argv[3].split(',') if len(sys.argv) > 3 else 'surfaces typography layout S1 RR1 G1 A6'.split()
R = f'{D}/../raw/r{r}'; os.makedirs(R, exist_ok=True)
def one(mode, e, arms):
    for t in range(1, 4):
        log = R + '/run.log'; before = open(log).read() if os.path.exists(log) else ''
        s = sp.run([sys.executable, D + '/drive.py', mode, r, e, ','.join(arms)]).returncode
        if s == 0: return
        if s != 3: sys.exit(s)
        os.rename(log, f'{R}/refused-{e}-{mode}-{t}.log'); open(log, 'w').write(before); print(f'== {e} {mode} repeated', flush=True)
    sys.exit(1)
back = way == 'back'
for e in E[::-1] if back else E:
    jobs = [('read', Q2 if e in ('surfaces', 'G1') else Q1)] + ([('old', ['xc', 'canvas'])] if e in ('typography', 'layout', 'A6') else [])
    for mode, arms in jobs[::-1] if back else jobs: one(mode, e, arms[::-1] if back else arms)
print(f'== round {r} complete', flush=True)
