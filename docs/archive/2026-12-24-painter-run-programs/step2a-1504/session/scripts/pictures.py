# /// script
# dependencies = ["numpy", "pillow"]
# ///
"""Compare two directories of pictures, pixel by pixel.
usage: uv run pictures.py <dir-a> <dir-b> <most pixels> <most levels> <entry>...
Exits 1 when a picture is over a limit. Lists where the differing pixels are."""
import sys
import numpy as np
from PIL import Image
a, b = sys.argv[1:3]; most, levels = int(sys.argv[3]), int(sys.argv[4]); bad = 0
for e in sys.argv[5:]:
    p, q = (np.asarray(Image.open(f'{d}/{e}.png').convert('RGBA')).astype(int) for d in (a, b))
    if p.shape != (1080, 2340, 4) or q.shape != p.shape: sys.exit(f'{e}: shapes {p.shape} {q.shape}')
    d = np.abs(q - p).max(2); n = int((d > 0).sum()); over = n > most or d.max() > levels; bad |= over
    by = ', '.join(f'{int((d == v).sum())} by {v}' for v in np.unique(d) if v)
    print(f'{e:11}{n:7} px differ, largest {int(d.max())}{" (" + by + ")" if n else ""}{"  OVER THE LIMIT" if over else ""}')
    if n:
        ys, xs = np.nonzero(d); print('   box x', xs.min(), xs.max(), 'y', ys.min(), ys.max(),
              ' first', [(int(x), int(y), int(d[y, x])) for x, y in list(zip(xs, ys))[:12]])
sys.exit(int(bad))
