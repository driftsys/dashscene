from tables import O,delay,raw,st
for d in sorted((O/'logs').glob('delay-*')):
    if not (d/'clock-end').exists(): continue
    rows=delay(d,diagnostic=True)
    print(d.name,'accepted' if d.name in raw(O,'accepted').split() else 'rejected, descriptive only',len(rows))
    print(rows)
    for i,k in enumerate(['frame delta','camera ms','next present within 1 s, ms']):
        v=[x[i] for x in rows if x[i]==x[i]]
        if v: print(k,len(v),min(v),st.median(v),max(v))
    clocks=[list(map(float,l.split()[1:])) for l in raw(d,'latency').splitlines() if l.startswith('clock ')]
    print('max poll interval s',max(b[0]-a[0] for a,b in zip(clocks,clocks[1:])), 'median date bracket ms',st.median(1000*(b-a) for a,u,b in clocks))
