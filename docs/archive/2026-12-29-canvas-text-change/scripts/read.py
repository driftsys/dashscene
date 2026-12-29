"""Reads one launch directory. Shared by session.py (refusals, RULES.md section 4) and report.py (tables)."""
import glob, importlib.util, math, os, re, sys, tempfile
W = '<worktrees>/v021-canvas-text-change'
sys.dont_write_bytecode = True
_s = importlib.util.spec_from_file_location('frame_table', os.path.dirname(os.path.abspath(__file__)) + '/frame-table.py')
ft = importlib.util.module_from_spec(_s); _s.loader.exec_module(ft)
APP = 'com.driftsys.dashscene.showcase'
SC = ['surfaces', 'typography', 'layout']
GPU = re.compile(r'^ *([\d.]+) +(\d+) +\d+ I Unity +: \[showcase\] gpu time — (scene|document) (.+?) at (\d+x\d+) over (\d+) frames — gpu mean (\S+) p50 (\S+) p95 (\S+) max (\S+) ms, unread (\d+)', re.M)
mean = lambda v: sum(v) / len(v)
def text(p): return open(p, encoding='utf-8', errors='replace').read().replace('\r', '')
def hist(line): return {int(a): int(b) for a, b in re.findall(r'(\d+)ms=(\d+)', line)}
def over(h): return sum(v for k, v in h.items() if k >= 17), sum(h.values())
def without_record(d):
    """The reading of a dump that has no record of the player's layer: the display's part only (RULES.md, second addition)."""
    return dict(layer=0, fps=math.nan, dropped=0, hist={}, **d)
def with_layer(paths):
    """The tool gives no CPU row for a dump without the player's layer. It gets a copy that has an empty record of that layer; the
    CPU seconds and the window come from the sampler and the markers, and not from that record."""
    out = []; tmp = None
    for p in paths:
        if any(l.startswith('layerName = ') and APP in l and '(BLAST)' in l for l in text(p).split('\n')): out.append(p); continue
        tmp = tmp or tempfile.mkdtemp(prefix='layer-', dir=os.path.dirname(os.path.dirname(os.path.abspath(__file__))) + '/tmp'); q = tmp + '/' + os.path.basename(p)
        open(q, 'w').write(text(p) + f'\nlayerName = SurfaceView[{APP}/com.unity3d.player.UnityPlayerActivity](BLAST)#0\ntotalFrames = 0\ndroppedFrames = 0\n'); out.append(q)
    return out
def dump(path):
    """The compositor's dump: the player's layer and the display. A bucket has the name of its lower bound."""
    t = text(path); g = lambda k, s: float(re.search(rf'^ *{k} = ([\d.]+)', s, re.M)[1])
    b = [x for x in re.split(r'(?=^layerName = )', t, flags=re.M) if x.startswith('layerName = ') and APP in x.split('\n')[0] and '(BLAST)' in x.split('\n')[0]]
    assert len(b) <= 1, f'{path}: {len(b)} layers'
    head = t[:t.index('layerName = ')] if 'layerName = ' in t else t
    shown = dict(display=hist(re.search(r'presentToPresent histogram is as below:\n(.*)', head)[1]),
                composed=int(g('totalFrames', head)), missed=int(g('missedFrames', head)), on=g('displayOnTime', head) / 1000,
                window=g('statsEnd', head) - g('statsStart', head))
    if not b: return without_record(shown)
    b = b[0]
    return dict(layer=int(g('totalFrames', b)), fps=g('averageFPS', b), dropped=int(g('droppedFrames', b)),
                hist=hist(re.search(r'present2present histogram is as below:\n(.*)', b)[1]), **shown)
def panel(d):
    """D1's panel-rate test ("Met when" of the budget record) on one dump, by the player's layer."""
    a, n = over(d['hist']); x, y = over(d['display'])
    return dict(a=a, n=n, share=100 * a / n if n else math.nan, dshare=100 * x / y, ok=n > 0 and d['fps'] >= 59 and d['dropped'] == 0 and a / n <= .01)
def touched(t):
    for l in t.split('\n'):
        if 'swipe-up (server) is stealing touch' in l or ('ActivityTaskManager: START ' in l and APP not in l and 'android.intent.category.HOME' not in l):
            return 'the phone was touched: ' + l.strip()[:160]
SHADER = re.compile(r'(shader|pipeline|variant).*(error|fail|not supported|missing|invalid)|(error|fail\w*).*(shader|pipeline|variant)|InternalError|VK_ERROR|Local keyword', re.I)
def shader_errors(t):
    """Lines of the player's process that report a shader, variant or pipeline failure."""
    m = re.search(r'^ *[\d.]+ +(\d+) +\d+ \w Unity +: \[showcase\] renderer: ', t, re.M)
    if not m: return ['no player process in the log']
    return [l for l in t.split('\n') if re.match(rf' *[\d.]+ +{m[1]} ', l) and SHADER.search(l) and '[dashscene]' not in l]
def player_errors(t):
    """Lines of the player's process at error level from Unity, or that name an exception. Added for this session."""
    m = re.search(r'^ *[\d.]+ +(\d+) +\d+ \w Unity +: \[showcase\] renderer: ', t, re.M)
    if not m: return ['no player process in the log']
    return [l for l in t.split('\n') if re.match(rf' *[\d.]+ +{m[1]} ', l) and (re.search(r' [EF] Unity +: ', l) or re.search(r'\w*Exception\b', l))]
def cost(d, renderer, state):
    """({scene: reading}, reasons to refuse the launch) of one unity-frame-cost.sh launch."""
    why = []; log = d + '/sweep-A.log'; t = text(log)
    if set(re.findall(r'\[showcase\] renderer: (\S+)', t)) != {renderer}: why.append('renderer readback')
    if set(re.findall(r'\[showcase\] pulse: (.+?) *$', t, re.M)) != {'off' if state == 'rest' else 'every 0.5 s'}: why.append('pulse readback')
    if set(re.findall(r'\[showcase\] graphics: (\w+)', t)) != {'Vulkan'}: why.append('graphics is not Vulkan')
    if re.search(r' E Unity +: \[dashscene\]', t): why.append('the player reported an error')
    if touched(t): why.append(touched(t))
    drew = re.findall(r'\[showcase\] drew scene (\w+):', t)
    if drew[:3] != SC: why.append(f'entries drawn {drew}')
    cap = ft.read([log]); dumps = sorted(glob.glob(d + '/A-entry-*-sf-timestats.txt'))
    rows, bad = ft.unity_cpu_rows(cap, with_layer(dumps), 100, APP); rows = {r['entry']: r for r in rows}
    marks = {(m[1], m[2]): float(m[0]) for m in re.findall(r'^ *([\d.]+) +\d+ +\d+ I dashscene-window: entry (\d+) (start|end) pid=', t, re.M)}
    lines = t.count('timeRecords is at its maximum size'); out = {}
    for i, sc in [(2, SC[1])]:                       # this session reads typography only
        a, b = marks[str(i), 'start'], marks[str(i), 'end']
        w = [(float(m[6]), int(m[5]), int(m[10]), float(m[9]), m[4], float(m[0])) for m in GPU.findall(t) if m[3] == sc and m[2] == 'scene' and a <= float(m[0]) <= b + 1.5]
        r = out[sc] = dict(lines=lines); r['first'] = w[0] if w else None
        counted, refused = [], []
        for x in w[1:]: (counted if x[4] == '2340x1080' and x[1] + x[2] == 240 and .1 <= x[0] <= 100 and .1 <= x[3] <= 100 else refused).append(x)
        r['windows'], r['refused_windows'] = counted, refused
        gaps = [q[5] - p[5] for p, q in zip(counted, counted[1:])]
        if len(counted) < 4 or any(not 3.8 <= g <= 4.5 for g in gaps): why.append(f'{sc}: {len(counted)} consecutive windows, gaps {[round(g, 2) for g in gaps]}, {len(refused)} refused')
        if not counted: continue
        r['gpu'] = mean([x[0] for x in counted]); r['unread'] = sum(x[2] for x in counted); r['frames'] = 240 * len(counted)
        k = dump(f'{d}/A-entry-{i}-sf-timestats.txt'); r['dump'] = k; r['panel'] = panel(k)
        c = rows[i]
        if c['cpu'] is None or c['span'] is None: why.append(f'{sc}: no CPU figure'); continue
        total = c['span'] * c['cpu'] * 10                         # ms of process CPU, unrounded
        r['span'] = c['span']; r['pct'] = c['cpu']; r['drawn'] = c['drawn']
        own = 240 * (len(w) - 1) / (w[-1][5] - w[0][5]) * k['on']   # the player's own frames in the dump's interval
        r['count'] = dict(layer=k['layer'], composed=k['composed'], sum=k['composed'] + k['missed'], player=own)
        r['cpu'] = {q: total / n if n else math.nan for q, n in r['count'].items()}
        r['cpu']['primary'] = r['cpu']['sum']   # RULES.md of this session: always composed plus missed
        if not 24.5 <= c['span'] <= 26.5: why.append(f'{sc}: window of {c["span"]:.1f} s')
        if not 1450 <= r['count']['sum'] <= 1560: why.append(f'{sc}: {k["composed"]} + {k["missed"]} frames')
        if state == 'rest' and c['drawn'] != 0: why.append(f'{sc}: {c["drawn"]} frames drawn at rest')
        if state == 'transition' and c['drawn'] < 1200: why.append(f'{sc}: {c["drawn"]} frames drawn in a transition')
    return out, why
def cadence(d):
    """One gpu-capture.sh reading: the 10 s window and the frameReady cadence of the --latency dump."""
    k = dump(d + '/sf-timestats.txt'); rows = [list(map(int, l.split())) for l in text(d + '/sf-latency.txt').split('\n') if re.match(r'^\d+\s+\d+\s+\d+\s*$', l)]
    rows = [x for x in rows if all(0 < v < 9e18 for v in x)]; f = lambda c: [(b[c] - a[c]) / 1e6 for a, b in zip(rows, rows[1:])]
    return dict(dump=k, panel=panel(k), rows=len(rows), ready=mean(f(2)) if len(rows) > 1 else None, present=f(1))
