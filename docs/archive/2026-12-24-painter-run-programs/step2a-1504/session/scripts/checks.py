"""Checks over the logs that report.py does not make. usage: checks.py first | windows | discarded | rates | cores
first      longest interval of the first 240 frames after the load frame, every log that has the line
windows    every GPU window of the final rounds, with the ones no GPU time can have
discarded  the complete launches that were discarded, beside the final rounds of the same arm
rates      CPU per extra draw and per scene, and the split of the GPU gain since step 1
cores      the core of the sampled thread, final rounds, samples per core"""
import glob, os, re, sys
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import analyse as A
os.chdir(os.path.dirname(os.path.dirname(os.path.abspath(__file__))))
E = A.ENTRIES
def text(f): return open(f, errors='replace').read().replace('\r', '')
def logs(*pats): return [f for p in pats for f in sorted(glob.glob(p))]
def windows(f):
    # Same windows as analyse.read(): the first visit of an entry, the first window dropped.
    return {e: [(float(m[4]), m[0]) for m in A.GPU.finditer(p) if m[1] == e][1:] for e, p in A.first_visit(text(f)).items()}
def bad(f):
    out = []
    for e, w in windows(f).items():
        for g, l in w:
            top = float(re.search(r'max ([\d.]+) ms', l)[1])
            if not 0.1 < g < 100 or not 0.1 < top < 100: out.append((e, g, l))
    return out
def mean(v): return sum(v) / len(v)
mode = sys.argv[1]
if mode == 'first':
    fs = logs('first-*/logcat.log', 'shots/*/logcat.log', 'r[0-9]-*/sweep-A.log', 'interrupted/r*/sweep-A.log', 'interrupted/*/r*/sweep-A.log')
    rows = []
    for f in fs:
        t = text(f); got = {}
        for e, load, big, at in re.findall(r'\[session\] first window — (.+?): load frame ([\d.]+) ms, longest after it ([\d.]+) ms at (\d+)', t):
            got.setdefault(e, (float(load), float(big), int(at)))
        stamp = re.search(r'^\s*(\d{9,}\.\d+)', t, re.M)
        rows.append((float(stamp[1]) if stamp else 0, os.path.dirname(f), got))
    rows.sort()
    print('ms (frame index) after the load frame; launches in the order of the device clock')
    print(f'{"launch":38}' + ''.join(f'{e.split()[1]:>13}' for e in E))
    for _, d, got in rows:
        print(f'{d:38}' + ''.join(f'{got[e][1]:7.1f} ({got[e][2]:3})' if e in got else f'{"-":>13}' for e in E))
if mode == 'windows':
    n = 0; b = 0; lo, hi, top, unread = 1e99, 0, 0, 0
    for f in logs('r[0-9]-*/sweep-A.log', 'interrupted/r*/sweep-A.log', 'interrupted/*/r*/sweep-A.log'):
        w = [g for v in windows(f).values() for g, _ in v]; x = bad(f)
        if f[0] == 'r':
            n += len(w); b += len(x)
            lo, hi = min(lo, *w), max(hi, *w)
            for v in windows(f).values():
                for _, l in v: top = max(top, float(re.search(r'max ([\d.]+) ms', l)[1])); unread = max(unread, int(re.search(r'unread (\d+)', l)[1]))
        print(f'{f}: {len(w)} windows used, {len(x)} with a mean or a maximum outside 0.1 to 100 ms')
        for e, g, l in x: print('   ', e, g, '|', l)
    print(f'final rounds: {n} windows, {b} outside; smallest {lo}, largest {hi} ms; largest single frame {top} ms; most unread frames in a window {unread}')
if mode == 'discarded':
    for d in ('r1-clip-oneloop', 'r2-clip-noneloop', 'r1-rest-bound0', 'r1-every-bound0', 'second/r1-clip-product'):
        arm = d.split('/')[-1][3:]; old = A.read('interrupted/' + d); fin = [A.read(x) for x in sorted(glob.glob(f'r[0-9]-{arm}'))]
        f = lambda v, n: '-' if v is None else f'{v:.{n}f}'
        for e in E:
            print(f'{d:24}{e:17} gpu {f(old[e]["gpu"], 3)}  final {" / ".join(f(r[e]["gpu"], 3) for r in fin)}   cpu {f(old[e]["cpu"], 2)}  final {" / ".join(f(r[e]["cpu"], 2) for r in fin)}  {old[e]["why"] or ""}{old[e].get("cpu_refused", "")}')
if mode == 'rates':
    get = lambda arm, e, k: [r[e][k] for r in (A.read(d) for d in sorted(glob.glob(f'r[0-9]-{arm}'))) if r[e][k] is not None]
    for s in ('rest', 'every'):
        for e, n in (('scene surfaces', 14), ('scene typography', 1), ('scene layout', 2), ('diag K400', 399)):
            for arm in ('unbounded', 'product'):
                if arm == 'product' and (s == 'rest' or e == 'diag K400'): continue
                a, b = get(f'{s}-{arm}', e, 'cpu'), get(f'{s}-bound0', e, 'cpu')
                if not a or not b: print(s, e, arm, 'no CPU value'); continue
                q = (mean(a) - mean(b)) * 1000 / n
                print(f'{s} {e} {arm} minus bound0: {a} - {b} = {mean(a)-mean(b):+.3f} ms for {n} draws; {q:.2f} us a draw, extreme pairs '
                      f'{(min(a)-max(b))*1000/n:.2f} to {(max(a)-min(b))*1000/n:.2f}; 64/128/256 draws ' + ' / '.join(f'{x*q/1000:.2f}' for x in (64, 128, 256)) + ' ms')
    print('\npainter CPU at rest with 12 runs, typography')
    for arm in ('painter-rest', 'clip-product', 'rest-unbounded', 'canvas-rest'): print(' ', arm, get(arm, 'scene typography', 'cpu'))
    step1 = {}
    for l in open('../../../2026-12-24-painter-fragment-reads/step1-1504/confirm/RESULTS.md'):
        m = re.match(r'\| `(\w+)` \| painter \| ([\d.]+) \| ([\d.]+) \| ([\d.]+) ', l)
        if m: step1.setdefault('scene ' + m[1], float(m[4]))
    print('\nGPU at rest: step 1, bound 0, product (painter-rest); gain without the new cut, gain of the runs')
    for e in E[:3]:
        z, p, s1 = mean(get('rest-bound0', e, 'gpu')), mean(get('painter-rest', e, 'gpu')), step1[e]
        print(f'  {e} {s1:.3f} {z:.3f} {p:.3f}  {s1-z:.3f} + {z-p:.3f} = {s1-p:.3f}; {100*(s1-z)/(s1-p):.0f} % without the new cut')
    print('\nms per megapixel above the floor, area 1.2312 Mpx a layer')
    for e, n in (('diag S1', 1), ('diag RR1', 1), ('diag A6', 6)):
        print(' ', e, *(f'{a} {(mean(get(a + "-rest", e, "gpu")) - mean(get("none-rest", e, "gpu")))/n/1.2312:.3f}' for a in ('painter', 'canvas')))
    print('\nCPU and cut time, K400 without a bound and with bound 0')
    for a in ('every-unbounded', 'every-bound0', 'every-product'): print(' ', a, 'routing', get(a, E[7], 'routing'), 'with materials', get(a, E[7], 'cut'))
if mode == 'cores':
    print(f'{"launch":22}' + ''.join(f'{e.split()[1]:>12}' for e in E))
    for d in sorted(glob.glob('r[0-9]-*')):
        r = A.read(d); print(f'{d:22}' + ''.join(f'{r[e]["cores"]:>12}' for e in E))
