#!/usr/bin/env python3
"""A against B in the cost windows: per-thread CPU (same TID and start time at both ends), ms/s. Reads only."""
import sys, io, contextlib, statistics as st
with contextlib.redirect_stdout(io.StringIO()):
    import cost
def grp(th):
    out = {}
    for n, v in th.items():
        k = 'binder:*' if n.startswith('binder') else 'Job.Worker *' if n.startswith('Job.Worker') else n
        out[k] = out.get(k, 0) + v
    return out
for iv in (1, 60):
    a = [grp(cost.arms[iv][i]['threads']) for i in (1, 2, 3)]; b = grp(cost.rows[cost.acc[f'b-cost-{iv}']]['threads'])
    names = sorted(set(b) | set().union(*a), key=lambda n: -max(b.get(n, 0), st.mean(x.get(n, 0) for x in a)))
    print(f'interval {iv}: thread | A mean [min, max] | B | B - A mean')
    for n in names:
        av = [x.get(n, 0.0) for x in a]
        if max(av + [b.get(n, 0)]) < 1.5: continue
        print(f'  {n:18s} {st.mean(av):7.2f} [{min(av):6.2f}, {max(av):6.2f}]  {b.get(n, 0):7.2f}  {b.get(n, 0) - st.mean(av):+7.2f}')
    ac = [cost.arms[iv][i]['cpu'] for i in (1, 2, 3)]; bc = cost.rows[cost.acc[f'b-cost-{iv}']]['cpu']
    print(f'  process            {st.mean(ac):7.2f} [{min(ac):6.2f}, {max(ac):6.2f}]  {bc:7.2f}  {bc - st.mean(ac):+7.2f}')
    for k in ['gpu', 'render', 'updates', 'gpu_per_render', 'composed', 'missed', 'display', 'present']:
        av = [cost.arms[iv][i][k] for i in (1, 2, 3)]; bv = cost.rows[cost.acc[f'b-cost-{iv}']][k]
        print(f'  {k:18s} {st.mean(av):9.4f} [{min(av):.4f}, {max(av):.4f}]  {bv:9.4f}  {bv - st.mean(av):+.4f}  B inside A range: {min(av) <= bv <= max(av)}')
r = cost.rows['b-cost-1-0']
print('B interval 1, Updates/s per totals step:', [round(u, 1) for u, c, dt in r['step_rates']])
print('B interval 1 CPU per rendered frame ms:', r['cpu'] / r['render'], '; A:', [cost.arms[1][i]['cpu'] / cost.arms[1][i]['render'] for i in (1, 2, 3)])
print('per-state means at 4, 6, 12 (nominal rounds against the slow round):')
for iv, slow in ((4, 1), (6, 1), (12, 2)):
    nom = [cost.arms[iv][i] for i in (1, 2, 3) if i != slow]; s = cost.arms[iv][slow]
    print(f"  interval {iv}: nominal rounds mean cpu {st.mean(x['cpu'] for x in nom):.2f} gpu {st.mean(x['gpu'] for x in nom):.3f} render {st.mean(x['render'] for x in nom):.4f} updates {st.mean(x['updates'] for x in nom):.3f}; slow round r{slow}: cpu {s['cpu']:.2f} gpu {s['gpu']:.3f} render {s['render']:.4f} updates {s['updates']:.3f}")
