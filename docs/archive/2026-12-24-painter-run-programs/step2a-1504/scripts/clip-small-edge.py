# float32 port: ClipStateOf against the square-box clip coverage at the grown quad's corners
import numpy as np
f=np.float32; rng=np.random.default_rng(1); N=4_000_000
for aa in [0,1e-7,1e-6,4e-6,1e-5,1e-4,1e-3,1e-2,0.1,0.5,1]:
    aa=f(aa)
    box=np.stack([rng.uniform(0,900,N),rng.uniform(0,900,N),rng.uniform(5,400,N),rng.uniform(5,400,N)]).astype(f)
    out=rng.uniform(0,3,N).astype(f); g=out+aa
    # quads whose grown edge lands on or next to the inset left edge
    x=(box[0]+aa+g)+0; x=np.nextafter(x,np.where(rng.random(N)<.5,f(-1e9),f(1e9))).astype(f)
    w=(box[2]*f(.4)); y=(box[1]+box[3]*f(.45)); h=box[3]*f(.05)
    l=x-g; r=(x+w)+g; t=y-g; b=(y+h)+g
    none=(l>=box[0]+aa)&(r<=box[0]+box[2]-aa)&(t>=box[1]+aa)&(b<=box[1]+box[3]-aa)
    hs=box[2]*f(.5); c=box[0]+hs; hy=box[3]*f(.5); cy=box[1]+hy
    d=np.maximum(np.abs(l-c)-hs,np.abs(t-cy)-hy)
    cov=np.where(d<=0,1,0) if aa<=0 else np.clip(f(.5)-d/aa,0,1)
    bad=none&(cov<1)
    print(f"edge {aa:g}: none {none.sum()}, none with coverage below 1: {bad.sum()}, lowest coverage {cov[none].min() if none.any() else '-'}")
