"""GPU cost per entry. usage: analyse.py <label>=<sweep log>...
A reading, as in the session: the mean of an entry's `gpu mean` windows after the first.
Refused unless the renderer read back is the label's first word (painter, canvas, none),
the pulse is off, every window is at 2340x1080 and at least three are left."""
import gzip, re, sys
ENTRIES = ['scene surfaces', 'scene typography', 'scene layout', 'diag S1', 'diag RR1', 'diag G1', 'diag A6']
GPU = re.compile(r'\[showcase\] gpu time — (.+?) at (\d+x\d+) over (\d+) frames — gpu mean ([\d.]+) .*unread (\d+)')
print('label'.ljust(22) + ''.join(e.split()[1].rjust(12) for e in ENTRIES) + '   windows')
bad = 0
for a in sys.argv[1:]:
    label, path = a.split('=', 1)
    t = (gzip.open if path.endswith('.gz') else open)(path, 'rt', errors='replace').read().replace('\r', '')
    why = []
    if set(re.findall(r'\[showcase\] renderer: (\S+)', t)) != {label.split('-')[0]}: why.append('renderer')
    if set(re.findall(r'\[showcase\] pulse: (.+)', t)) != {'off'}: why.append('pulse')
    got, last = {}, None
    for m in GPU.finditer(t):
        if m[1] != last:
            if m[1] in got: break          # the walk has wrapped to the first entry
            got[m[1]] = []; last = m[1]
        got[m[1]].append((m[2], float(m[4])))
    row, count = '', []
    for e in ENTRIES:
        w = got.get(e, [])[1:]; count.append(len(w))
        if len(w) < 3 or any(x[0] != '2340x1080' for x in w): why.append(e); row += 'refused'.rjust(12)
        else: row += f'{sum(x[1] for x in w) / len(w):12.3f}'
    print(label.ljust(22) + row + '   ' + '/'.join(map(str, count)) + (f'  REFUSED {why}' if why else ''))
    bad |= bool(why)
sys.exit(int(bad))
