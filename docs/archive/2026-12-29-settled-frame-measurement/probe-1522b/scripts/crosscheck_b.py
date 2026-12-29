from pathlib import Path
import statistics as s
import tables
for key,name in map(str.split,Path('b-accepted').read_text().splitlines()):
    d=Path('logs')/name
    n=int(key.split('-')[-1])
    log=(d/'player.log').read_text(errors='replace').splitlines()
    if 'delay' in key:
        times=[]; gaps=[]; pending=None; last=None
        for line in log:
            if '[probe] update ' in line:
                f,t,a,h,k,b,c,due=line.split()[-8:]
                if last and idle: gaps.append(float(t)-last)
                last=float(t); idle=h=='False'
                if float(due):
                    assert pending is None
                    pending=last
            elif '[probe] render ' in line and pending is not None:
                times.append(float(line.split()[-2])-pending)
                pending=None
        assert len(times)==20
        times.sort()
        v=[1000*x for x in [times[0],(times[9]+times[10])/2,times[17],times[19],max(gaps)]]
        a=tables.delay(d,n)
        assert v==a['camera']['ms']+[a['settled']['ms'][-1]]
        print(name,v)
    else:
        def point(file):
            epoch,stat,*rest=(d/file).read_text().splitlines()
            return float(epoch),sum(map(int,stat.split()[13:15]))
        start,x=point('start'); end,y=point('end')
        rows=[list(map(float,l.split()[-7:])) for l in log if '[probe] totals ' in l and start<=float(l.split()[0])<=end]
        diff=[b-a for a,b in zip(rows[0],rows[-1])]
        v=[(y-x)*1000/int((d/'hz').read_text())/(end-start),diff[3]/diff[0],diff[1]/diff[0]]
        a=tables.cost(d,n,False)
        assert all(abs(m-a[k])<1e-8 for m,k in zip(v,['cpu','gpu','render']))
        print(name,v)
