# /// script
# dependencies = ["numpy", "pillow"]
# ///
"""A stricter reading than task10-stroke-edges.py. usage: uv run ... <out directory>
A stroke pixel is a full one where all 8 neighbours are inked by the stroke too and its ink is
within 2 levels of each neighbour's; every other stroke pixel is an edge one. 'full' pixels
are the inside of a band. Prints how the changed pixels split, beside the split of all."""
import sys
from pathlib import Path
import numpy as np
from PIL import Image
out = Path(sys.argv[1]); t = out/'task-10'
rd = lambda p: np.asarray(Image.open(p).convert('RGBA')).astype(int)
for name in ('00.png', '02.png'):
    new, full, none = rd(t/'compare'/name), rd(t/'gate-cut/commit-FullQuadStrokes/painter'/name), rd(t/'gate-cut/nostroke-None/painter'/name)
    ink = np.abs(full-none).max(2); p = np.pad(ink, 1)
    n = np.stack([p[1+y:1+y+ink.shape[0], 1+x:1+x+ink.shape[1]] for y in (-1,0,1) for x in (-1,0,1)])
    beside = (n == 0).any(0)                       # a neighbour has no stroke ink
    line = np.minimum(np.abs(n[1]-ink)+np.abs(n[7]-ink), np.abs(n[3]-ink)+np.abs(n[5]-ink))
    across = np.maximum(np.maximum(n[1], n[7]), np.maximum(n[3], n[5])) - ink   # a 4-neighbour has more ink
    s = ink > 0; at = np.abs(new-full).max(2) > 0
    for label, m in (('beside a pixel without stroke ink', beside), ('less ink than a 4-neighbour by more than 2 levels', across > 2), ('either', beside | (across > 2))):
        print(f'{name}: {label}: changed {int((at&m).sum())} of {int(at.sum())}, all stroke pixels {int((s&m).sum())} of {int(s.sum())}')
