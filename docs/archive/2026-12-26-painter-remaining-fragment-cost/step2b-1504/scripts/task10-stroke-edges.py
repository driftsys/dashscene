# /// script
# dependencies = ["numpy", "pillow"]
# ///
"""Where the pixels that the branch changes are. usage: uv run task10-stroke-edges.py <out directory>
A pixel is inked by a stroke where the picture with the stroke runs left out differs from the
picture with full-quad strokes. It is a stroke edge where, inside its 3 x 3 neighbourhood,
inked and not inked pixels meet, or the ink is partial: the largest channel difference to the
stroke-less picture is below the largest one within 3 pixels by more than 2 levels."""
import sys
from pathlib import Path
import numpy as np
from PIL import Image
out = Path(sys.argv[1]); t = out/'task-10'
rd = lambda p: np.asarray(Image.open(p).convert('RGBA')).astype(int)
def grow(a, r, f):
    p = np.pad(a, r, mode='edge'); return f(np.stack([p[r+y:r+y+a.shape[0], r+x:r+x+a.shape[1]] for y in range(-r, r+1) for x in range(-r, r+1)]), axis=0)
for p in sorted((t/'compare').glob('*.png')):
    new, base, full, none = rd(p), rd(out/'base/compare'/p.name), rd(t/'gate-cut/commit-FullQuadStrokes/painter'/p.name), rd(t/'gate-cut/nostroke-None/painter'/p.name)
    ink = np.abs(full-none).max(2)
    touched = ink > 0
    rim = grow(touched.astype(int), 1, np.max) != grow(touched.astype(int), 1, np.min)
    partial = touched & (ink + 2 < grow(ink, 3, np.max))
    for label, other in (('base', base), ('full quads', full)):
        d = np.abs(new-other).max(2); at = d > 0
        ch = (np.abs(new-other) > 0).sum()
        print(f'{p.name} against {label:10}: {int(at.sum()):4} pixels, largest {int(d.max())}, at 1 level {int((d==1).sum())}; signs +{int(((new-other)>0).sum())} -{int(((new-other)<0).sum())} over {int(ch)} channel values; '
              f'inked by a stroke {int((at&touched).sum())}, on a stroke edge {int((at&(rim|partial)).sum())}, not inked {int((at&~touched).sum())}'
              + ('; not inked at ' + str([(int(x), int(y)) for y, x in zip(*np.nonzero(at&~touched))][:6]) if (at&~touched).any() else ''))
    print(f'   stroke pixels {int(touched.sum())}, of them edges {int((touched&(rim|partial)).sum())}')
