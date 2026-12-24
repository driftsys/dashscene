"""Last core of the busy threads in each cadence capture's /proc snapshots, and
of the process's main thread (field 39) in the sampler lines of each round."""
import re, glob, os, sys
from collections import Counter
O = os.path.dirname(os.path.abspath(__file__))
def parse(l):
    m = re.match(r"\d+ \((.*)\) \S (.*)", l)
    if not m: return None
    f = m.group(2).split()          # f[0] is field 4
    return m.group(1), int(l.split()[0]), int(f[10]) + int(f[11]), int(f[35])
print("busiest threads over the 1 s between two snapshots: name, jiffies, core before>after")
for p in sorted(glob.glob(O + "/c*/*/*/threads.txt")):
    a, _, b = open(p).read().replace("\r", "").partition("\n==\n")
    A = {x[1]: x for x in map(parse, a.splitlines()) if x}; B = {x[1]: x for x in map(parse, b.splitlines()) if x}
    d = sorted(((B[t][2] - A[t][2], B[t][0], A[t][3], B[t][3]) for t in B if t in A), reverse=True)[:4]
    print(os.path.relpath(os.path.dirname(p), O).ljust(36), "; ".join(f"{n} {j} {x}>{y}" for j, n, x, y in d))
