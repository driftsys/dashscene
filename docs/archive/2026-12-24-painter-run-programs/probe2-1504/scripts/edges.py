"""Compare the ten edges of the `layout` scene with its geometry (issue #1509).

usage: edges.py <2340x1080 screenshot>
Exits 1 when a sample of an edge is more than 0.015 of coverage from the geometry,
2 when the picture cannot be read as the scene.

From crosscheck/q.py and p.py, which read 40 samples at the middle of each edge.
This reads every pixel of the edge's straight part: the corner radius and one pixel
are left out at each end. Coverage is (pixel - outside) / (inside - outside) on the
channel where the two differ most; outside is taken 3 px beyond the edge, in the same
row or column. The geometry is recomputed from corpus/showcase/src/layout.rs."""
import math, sys
import numpy as np
from PIL import Image

LIMIT = 0.015
im = np.asarray(Image.open(sys.argv[1]).convert('RGB')).astype(float)
H, W = im.shape[:2]
if (W, H) != (2340, 1080):
    print(f'not a 2340x1080 picture: {W}x{H}'); sys.exit(2)

unit = min(W / 960, H / 600)
margin, gap, pg = 30 * unit, 16 * unit, 10 * unit
col, stack = W - 2 * margin, H - 2 * margin - 2 * gap
top = margin + stack * 0.34 + gap + pg
row = (stack * 0.5 - 3 * pg) / 2
c0 = 140 * unit
frac = (col - 4 * pg - c0) / 3
x1 = margin + pg + c0 + pg
radius = 8 * unit * 0.6
RECTS = {'wide': (x1, top, col - 3 * pg - c0, row), 'one': (x1, top + row + pg, frac, row),
         'two': (x1 + frac + pg, top + row + pg, 120 * unit, 40 * unit),
         'tall': (margin + pg, top, c0, 2 * row + pg)}
EDGES = [('wide', 'top'), ('wide', 'bottom'), ('wide', 'right'), ('one', 'top'), ('one', 'bottom'),
         ('two', 'top'), ('two', 'bottom'), ('tall', 'top'), ('tall', 'bottom'), ('tall', 'left')]

over = 0
for name, side in EDGES:
    x, y, w, h = RECTS[name]
    across = side in ('top', 'bottom')
    start, size = (x, w) if across else (y, h)
    low, extent = (y, h) if across else (x, w)
    edge = low if side in ('top', 'left') else low + extent
    out = -1 if side in ('top', 'left') else 1
    # The pixel the edge crosses, or the first one outside where it lies on a boundary.
    at = math.floor(edge) if abs(edge - round(edge)) > 1e-6 else (round(edge) - 1 if out < 0 else round(edge))
    exact = min(1.0, max(0.0, 0.5 - (abs(at + 0.5 - (low + extent / 2)) - extent / 2)))
    span = np.arange(math.ceil(start + radius) + 1, math.floor(start + size - radius) - 1)
    line = (lambda p: im[p, span]) if across else (lambda p: im[span, p])
    inside, outside = im[int(y + h / 2), int(x + w / 2)], line(at + 3 * out)
    if (np.abs(inside - outside).max(1) < 20).any():
        print(f'{name} {side}: the inside and the outside are not told apart'); sys.exit(2)
    k = np.abs(inside - outside).argmax(1); i = np.arange(len(span))
    got = (line(at)[i, k] - outside[i, k]) / (inside[k] - outside[i, k])
    worst = np.abs(got - exact).max()
    bad = worst > LIMIT
    over += bad
    print(f'{name:5}{side:7} pixel {at:5} exact {exact:.3f}  picture {got.min():.3f}..{got.max():.3f}'
          f'  largest difference {worst:.3f} over {len(span)} samples{"  ABOVE" if bad else ""}')
print(f'{over} of {len(EDGES)} edges above {LIMIT}')
sys.exit(1 if over else 0)
