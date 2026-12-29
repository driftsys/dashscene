"""Offline only. No command execution or writes to previous launches."""
import ast, tempfile, re
from pathlib import Path
import tables as t, session
assert __debug__
old=t.O.parent/'probe-1522'
ref={k:ast.literal_eval(v) for k,v in re.findall(r'^(r\d-painter-\d+) (\{.*\})$',t.raw(old,'tables.txt'),re.M)}
assert len(ref)==12
for key,directory in map(str.split,t.raw(old,'accepted').splitlines()):
    if key not in ref: continue
    n=int(key.split('-')[-1])
    d=old/'logs'/directory
    assert session.landscape(session.inspect(d,'painter',n,False))
    assert t.cost(d,n,False)==ref[key]
    assert t.vote(t.raw(d,'sf'))==60/n
assert not session.landscape(t.raw(old/'logs/r1-painter-60-1','player.log'))
print('12 painter windows, all fields, votes and readbacks match. Portrait rejected.')
for d in sorted((old/'logs').glob('delay-*-?')):
    cameras=[float(l.split('[probe] render ')[1].split()[1]) for l in t.raw(d,'player.log').splitlines() if '[probe] render ' in l]
    assert len(cameras)=={'delay-1-0':20,'delay-60-0':9,'delay-60-1':9,'delay-60-2':11}[d.name]
print('All four archived camera counts match.')
with tempfile.TemporaryDirectory() as tmp:
    d=Path(tmp)
    (d/'votes').write_text(''.join(f'poll {i}\nlayerName = SurfaceView[{t.read.APP}](BLAST)#1\nframeRate = 60.00\n' for i in range(90)))
    lines=[]
    for f in range(89*60):
        now=f/60
        fired=0<f<=4800 and f%240==0
        lines.append(f'{now} [probe] update {f} {now} {fired} {fired} 1 True True {now-.005 if fired else 0}')
        lines.append(f'{now} [probe] render {f} {now+.003} True')
    lines.append('[probe] complete')
    (d/'player.log').write_text('\n'.join(lines))
    row=t.delay(d,1)
    assert row['ten']['count']==20 and abs(row['camera']['ms'][1]-3)<1e-8
    assert t.sustained([i/30 for i in range(10)]) is None
    for i in (480,482):
        bad=lines.copy()
        bad[i]=bad[i].replace('True True 1','False True 1') if i==480 else ''
        (d/'player.log').write_text('\n'.join(bad))
        try: t.delay(d,1)
        except AssertionError: pass
        else: raise AssertionError('invalid series accepted')
print('Synthetic 20 advances, ten-frame timing, 30 Hz, missing advance and missing Update controls passed.')
