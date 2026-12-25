"""Where a variant differs from A, and A against the confirmation session's pictures."""
import numpy as np; from PIL import Image
im=lambda p:np.asarray(Image.open(p).convert('RGB')).astype(int)
for d in ('S1','RR1','G1','A6','surfaces','typography','layout'):
    print('A against confirm',d,np.abs(im(f'shots/{d}-a.png')-im(f'../../2026-12-24-painter-fragment-reads/step1-1504/confirm/shots/confirm/{d}.png')).max())
def edge(a):  # local contrast, 3x3
    g=np.zeros(a.shape[:2],int)
    for ax in (0,1):
        for s in (1,-1): g=np.maximum(g,np.abs(a-np.roll(a,s,ax)).max(2))
    return g
for d in ('surfaces','typography','layout'):
    a=im(f'shots/{d}-a.png'); g=edge(a)
    for v in ('d','xc'):
        e=np.abs(im(f'shots/{d}-{v}.png')-a).max(2); y,x=np.nonzero(e)
        print(d,v,'px',len(x),'levels',np.bincount(e[e>0]).tolist(),'contrast with a neighbour, min',g[y,x].min(),'px with contrast<8:',int((g[y,x]<8).sum()),'sample',[(int(i),int(j),int(g[j,i])) for i,j in list(zip(x,y))[::max(1,len(x)//8)]])
