"""Offline harness controls. No device or APK required."""
from pathlib import Path
from tempfile import TemporaryDirectory
import tables,session
with TemporaryDirectory() as tmp:
    d=Path(tmp)
    def sample(k,t,cpu):
        line='123 (name with ) spaces) S '+'0 '*10+str(cpu)+' 0 '+'0 '*10
        (d/k).write_text(f'{t}\n{line}\n{line}\n')
    sample('start',100,20); sample('end',125,270)
    (d/'hz').write_text('100')
    (d/'sf').write_text('totalFrames = 1500\nmissedFrames = 7\nlayerName = SurfaceView[com.driftsys.dashscene.showcase](BLAST)#1\ntotalFrames = 25\naverageFPS = 1\n')
    (d/'player.log').write_text('100.1 [probe] totals 3 2 2 4 2 180 60\n124.1 [probe] totals 27 26 26 52 26 1620 60\n')
    row=tables.cost(d)
    assert (row['cpu'],row['gpu'],row['render'],row['present'],row['display'],row['updates'])==(100,2,1,1,60,60)
    (d/'latency').write_text('clock 100 50 100\n0 50012000000 0\n')
    pair='100 [probe] advance 25 3 True 2.4\n100.001 [probe] render 25 3.001 True\n'
    (d/'player.log').write_text(pair*20)
    a=tables.delay(d)
    assert len(a)==20 and abs(a[0][1]-1)<.00001 and abs(a[0][2]-12)<.00001
    (d/'player.log').write_text(pair*19)
    try: tables.delay(d)
    except AssertionError: pass
    else: raise AssertionError('short capture accepted')
    prefix=' 100.1 22 33 I Unity   : [showcase] '
    t=''.join(prefix+x+'\n' for x in ('renderer: painter','graphics: Vulkan, Adreno','drew scene surfaces: test','pulse: off','interval: 60'))
    (d/'player.log').write_text(t)
    session.inspect(d,'painter',60,0)
    for bad in [t.replace('60','1'),t+'100.2 22 33 W Unity   : shader warning\n']:
        (d/'player.log').write_text(bad)
        try: session.inspect(d,'painter',60,0)
        except RuntimeError: pass
        else: raise AssertionError('bad readback or shader accepted')
print('Synthetic counter, delay, short capture, readback and shader controls passed')
