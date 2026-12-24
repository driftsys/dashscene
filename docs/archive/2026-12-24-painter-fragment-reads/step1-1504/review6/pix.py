import numpy as np; from PIL import Image; from collections import Counter
S='docs/archive/2026-12-24-painter-fragment-reads/step1-1504/session/shots/'; P='docs/archive/2026-12-24-painter-fragment-reads/probe-1504/shots/'
rd=lambda f:np.asarray(Image.open(f).convert('RGB')).astype(int)
import glob,os; print(sorted(map(os.path.basename,glob.glob(P+'*'))))
for a,b in (('float','after-float'),('before','float'),('before','before-2'),('after-float','after-float-2')):
  for e in ('surfaces','typography','layout','S1','RR1','G1','A6'):
    d=rd(S+b+'/'+e+'.png')-rd(S+a+'/'+e+'.png'); m=(d!=0).any(2); print(a,b,e,int(m.sum()),'max',np.abs(d).max(),'n>1',int((np.abs(d).max(2)>1).sum()),Counter(map(tuple,d[m].tolist())).most_common(4) if m.any() else '')
im=Image.open(S+'before/surfaces.png'); print(im.mode,im.info.keys())
