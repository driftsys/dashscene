# /// script
# dependencies = ["numpy", "pillow"]
# ///
"""Compare two directories of PNG pictures.

usage: uv run compare.py <dir-a> <dir-b> <most pixels> <most levels> [--names a.png,b.png]
For each picture: the number of pixels that differ on any channel, alpha included,
and the largest channel difference in levels of 255. Exits 1 when a picture is over
either limit, when two shapes or pixel formats differ, or when the directories do not
hold the same names; 2 when a directory holds no picture or the arguments are wrong.
With --names, only the named pictures are compared, and a name that is absent from either
directory exits 2."""
import sys
from pathlib import Path
import numpy as np
from PIL import Image

only = None
if len(sys.argv) == 7 and sys.argv[5] == '--names':
    only = set(sys.argv[6].split(','))
elif len(sys.argv) != 5:
    print(__doc__); sys.exit(2)
a, b = Path(sys.argv[1]), Path(sys.argv[2])
most_pixels, most_levels = int(sys.argv[3]), int(sys.argv[4])
names_a, names_b = ({p.name for p in d.glob('*.png')} for d in (a, b))
if not names_a or not names_b:
    print(f'no picture: {a} holds {len(names_a)}, {b} holds {len(names_b)}'); sys.exit(2)
if only is not None:
    absent = [f'{name!r} is not in {d}' for name in sorted(only) for d, held in ((a, names_a), (b, names_b)) if name not in held]
    if absent:
        print('\n'.join(absent)); sys.exit(2)
    names_a = names_b = only

failed = 0
for name in sorted(names_a ^ names_b):
    print(f'{name:20} only in {a if name in names_a else b}  FAIL'); failed += 1
for name in sorted(names_a & names_b):
    left, right = Image.open(a / name), Image.open(b / name)
    if (left.size, left.mode) != (right.size, right.mode):
        print(f'{name:20} {left.size} {left.mode} against {right.size} {right.mode}  FAIL'); failed += 1
        continue
    # A palette or 16-bit picture would need its own reading; none is expected.
    if left.mode not in ('RGB', 'RGBA', 'L'):
        print(f'{name:20} unexpected pixel format {left.mode}  FAIL'); failed += 1
        continue
    d = np.abs(np.asarray(left).astype(int) - np.asarray(right).astype(int))
    pixels = int((d.reshape(d.shape[0], d.shape[1], -1).max(2) > 0).sum())
    levels = int(d.max())
    over = pixels > most_pixels or levels > most_levels
    failed += over
    print(f'{name:20} {left.size[0]}x{left.size[1]} {left.mode}  {pixels} pixels differ, largest {levels} levels{"  FAIL" if over else ""}')
print(f'{len(names_a & names_b)} pictures compared, {failed} failed, limits {most_pixels} pixels and {most_levels} levels')
sys.exit(1 if failed else 0)
