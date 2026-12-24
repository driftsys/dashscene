"""Assign every differing pixel of before against float to a node of its scene.
usage: attribute.py   (reads session/levels-before-float-*.npy, written by levels.py)
Node boxes are recomputed from corpus/showcase/src/layout.rs and surfaces.rs at 2340x1080.
On `layout`, `edge` is a pixel whose centre is within one pixel of a node's outline, or of
the inner line of the one stroke."""
import sys; from collections import Counter
import numpy as np; sys.argv = ['x', 'y', 'z', '-']
exec(open(__file__.replace('attribute.py', 'pictures.py')).read().split('a, b = ')[0])
W, H = 2340.0, 1080.0; u = min(W / 960, H / 600)
def sdf(x, y, box, r):
    bx, by, bw, bh = box; qx = abs(x - bx - bw / 2) - bw / 2 + r; qy = abs(y - by - bh / 2) - bh / 2 + r
    return np.hypot(np.maximum(qx, 0), np.maximum(qy, 0)) + np.minimum(np.maximum(qx, qy), 0) - r
def load(e): return np.load(f'{STEP}/session/levels-before-float-{e}.npy')
def show(name, k, ys, xs, n, d):
    if k.any(): print(f'  {name:30}{int(k.sum()):7} px, screenshot max {np.abs(d[k]).max()}, frame levels max {n[k].max()}, x {xs[k].min()}..{xs[k].max()} y {ys[k].min()}..{ys[k].max()}  {Counter(tuple(map(int, v)) for v in d[k]).most_common(2)}')

m, g, col, pg, chip, r = 30 * u, 16 * u, W - 60 * u, 10 * u, 26 * u, 8 * u; st = H - 2 * m - 2 * g; pw = (col - 2 * g) / 3; k6 = r * .6
gt = m + st * .34 + g; top = gt + pg; row = (st * .5 - 3 * pg) / 2; x1 = m + pg + 140 * u + pg; f = (col - 4 * pg - 140 * u) / 3
fx, fw = m + pw + g, (pw - 4 * pg - chip * 1.4) / 2; mid = m + st * .17; ry = gt + st * .5 + g; rh = st * .16; r0 = m + (col - 4 * 120 * u - 3 * g) / 2
N = {'panel-column': (m, m, pw, 2 * pg + 3 * chip + 2 * pg, r), 'panel-fill': (fx, m, pw, st * .34, r), 'panel-wrap': (fx + pw + g, m, pw, st * .34, r),
     'panel-grid': (m, gt, col, st * .5, r), 'reflow': (m, ry, col, rh, r),
     'grid-tall VIOLET': (m + pg, top, 140 * u, 2 * row + pg, k6), 'grid-wide CRIMSON': (x1, top, col - 3 * pg - 140 * u, row, k6),
     'grid-one': (x1, top + row + pg, f, row, k6), 'grid-two': (x1 + f + pg, top + row + pg, 120 * u, 40 * u, k6),
     'fill-fixed': (fx + pg, mid - chip, chip * 1.4, chip * 2, k6), 'fill-a': (fx + 2 * pg + chip * 1.4, mid - 1.5 * chip, fw, 3 * chip, k6),
     'fill-b': (fx + 3 * pg + chip * 1.4 + fw, mid - 2 * chip, fw, 4 * chip, k6)}
for i in range(3): N[f'column-{"abc"[i]}'] = (m + pg, m + pg + i * (chip + pg), pw - 2 * pg, chip, k6)
for i in range(7): N[f'wrap-{i} VIOLET'] = (fx + pw + g + pg + i * (chip * 1.7 + pg), m + pg, chip * 1.7, chip, k6)
for i in range(4): N[f'reflow-{"abcd"[i]}{" CRIMSON" if i == 1 else ""}'] = (r0 + i * (120 * u + g), ry + rh / 4, 120 * u, rh / 2, k6)
ys, xs, n = load('layout'); d = (read('float', 'layout') - read('before', 'layout'))[ys, xs]
near = np.full(len(n), 99.0); X, Y = xs + .5, ys + .5
for name, b in N.items():
    s = sdf(X, Y, b[:4], b[4]); near = np.minimum(near, abs(s))
    if name.startswith('reflow-b'): near = np.minimum(near, abs(s + 2 * u))
edge = near <= 1.0
print(f'layout: {len(n)} px'); show('edge', edge, ys, xs, n, d)
left = ~edge
for c in ('VIOLET', 'CRIMSON'):
    k = np.zeros(len(n), bool)
    for name, b in N.items():
        if name.endswith(c): k |= sdf(X, Y, b[:4], b[4]) < 0
    show('interior ' + c, left & k, ys, xs, n, d); left &= ~k
show('NOT ASSIGNED', left, ys, xs, n, d)

hh = None; src = 0
F, B = read('float', 'surfaces'), read('before', 'surfaces'); ys, xs, n = load('surfaces'); d = (F - B)[ys, xs]; X, Y = xs + .5, ys + .5
def tile(c, rw): return (51.0 + c * 281.8, 212.0 + rw * 282.0, 254.0, 254.0)   # read off the picture, one pixel of slack
T = {'group-back (CRIMSON)': (1766, 534, 148, 148), 'header glyphs': (95, 85, 870, 60), 'header gradient and stroke': (50, 50, 2240, 134),
     'tile-linear': (328, 208, 262, 262), 'tile-radial': (606, 205, 269, 269), 'tile-angular': (894, 211, 256, 256), 'tile-diamond': tile(4, 0),
     'clip-overflow': tile(4, 1), 'mask-content': tile(5, 1), 'frost': (162, 432, 538, 377)}
left = np.ones(len(n), bool); print(f'surfaces: {len(n)} px')
for name, (x, y, w, h) in T.items():
    k = left & (X > x) & (X < x + w) & (Y > y) & (Y < y + h)
    if name == 'header glyphs': k &= (X < 410) | (X > 655)
    show(name, k, ys, xs, n, d); left &= ~k
show('NOT ASSIGNED', left, ys, xs, n, d)
