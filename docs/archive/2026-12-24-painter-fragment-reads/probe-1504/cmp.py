import sys,os
from PIL import Image; import numpy as np
D=sys.argv[1]; ref=sys.argv[2] if len(sys.argv)>2 else 'a'
im=lambda n:np.asarray(Image.open(f'{D}/{n}.png').convert('RGB')).astype(int)
arms=[a for a in (sys.argv[3].split(',') if len(sys.argv)>3 else 'b,c,k,r,f,canvas'.split(','))]
for d in ('S1','RR1','G1','A6','surfaces','typography','layout'):
    a=im(f'{d}-{ref}'); bg=im(f'S1-{ref}')[1000,2000]; m=(a!=bg).any(2)
    print(d,a.shape,'non-background px',m.sum(), end=' | ')
    for v in arms:
        if not os.path.exists(f'{D}/{d}-{v}.png'): continue
        x=im(f'{d}-{v}'); e=np.abs(x-a); print(f'{v}: max {e.max()} px>0 {(e.max(2)>0).sum()}', end=' ; ')
    print()
