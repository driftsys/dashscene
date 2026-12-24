exec(open('<scratch>/p.py').read().split("A,B,K=")[0])
import math
A,B=rd('layout-a'),rd('layout-b')
def tr(v):
    a=abs(v)
    if a==0:return 0.
    s=2.**(math.floor(math.log2(a))-10);return math.floor(a/s)*s
def cov(im,x,y,inn,out):
    p,i,o=px(im,x,y),px(im,*inn),px(im,*out)
    c=max(range(3),key=lambda k:abs(i[k]-o[k]));return (p[c]-o[c])/(i[c]-o[c])
R={'wide':(342,411.696,1926,201.6),'one':(342,631.296,636,201.6),'two':(996,631.296,216,72),'tall':(72,411.696,252,421.2)}
for n,(x,y,w,h) in R.items():
    cx,cy=x+w/2,y+h/2; mx,my=int(cx),int(cy)
    E={'top':(mx,math.floor(y)),'bottom':(mx,math.floor(y+h)),'left-1':(math.ceil(x)-1,my),'right':(math.floor(x+w),my)}
    for e,(X,Y) in E.items():
        inn=(mx,my);out={'top':(mx,Y-3),'bottom':(mx,Y+3),'left-1':(X-3,my),'right':(X+3,my)}[e]
        v,hh=((Y+.5-cy),h/2) if e in('top','bottom') else ((X+.5-cx),w/2)
        c=lambda q:max(0,min(1,.5-(q-hh)))
        vals=lambda im:sorted({round(cov(im,X+(i if e in('top','bottom') else 0),Y+(0 if e in('top','bottom') else i),inn,out),3) for i in range(-20,20)})
        print(n,e,'exact %.3f'%c(abs(v)),'trunc16 %.3f'%c(tr(v)),'trunc16-just-below %.3f'%c(tr(abs(v)-1e-4)),'A',vals(A),'B',vals(B))
