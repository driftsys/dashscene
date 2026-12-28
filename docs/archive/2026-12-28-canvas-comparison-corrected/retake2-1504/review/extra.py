"""Missed frames: renderer or position; the refused launch; entries 4 to 6; error lines; pictures. usage: extra.py > extra.txt"""
import re,glob,hashlib,statistics as S
from parse import *
D=sess('retake2-1504');P=sess('retake-1504')
tot=lambda o:sum(o[s]['miss'] for s in SC)
for nm,X in(('now',D),('last',P)):
    cp=[];sf=[]
    for n in range(1,7):
        for st in ST:
            p,c=tot(X[n,st,'painter']),tot(X[n,st,'canvas'])
            if max(p,c)>600: continue
            cp.append(c-p);sf.append((c-p) if n%2 else (p-c))
    print(nm,'pairs without a 30 Hz launch',len(cp),'Canvas minus painter',cp,'mean %.1f'%S.mean(cp),'above 0:',sum(x>0 for x in cp),'| second minus first',sf,'mean %.1f'%S.mean(sf),'above 0:',sum(x>0 for x in sf))
    L=sorted((k for k in X if tot(X[k])<600),key=lambda k:X[k]['surfaces']['t0']);t0=X[1,'rest','painter']['surfaces']['t0']
    order=sorted(X,key=lambda k:X[k]['surfaces']['t0'])
    print('   r(missed, minutes) %.2f'%S.correlation([X[k]['surfaces']['t0']-t0 for k in L],[tot(X[k]) for k in L]),'r(missed, position) %.2f'%S.correlation([order.index(k)%5+1 for k in L],[tot(X[k]) for k in L]),'n',len(L))
def dumpn(p):
    h=rd(p).split('\nlayerName = ')[0];g=lambda k:int(re.search(r'^'+k+r' = (\d+)',h,re.M)[1]);return g('totalFrames'),g('missedFrames'),'BLAST' in rd(p)
L=B+'retake2-1504/logs/'
print('refused:');[print('  ',p.split('refused/')[1],dumpn(p)) for p in sorted(glob.glob(L+'refused/*/*/sf-timestats.txt'))]
for nm in('retake2-1504','retake-1504'):
    for d in sorted(glob.glob(f'{at(nm)}/logs/[ru][1-6-]*')):
        q=[dumpn(f'{d}/A-entry-{i}-sf-timestats.txt') for i in range(1,7)]
        if any(a[1]>200 or not a[2] for a in q): print(nm,d.split('/')[-1],'entries 1-6 (composed, missed, layer record)',q)
    for p in glob.glob(f'{at(nm)}/logs/*/*/sf-timestats.txt'):
        a=dumpn(p)
        if a[1]>100 or not a[2]: print(nm,p.split('logs/')[1],a)
for nm in('retake2-1504','retake-1504'):
    c={'p':0,'c':0};
    for r in R: print(nm,'10 s windows missed',r,[sum(dumpn(f'{at(nm)}/logs/c{n}-{s}/{e}-{r}/sf-timestats.txt')[1] for e in SC for s in ST) for n in range(1,7)])
fs=glob.glob(L+'*/sweep-A.log')+glob.glob(L+'*/logcat.log')+glob.glob(L+'refused/*/logcat.log');n=0
for f in fs:
    for l in rd(f).split('\n'):
        if re.search(r'\s[EF] Unity\s*:|Local keyword|Fatal signal',l): n+=1;print(f,l[:200])
print('logs',len(fs),'error lines',n)
for e in SC:
    a,b=[open(f'{B}{x}/{e}.png','rb').read() for x in('retake2-1504/logs/shots-painter','../2026-12-26-painter-remaining-fragment-cost/step2b-1504/session/shots/product')];print('painter picture',e,'same bytes',a==b)
w=[D[k][s]['win'] for k in D for s in SC];print('GPU windows a launch and scene',{len(x) for x in w})
T=rd(B+'retake2-1504/session.log');r=[(m[1],float(m[2])) for m in re.finditer(r'(?:cost|cadence) ([rc]\d-\S+) (?:start|end): .*?battery ([\d.]+)',T)]
for n in '123456': z=[b for a,b in r if a[1]==n];print('round',n,'battery',min(z),max(z),len(z))
