"""Every reading of the session. usage: analyse.py <cost directory>...
Per directory and entry: GPU frame time (mean of the `gpu mean` windows after the first), the
process CPU per presented frame and the dropped frames (unity-cpu.md), the runs, and, where the
player drew on every frame, the draw time, the cut time and the cores the main thread ran on.
A reading is refused, and listed, unless every window is at 2340x1080 and at least three are
left after the first. With `--json <file>` the values are written there too."""
import json, os, re, sys
ENTRIES = ['scene surfaces', 'scene typography', 'scene layout',
           'diag S1', 'diag RR1', 'diag G1', 'diag A6', 'diag K400']
GPU = re.compile(r'\[showcase\] gpu time — (.+?) at (\d+x\d+) over (\d+) frames — gpu mean ([\d.]+) .*unread (\d+)')
def first_visit(t):
    """The text of each entry's first visit: from its `entry` line to the next one."""
    parts = re.split(r'(?=\[session\] entry )', t); got = {}
    for p in parts[1:]:
        e = re.match(r'\[session\] entry (.+?): ', p)[1]
        if e in got: break
        got[e] = p
    return got
def mean(x): return sum(x) / len(x) if x else None
def read(d):
    t = open(d + '/sweep-A.log', errors='replace').read().replace('\r', '')
    cpu = {}
    for l in open(d + '/unity-cpu.md'):
        c = [x.strip() for x in l.split('|')]
        if len(c) > 9 and c[1] == 'A': cpu[ENTRIES[int(c[2]) - 1]] = (c[5], c[6], c[7], c[8])
    out = {}
    for e, p in first_visit(t).items():
        r = {'why': []}
        w = [(m[2], float(m[4]), int(m[5])) for m in GPU.finditer(p) if m[1] == e][1:]
        r['windows'] = len(w)
        if len(w) < 3: r['why'].append(f'{len(w)} windows')
        if any(x[0] != '2340x1080' for x in w): r['why'].append('extent')
        r['gpu'] = mean([x[1] for x in w])
        r['gpu_windows'] = [x[1] for x in w]
        f, dr, pc, ms = cpu.get(e, ('', '', '', ''))
        r['frames'], r['dropped'] = f, dr
        try: r['cpu'] = float(ms)
        except ValueError: r['cpu'] = None; r['why'].append(f'cpu "{ms}"')
        # The compositor's count for the layer is sometimes short of its count of composed
        # frames, while the player's own windows show 60 frames a second. The CPU per presented
        # frame is then too high by that ratio, so that CPU reading is refused, and listed.
        total = int(re.search(r'totalFrames = (\d+)', open(f'{d}/A-entry-{ENTRIES.index(e) + 1}-sf-timestats.txt').read())[1])
        if f.isdigit() and int(f) < 0.98 * total:
            r['cpu_refused'] = f'cpu {ms}: the layer has {f} presented frames of {total} composed'
            r['cpu'] = None
        runs = re.findall(r'\[session\] runs (\S+?(?: rest)?) — .+?: (.+?); most runs', p)
        r['runs'] = runs[-1][1] if runs else ''
        r['run_variants'] = sorted({re.match(r'runs (\d+)', x[1])[1] for x in runs})
        c = [(int(a), float(b), float(m), float(k)) for a, b, m, k in re.findall(
            r'\[session\] cut cost — .+?: (\d+) draws, routing mean ([\d.]+) max ([\d.]+) us, routing and materials mean ([\d.]+) us', p)]
        c = [x for x in c if x[0] >= 240][1:]        # whole windows, the first dropped
        r['cut_windows'] = len(c)
        r['routing'], r['cut'] = mean([x[1] for x in c]), mean([x[3] for x in c])
        dw = [float(x) for x in re.findall(r'\[showcase\] frame cost — .*?draw mean ([\d.]+)', p)][1:]
        r['draw'] = mean(dw)
        th = re.findall(r'\[showcase\] thread cost — (.+)', p)
        r['thread'] = th[-1] if th else ''
        fw = re.search(r'\[session\] first window — .+?: (.+)', p)
        r['first'] = fw[1] if fw else ''
        cores = re.findall(r'dashscene-cpu.*?: (\d+ \(.*\) .*)', p)
        n = {}
        for x in cores:
            k = x.rsplit(')', 1)[1].split()
            if len(k) > 36: n[k[36]] = n.get(k[36], 0) + 1
        r['cores'] = ' '.join(f'{k}:{v}' for k, v in sorted(n.items()))
        out[e] = r
    return out
if __name__ == '__main__':
    a = sys.argv[1:]; js = None
    if a[0] == '--json': js, a = a[1], a[2:]
    al = {}; bad = 0
    for d in a:
        al[os.path.basename(d.rstrip('/'))] = got = read(d)
        print('##', d)
        for e in ENTRIES:
            r = got.get(e)
            if not r: print(f'  {e}: REFUSED, not in the log'); bad = 1; continue
            f = lambda v, n=3: '-' if v is None else f'{v:.{n}f}'
            print(f"  {e:17} gpu {f(r['gpu'])} ({r['windows']} w)  cpu {f(r['cpu'], 2)}  frames {r['frames']} dropped {r['dropped']}"
                  f"  draw {f(r['draw'])}  routing {f(r['routing'])} us  cut {f(r['cut'])} us  main-thread cores {r['cores']}"
                  + (f"  REFUSED {r['why']}" if r['why'] else '') + (f"  CPU REFUSED {r['cpu_refused']}" if 'cpu_refused' in r else ''))
            bad |= bool(r['why'])
    if js: json.dump(al, open(js, 'w'), indent=1)
    sys.exit(bad)
