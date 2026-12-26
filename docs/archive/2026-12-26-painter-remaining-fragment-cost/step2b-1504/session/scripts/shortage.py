"""Does each frame the compositor missed take a batch of about 66 frames out of the layer's own count?
usage: shortage.py <launch directory>...; one line per entry that is short or that has a missed frame, then the sums."""
import collections, glob, re, sys
by = collections.defaultdict(list); n = 0
for d in sys.argv[1:]:
    for f in sorted(glob.glob(d + '/*sf-timestats.txt')):
        t = open(f, errors='replace').read().replace('\r', '')
        total, missed = (int(re.search(rf'^{k} = (\d+)', t, re.M)[1]) for k in ('totalFrames', 'missedFrames'))
        b = [x for x in re.split(r'\n\s*\n', t) if re.search(r'^layerName = SurfaceView.*showcase.*\(BLAST\)', x, re.M)]
        if not b: continue
        # The layer's block starts at its name; the global totalFrames is in another block.
        layer = int(re.search(r'layerName = SurfaceView.*?\ntotalFrames = (\d+)', b[0], re.S)[1]) if re.search(r'layerName = SurfaceView.*?\ntotalFrames = (\d+)', b[0], re.S) else None
        if layer is None: print('unread', f); continue
        n += 1; by[missed].append(total - layer)
for m, v in sorted(by.items()): print(f'missed {m}: {len(v)} entries, composed minus presented: smallest {min(v)}, largest {max(v)}, mean {sum(v)/len(v):.1f}' + (f', per missed frame {sum(v)/len(v)/m:.1f}' if m else ''))
print(n, 'entries')
