"""Pixels that differ from step 1 in the 8 rows about the seam of each angular gradient on `surfaces`.
usage: uv run --with numpy --with pillow seams.py"""
import os
import numpy as np
from PIL import Image
os.chdir(os.path.dirname(os.path.dirname(os.path.abspath(__file__))))
load = lambda f: np.asarray(Image.open(f).convert('RGB')).astype(int)
a = load('../../../2026-12-24-painter-fragment-reads/step1-1504/confirm/shots/confirm/surfaces.png')
for arm in ('product', 'bound0'):
    b = load(f'shots/{arm}/surfaces.png'); d = np.abs(a - b).max(2)
    for name, y, x0, x1 in (('tile', 339, 1022, 1149), ('clipped circle', 621, 1586, 1683)):
        s = d[y-4:y+4, x0:x1]
        print(f'{arm}, {name}: rows {y-4} to {y+3}, x {x0} to {x1-1} ({x1-x0} px): {int((s > 0).sum())} of {s.size} pixels differ;'
              f' largest colour step across the seam {np.abs(b[y-2, x0+20:x1-5] - b[y+1, x0+20:x1-5]).max()}')
