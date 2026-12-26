"""usage: rounds.py <plan>; runs its launches in order, and a refused launch again, at most three times.
Round n of an arm is raw/r<n>-<arm>. In even rounds the arms and the entries are in reverse order.
Between launches it waits while the thermal status is above 0 or the battery is 6 C above --cool's base."""
import subprocess as sp, sys, os, time
D = os.path.dirname(os.path.abspath(__file__)); ADB = '<android-sdk>/platform-tools/adb'
OUT = os.path.dirname(D)
SC, DOCS, ST = 'surfaces,typography,layout', 'G1,A6', 'thin,thick'
P, C = '-renderer painter', '-renderer canvas'
ARMS = {
 'painter-rest': (f'{P} -pulse 0', SC), 'canvas-rest': (f'{C} -pulse 0', SC), 'none-rest': ('-renderer none -pulse 0', SC),
 'painter-docs': (f'{P} -pulse 0', DOCS), 'canvas-docs': (f'{C} -pulse 0', DOCS),
 'painter-pulse': (f'{P} -pulse 0.5', SC), 'canvas-pulse': (f'{C} -pulse 0.5', SC),
 'strokes-hollow': (f'{P} -pulse 0', ST), 'strokes-full': (f'{P} -pulse 0 -gate-cut FullQuadStrokes', ST),
 'rows-product': (f'{P} -pulse 0', 'rows33'), 'rows-general': (f'{P} -pulse 0 -gate-cut General', 'rows33'),
 'every': (f'{P} -pulse 0 -draw-every-frame', SC + ',rows33,K400')}
FULL = list(ARMS)
PLAN = {'1': FULL, '2': FULL, '3': FULL[:2], '4': FULL[:2], '5': FULL[:2], '6': FULL[:3]}
PLAN['2'] = [a for a in FULL if a != 'none-rest']
def dev(c): return sp.run([ADB, '-s', '<device-serial>', 'shell', c], capture_output=True, text=True).stdout.strip()
def cool():
    waited = 0
    while True:
        try: t, s = int(dev('dumpsys battery | grep temperature').split()[-1]) / 10, int(dev("dumpsys thermalservice | grep -m1 'Thermal Status'").split()[-1])
        except (ValueError, IndexError): sys.exit('no device')
        if s == 0 and t <= BASE + 6: break
        if not waited: open(OUT + '/session.log', 'a').write(time.strftime('%H:%M:%S ') + f'PAUSE to cool: battery {t} C, thermal {s}\n')
        waited += 30; time.sleep(30)
    if waited: open(OUT + '/session.log', 'a').write(time.strftime('%H:%M:%S ') + f'pause ended after {waited} s: battery {t} C, thermal {s}\n')
BASE = float(sys.argv[2])
for n in sys.argv[1].split(','):
    back = int(n) % 2 == 0
    for a in PLAN[n][::-1] if back else PLAN[n]:
        args, entries = ARMS[a]; e = entries.split(',')
        if os.path.exists(f'{OUT}/raw/r{n}-{a}'): continue
        for t in range(3):
            cool(); s = sp.run([sys.executable, D + '/session.py', 'cost', f'r{n}-{a}', f'{args} -entries {",".join(e[::-1] if back else e)}']).returncode
            if s == 0: break
            if s != 3: sys.exit(f'round {n} {a}: exit {s}')
        else: sys.exit(f'round {n} {a}: refused three times')
print('rounds complete', flush=True)
