"""Export every matching timestats bucket, including empty polls."""
import csv,re
from collections import Counter
import tables as t
O=t.O
with (O/'b-votes.csv').open('w') as stream:
    writer=csv.writer(stream)
    writer.writerow(['attempt','epoch','layer','refresh','render','vote','totalFrames'])
    for path in sorted((O/'logs').glob('b-delay-*/votes')):
        counts=Counter()
        for poll in re.split('^poll ',path.read_text(),flags=re.M)[1:]:
            epoch=poll.split()[0]
            rates=[]
            for bucket in re.split('(?=^displayRefreshRate = )',poll,flags=re.M):
                def field(k,block):
                    m=re.search('^'+k+' = (\\S+)',block,re.M)
                    return m[1] if m else ''
                for layer in bucket.split('layerName = ')[1:]:
                    name=layer.splitlines()[0]
                    if name.startswith('SurfaceView['+t.read.APP) and '(BLAST)' in name:
                        rate=field('frameRate',layer)
                        writer.writerow([path.parent.name,epoch,name,field('displayRefreshRate',bucket),field('renderRate',bucket),rate,field('totalFrames',layer)])
                        if rate: rates.append(float(rate))
            if not rates: writer.writerow([path.parent.name,epoch,'','','','',''])
            counts[tuple(sorted(set(rates)))]+=1
        print(path.parent.name,dict(counts))
