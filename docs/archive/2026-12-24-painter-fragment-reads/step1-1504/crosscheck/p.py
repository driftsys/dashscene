import zlib,struct,sys
D='docs/archive/2026-12-24-painter-fragment-reads/probe-1504/shots/'
def rd(n):
    b=open(D+n+'.png','rb').read();i=8;z=b''
    while i<len(b):
        L,=struct.unpack('>I',b[i:i+4]);t=b[i+4:i+8];d=b[i+8:i+8+L];i+=12+L
        if t==b'IHDR':w,h,bd,ct=struct.unpack('>IIBB',d[:10])
        if t==b'IDAT':z+=d
    bpp={2:3,6:4}[ct]*(bd//8);r=zlib.decompress(z);s=w*bpp;prev=bytearray(s);rows=[]
    for y in range(h):
        f=r[y*(s+1)];c=bytearray(r[y*(s+1)+1:(y+1)*(s+1)])
        if f==1:
            for x in range(bpp,s):c[x]=(c[x]+c[x-bpp])&255
        elif f==2:
            c=bytearray((p+q)&255 for p,q in zip(c,prev))
        elif f==3:
            for x in range(s):c[x]=(c[x]+(((c[x-bpp] if x>=bpp else 0)+prev[x])>>1))&255
        elif f==4:
            for x in range(s):
                a=c[x-bpp] if x>=bpp else 0;u=prev[x];q=prev[x-bpp] if x>=bpp else 0
                pa=abs(u-q);pb=abs(a-q);pc=abs(a+u-2*q)
                c[x]=(c[x]+(a if pa<=pb and pa<=pc else u if pb<=pc else q))&255
        rows.append(c);prev=c
    return w,h,bpp,rows
from collections import Counter
def px(im,x,y):b=im[2];return tuple(im[3][y][x*b:x*b+3])
A,B,K=rd('layout-a'),rd('layout-b'),rd('layout-canvas');w,h=A[:2];print(w,h)
cols=Counter();rw=Counter();n=0;mx=0;seq=[]
for y in range(h):
    if A[3][y]==B[3][y]:continue
    for x in range(w):
        p,q=px(A,x,y),px(B,x,y)
        if p!=q:
            n+=1;m=max(abs(i-j) for i,j in zip(p,q));mx=max(mx,m);cols[x]+=1;rw[y]+=1
            if x==2268:seq.append((y,p))
print(n,mx,cols.most_common(12),rw.most_common(12));print(len(seq),seq[:6],seq[-2:])
if seq:
    y0=seq[0][0];print(''.join('#' if px(A,2268,y)!=px(B,2268,y) else '.' for y in range(y0,y0+300)))
    ym=seq[len(seq)//2][0]
    for x in range(2265,2271):print(x,px(A,x,ym),px(A,x,ym+1),px(A,x,ym+2),px(B,x,ym),px(K,x,ym))
S,T,U=rd('surfaces-a'),rd('surfaces-b'),rd('surfaces-c');n=0;ex=Counter();ins=0;m2=0;bx=[9999,9999,0,0]
print('surf a==b',S[3]==T[3])
for y in range(h):
    if T[3][y]==U[3][y]:continue
    for x in range(w):
        p,q=px(T,x,y),px(U,x,y)
        if p!=q:
            n+=1;ex[tuple(j-i for i,j in zip(p,q))]+=1
            if 1620<=x<1980 and 480<=y<720:ins+=1
            else:bx=[min(bx[0],x),min(bx[1],y),max(bx[2],x),max(bx[3],y)]
print(n,ins,ex,bx)
