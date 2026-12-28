"""Independent parser of the raw logs (reviewer). Imports nothing from the session's scripts. usage: parse.py > parse.txt"""
import os,re,bisect,statistics as S,itertools
B=os.path.dirname(os.path.dirname(os.path.dirname(os.path.abspath(__file__))))+'/'
def at(n): return B+(n if n!='retake-1504' else '../2026-12-27-canvas-comparison-retake')
SC=['surfaces','typography','layout'];ST=['rest','transition'];R=['painter','canvas'];A=1000/60/100
def rd(p): return open(p,encoding='utf-8',errors='replace').read().replace('\r','')
def launch(d,ren,st):
    t=rd(d+'/sweep-A.log'); mk={};cpu={};gpu=[];seen=set()
    for l in t.split('\n'):
        m=re.match(r'\s*(\d+\.\d+)\s+(\d+)\s+(\d+)\s+\w\s+([\w-]+)\s*:\s(.*)',l)
        if not m: continue
        e=float(m[1]);tag=m[4];x=m[5]
        if tag=='dashscene-window':
            q=re.match(r'entry (\d+) (start|end) pid=(\d+)',x); mk.setdefault((int(q[1]),q[2]),(e,int(q[3])))
        elif tag=='dashscene-cpu':
            q=re.match(r'(\d+) \(.*\) (.*)',x)
            if q:
                f=q[2].split(); cpu.setdefault(int(q[1]),{})[e]=int(f[11])+int(f[12])
        elif tag=='Unity' and 'gpu time' in x:
            q=re.search(r'scene (\w+) at (\d+x\d+) over (\d+) frames . gpu mean ([\d.]+) .*max ([\d.]+) ms, unread (\d+)',x)
            if q and (e,x) not in seen: seen.add((e,x));gpu.append((e,q[1],q[2],int(q[3]),float(q[4]),int(q[6])))
    assert set(re.findall(r'\[showcase\] renderer: (\S+)',t))=={ren}, d
    assert set(re.findall(r'\[showcase\] pulse: (.+?) *$',t,re.M))=={'off' if st=='rest' else 'every 0.5 s'}, d
    o={}
    for i,sc in enumerate(SC,1):
        a,pid=mk[i,'start'];b,_=mk[i,'end']
        g=[w for w in gpu if w[1]==sc and a<=w[0]<=b+1.5]; c=g[1:]
        assert all(w[2]=='2340x1080' and w[3]+w[5]==240 for w in c),(d,sc,c)
        s=sorted(cpu[pid].items()); es=[x[0] for x in s]
        i0=bisect.bisect_right(es,a)-1;i1=bisect.bisect_right(es,b)-1
        rate=(s[i1][1]-s[i0][1])*10/(s[i1][0]-s[i0][0])   # ms CPU per s
        def interp(z):
            k=max(1,min(bisect.bisect_right(es,z),len(s)-1));(x0,y0),(x1,y1)=s[k-1],s[k];return y0+(y1-y0)*(z-x0)/(x1-x0)
        q=rd(f'{d}/A-entry-{i}-sf-timestats.txt');h=q.split('\nlayerName = ')[0]
        n=lambda k:int(re.search(r'^'+k+r' = (\d+)',h,re.M)[1])
        H={int(u):int(v) for u,v in re.findall(r'(\d+)ms=(\d+)',re.search(r'presentToPresent histogram is as below:\n(.*)',h)[1])}
        N=n('totalFrames')+n('missedFrames')
        o[sc]=dict(gpu=S.mean(w[4] for w in c),win=[w[4] for w in c],unread=sum(w[5] for w in c),n=len(c),cpu=rate*(b-a)/N,cpui=(interp(b)-interp(a))*10/N,
          comp=n('totalFrames'),miss=n('missedFrames'),client=n('clientCompositionFrames'),t0=a,span=b-a,H=H,s33=sum(v for k,v in H.items() if 30<=k<=36)/max(1,sum(H.values())),
          fps=(len(c))*240/(c[-1][0]-g[0][0]),rr=re.search(r'displayRefreshRate = (\d+)',q)[1] if 'displayRefreshRate' in q else '?',sw=n('refreshRateSwitches'))
    return o
def sess(name):
    return {(n,s,r):launch(f'{at(name)}/logs/r{n}-{s}-{r}',r,s) for n in range(1,7) for s in ST for r in R+(['none'] if s=='rest' else [])}
def agg(D,sc,st,q,skip=lambda n,s,r:False):
    v={r:[D[n,st,r][sc][q] for n in range(1,7) if not skip(n,st,r)] for r in R}
    m={r:S.mean(v[r]) for r in R};sp={r:max(v[r])-min(v[r]) for r in R};d=m['painter']-m['canvas'];b=max(sp.values())
    return v,m,sp,d,b,('met' if d<=A else 'failed' if d>A+b else 'no result')
if __name__=='__main__':
    D=sess('retake2-1504');P=sess('retake-1504')
    print('## 1/2 recomputed against tables.txt')
    T=rd(B+'retake2-1504/tables.txt');RS=rd(B+'retake2-1504/RESULTS.md');bad=0;cnt=0
    for name,T0 in (('tables',T),('RESULTS',RS)):
        # order in both files: GPU per-round table comes before the CPU per-round table
        seen={}
        for m in re.finditer(r'^\| (\w+) \| (\w+) \| (painter|canvas) \| ((?:\d+\.\d+ \| ?){8})$',T0,re.M):
            k=m.groups()[:3];q=['gpu','cpu'][seen.get(k,0)];seen[k]=seen.get(k,0)+1
            f=[float(x) for x in m[4].split('|')[:8]];v=[D[n,k[1],k[2]][k[0]][q] for n in range(1,7)]
            for lab,x,y in zip(['r1','r2','r3','r4','r5','r6','mean','spread'],f,v+[S.mean(v),max(v)-min(v)]):
                cnt+=1
                if abs(x-y)>.001: bad+=1;print('MISMATCH',name,k,q,lab,x,round(y,4))
    print('cells compared',cnt,'mismatches',bad)
    pol={'all':lambda n,s,r:False,'no r4':lambda n,s,r:n==4,'no two':lambda n,s,r:(n,s,r) in((4,'rest','painter'),(4,'transition','canvas')),'no r6':lambda n,s,r:n==6}
    for q in('gpu','cpu','cpui'):
        for sc in SC:
            for st in ST:
                for p,f in pol.items():
                    v,m,sp,d,b,w=agg(D,sc,st,q,f);print(f'{q:4} {sc:10} {st:10} {p:6} P {m["painter"]:.4f} C {m["canvas"]:.4f} d {d:+.4f} band {b:.4f} (P {sp["painter"]:.4f} C {sp["canvas"]:.4f}) {w}; D1 above band {d>b}')
    print('## 3 30 Hz');
    for nm,X in(('now',D),('last',P)):
        for (n,s,r),o in X.items():
            for sc in SC:
                k=o[sc]
                if k['miss']>200: print(nm,n,s,r,sc,'comp',k['comp'],'miss',k['miss'],f'share 30-36ms {k["s33"]:.3f} composed/s {k["comp"]/k["span"]:.1f} player fps {k["fps"]:.2f} rr {k["rr"]} sw {k["sw"]}, client {k["client"]}, unread {k["unread"]}')
    print('client==composed everywhere',all(k['client']==k['comp'] for o in D.values() for k in o.values()))
    print('## 4 missed by launch in time order')
    for nm,X in(('now',D),('last',P)):
        order=sorted(X,key=lambda k:X[k]['surfaces']['t0']);t00=X[order[0]]['surfaces']['t0'];pe=None
        for i,k in enumerate(order):
            o=X[k];pos=i%5+1;t=o['surfaces']['t0'];print(nm,'r%d-%s-%s'%k,'pos',pos,'min %.1f'%((t-t00)/60),'gap s %s'%('-' if pe is None else round(t-pe)),'missed',[o[s]['miss'] for s in SC]);pe=t+175
        for lab,ex in(('all',0),('without 30Hz launches',1)):
            L=[k for k in order if not(ex and X[k]['surfaces']['miss']>200)]
            M=lambda K:(len(K),round(S.mean(sum(X[k][s]['miss'] for s in SC) for k in K),1),S.median(sum(X[k][s]['miss'] for s in SC) for k in K)) if K else None
            print(nm,lab,'launch totals (n, mean, median):')
            for st in ST+['*']:
                for r in R+['none']: print('   ',st,r,M([k for k in L if st in(k[1],'*') and k[2]==r]))
            for pos in range(1,6): print('    pos',pos,M([k for k in L if order.index(k)%5+1==pos]))
            for r in R:print('    ',r,'first of pair',M([k for k in L if k[2]==r and (k[0]%2==1)==(r=='painter')]),'second',M([k for k in L if k[2]==r and (k[0]%2==1)!=(r=='painter')]))
            for n in range(1,7): print('    round',n,M([k for k in L if k[0]==n]))
    print('## 4b effect of missed frames, deviation from the mean of the same row and renderer over launches at 60 Hz')
    for nm,X in(('now',D),('last',P)):
        for q in('gpu','cpu'):
            xs=[];ys=[];hi=[];n0={}
            for sc in SC:
                for st in ST:
                    for r in R:
                        z=[X[n,st,r][sc] for n in range(1,7)];nz=[k for k in z if k['miss']<200];m=S.mean(k[q] for k in nz)
                        for k in nz: xs.append(k['miss']-S.mean(j['miss'] for j in nz));ys.append(k[q]-m)
                        for k in z:
                            if k['miss']>=200: hi.append((sc,st,r,round(k[q]-m,3)))
                        f=[k[q] for k in nz if k['miss']<15];g=[k[q] for k in nz if k['miss']>=15];n0[sc,st,r]=(len(f),len(g),round(S.mean(g)-S.mean(f),4) if f and g else None)
            den=sum(a*a for a in xs);sl=sum(a*b for a,b in zip(xs,ys))/den;rr=S.correlation(xs,ys)
            print(nm,q,f'60 Hz windows: slope {sl*10:+.5f} ms per 10 missed, r {rr:+.2f}, n {len(xs)}; 30 Hz minus 60 Hz mean:',hi)
            u=[v[2] for v in n0.values() if v[2] is not None];print('    >=15 missed minus <15, per row:',n0,'mean',round(S.mean(u),4))
    print('## 4c the floor, r6 30 Hz');
    for sc in SC: print(sc,[(round(D[n,'rest','none'][sc]['gpu'],3),round(D[n,'rest','none'][sc]['cpu'],3),D[n,'rest','none'][sc]['miss']) for n in range(1,7)])
    print('## 5 duplicate or order check');
    order=sorted(D,key=lambda k:D[k]['surfaces']['t0']);print([('r%d-%s-%s'%k) for k in order]);ts=[D[k][s]['t0'] for k in order for s in SC];print('windows',len(ts),'distinct starts',len(set(ts)))
    print('## 6 between sessions')
    for q in('gpu','cpu'):
        for sc in SC:
            for st in ST:
                a=agg(P,sc,st,q);b=agg(D,sc,st,q);bb=agg(D,sc,st,q,pol['no two'])
                dp=b[1]['painter']-a[1]['painter'];dc=b[1]['canvas']-a[1]['canvas']
                print(f'{q} {sc} {st}: painter {dp:+.4f}, canvas {dc:+.4f} (without the two launches {bb[1]["painter"]-a[1]["painter"]:+.4f}, {bb[1]["canvas"]-a[1]["canvas"]:+.4f}); bands last {a[4]:.3f} now {b[4]:.3f} (without two {bb[4]:.3f}); Canvas spreads {a[2]["canvas"]:.3f} {b[2]["canvas"]:.3f}; |canvas|>|drift|+both bands {abs(dc)>abs(dp)+a[4]+b[4]}, without two {abs(bb[1]["canvas"]-a[1]["canvas"])>abs(bb[1]["painter"]-a[1]["painter"])+a[4]+bb[4]}; ranges canvas last {min(a[0]["canvas"]):.3f}-{max(a[0]["canvas"]):.3f} now {min(b[0]["canvas"]):.3f}-{max(b[0]["canvas"]):.3f}')
