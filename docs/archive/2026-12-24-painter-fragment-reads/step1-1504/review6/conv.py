import io,contextlib
with contextlib.redirect_stdout(io.StringIO()): exec(open('docs/archive/2026-12-24-painter-fragment-reads/step1-1504/review6/diamond.py').read())
S0=samp(t); v=np.floor(S0+.5)
for lim in (.35,.4,.45,.5):
  safe=k&(np.abs(S0-v).max(-1)<lim)
  for name,im in (('before',b),('float',f)):
    e=(im[ys,xs]-p3(v))[safe]; q=np.unique(np.concatenate([v[safe],im[ys,xs][safe]],1),axis=0); r=q[:,3:]-p3(q[:,:3])
    print(name,'tie margin',lim,'px',safe.sum(),'pairs',len(q),'residual min',r.min(0).round(3),'max',r.max(0).round(3),'pairs>.5',int((np.abs(r).max(1)>.5).sum()),'worst',q[np.abs(r).max(1).argmax()].astype(int))
for s in ((118,104,210),(118,103,210),(118,104,211),(118,103,211),(118,102,211)): print(s,p3(s).round(3))
# all 1-level or 2-level drawn pairs allowed at converter error tol
import itertools
for tol in (.5,.503,.51,.52,.55,.6,.62,.65):
    a=[x for x,_ in src((115,103,204),tol)];c=[x for x,_ in src((116,105,204),tol)]
    ds=[max(abs(i-j) for i,j in zip(x,y)) for x in a for y in c]; print(tol,'min',min(ds,default=None),'max',max(ds,default=None))
# whole-picture check: distinct flat colours needing >0.5 in every candidate
for e in ('surfaces','G1'):
  for n in ('before','float','canvas'):
    c,ct=np.unique(rd(n,e).reshape(-1,3),axis=0,return_counts=True); c=c[ct>=60]; m=np.array([ (src(x,3) or [(0,9)])[0][1] for x in c]); print(e,n,len(c),'colours min-residual max',m.max(),'>.5:',int((m>.5).sum()),[ (c[i].tolist(),m[i]) for i in np.argsort(-m)[:4]])
