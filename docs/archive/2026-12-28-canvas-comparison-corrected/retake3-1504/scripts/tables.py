"""The tables of RULES.md. usage: tables.py [<logs directory> <number of rounds>] > tables.txt"""
import glob, math, os, re, statistics as S, sys
sys.dont_write_bytecode = True
D = os.path.dirname(os.path.abspath(__file__)); sys.path.insert(0, D)
import read
LOGS = sys.argv[1] if len(sys.argv) > 1 else os.path.dirname(D) + '/logs'; N = range(1, (int(sys.argv[2]) if len(sys.argv) > 2 else 12) + 1)
A = 1000 / 60 / 100; RS = ['painter', 'canvas', 'none']; Q = ['GPU', 'CPU', 'SUM']
def load(d, r):
    o, why = read.cost(d, r, 'rest'); k = o['surfaces']
    return dict(GPU=k['gpu'], CPU=k['cpu']['sum'], SUM=k['gpu'] + k['cpu']['sum'], composed=k['dump']['composed'], missed=k['dump']['missed'],
                rate=k['dump']['composed'] / k['span'], windows=len(k['windows']), unread=k['unread'], hist=read.over(k['dump']['display']), why=why)
def num(v, sign=False):
    d = 3
    while v and round(v, d) == 0 and d < 9: d += 1
    return f'{v:{"+" if sign else ""}.{d}f}'
def table(t, head, rows):
    print(f'\n## {t}\n\n| ' + ' | '.join(head) + ' |\n|' + ' --- |' * len(head))
    for r in rows: print('| ' + ' | '.join(map(str, r)) + ' |')
R = {(n, r): load(f'{LOGS}/r{n}-rest-{r}', r) for n in N for r in RS}
assert not any(v['why'] for v in R.values())
v = lambda q, r, ns=N: [R[n, r][q] for n in ns]
diff = lambda q, ns=N: [a - b for a, b in zip(v(q, 'painter', ns), v(q, 'canvas', ns))]
table('surfaces at rest, each round, ms (CPU: process CPU over composed plus missed frames)', ['round', 'first'] + [f'{q} {x}' for q in Q for x in ('painter', 'Canvas', 'difference')],
      [[n, 'painter' if n % 2 else 'Canvas'] + [y for q in Q for y in (num(R[n, 'painter'][q]), num(R[n, 'canvas'][q]), num(diff(q)[n - 1], True))] for n in N])
def summary(ns):
    o = []
    for q in Q:
        d = diff(q, ns); m = S.mean(d); sd = S.stdev(d); se = sd / math.sqrt(len(d)); sp = [max(x) - min(x) for x in (v(q, 'painter', ns), v(q, 'canvas', ns))]; band = max(sp)
        verdict = 'met' if m <= A else 'failed' if m > A + band else 'no result'
        side = 'above A by more than 2 SE' if m - A > 2 * se else 'below A by more than 2 SE' if A - m > 2 * se else 'within 2 SE of A'
        o.append([q, num(S.mean(v(q, 'painter', ns))), num(S.mean(v(q, 'canvas', ns))), num(m, True), num(sd), num(se), f'{sum(x > 0 for x in d)} of {len(d)}', num(min(d), True), num(max(d), True), num(sp[0]), num(sp[1]), num(band), verdict, num(m - A, True), f'{(m - A) / se:+.2f}', side])
    return o
H = ['quantity', 'painter mean', 'Canvas mean', 'mean difference', 'standard deviation', 'standard error', 'painter above', 'least', 'greatest', 'painter spread', 'Canvas spread', 'band', 'verdict', 'mean minus A', 'the same in SE', 'against A']
table(f'Paired differences, painter minus Canvas, ms; A = {A:.4f}', H, summary(N))
table('The floor, ms', ['round'] + Q, [[n] + [num(R[n, 'none'][q]) for q in Q] for n in N] + [['mean'] + [num(S.mean(v(q, 'none'))) for q in Q]])
for t, ns in (('odd rounds, painter first', [n for n in N if n % 2]), ('even rounds, Canvas first', [n for n in N if not n % 2])): table('By order (not in the rules; selects nothing): ' + t, H, summary(ns))
table('Frames of the 25 s window', ['round', 'renderer', 'composed', 'missed', 'composed per second', 'intervals of 17 ms and more (display)', 'GPU windows', 'unread GPU frames'],
      [[n, r, k['composed'], k['missed'], f'{k["rate"]:.2f}', f'{k["hist"][0]} of {k["hist"][1]}', k['windows'], k['unread']] for (n, r), k in R.items()])
o = []
for d in sorted(glob.glob(LOGS + '/refused/r*')):
    r = re.search(r'-rest-(\w+)-\d+$', d)[1]; k = load(d, r); o.append([os.path.basename(d), num(k['GPU']), num(k['CPU']), num(k['SUM']), k['composed'], k['missed'], f'{k["rate"]:.2f}', '; '.join(k['why']) or '30 Hz test'])
table('Refused launches (in no mean)', ['launch', 'GPU', 'CPU', 'SUM', 'composed', 'missed', 'composed per second', 'reason'], o or [['none'] + ['-'] * 7])
# A second computation with the parser written for the independent review, which shares no code with read.py.
src = open(D + '/review-parse.py').read(); E = {}; exec(src[:src.index('def sess(')].replace("SC=['surfaces','typography','layout']", "SC=['surfaces']"), E)
w = {q: 0 for q in ('GPU', 'CPU')}
for (n, r), k in R.items():
    x = E['launch'](f'{LOGS}/r{n}-rest-{r}', r, 'rest')['surfaces']; w['GPU'] = max(w['GPU'], abs(x['gpu'] - k['GPU'])); w['CPU'] = max(w['CPU'], abs(x['cpu'] - k['CPU']))
print(f'\nLargest difference from the independent parser over {len(R)} launches: GPU {w["GPU"]:.6f} ms, CPU {w["CPU"]:.6f} ms')
