import sys; sys.path.insert(0,'review6'); from p3 import *
for v in (118.5,103.5,210.5,118.466,103.534,210.466):
    x=v/255; m,e=np.frexp(x); tr=np.ldexp(np.floor(m*2048)/2048,e); print(v,'trunc16',tr*255,'near16',float(np.float16(x))*255)
s=rd('before','S1'); print('S1 painted px',int((s!=s[-1,-1]).any(2).sum()),'canvas',int((rd('canvas','S1')!=rd('canvas','S1')[-1,-1]).any(2).sum()))
for n in ('before','float','canvas'): print(n,'RR1',rd(n,'RR1')[400,700],'S1',rd(n,'S1')[400,700])
a,b,c=rd('before','typography'),rd('float','typography'),rd('canvas','typography'); d=b-a; y,x=np.nonzero(np.abs(d).max(2)>1); print('typo >1',list(zip(x,y)),a[y,x],b[y,x],a[y[0]-2:y[0]+3,x[0]-3:x[0]+4].tolist())
Z='docs/archive/2026-12-24-painter-fragment-reads/probe-1504/shots/'
for e in ('surfaces','typography','layout','S1','RR1','G1','A6'):
    p=lambda n:np.asarray(Image.open(Z+e+'-'+n+'.png').convert('RGB')).astype(int)
    print(e,'before==probe a',(p('a')==rd('before',e)).all(),'| after-float vs probe C px',int((p('c')!=rd('after-float',e)).any(2).sum()),'max',np.abs(p('c')-rd('after-float',e)).max())
