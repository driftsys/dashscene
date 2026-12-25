"""Per dumped GLES program: storage buffers indexed by each stage, and interpolant locations.
usage: stages.py <dir>. A buffer counts when the stage's main() indexes it."""
import glob,os,re,sys
D=sys.argv[1]
for f in sorted(glob.glob(D+'/*.glsl')):
    s=open(f,errors='replace').read(); i=s.find('#ifdef FRAGMENT'); assert i>0
    out=[]
    for name,g in(('vertex',s[:i]),('fragment',s[i:])):
        decl=set(re.findall(r'readonly buffer (\w+)',g)); used=set(re.findall(r'(\w+)_buf\[[^\]]',g[g.find('void main()'):]))
        io=re.findall(r'layout\(location = (\d+)\) ((?:flat |smooth )?)'+('out' if name=='vertex' else 'in')+r' +\w+ +(\w+) (vs_\w+)',g)
        out.append(f"{name}: buffers {len(used)} {','.join(sorted(used))} (declared {len(decl)}), locations {len({x[0] for x in io})} [{' '.join(x[2] for x in io)}]")
    print(f'{os.path.basename(f)[:-5]:34}',' | '.join(out))
