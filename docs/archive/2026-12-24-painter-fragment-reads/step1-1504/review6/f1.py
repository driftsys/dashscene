import io,contextlib
with contextlib.redirect_stdout(io.StringIO()): exec(open('docs/archive/2026-12-24-painter-fragment-reads/step1-1504/review6/diamond.py').read())
S0=samp(t); v=np.floor(S0+.5); safe=k&(np.abs(S0-v).max(-1)<.35)
q=np.unique(np.concatenate([v[safe],b[ys,xs][safe]],1),axis=0)
# is the known-colour map single valued?
cnt=Counter(tuple(x[:3]) for x in q.tolist()); print('sRGB colours',len(cnt),'mapping to >1 screenshot value',sum(c>1 for c in cnt.values()))
r=q[:,3:]-p3(q[:,:3]); lo,hi=r.min(0),r.max(0); print('empirical residual',lo.round(3),hi.round(3))
# near this colour only
nr=(np.abs(q[:,:3]-[118,103,210]).max(1)<=12); print('near residuals',r[nr].min(0).round(3),r[nr].max(0).round(3),nr.sum()); print(np.c_[q[nr],r[nr].round(2)])
def cand(p,slack):
    c=np.array([(R,G,B) for R in range(112,124) for G in range(98,110) for B in range(205,216)]);e=np.array(p)-p3(c); return c[((e>=lo-slack)&(e<=hi+slack)).all(1)]
for s in (0,.02,.04,.06):
    x,y=cand((115,103,204),s),cand((116,105,204),s); ds=[int(np.abs(i-j).max()) for i in x for j in y]; print('slack',s,x.tolist(),y.tolist(),'diff range',(min(ds),max(ds)) if ds else None)
z=tt[0]; ex=(A+(B-A)*z)*255; print('exact',ex,'P3 of exact',p3(ex),'P3 of strip',p3(samp(np.array(z))))
for n in ('canvas',): 
    c=rd(n,'surfaces'); print(n,Counter(map(tuple,c[yy,xx].tolist())))
for n in 'a b c d h'.split():
    import os
    for d_ in ('shots','shots-settled','shots-b'):
        p=f'docs/archive/2026-12-24-painter-fragment-reads/probe-1504/{d_}/surfaces-{n}.png'
        if os.path.exists(p): print(d_,n,Counter(map(tuple,np.asarray(Image.open(p).convert('RGB')).astype(int)[yy,xx].tolist())), 'equal before:',bool((np.asarray(Image.open(p).convert('RGB'))==b).all()))
# largest ideal P3 change for a one-level drawn change anywhere near / overall sample
g=np.random.default_rng(1).integers(0,255,(200000,3)); n=np.array(list(itertools.product((-1,0,1),repeat=3))); m_=0
for o in n: m_=np.maximum(m_,np.abs(p3(np.clip(g+o,0,255))-p3(g)).max(0))
print('max ideal P3 step for 1 level',m_, 'at this colour',max(np.abs(p3(np.array([118,103,211])+o)-p3((118,103,211))).max() for o in n))
