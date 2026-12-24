"""The panel-rate test of D1 over every compositor dump: averageFPS >= 59, no dropped
frame, at most 1 % of present-to-present intervals above 17 ms. Prints the misses."""
import glob, os, re
S = os.path.dirname(os.path.dirname(os.path.abspath(__file__))) + '/session/'; n = miss = 0
E = ['surfaces', 'typography', 'layout', 'S1', 'RR1', 'G1', 'A6']
for f in sorted(glob.glob(S + '[rp][12]-*/A-entry-*-sf-timestats.txt')):
    for part in open(f).read().split('layerName = ')[1:]:
        if 'com.driftsys.dashscene.showcase' not in part.split('\n')[0]: continue
        fps = re.search(r'averageFPS = ([\d.]+)', part); tot = int(re.search(r'totalFrames = (\d+)', part)[1])
        if tot < 100: continue
        drop = int(re.search(r'droppedFrames = (\d+)', part)[1])
        h = re.search(r'present2present histogram is as below:\n(.*)', part)[1]
        b = [(int(a), int(c)) for a, c in re.findall(r'(\d+)ms=(\d+)', h)]
        late = sum(c for a, c in b if a > 17); al = sum(c for _, c in b); n += 1
        if float(fps[1]) < 59 or drop or late > al / 100:
            miss += 1; print(f'MISS {f.split("/")[-2]:16} {E[int(re.search("entry-(\\d+)", f)[1]) - 1]:11} averageFPS {fps[1]} dropped {drop} intervals over 17 ms {late}/{al}  {[x for x in b if x[0] > 17 and x[1]][-3:]}')
print(n, 'windows,', miss, 'missed')
