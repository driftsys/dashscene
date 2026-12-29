"""Report pixel equality and bracket each capture by camera timestamps."""
import subprocess as sp
from tables import O,raw
accepted=dict(l.split() for l in raw(O,'accepted').splitlines())
paths=[]
for n in (1,60):
    name=accepted[f'r1-painter-{n}']
    d=O/'logs'/name
    path=O/'pictures'/(name+'.png')
    paths.append(path)
    a,b=[float(raw(d,'picture-'+k)) for k in ('before','after')]
    rows=[(float(l.split()[0]),*map(float,l.split('[probe] totals ')[1].split())) for l in raw(d,'player.log').splitlines() if '[probe] totals ' in l]
    before=max(r for r in rows if r[0]<=a)
    after=min(r for r in rows if r[0]>=b)
    print(n,a,b,before,after,'camera age at preceding log',before[1]-before[5],'unchanged through capture',before[2]==after[2])
sizes=[sp.check_output(['magick','identify','-format','%wx%h',p]) for p in paths]
assert sizes[0]==sizes[1]
print(sizes)
r=sp.run(['magick','compare','-channel','RGB','-metric','AE',*paths,'null:'],capture_output=True,text=True)
print('differing pixels',r.stderr)
r.check_returncode()
