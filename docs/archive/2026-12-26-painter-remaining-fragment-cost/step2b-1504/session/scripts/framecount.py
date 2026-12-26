"""Which count of frames is right for CPU per frame?
For each entry: the compositor's composed and missed frames, the refreshes in its interval, and the frames the player
itself drew in the same interval, from the time stamps of its own 240-frame window lines.
usage: framecount.py <launch directory>..."""
import glob, re, sys
print('launch / entry            composed missed   sum  refreshes  player frames  CPU ms per frame over: composed  sum  player')
for d in sys.argv[1:]:
    try: log = open(d + '/sweep-A.log', errors='replace').read()
    except FileNotFoundError: continue
    w = {}
    for t, e in re.findall(r'(\d+\.\d+) +\d+ +\d+ I Unity +: \[showcase\] gpu time — \w+ (\S+)', log): w.setdefault(e, []).append(float(t))
    rows = [l.split('|') for l in open(d + '/unity-cpu.md') if l.startswith('| A')] if glob.glob(d + '/unity-cpu.md') else []
    for i, (e, t) in enumerate(w.items(), 1):
        f = f'{d}/A-entry-{i}-sf-timestats.txt'
        if not glob.glob(f): continue
        s = open(f).read(); g = lambda k: int(re.search(k + r' = (\d+)', s)[1])
        c, m, on = g('totalFrames'), g('missedFrames'), g('displayOnTime') / 1000
        fps = 240 * (len(t) - 1) / (t[-1] - t[0]); mine = fps * on
        cpu = ''
        if i <= len(rows):
            r = [x.strip() for x in rows[i - 1]]
            try: ms = float(r[8]) * int(r[5]); cpu = f'{ms/c:7.3f} {ms/(c+m):7.3f} {ms/mine:7.3f}'
            except ValueError: cpu = 'none'
        print(f'{d.split("/")[-1]:20}{e:11}{c:6}{m:6}{c+m:7}{on*60:9.0f}{mine:11.0f}      {cpu}')
