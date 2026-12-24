#!/usr/bin/env python3
"""Tables and verdicts of story #1451 from r<N>/ and c<N>/. Usage: analyse.py <rounds...>

GPU per-round mean: mean of `gpu mean` over the windows after the first one of
the entry (D1); needs at least three. Panel rate: layer averageFPS >= 59,
droppedFrames 0, at most 1 % of presented intervals above 17 ms, in every round's
10 s window. CPU: `cpu ms per presented frame` of unity-cpu.md.
"""
import re, sys, os
from statistics import mean
O = os.path.dirname(os.path.abspath(__file__))
SC = ["surfaces", "typography", "layout"]; ST = ["rest", "transition"]; RE = ["painter", "canvas", "none"]
rounds = [int(a) for a in sys.argv[1:]]

def cells(path):
    if not os.path.exists(path): return []
    return [[c.strip() for c in l.strip().strip("|").split("|")] for l in open(path, encoding="utf-8") if re.match(r"\| [A-Z] \| ", l)]

def gpu(n, st, r, sc):
    w = [c for c in cells(f"{O}/r{n}/{st}-{r}/unity-gpu.md") if c[1] == f"scene {sc}"]
    assert all(c[2] == r and c[3] == "2340x1080" for c in w), (n, st, r, sc)
    w = w[1:]
    ok = len(w) >= 3 and any(int(c[4]) > 0 for c in w)
    vals = [float(c[5]) for c in w if c[5] != "—"]
    un = sum(int(c[9]) for c in w); fr = sum(int(c[4]) for c in w)
    return dict(ok=ok, n=len(w), mean=mean(vals) if vals else None, unread=un / (un + fr) if un + fr else None)

def cpu(n, st, r, sc):
    for c in cells(f"{O}/r{n}/{st}-{r}/unity-cpu.md"):
        if int(c[1]) == SC.index(sc) + 1:
            return dict(ms=float(c[7]) if c[7] != "—" else None, pct=c[6], presented=int(c[4]), dropped=int(c[5]), drawn=int(c[8]), win=float(c[3]))

def threads(n, st, r, sc):
    w = [c for c in cells(f"{O}/r{n}/{st}-{r}/unity-threads.md") if f"scene {sc}" in c]
    return w

def cad(n, st, r, sc):
    d = f"{O}/c{n}/{st}/{sc}-{r}"
    t = open(d + "/sf-timestats.txt", encoding="utf-8", errors="replace").read().replace("\r", "")
    b = [x for x in re.split(r"(?=layerName = )", t) if x.startswith("layerName") and "com.driftsys.dashscene.showcase" in x.split("\n")[0] and "(BLAST)" in x.split("\n")[0]]
    assert len(b) == 1, (d, len(b)); b = b[0]
    f = lambda k: re.search(rf"^{k} = ([\d.]+)", b, re.M).group(1)
    h = re.search(r"present2present histogram is as below:\n(.*)", b).group(1)
    h = {int(a): int(c) for a, c in re.findall(r"(\d+)ms=(\d+)", h)}
    over = sum(c for a, c in h.items() if a > 17); tot = sum(h.values())
    rows = [list(map(int, l.split())) for l in open(d + "/sf-latency.txt") if re.match(r"^\d+\s+\d+\s+\d+\s*$", l)]
    rows = [x for x in rows if all(0 < v < 9e18 for v in x)]
    rd = [(b2[2] - a[2]) / 1e6 for a, b2 in zip(rows, rows[1:])]
    lp = [(b2[1] - a[1]) / 1e6 for a, b2 in zip(rows, rows[1:])]
    s = re.search(r"statsStart = (\d+)\nstatsEnd = (\d+)", t)
    fps, dr = float(f("averageFPS")), int(f("droppedFrames"))
    return dict(fps=fps, dropped=dr, over=over, tot=tot, rows=len(rows), ready=mean(rd) if rd else None,
                lover=sum(v > 17 for v in lp), ln=len(lp), frames=int(f("totalFrames")), win=int(s.group(2)) - int(s.group(1)),
                met=fps >= 59 and dr == 0 and tot > 0 and over / tot <= .01)

def judge(p, c):
    P, C = mean(p), mean(c); band = max(max(p) - min(p), max(c) - min(c)); d = P - C
    return P, C, d, band, "pass" if d <= 0 else ("FAIL" if d > band else "not a result")
F = lambda v, k=2: "—" if v is None else f"{v:.{k}f}"
if __name__ == "__main__":
    print("## GPU time (`gpuFrameTime`), ms\n\n| scene | state | renderer | " + " | ".join(f"r{n}" for n in rounds) + " | mean | windows counted | unread % | dumps |\n" + "|---" * (7 + len(rounds)) + "|")
    for sc in SC:
        for st in ST:
            for r in RE:
                g = [gpu(n, st, r, sc) for n in rounds]
                bad = "" if all(x["ok"] for x in g) else " (NOT A READING)"
                print(f"| {sc} | {st} | {r} | " + " | ".join(F(x["mean"], 3) for x in g) + f" | {F(mean(x['mean'] for x in g),3)}{bad} | " + "/".join(str(x["n"]) for x in g) + " | " + " / ".join(F(100 * x["unread"], 1) for x in g) + f" | `r{{{','.join(map(str,rounds))}}}/{st}-{r}/` |")
    print("\n## Compositor, 10 s window: panel-rate test and `frameReady` cadence\n\n| scene | state | renderer | averageFPS | dropped | >17 ms / intervals (histogram) | >17.0 ms / intervals (`--latency`) | latency rows | frameReady mean ms | met | dumps |\n" + "|---" * 11 + "|")
    C = {}
    for sc in SC:
        for st in ST:
            for r in RE:
                k = [cad(n, st, r, sc) for n in rounds]; C[sc, st, r] = k; J = lambda f: " / ".join(f(x) for x in k)
                print(f"| {sc} | {st} | {r} | {J(lambda x:F(x['fps']))} | {J(lambda x:str(x['dropped']))} | {J(lambda x:'%d of %d'%(x['over'],x['tot']))} | {J(lambda x:'%d of %d'%(x['lover'],x['ln']))} | {J(lambda x:str(x['rows']))} | {J(lambda x:F(x['ready']))} | {J(lambda x:'yes' if x['met'] else 'NO')} | `c{{{','.join(map(str,rounds))}}}/{st}/{sc}-{r}/` |")
    print("\n## Process CPU per presented frame, ms\n\n| scene | state | renderer | " + " | ".join(f"r{n}" for n in rounds) + " | mean | spread | cpu % of one core | presented / dropped | drawn (player) |\n" + "|---" * (8 + len(rounds)) + "|")
    for sc in SC:
        for st in ST:
            for r in RE:
                g = [cpu(n, st, r, sc) for n in rounds]; v = [x["ms"] for x in g]
                print(f"| {sc} | {st} | {r} | " + " | ".join(F(x) for x in v) + f" | {F(mean(v))} | {F(max(v)-min(v))} | " + " / ".join(x["pct"] for x in g) + " | " + ", ".join(f"{x['presented']}/{x['dropped']}" for x in g) + " | " + " / ".join(str(x["drawn"]) for x in g) + " |")
    print("\n## Main-thread time in transition (wall, `unity-threads.md`), ms, first window left out\n\n| scene | renderer | mean per round | p50 | p95 | max |\n|---|---|---|---|---|---|")
    for sc in SC:
        for r in RE[:2]:
            t = [threads(n, "transition", r, sc)[1:] for n in rounds]
            if not all(t): print(f"| {sc} | {r} | too few windows | | | |"); continue
            hd = [c.strip() for l in open(f"{O}/r{rounds[0]}/transition-{r}/unity-threads.md", encoding="utf-8") if l.startswith("| sweep") for c in l.strip().strip("|").split("|")]
            col = lambda k: " / ".join(F(mean(float(c[hd.index(k)]) for c in x)) for x in t)
            print(f"| {sc} | {r} | {col('main mean')} | {col('main p50')} | {col('main p95')} | {col('main max')} |")
    print("\n## Verdicts\n\n| scene | state | GPU instrument | painter | Canvas | difference | band | GPU | CPU painter | CPU Canvas | difference | CPU per frame |\n" + "|---" * 12 + "|")
    cnt = {"GPU": {}, "CPU": {}}
    for sc in SC:
        for st in ST:
            at = all(x["met"] for r in RE[:2] for x in C[sc, st, r])
            if at: a, b = ([gpu(n, st, r, sc)["mean"] for n in rounds] for r in RE[:2])
            else: a, b = ([x["ready"] for x in C[sc, st, r]] for r in RE[:2])
            P, Q, d, band, v = judge(a, b)
            x, y = ([cpu(n, st, r, sc)["ms"] for n in rounds] for r in RE[:2])
            cv = "lower" if mean(x) < mean(y) else "NOT lower"
            cnt["GPU"][v] = cnt["GPU"].get(v, 0) + 1; cnt["CPU"][cv] = cnt["CPU"].get(cv, 0) + 1
            print(f"| {sc} | {st} | {'gpuFrameTime' if at else 'frameReady cadence'} | {P:.3f} | {Q:.3f} | {d:+.3f} | {band:.3f} | {v} | {mean(x):.2f} | {mean(y):.2f} | {mean(x)-mean(y):+.2f} | {cv} |")
    print("\nCounts:", cnt)
