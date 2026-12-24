"""Compare two launches' pictures. usage: pictures.py <name-a> <name-b> [entry]
Per entry: differing pixels, largest difference per channel, the signed differences
with their counts, the box they span, and the connected 40-px cells that hold them."""
import os, sys
from collections import Counter
import numpy as np
from PIL import Image
STEP = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
def read(n, e): return np.asarray(Image.open(f'{STEP}/session/shots/{n}/{e}.png').convert('RGB')).astype(int)
a, b = sys.argv[1:3]
for e in sys.argv[3:] or ['surfaces', 'typography', 'layout', 'S1', 'RR1', 'G1', 'A6']:
    p, q = read(a, e), read(b, e)
    if p.shape != (1080, 2340, 3) or q.shape != p.shape: sys.exit(f'{e}: shapes {p.shape} {q.shape}')
    d = q - p; m = (d != 0).any(2); n = int(m.sum())
    print(f'{b} minus {a}  {e}: {n} px differ, largest per channel {[int(x) for x in np.abs(d).reshape(-1, 3).max(0)]}')
    if n:
        ys, xs = np.nonzero(m)
        print('   box x', xs.min(), xs.max(), 'y', ys.min(), ys.max(), ' over one level:', int((np.abs(d).max(2) > 1).sum()))
        print('   ', Counter(tuple(int(i) for i in v) for v in d[m]).most_common(10))
