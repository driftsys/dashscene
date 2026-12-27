"""The timed rounds of RULES.md. usage: rounds.py 1,2,3,4,5,6. A refused launch is taken again at once in the same position."""
import os, subprocess as sp, sys
sys.dont_write_bytecode = True
D = os.path.dirname(os.path.abspath(__file__)); sys.path.insert(0, D); import read; LOGS = os.path.dirname(D) + '/logs'
COST = [('painter', 'rest'), ('canvas', 'rest'), ('none', 'rest'), ('painter', 'transition'), ('canvas', 'transition')]
for n in map(int, sys.argv[1].split(',')):
    odd = n % 2
    plan = [('cost', f'r{n}-{s}-{r}', r, s) for r, s in COST] + [('cadence', f'c{n}-{s}', 'painter' if odd else 'canvas', s) for s in ('rest', 'transition')]
    for mode, name, r, s in plan if odd else plan[::-1]:
        if os.path.exists(f'{LOGS}/{name}'): continue
        for _ in range(4):
            rc = sp.run([sys.executable, D + '/session.py', mode, name, r, s]).returncode
            if rc != 3: break
        if rc: sys.exit(f'{name}: exit {rc}')
    print(f'ROUND {n} DONE', flush=True)
    for s in ('rest', 'transition'):                    # the brief's stop condition, on the means of the rounds so far
        for e in ('surfaces', 'typography'):
            a, b = ([read.cost(f'{LOGS}/r{k}-{s}-{r}', r, s)[0][e]['gpu'] for k in range(1, n + 1)] for r in ('painter', 'canvas'))
            print(f'  {s} {e}: painter {read.mean(a):.3f} Canvas {read.mean(b):.3f}', flush=True)
            if read.mean(a) > read.mean(b): sys.exit(f'STOP: {e} {s} reads above the Canvas on the GPU')
