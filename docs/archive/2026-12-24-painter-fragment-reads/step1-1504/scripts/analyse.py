"""Tables from session/<run>/sweep-A.log. usage: analyse.py rest|pulse <run-prefix>...
A reading is one entry of one launch: the mean of its `gpu mean` windows after the first.
Refused unless the arm, renderer, entry and 2340x1080 are in the line that follows
every window, the readbacks name them, and three windows are left after the first."""
import os, re, sys
STEP = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
ENTRIES = ['scene surfaces', 'scene typography', 'scene layout', 'diag S1', 'diag RR1', 'diag G1', 'diag A6']
GPU = re.compile(r'\[showcase\] gpu time — (.+?) at (\d+x\d+) over (\d+) frames — gpu mean ([\d.]+) .*unread (\d+)')
ARM = re.compile(r'\[showcase\] arm (\S+), renderer (\S+), (.+?) at (\d+x\d+), (.*)')
state = sys.argv[1]; rounds = sys.argv[2:]
arms = ['before', 'float', 'after-float', 'canvas', 'none'] if state == 'rest' else ['before', 'after-float', 'canvas']
KEY = {'before': 'DS_ARM_BEFORE', 'float': 'DS_ARM_FLOAT', 'after-float': 'DS_ARM_AFTER_FLOAT'}
V, refused = {}, []
for r in rounds:
    for arm in arms:
        path = f'{STEP}/session/{r}-{arm}/sweep-A.log'
        if not os.path.exists(path): refused.append((r, arm, 'no log')); continue
        text = open(path, errors='replace').read().replace('\r', '')
        renderer = arm if arm in ('canvas', 'none') else 'painter'; said = '-' if renderer == arm else arm
        pulse = 'off' if state == 'rest' else 'every 0.5 s'
        why = [w for w in (f'[showcase] renderer: {renderer}\n', f'[showcase] pulse: {pulse}\n') if w not in text]
        got, seen, last = {}, [], None
        events = [(m.start(), 'g', m) for m in GPU.finditer(text)] + [(m.start(), 'a', m) for m in ARM.finditer(text)]
        events.sort(key=lambda e: e[0])
        for i, (_, kind, m) in enumerate(events):
            if kind != 'g': continue
            nxt = events[i + 1][2] if i + 1 < len(events) and events[i + 1][1] == 'a' else None
            entry = m[1]
            if entry != last:
                if entry in seen: break          # the walk has wrapped to the first entry
                seen.append(entry); last = entry; got[entry] = []
            ok = (nxt is not None and nxt[1] == said and nxt[2] == renderer and nxt[3] == entry
                  and nxt[4] == m[2] == '2340x1080' and int(m[3]) > 0
                  and (arm not in KEY or all(KEY[arm] in w and 'DASHSCENE_PROCEDURAL' in w and w.count('DS_ARM_') == 1
                                             for w in re.findall(r'\[(Dashscene/[^\]]*)\]', nxt[5] ) or [''])))
            got[entry].append((float(m[4]), int(m[5]), int(m[3]), ok))
        for entry in ENTRIES:
            w = got.get(entry, [])[1:]
            if why or len(w) < 3 or not all(x[3] for x in w):
                refused.append((r, arm, entry, why, len(w), [x[3] for x in w])); continue
            V.setdefault((entry, arm), {})[r] = (sum(x[0] for x in w) / len(w), len(w), min(x[0] for x in w),
                                                 max(x[0] for x in w), sum(x[1] for x in w), sum(x[2] for x in w))
print('state', state, 'rounds', rounds, 'readings', sum(len(v) for v in V.values()), 'refused', len(refused))
for x in refused: print('REFUSED', x)
mean = lambda k: sum(x[0] for x in V[k].values()) / len(V[k])
spread = lambda k: max(x[0] for x in V[k].values()) - min(x[0] for x in V[k].values())
print('\n| entry | arm | ' + ' | '.join(rounds) + ' | mean | spread | windows | unread/read |'); print('|---|---|' + '---:|' * (len(rounds) + 4))
for e in ENTRIES:
    for a in arms:
        if (e, a) not in V: continue
        v = V[e, a]
        print(f'| {e} | {a} | ' + ' | '.join(f'{v[r][0]:.3f}' if r in v else '-' for r in rounds)
              + f' | {mean((e, a)):.3f} | {spread((e, a)):.3f} | {"/".join(str(x[1]) for x in v.values())} | {sum(x[4] for x in v.values())}/{sum(x[5] for x in v.values())} |')
def compare(a, b):
    print(f'\n{a} minus {b}; band = larger spread of the two')
    for e in ENTRIES:
        if (e, a) in V and (e, b) in V:
            d, band = mean((e, a)) - mean((e, b)), max(spread((e, a)), spread((e, b)))
            print(f'  {e:17} {d:+.3f}  band {band:.3f}  {"within the band" if abs(d) <= band else "HIGHER" if d > 0 else "lower"}')
compare('after-float', 'before')
if state == 'rest': compare('float', 'before'); compare('after-float', 'float')
compare('after-float', 'canvas'); compare('before', 'canvas')
