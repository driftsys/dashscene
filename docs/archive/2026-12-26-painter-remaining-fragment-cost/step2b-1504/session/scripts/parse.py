"""Reads one launch of the session. Used by session.py (to refuse a launch), analyse.py and report.py.

A GPU reading of an entry is the mean of its `gpu mean` windows (240 frames each) after the first one is
dropped. A window is refused when its mean or its largest frame is outside 0.1 to 100 ms. Each window
line must be followed by the player's own `[session] window` line that names the entry, the extent, the
renderer, the arguments, the cut, and the keywords read from the drawn materials. At least four counted
windows are required. A CPU reading is the process CPU of unity-cpu.md over the compositor's composed plus missed frames."""
import os, re
GPU = re.compile(r'\[showcase\] gpu time — (.+?) at (\d+x\d+) over (\d+) frames — gpu mean ([\d.eE+-]+) .*? max ([\d.eE+-]+) ms, unread (\d+)')
STATE = re.compile(r'renderer (\w+), draw every frame (yes|no), pulse ([\d.eE+-]+); (?:no painter|cut (\w+), draws (\d+), materials (\d+), edge ([\d.eE+-]+): (.*))$')
GROUP = re.compile(r'(\w+)/(\w+)\[([\w+]*)\] runs (\d+) instances (\d+) vertices (\d+)')
PROGRAM = {'General': None, 'Solid': 'DS_ONLY_SOLID', 'Square': 'DS_ONLY_SQUARE', 'Linear': 'DS_ONLY_LINEAR',
           'Radial': 'DS_ONLY_RADIAL', 'Angular': 'DS_ONLY_ANGULAR', 'Diamond': 'DS_ONLY_DIAMOND', 'Stroke': 'DS_ONLY_STROKE', 'Text': None}
CLIP = {'None': None, 'OneBox': 'DS_ONE_CLIP_BOX', 'Loop': 'DS_HAS_CLIPS'}
mean = lambda v: sum(v) / len(v) if v else None

def wants(args):
    w = args.split()
    after = lambda f, d: w[w.index(f) + 1] if f in w else d
    return {'renderer': after('-renderer', None), 'pulse': float(after('-pulse', 2.5)), 'cut': after('-gate-cut', 'None'),
            'every': 'yes' if '-draw-every-frame' in w else 'no', 'entries': after('-entries', '').split(',')}

def groups(text):
    """{(program, clip): (runs, instances, vertices, keywords)}, and why the keywords or the vertices are wrong."""
    out, why = {}, []
    if GROUP.sub('', text).strip(', '): why.append('unread text in the runs: ' + GROUP.sub('', text).strip(', ')[:80])
    for p, c, k, r, i, v in GROUP.findall(text):
        k = set(filter(None, k.split('+')))
        if (p, c) in out: why.append(f'{p}/{c} drawn with two sets of keywords')
        out[p, c] = (int(r), int(i), int(v), '+'.join(sorted(k)))
        if {x for x in k if x.startswith('DS_ONLY_')} != ({PROGRAM[p]} - {None}): why.append(f'{p}/{c} keywords {k}')
        if k & {'DS_ONE_CLIP_BOX', 'DS_HAS_CLIPS'} != ({CLIP[c]} - {None}): why.append(f'{p}/{c} keywords {k}')
        if int(v) != int(i) * (24 if p == 'Stroke' else 6): why.append(f'{p}/{c}: {v} vertices for {i} instances')
    return out, why

def state_ok(m, want):
    """Why the player's readback `m` (a STATE match) is not what was asked, or None."""
    if not m: return 'a line without the readback'
    if m[1] != want['renderer'] or m[2] != want['every'] or abs(float(m[3]) - want['pulse']) > 1e-6: return 'arguments ' + m[0][:80]
    if want['renderer'] != 'painter': return 'a painter in the readback' if m[4] else None
    if m[4] != want['cut']: return f'cut {m[4]}'
    got, bad = groups(m[8])
    if sum(x[0] for x in got.values()) != int(m[5]): return f'the runs do not add up to {m[5]} draws'
    return bad[0] if bad else None

def visits(t):
    """[(label, text)] for each entry shown, in order."""
    return [(re.match(r'\[session\] entry (.+?): ', p)[1], p) for p in re.split(r'(?=\[session\] entry )', t)[1:]]

def read(d, args):
    """{entry's last word: reading}, and the reasons that refuse the launch."""
    want, why = wants(args), []
    t = open(d + '/sweep-A.log', errors='replace').read().replace('\r', '')
    if set(re.findall(r'\[showcase\] renderer: (\S+)', t)) != {want['renderer']}: why.append('renderer readback')
    if set(re.findall(r'\[showcase\] graphics: (\w+)', t)) != {'Vulkan'}: why.append('graphics is not Vulkan')
    if re.search(r' E Unity +: \[dashscene\].*', t): why.append('the player reported ' + re.search(r'\[dashscene\].*', t)[0][:160])
    seen = visits(t); n = len(want['entries'])
    if [e.split()[-1] for e, _ in seen[:n]] != want['entries'] or len(seen) not in (n, n + 1): why.append(f'entries {[e for e, _ in seen]}')
    cpu = {}
    for l in open(d + '/unity-cpu.md'):
        c = [x.strip() for x in l.split('|')]
        if len(c) > 9 and c[1] == 'A': cpu[int(c[2])] = (c[5], c[6], c[8])
    out = {}
    for at, (label, p) in enumerate(seen[:n], 1):
        r = {'why': [], 'label': label}; e = label.split()[-1]; out[e] = r
        lines = p.split('\n'); w, refused = [], []
        for i, l in enumerate(lines):
            g = GPU.search(l)
            if not g: continue
            s = next((x for x in lines[i + 1:i + 60] if '[session] window — ' in x), '')
            if g[1] != label or g[2] != '2340x1080' or int(g[3]) + int(g[6]) != 240 or f'[session] window — {label} at 2340x1080: ' not in s:
                r['why'].append('window readback: ' + l[-160:]); continue
            m = STATE.search(s); bad = state_ok(m, want)
            if bad: r['why'].append('window readback: ' + bad); continue
            w.append((float(g[4]), float(g[5]), int(g[6]), m))
        counted = []
        for x in w[1:]: (counted if 0.1 <= x[0] <= 100 and 0.1 <= x[1] <= 100 else refused).append(x)
        r['windows'], r['refused_windows'] = [x[0] for x in counted], [(x[0], x[1]) for x in refused]
        r['unread'] = sum(x[2] for x in counted); r['max'] = max([x[1] for x in counted], default=None)
        if len(counted) < 4: r['why'].append(f'{len(counted)} counted windows')
        r['gpu'] = mean(r['windows'])
        r['draws'] = sorted({int(x[3][5]) for x in w if x[3][5]}); r['runs'] = sorted({x[3][8] for x in w if x[3][8]}); r['edge'] = sorted({x[3][7] for x in w if x[3][7]})
        f, dropped, ms = cpu.get(at, ('', '', '')); r['frames'], r['dropped'] = f, dropped
        try: r['cpu'] = float(ms)
        except ValueError: r['cpu'] = None; r['why'].append(f'cpu "{ms}"')
        # Each frame that the compositor misses takes a batch of about 66 frames out of its count for the layer
        # (shortage.py), and one frame out of its count for the display. Composed plus missed is the player's own
        # count of frames, or at most 11 of about 1510 below it (framecount.txt), so the CPU per frame is taken over that sum, for every
        # launch. `cpu_composed` is the value over the composed frames only. `cpu_layer` is the value over the layer's count, as unity-cpu.md prints it, where
        # that count is at least 98 % of the display's: the rule of step 2a.
        ts = open(f'{d}/A-entry-{at}-sf-timestats.txt').read()
        total, r['missed'] = (int(re.search(k + r' = (\d+)', ts)[1]) for k in ('totalFrames', 'missedFrames'))
        r['composed'], r['cpu_layer'] = total, None
        if r['cpu'] is not None and f.isdigit():
            if int(f) >= 0.98 * total: r['cpu_layer'] = r['cpu']
            ms = r['cpu'] * int(f); r['cpu_composed'], r['cpu'] = ms / total, ms / (total + r['missed'])
        if not 1450 <= total + r['missed'] <= 1560: r['why'].append(f'{total} + {r["missed"]} frames in 25 s')
        # The compositor is sometimes in a state in which it misses nearly every second frame. No CPU reading is taken
        # there. The launches that draw every frame are read for the time of the cut only, so they stay.
        r['bad_state'] = r['missed'] > 0.05 * total
        if r['bad_state'] and '-draw-every-frame' not in args: r['why'].append(f'the compositor missed {r["missed"]} frames in 25 s')
        c = [tuple(map(float, x)) for x in re.findall(r'\[session\] cut cost — .+?: (\d+) cuts, routing mean ([\d.]+) max ([\d.]+) us, with materials mean ([\d.]+) max ([\d.]+) us', p)]
        r['cuts'] = c[1:]                                  # one line for each 240 drawn frames, the first dropped
        if '-draw-every-frame' in args and len(c) < 5: r['why'].append(f'{len(c)} cut windows')
        dw = [float(x) for x in re.findall(r'\[showcase\] frame cost — .*?draw mean ([\d.]+)', p)][1:]; r['draw'] = mean(dw)
        fw = re.search(r'\[session\] first window — .+?: (load frame [^;]+)', p); r['first'] = fw[1] if fw else None
        n_cores = {}
        for x in re.findall(r'dashscene-cpu.*?: (\d+ \(.*\) .*)', p):
            k = x.rsplit(')', 1)[1].split()
            if len(k) > 36: n_cores[k[36]] = n_cores.get(k[36], 0) + 1
        r['cores'] = ' '.join(f'{k}:{v}' for k, v in sorted(n_cores.items()))
    return out, why

def touched(t):
    """A person's gesture, or another app started, during the launch."""
    for l in t.split('\n'):
        if 'swipe-up (server) is stealing touch' in l or ('ActivityTaskManager: START ' in l and 'com.driftsys.dashscene.showcase' not in l and 'android.intent.category.HOME' not in l):
            return 'the phone was touched: ' + l.strip()[:160]
