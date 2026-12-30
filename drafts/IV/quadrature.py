"""Secondary floating-point test, deliberately separate from the Taylor enclosure.
Uses the ordered triple domain, and integrates the second mark directly.
No third-party packages. This file does NOT certify any analytic estimate.
"""
from math import cos,pi,log,exp,fsum
from functools import lru_cache
def gauss(n):
    def poly(x):
        p,t=1.,x
        for k in range(2,n+1):
            p,t=t,((2*k-1)*x*t-(k-1)*p)/k
        return t,n*(p-x*t)/(1-x*x)
    out=[]
    for i in range(n):
        x=cos(pi*(i+.75)/(n+.5))
        for _ in range(12):
            y,dy=poly(x)
            x2=x-y/dy
            if abs(x2-x)<2e-16:break
            x=x2
        out.append((x,2/((1-x*x)*poly(x)[1]**2)))
    return out
def run(n=16,hz=2048):
    rule=gauss(n)
    def integrate(f,l,r,cuts=()):
        if r<=l:return 0.
        p=sorted({l,r}|{x for x in cuts if l<x<r})
        return fsum((b-a)/2*w*f((b+a+(b-a)*z)/2)
                    for a,b in zip(p,p[1:]) for z,w in rule)
    def tab(sg):
        # Exact base interval, then piecewise cubic Hermite integration.
        h=1/hz
        v=[1.]*(2*hz+1)
        def deriv(i,right):
            return 0. if i<2*hz or (i==2*hz and not right) else sg*v[i-hz]/((i-hz)*h)
        for k in range(2*hz,14*hz):
            p=k-hz;l=p*h;r=l+h
            a=v[p]/l;b=v[p+1]/r
            c=(deriv(p,True)-a)/l
            d=(deriv(p+1,False)-b)/r
            v.append(v[-1]+sg*h*((a+b)/2+h*(c-d)/12))
        def val(x):
            if x<=2:return 1.
            if x>=14:return x*exp(-.5772156649015329) if sg==1 else 0.
            i=int(x*hz)
            t=x*hz-i
            return (v[i]*(1+2*t)+h*deriv(i,True)*t)*(1-t)**2+(v[i+1]*(3-2*t)-h*deriv(i+1,False)*(1-t))*t*t
        return val
    J=tab(1);K=tab(-1)
    G=lambda s:J(s)+K(s)
    g=lambda s:J(s)-K(s)
    F=lambda s:G(s)/s
    f=lambda s:g(s)/s
    c=exp(-.5772156649015329)
    a=.115;b=.357;l=.06;r=1/7;m=25/128;t=19/96
    d=lambda v:min((1+v)/2,57/64-1.5*v)
    dh=integrate(lambda v:f((d(v)-v)/v)/v**2,m,t)
    H=2*G((1/m+1)/2)-c-dh
    def inner(v,signal):
        stop=min(v,25/96-4*v/3)
        cuts=[m-v]
        for k in range(2,15):
            cuts.extend([(.5-.5*v)/(k+1),(.5-.5*v)/(k+.5),(57/64-2.5*v)/(k+2.5)])
        def delta(w):
            u=(d(v)-v-w)/w
            y=(d(v+w)-v-w)/w
            return ((f(y)-f(u)) if signal else (F(u)-F(y)))/(w*w)
        return integrate(delta,.01,stop,cuts)/v
    def saving(start,stop,signal):
        xs=[i/1000 for i in range(60,144)]+[m/2,25/224]
        return integrate(lambda v:inner(v,signal),start,stop,xs)
    top=saving(l,r,True);bot=saving(l,r,False);da=saving(l,a,True)
    def level(v):
        return max(.5,min(d(v),19/16-8*v/3))
    def mark(v):return F((level(v)-v)/a)/(2*a*v)
    R=integrate(mark,a,b,[m,57/224,33/128,1-6*a,(57/64-3*a)/2.5])-(top-da)/2
    def score(x):
        u=min(1-x,57/160+.6*x)
        return F(u/(2*u-1))-c if u>=.569 else -1
    peak=103/256
    edges=[b,peak,.431,(.569-57/160)/.6]
    divs=[(0,k) for k in edges]+[(-1,1-k) for k in edges]+[(-.5,.5),(-2.5,57/64)]
    def over(v):
        def fn(x):
            y=1-v-x
            return (H-max(bot,score(x),score(y)))/(v*x*y)
        return integrate(fn,b,(1-v)/2,[p*v+q for p,q in divs])
    triple=integrate(over,a,1-2*b,[(s-q)/(p-u) for p,q in divs for u,s in divs if p!=u])
    C=J(7)-1
    D=2*g(4)-c+top
    om=lambda v:J(1/v-1)/(1/v-1)
    E=integrate(lambda v:f((d(v)-v)/v)**2/(om(v)*v*v),r,t,[1/6,1/5,m])
    y=1.3185
    l1,r1=103/25,6.
    for _ in range(50):
        z=(l1+r1)/2
        if y*J(z)>4:r1=z
        else:l1=z
    penalty=integrate(lambda s:(y-4/J(s))**2*J(s)/s,r1,6,[5])
    margin=2*g((1/a+1)/2)-c+da-R-triple
    out={'D improvement':top,'H improvement':bot,'R reduced':R,'triple cap':triple,
         'T reduced':((H-bot)**2+E)/C,'T failure':(2*y*D+penalty)/C-y*y,
         'signed margin':margin}
    return out
if __name__=='__main__':
    import sys
    n=int(sys.argv[1]) if len(sys.argv)>1 else 12
    for key,x in run(n).items():print(key,format(x,'.13f'))
