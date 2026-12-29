"""The untimed launches and the six rounds of RULES.md. A refused launch is taken again at once in the same position."""
import os, subprocess as sp, sys
D = os.path.dirname(os.path.abspath(__file__)); LOGS = os.path.dirname(D) + '/logs'
plan = [(f'u-transition-{r}', r) for r in ('painter', 'canvas')]
for n in range(1, 7): plan += [(f'r{n}-transition-{r}', r) for r in (('painter', 'canvas') if n % 2 else ('canvas', 'painter'))]
for name, r in plan:
    if os.path.exists(f'{LOGS}/{name}'): continue
    count = {3: 0, 4: 0}
    while True:
        rc = sp.run([sys.executable, D + '/session.py', 'cost', name, r, 'transition'], stdin=sp.DEVNULL).returncode
        if rc not in count: break
        count[rc] += 1
        if count[4] == 3 or count[3] == 4: break     # the launch and two retakes at 30 Hz, or four other refusals
    if rc: sys.exit(f'{name}: exit {rc}')
print('ALL ROUNDS DONE')
