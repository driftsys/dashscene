"""The first window (240 frames) of each entry of every launch. usage: first.py > ../first.txt
For first-*: also what the compositor counted from before the entry's load to the end of its first window:
presented and dropped frames of the player's layer, and the intervals between two presents that were longer
than one refresh (the presentToPresent histogram above 17 ms). The window of the first entry starts before
the launch, so it holds the start of the player too."""
import glob, os, re, sys
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import parse
os.chdir(os.path.dirname(os.path.dirname(os.path.abspath(__file__))))
def layer(path):
    t = open(path, errors='replace').read().replace('\r', '')
    b = [x for x in re.split(r'\n\s*\n', t) if re.search(r'^layerName = .*com\.driftsys\.dashscene\.showcase', x, re.M)]
    b = [x for x in b if '(BLAST)' in x] or b
    if not b: return 'no layer'
    b = b[0]; g = lambda k: re.search(rf'^{k} = (\d+)', b, re.M)
    h = re.search(r'present2present histogram is as below:\n(.*)', b) or re.search(r'presentToPresent histogram is as below:\n(.*)', b)
    late = ' '.join(x for x in h[1].split() if int(x.split('ms=')[0]) > 17 and not x.endswith('=0')) if h else 'no histogram'
    return f'presented {g("totalFrames")[1]}, dropped {g("droppedFrames")[1]}, longer than one refresh: {late or "none"}'
fs = sorted(glob.glob('first-*/logcat.log') + glob.glob('shots/*/logcat.log') + glob.glob('raw/r*/sweep-A.log'),
            key=lambda f: float(re.search(r'^\s*(\d{9,}\.\d+)', open(f, errors='replace').read(), re.M)[1]))
rows = []
for f in fs:
    t = open(f, errors='replace').read().replace('\r', ''); d = os.path.dirname(f); got = {}
    for e, load, big, at, late in re.findall(r'\[session\] first window — (.+?): load frame ([\d.]+) ms, longest after it ([\d.]+) ms at (\d+), above 20 ms:([^;]*);', t):
        got.setdefault(e.split()[-1], (float(load), float(big), int(at), late))
    rows.append((d, got))
E = 'surfaces typography layout S1 RR1 G1 A6 K400 rows33 thin thick stroke'.split()
for i, name in ((1, 'longest interval after the load frame, ms (its index)'), (0, 'load frame, ms')):
    print(f'\n## {name}; launches in the order they ran\n{"launch":28}' + ''.join(f'{e:>13}' for e in E))
    for d, got in rows:
        print(f'{d:28}' + ''.join(f'{(f"{got[e][i]:.1f}" + (f" ({got[e][2]})" if i else "")) if e in got else "-":>13}' for e in E))
print('\n## first-*: intervals above 20 ms (index:ms, 0 is the load frame), and the compositor')
for d, got in rows:
    if d.startswith('first-'):
        print(d)
        for e in E: print(f'  {e:11} {got[e][3] if e in got else "-"} | {layer(f"{d}/{e}-sf-timestats.txt")}')
