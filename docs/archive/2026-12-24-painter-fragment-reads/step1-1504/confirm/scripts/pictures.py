"""Compare two directories of pictures, pixel by pixel. usage: pictures.py <dir-a> <dir-b>
Exits 1 when a picture differs."""
import sys
import numpy as np
from PIL import Image
a, b = sys.argv[1:3]; any_ = 0
for e in ['surfaces', 'typography', 'layout', 'S1', 'RR1', 'G1', 'A6']:
    p, q = (np.asarray(Image.open(f'{d}/{e}.png').convert('RGBA')).astype(int) for d in (a, b))
    if p.shape != (1080, 2340, 4) or q.shape != p.shape: sys.exit(f'{e}: shapes {p.shape} {q.shape}')
    d = np.abs(q - p); m = d.any(2); n = int(m.sum()); any_ |= n > 0
    colours = len(np.unique(q.reshape(-1, 4), axis=0))
    print(f'{e:11}{n:9} px differ, largest channel difference {int(d.max())}, of {m.size} px; {colours} colours in the second')
    if n:
        ys, xs = np.nonzero(m); print('   box x', xs.min(), xs.max(), 'y', ys.min(), ys.max())
sys.exit(int(any_))
