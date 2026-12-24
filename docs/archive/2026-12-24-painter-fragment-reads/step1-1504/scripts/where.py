"""Where two pictures differ: connected regions (dilated by 6 px). usage: where.py <a> <b> <entry> [min level]"""
import sys; from collections import Counter
import numpy as np; sys.argv, A = ['x', 'y', 'z', '-'], sys.argv
exec(open(__file__.replace('where.py', 'pictures.py')).read().split('a, b = ')[0])
a, b, e = A[1:4]; lo = int(A[4]) if len(A) > 4 else 1
p, q = read(a, e), read(b, e); d = q - p; m = np.abs(d).max(2) >= lo
g = np.zeros((m.shape[0] // 6 + 1, m.shape[1] // 6 + 1), bool); ys, xs = np.nonzero(m); g[ys // 6, xs // 6] = True
lab = np.zeros(g.shape, int); n = 0
for s in zip(*np.nonzero(g)):
    if lab[s]: continue
    n += 1; st = [s]; lab[s] = n
    while st:
        y, x = st.pop()
        for v in range(max(0, y - 1), min(g.shape[0], y + 2)):
            for u in range(max(0, x - 1), min(g.shape[1], x + 2)):
                if g[v, u] and not lab[v, u]: lab[v, u] = n; st.append((v, u))
L = lab[ys // 6, xs // 6]
for i in np.argsort(-np.bincount(L))[:40]:
    k = L == i
    if not k.any(): continue
    Y, X = ys[k], xs[k]
    print(f'{k.sum():7} px  x {X.min()}..{X.max()} y {Y.min()}..{Y.max()}  {Counter(tuple(int(c) for c in v) for v in d[Y, X]).most_common(5)}  e.g. {tuple(map(int,p[Y[0], X[0]]))}->{tuple(map(int,q[Y[0], X[0]]))}')
