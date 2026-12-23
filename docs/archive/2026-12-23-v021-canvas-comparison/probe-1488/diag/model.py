#!/usr/bin/env python3
"""Wave 11: F, I, R and the scene predictions. Inputs are two-round means (analyse.py)."""
fl = 0.694                       # mean of the 22 -renderer none readings
P = dict(E0=.694, E1=.702, S1=3.111, A1=3.099, A6=13.558, N400=.768, G1=4.606, RR1=3.233, surfaces=11.074, typography=7.474, layout=6.896)
K = dict(S1=1.010, A1=.994, A6=2.547, G1=.987, RR1=.999, surfaces=1.764, typography=1.498, layout=1.495)
C = dict(E0=.693, E1=.715, S1=1.016, A1=1.034, A6=2.578, N400=.851, G1=1.111, RR1=1.024, surfaces=2.186, typography=1.627, layout=2.184)
AP, AC = 1.5210 * .811, 1.520 * .810   # Mpx per layer: painter quad (+1 px margin), canvas
for n, T, a in ('painter', P, AP), ('const', K, AP), ('canvas', C, AC):
    print(n, 'R:', {k: round((T[k] - fl) / (a * (6 if k == 'A6' else 1)), 3) for k in ('S1', 'A1', 'RR1', 'G1', 'A6')},
          'R extra layer (A6-A1)/5:', round((T['A6'] - T['A1']) / 5 / a, 3))
    if 'E1' in T: print('   F = E1-floor', round(T['E1'] - fl, 3), ' I = (N400-E1)/399 =', round((T['N400'] - T['E1']) / 399 * 1000, 3), 'us')
# Mpx by kind, from diag_area.rs diag_by_kind, minus what the Unity painter refuses
A = dict(surfaces=dict(sq=0, rr=.7316 + .1093, grad=.3030 + 2.0478 + .2070, stroke=.5719 + .1413, text=.0252, n=88),
         typography=dict(sq=2.2499, rr=.4767, grad=0, stroke=0, text=.1709 + .0348, n=393),
         layout=dict(sq=.8196, rr=2.1620, grad=0, stroke=.0164, text=0, n=91))
r = lambda k: (P[k] - fl) / AP
i = (P['N400'] - P['E1']) / 399
kc = (K['A6'] - fl) / 6 / AP
cv = (C['A6'] - fl) / 6 / AC
for s, a in A.items():
    area = sum(v for k, v in a.items() if k != 'n')
    # stroke and text have no arm: stroke takes RR1's rate, text S1's
    p = a['sq'] * r('S1') + (a['rr'] + a['stroke']) * r('RR1') + a['grad'] * r('G1') + a['text'] * r('S1') + a['n'] * i
    m = P[s] - fl; c = area * kc + a['n'] * i; mc = K[s] - fl
    print(f"{s:10} area {area:.3f} painter pred {p:.2f} meas {m:.2f} ({100*p/m:.0f} %) flat-solid {100*(area*r('S1')+a['n']*i)/m:.0f} % | instances term {a['n']*i:.3f} | const pred {c:.2f} meas {mc:.2f} ({100*c/mc:.0f} %) | shader share {100*(P[s]-K[s])/m:.0f} % | canvas excess {C[s]-fl:.2f} = {(C[s]-fl)/cv:.2f} Mpx at its A6 rate")
