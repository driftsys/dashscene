"""The compiled GLES text of the arms: fragment-stage buffers and mediump values,
and equality with the texts dumped from the unpatched trees by the earlier tasks."""
import glob, os, re, sys
G = os.path.dirname(os.path.dirname(os.path.abspath(__file__))) + '/gles/'; bad = 0
for f in sorted(glob.glob(G + 'arms/*.glsl')):
    arm, name = os.path.basename(f).split('+'); t = open(f).read()
    assert t.count('#ifdef FRAGMENT') == 1 and t.count('#ifdef VERTEX') == 1, f
    frag = t[t.index('#ifdef FRAGMENT'):]
    bufs = sorted(set(re.findall(r'\b(_Ds(?:Instances|Paints|Strokes|Glyphs|ClipBoxes|Extents))\w*', frag)))
    med = [l.strip() for l in frag.splitlines() if 'mediump' in l and not l.strip().startswith('precision')]
    ok = ('_DsInstances' in bufs) == (arm != 'AFTER_FLOAT') and bool(med) == (arm == 'BEFORE')
    same = {d: open(G + d + '/' + name).read() == t for d in ('base', 'task2', 'task4b')}
    want = {'BEFORE': 'base', 'FLOAT': 'task2', 'AFTER_FLOAT': 'task4b'}[arm]
    bad += not ok or not same[want]
    print(f'{arm:12}{name:68} fragment buffers {",".join(bufs) or "none"}; mediump lines {len(med)}; equals {[d for d in same if same[d]]}{"" if ok else "  WRONG"}')
sys.exit(1 if bad else 0)
