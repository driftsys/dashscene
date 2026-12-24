import re,collections
S='docs/archive/2026-12-24-painter-fragment-reads/step1-1504/session/'
def rd(run):
    out=collections.OrderedDict(); lines=open(S+run+'/sweep-A.log',errors='replace').read().splitlines(); done=set(); last=None; arms=collections.Counter(); wrap=False
    for i,l in enumerate(lines):
        m=re.search(r'gpu time — (.+?) at (\d+x\d+) over (\d+) frames — gpu mean ([\d.]+)',l)
        a=re.search(r'\[showcase\] arm (\S+), renderer (\S+), (.+?) at (\d+x\d+), (.*)',l)
        if a: arms[(a[1],a[2],a[4],tuple(sorted(set(re.findall('DS_ARM_[A-Z_]+',a[5])))))]+=1
        if m:
            if m[1]!=last:
                if m[1] in done: break
                done.add(m[1]); last=m[1]
            out.setdefault(m[1],[]).append((float(m[4]),int(m[3])))
    return out,arms
T={}
for st,rs,arms in (('rest',('r1','r2'),('before','float','after-float','canvas','none')),('pulse',('p1','p2'),('before','after-float','canvas'))):
    for a in arms:
        d=[rd(f'{r}-{a}') for r in rs]
        for x in d: print(st,a,dict(x[1]))
        for e in d[0][0]:
            v=[sum(w for w,_ in x[0][e][1:])/len(x[0][e][1:]) for x in d]
            v4=[[w for w,_ in x[0][e]] for x in d]
            T[st,e,a]=(v,sum(v)/2,abs(v[0]-v[1])); print(f'  {e:17}{a:12}{v[0]:.3f} {v[1]:.3f} mean {sum(v)/2:.3f} spread {abs(v[0]-v[1]):.3f}', v4)
for st,A,B in (('rest','after-float','before'),('rest','float','before'),('rest','after-float','float'),('rest','after-float','canvas'),('pulse','after-float','before'),('pulse','after-float','canvas')):
    print(st,A,'-',B)
    for (s,e,a),x in T.items():
        if s==st and a==A:
            y=T[s,e,B]; print(f'   {e:17}{x[1]-y[1]:+.3f} band {max(x[2],y[2]):.3f} per round {x[0][0]-y[0][0]:+.3f} {x[0][1]-y[0][1]:+.3f}')
