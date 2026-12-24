import sys,itertools; from collections import Counter,defaultdict
import numpy as np; from PIL import Image
S='docs/archive/2026-12-24-painter-fragment-reads/step1-1504/session/shots/'
rd=lambda a,e:np.asarray(Image.open(S+a+'/'+e+'.png').convert('RGB')).astype(int)
M=np.array([[.8224621,.177538,0],[.0331941,.9668058,0],[.0170827,.0723974,.9105199]])
lin=lambda v:np.where(v<=.04045,v/12.92,((v+.055)/1.055)**2.4)
enc=lambda v:np.where(v<=.0031308,v*12.92,1.055*np.maximum(v,1e-9)**(1/2.4)-.055)
p3=lambda s:enc(lin(np.asarray(s,float)/255)@M.T)*255
def src(p,tol):
    c0=np.round(enc(np.clip(lin(np.asarray(p,float)/255)@np.linalg.inv(M).T,0,1))*255)
    c=np.array([c0+n for n in itertools.product(range(-4,5),repeat=3)]); e=np.abs(p3(c)-p).max(1); i=np.argsort(e)
    return [(tuple(c[j].astype(int)),round(float(e[j]),3)) for j in i if e[j]<=tol]
if __name__=='__main__':
    b,f=rd('before','surfaces'),rd('float','surfaces'); d=f-b; m=(np.abs(d).max(2)>1); ys,xs=np.nonzero(m)
    print(len(ys),xs.min(),xs.max(),ys.min(),ys.max(),Counter((tuple(b[y,x]),tuple(f[y,x])) for y,x in zip(ys,xs)))
    print(sorted(zip(xs,ys))[:12])
    for t in (.5,.55,.75,1.0):
        for p in ((115,103,204),(116,105,204)): print(t,p,src(p,t))
    print('forward of nearby sRGB'); 
    for r in range(119,123):
        for g in range(101,107): print((r,g,209),np.round(p3((r,g,209)),2))
