import sys,numpy as np
from PIL import Image
r=lambda p:np.asarray(Image.open(p).convert('RGB')).astype(int)
x2,xc=r('shots/surfaces-xc2.png'),r('shots/surfaces-xc.png'); a,de,x=[r(f'../shots/surfaces-{n}.png') for n in('a','de','xc')]
for y,c in np.argwhere((x2!=xc).any(2)): print('x',c,'y',y,'xc',xc[y,c],'xc2',x2[y,c],'A',a[y,c])
print('xc2 against player 2 DE: pixels',(x2!=de).any(2).sum(),'; against player 2 A:',(x2!=a).any(2).sum(),'; XC against A:',(xc!=a).any(2).sum())
