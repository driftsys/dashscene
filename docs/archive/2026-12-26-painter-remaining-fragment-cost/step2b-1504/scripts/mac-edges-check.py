# /// script
# dependencies = ["numpy", "pillow"]
# ///
"""Check the edges of the grid rects in a painter `layout` picture taken on the Mac.

usage: uv run mac-edges-check.py <png> [--base <values.json>] [--record <values.json>]

The geometry, the pixels and the samples are those of step1-1504/mac-edges.py, with one
difference: that script takes 41 samples about the middle of every edge, and the `two`
rect is less than 41 pixels high, so some of its left and right samples lie on the
rounded corners or beyond the rect. Here a sample must be on the straight part of the
edge: the corner radius and one pixel are left out at each end, as edges.py does.

Without --base, an edge passes when every measured coverage is within 0.015 of the exact
one. With --base, an edge that the base picture has over that limit passes instead when
its measured coverage is within 0.008 of the base values; every other edge keeps the
first rule. --record writes this picture's measured values, for use as --base.

Exits 1 when an edge fails, 2 when the picture cannot be read as the scene."""
import argparse, json, math, sys
import numpy as np
from PIL import Image

LIMIT, MOVE = 0.015, 0.008
ap = argparse.ArgumentParser()
ap.add_argument('png'); ap.add_argument('--base'); ap.add_argument('--record')
args = ap.parse_args()
base = json.load(open(args.base)) if args.base else {}
im = np.asarray(Image.open(args.png).convert('RGB')).astype(float); H, W = im.shape[:2]
if (W, H) != (640, 480):
    print(f'not a 640x480 picture: {W}x{H}'); sys.exit(2)

unit = min(W / 960, H / 600); m, g, pg = 30 * unit, 16 * unit, 10 * unit
col = W - 2 * m; stack = H - 2 * m - 2 * g; top = m + stack * .34 + g + pg; row = (stack * .5 - 3 * pg) / 2; c0 = 140 * unit
f = (col - 4 * pg - c0) / 3; x1 = m + pg + c0 + pg; radius = 8 * unit * 0.6
R = {'wide': (x1, top, col - 3 * pg - c0, row), 'one': (x1, top + row + pg, f, row),
     'two': (x1 + f + pg, top + row + pg, 120 * unit, 40 * unit), 'tall': (m + pg, top, c0, 2 * row + pg)}

def tr(v):  # mac-edges.py's 16-bit model; it only selects which pixels are read
    a = abs(v)
    if a == 0: return 0.
    s = 2. ** (math.floor(math.log2(a)) - 10); return math.floor(a / s) * s

values, failed, over_exact = {}, 0, 0
for n, (x, y, w, h) in R.items():
    cx, cy = x + w / 2, y + h / 2; mx, my = int(cx), int(cy); inside = im[my, mx]
    for e, ax, edge, s in (('top', 1, y, -1), ('bottom', 1, y + h, 1), ('left', 0, x, -1), ('right', 0, x + w, 1)):
        c, hh = ((cx, w / 2), (cy, h / 2))[ax]
        start, size, mid = (x, w, mx) if ax else (y, h, my)
        low, high = math.ceil(start + radius) + 1, math.floor(start + size - radius) - 1
        span = [mid + i for i in range(-20, 21) if low <= mid + i < high]
        beyond = int(math.floor(edge)) + 4 * s
        for p in (math.floor(edge) - 1, math.floor(edge), math.floor(edge) + 1):
            v = p + .5 - c
            ex, md, lo = (max(0, min(1, .5 - (q - hh))) for q in (abs(v), tr(v), tr(abs(v) - 1e-4)))
            if ex in (0, 1) and md == ex and lo == ex: continue
            got = []
            for t in span:
                q, o = (im[p, t], im[beyond, t]) if ax else (im[t, p], im[t, beyond])
                k = int(np.argmax(abs(inside - o)))
                if abs(inside[k] - o[k]) < 20:
                    print(f'{n} {e}: the inside and the outside are not told apart'); sys.exit(2)
                got.append(float((q[k] - o[k]) / (inside[k] - o[k])))
            key = f'{n} {e} {p}'; lo_v, hi_v = min(got), max(got); values[key] = [lo_v, hi_v]
            off = max(abs(lo_v - ex), abs(hi_v - ex)); over = off > LIMIT; over_exact += over
            rule, bad = 'exact', over
            if args.base:
                if key not in base:
                    print(f'{key}: the base values do not hold this edge'); sys.exit(2)
                bl, bh = base[key]
                if max(abs(bl - ex), abs(bh - ex)) > LIMIT:
                    off = max(abs(lo_v - bl), abs(hi_v - bh)); rule, bad = f'base {bl:.3f}..{bh:.3f}', off > MOVE
            failed += bad
            print(f'{n:5}{e:7} pixel {p:4} exact {ex:.3f} picture {lo_v:.3f}..{hi_v:.3f} over {len(span)} samples,'
                  f' contrast {abs(inside[k] - o[k]):.0f}, rule {rule}, off by {off:.4f}{"  FAIL" if bad else ""}')
print(f'{len(values)} edge pixels, {over_exact} over {LIMIT} from the exact value, {failed} failed')
if args.record:
    json.dump(values, open(args.record, 'w'), indent=1)
sys.exit(1 if failed else 0)
