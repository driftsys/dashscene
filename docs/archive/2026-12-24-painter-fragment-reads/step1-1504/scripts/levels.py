"""How many sRGB levels of the drawn frame a screenshot difference can stand for.
usage: levels.py <a> <b> [entry ...]

The phone's screenshot holds Display P3 values, so one level of the drawn frame can
move a P3 channel by 0, 1 or 2. For each pair of P3 colours this finds the closest two
sRGB colours (largest channel difference) that convert to them within TOL of a level.
The conversion is checked first on nine flat fills of the scenes' palette."""
import itertools, sys; from collections import Counter
import numpy as np; A, sys.argv = sys.argv, ['x', 'y', 'z', '-']
exec(open(__file__.replace('levels.py', 'pictures.py')).read().split('a, b = ')[0])
TOL = 0.55
M = np.array([[.8224621, .177538, 0], [.0331941, .9668058, 0], [.0170827, .0723974, .9105199]])
def lin(v): return np.where(v <= .04045, v / 12.92, ((np.maximum(v, 0) + .055) / 1.055) ** 2.4)
def enc(v): return np.where(v <= .0031308, v * 12.92, 1.055 * np.maximum(v, 1e-9) ** (1 / 2.4) - .055)
def p3(s): return enc(lin(np.asarray(s, float) / 255) @ M.T) * 255
def back(p): return enc(np.clip(lin(np.asarray(p, float) / 255) @ np.linalg.inv(M).T, 0, 1)) * 255
N = np.array(list(itertools.product(range(-3, 4), repeat=3)))
def sources(p):
    c = np.clip(np.round(back(p)) + N, 0, 255); return np.unique(c[(np.abs(p3(c) - p) <= TOL).all(1)], axis=0)
L, F = read('float', 'layout'), read('float', 'surfaces')
for rgb, im, (x, y) in (((.05, .07, .12), L, (20, 20)), ((.12, .16, .24), L, (400, 65)), ((.98, .78, .2), F, (2080, 650)),
                        ((.86, .24, .3), L, (1200, 500)), ((.14, .68, .62), L, (600, 720)), ((.52, .36, .86), L, (200, 600)),
                        ((.36, .71, .94), L, (300, 95)), ((.24, .64, .38), F, (1000, 620)), ((.92, .94, .98), F, (750, 600))):
    s = np.floor(np.float32(rgb) * np.float32(255) + .5)
    assert np.abs(p3(s) - im[y, x]).max() <= TOL, (rgb, p3(s), im[y, x])
cache = {}
def closest(p, q):
    if (p, q) not in cache:
        s, t = sources(np.array(p)), sources(np.array(q))
        cache[p, q] = int(np.abs(s[:, None] - t[None]).max(2).min()) if len(s) and len(t) else -1
    return cache[p, q]
if __name__ == '__main__':
    a, b = A[1:3]
    for e in A[3:] or ['surfaces', 'typography', 'layout', 'RR1', 'G1']:
        p, q = read(a, e), read(b, e); ys, xs = np.nonzero((p != q).any(2))
        n = np.array([closest(tuple(map(int, p[y, x])), tuple(map(int, q[y, x]))) for y, x in zip(ys, xs)])
        print(f'{b} minus {a}  {e}: pixels by levels of the drawn frame {dict(sorted(Counter(n.tolist()).items()))}')
        np.save(f'{STEP}/session/levels-{a}-{b}-{e}.npy', np.stack([ys, xs, n]))
