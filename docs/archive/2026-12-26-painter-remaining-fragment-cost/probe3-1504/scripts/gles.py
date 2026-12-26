"""Fragment stage of each dumped GLES program: size, reads, samples, mediump, interpolants."""
import glob,os,re
D=os.path.dirname(os.path.dirname(os.path.abspath(__file__)))+'/gles/'
for f in sorted(glob.glob(D+'*.glsl')):
    s=open(f,errors='replace').read(); i=s.find('#ifdef FRAGMENT'); g=s[i:]
    m=g.find('void main()'); b=g[m:]
    print(f"{os.path.basename(f):42} stmts {b.count(';'):4} buffers {','.join(sorted(set(re.findall(r'(_Ds\w+)_buf\[',b)))) or '-':28} texture {len(re.findall(r'texture(?:Lod)?\(',b))} atan/minmax-chains {b.count('if(')+b.count('if (')} mediump {len(re.findall('mediump',g))} flat-in {len(re.findall(r'flat in',g))} smooth-in {len(re.findall(r'^in ',g,re.M))}")
