"""Each arm's picture against P's. usage: pictures.py [dir]"""
import os, sys, numpy as np
from PIL import Image
L = os.path.dirname(os.path.dirname(os.path.abspath(__file__))) + '/' + (sys.argv[1] if len(sys.argv) > 1 else 'shots')
im = lambda n: np.asarray(Image.open(f'{L}/{n}.png').convert('RGB')).astype(int)
for d in 'S1 RR1 G1 A6 surfaces typography layout'.split():
    p = im(f'{d}-p'); print(d, p.shape, end=': ')
    for a in 'p2 ramp radsel layout textk all port sq sg w wq wqa canvas'.split():
        if os.path.exists(f'{L}/{d}-{a}.png'):
            e = np.abs(im(f'{d}-{a}') - p).max(2); print(f'{a} {(e > 0).sum()} px, {e.max()}', end='; ')
    print()
