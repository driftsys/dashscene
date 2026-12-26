"""Where W's picture differs from P's, by row and by column."""
import numpy as np, os, collections
from PIL import Image
L=os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
im=lambda n:np.asarray(Image.open(f'{L}/shots/{n}.png').convert('RGB')).astype(int)
for d in ('surfaces','layout'):
    e=np.abs(im(d+'-w')-im(d+'-p')); y,x=np.nonzero(e.max(2))
    print(d,'rows',sorted(collections.Counter(y.tolist()).items(),key=lambda t:-t[1])[:12]); print('   columns',sorted(collections.Counter(x.tolist()).items(),key=lambda t:-t[1])[:12], 'signed', np.unique((im(d+'-w')-im(d+'-p'))[e>0],return_counts=True))
    p=im(d+'-p'); c=[(int(a),int(b),p[b,a].tolist(),im(d+'-w')[b,a].tolist()) for a,b in list(zip(x,y))[::max(1,len(x)//8)]]; print('   sample x,y,P,W',c)
