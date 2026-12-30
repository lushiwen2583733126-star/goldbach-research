"""Validated arithmetic for the fourth note. Python >= 3.10, standard library.
All decisions use integers or fractions. Only display is rounded (outwards).
A Taylor model is p(x)/S + [-e,e]/S, valid for 0<=x<=1. No float inputs.
"""
from fractions import Fraction as Q
from math import isqrt
from functools import lru_cache
S=10**42
ORDER=30
LAST=17
def ceil(n,d): return -((-n)//d)
def check(test,what):
    if not test: raise ArithmeticError(what)
def rat(x):
    if isinstance(x,float): raise ValueError('Supply a rational number')
    return Q(x)
def scalar(x):
    if isinstance(x,T): return x
    f=rat(x)*S
    return T([f.numerator//f.denominator],int(f.denominator!=1))
class T:
    __slots__=('a','e')
    def __init__(self,coeff,err=0):
        a=list(coeff)
        while len(a)>1 and a[-1]==0:a.pop()
        self.a=a
        self.e=err
    def norm(self):return sum(map(abs,self.a))
    def bounds(self):
        r=self.norm()-abs(self.a[0])+self.e
        return self.a[0]-r,self.a[0]+r
    def __neg__(self):return T([-x for x in self.a],self.e)
    def __add__(self,b):
        b=scalar(b)
        y,z=self.a,b.a
        if len(z)>len(y):y,z=z,y
        c=y[:]
        for i,t in enumerate(z):c[i]+=t
        return T(c,self.e+b.e)
    __radd__=__add__
    def __sub__(self,b):return self+(-scalar(b))
    def __rsub__(self,b):return -self+b
    def __mul__(self,b):
        if isinstance(b,int):return T([b*z for z in self.a],abs(b)*self.e)
        b=scalar(b)
        a,c=self.a,b.a
        d=[0]*(len(a)+len(c)-1)
        for i,x in enumerate(a):
            if x:
                for j,y in enumerate(c):d[i+j]+=x*y
        e=(self.norm()+self.e)*b.e+b.norm()*self.e+sum(map(abs,d[ORDER+1:]))
        d=d[:ORDER+1]
        return T([x//S for x in d],len(d)+ceil(e,S))
    __rmul__=__mul__
    def __truediv__(self,b):
        b=scalar(b)
        lo=2*abs(b.a[0])-b.norm()-b.e
        check(lo>0,'split divisor interval')
        if len(b.a)==1 and not b.e:
            return T([x*S//b.a[0] for x in self.a],len(self.a)+ceil(self.e*S,lo))
        m=0 if len(b.a)==len(self.a)==1 else ORDER
        c=[]
        for j in range(m+1):
            u=self.a[j]*S if j<len(self.a) else 0
            u-=sum(b.a[i]*c[j-i] for i in range(1,min(j+1,len(b.a))))
            c.append(u//b.a[0])
        r=self-T(c)*b
        return T(c,ceil((r.norm()+r.e)*S,lo))
    def __rtruediv__(self,b):return scalar(b)/self
    def __pow__(self,n):
        if n==2:return self*self
        check(isinstance(n,int) and n>=0,'power')
        r=scalar(1)
        for _ in range(n):r=r*self
        return r
    def integral(self):
        return T([sum(v//(i+1) for i,v in enumerate(self.a))],self.e+len(self.a))
    def end(self):
        return T([sum(self.a)],self.e)
    def __repr__(self):return show(self)
def show(z,d=13):
    lo,hi=scalar(z).bounds()
    def dec(i):
        x=abs(i)
        return ('-' if i<0 else '')+str(x//10**d)+'.'+str(x%10**d).zfill(d)
    return '['+dec(lo*10**d//S)+', '+dec(ceil(hi*10**d,S))+']'
def report(name,z,lo=None,hi=None,d=13):
    print(name.ljust(31),show(z,d),flush=True)
    u,v=scalar(z).bounds()
    if lo is not None:check(u>S*rat(lo),name+' lower')
    if hi is not None:check(v<S*rat(hi),name+' upper')
def sqrtq(q):
    q=rat(q)
    t=isqrt(q.numerator*S*S//q.denominator)
    return T([t],1)
def hull(a,b):
    x,y=a.bounds()[0],b.bounds()[1]
    check(x<=y,'invalid hull')
    return T([(x+y)//2],(y-x+1)//2)
def tabulate(sign):
    # coefficients at t=(i+x)/4.  (i-4+x)y'(x)=sign*z(x).
    # Keep separate interval errors per coefficient until the final evaluation.
    nodes={i:([S],[0]) for i in range(4,8)}
    tail=ceil(LAST*S,3*4**ORDER)
    for i in range(8,4*LAST+1):
        aa,ee=nodes[i-1]
        a,e=[sum(aa)],[sum(ee)+(tail if i>8 else 0)]
        if i<4*LAST:
            z,r=nodes[i-4]
            for k in range(ORDER):
                den=(i-4)*(k+1)
                a.append((sign*(z[k] if k<len(z) else 0)-k*a[k])//den)
                e.append(ceil((r[k] if k<len(r) else 0)+k*e[k],den)+1)
        nodes[i]=(a,e)
    return {i:T(a,sum(e)+(tail if 8<=i<4*LAST else 0)) for i,(a,e) in nodes.items()}
TABLE={1:tabulate(1),-1:tabulate(-1)}
class Arc:
    """A homography (a+b*v)/(c+d*v), and its Taylor model in v=l+(r-l)*x."""
    def __init__(self,a=0,b=1,c=1,d=0):
        self.a,self.b,self.c,self.d=map(rat,(a,b,c,d))
    def __call__(self,v):
        return (self.a+self.b*v)/(self.c+self.d*v)
    def edges(self,l,r):
        check((self.c+self.d*l)*(self.c+self.d*r)>0,'pole')
        for i in range(4,4*LAST+1):
            q=Q(i,4)
            if self.b==q*self.d:continue
            v=(q*self.c-self.a)/(self.b-q*self.d)
            if l<v<r:yield v
def compose(sign,t,l,r):
    tl,tr=t(l),t(r)
    if tl==tr:return value(sign,tl)
    check(min(tl,tr)>=1 and max(tl,tr)<=LAST,'delay domain')
    i=(4*min(tl,tr))//1
    check(4*max(tl,tr)<=i+1,'split quarter cells')
    p=TABLE[sign][i]
    if len(p.a)==1:return p
    # Avoid multiplying an uncertain remainder by a large polynomial norm:
    # on this cell 0<=4t-i<=1 exactly.
    if tl*4==i and tr*4==i+1 and t.d==0:return p
    x=4*t(variable(l,r))-i
    y=T([p.a[-1]])
    for z in reversed(p.a[:-1]):
        err=y.e
        y=T([z])+T(y.a)*x
        y.e+=err
    return T(y.a,y.e+p.e)
@lru_cache(maxsize=16384)
def value(sign,q):
    q=rat(q)
    check(1<=q<=LAST,'node domain')
    i=(4*q)//1
    p=TABLE[sign][i]
    if 4*q==i:return T([p.a[0]],p.e)
    u=(4*q-i)
    z=0
    for c in reversed(p.a):z=c+z*u.numerator//u.denominator
    return T([z],p.e+len(p.a))
def J(q):return value(1,q)
def K(q):return value(-1,q)
def G(q):return J(q)+K(q)
def g(q):return J(q)-K(q)
def variable(l,r):
    return scalar(l)+T([0,S])*(r-l)
def integrate(f,l,r,arcs=(),step=Q(1,8),cuts=()):
    """Call f(v, jk, midpoint) on exact subintervals. jk(i) selects arcs[i]."""
    l,r=rat(l),rat(r)
    check(l<=r and step>0,'endpoints')
    edges={l,r}|{rat(x) for x in cuts if l<x<r}
    for a in arcs:edges.update(a.edges(l,r))
    m=l
    while m+step<r:
        m+=step
        edges.add(m)
    edges=sorted(edges)
    out=scalar(0)
    for l0,r0 in zip(edges,edges[1:]):
        @lru_cache(maxsize=None)
        def jk(i=0,sign=1):return compose(sign,arcs[i],l0,r0)
        out+=f(variable(l0,r0),jk,(l0+r0)/2).integral()*(r0-l0)
    return out
c=hull(g(LAST)/LAST,G(LAST)/LAST)
C=J(7)-1
D0=2*g(Q(7,2));U0=2*G(Q(7,2))
D=2*g(4)-c;U=2*G(4)-c
mu=Q(25,128);a0=Q(19,96);a=Q(23,200);b=Q(357,1000)
H=2*G(Q(153,50))-c
Id=Arc()
def correction(jshift,low=Q(103,25)):
    def fun(t,f,_):
        return 4*(f(1)-f(1,-1))**2*t/(t-jshift)**2/f(0)
    return integrate(fun,low,6,[Id,Arc(-jshift,1,2)])
def delta():
    return integrate(lambda t,f,_:(f()-f(0,-1))/t,2,Q(103,50),[Id])*64/57
dh=delta()
HH=H-dh
def penalty(y):
    # Isolate the zero of y J(t)-4 by rigorous bisection.
    l,r=Q(103,25),Q(6)
    check((y*J(l)-4).bounds()[1]<0<(y*J(r)-4).bounds()[0],'root')
    for _ in range(36):
        m=(l+r)/2
        lo,hi=(y*J(m)-4).bounds()
        if lo>0:r=m
        elif hi<0:l=m
        else:break
    def f(t,j,_):return (y*j()-4)**2/(t*j())
    z=integrate(f,r,6,[Id])
    return z+hull(scalar(0),integrate(f,l,r,[Id]))
def oldtail():
    q0=Q(103,256)
    root=1-3*mu
    stop=Q(LAST-1,2*LAST-1)
    cross=Arc(1,-1,1,-2)
    def fun(u,j,v):
        k=(j()+j(0,-1)) if v<root else scalar(2)
        F=(j(1)+j(1,-1))/cross(u) if v<stop else hull(c,G(LAST)/LAST)
        h=k/(1-u)+F-c
        return h*(h-H)/(u*(1-u))
    return (integrate(fun,q0,stop,[Arc(1,-1,mu),cross],Q(1,100),[root])+
            integrate(fun,stop,Q(1,2),[],Q(1,100)))
def marked(l,r,m,n,z):
    # b(v)=m-n*v
    def f(v,j,_):return (j()+j(0,-1))/v/(m-n*v)
    return integrate(f,l,r,[Arc(m,-n,z)],Q(1,200))
def R_old():
    return (marked(a,mu,Q(1,2),Q(1,2),a)+marked(mu,Q(1,4),Q(57,64),Q(5,2),a)+marked(Q(1,4),b,Q(1,2),1,a))/2
def vol(z,w):
    check(2<=(1-z)/w<=3 and 1-2*w<=w,'triple range')
    return integrate(lambda v,j,_:(j()-1)/v/(1-v),z,1-2*w,[Arc(1,-1,w)],Q(1,200))
def old():
    report('C',C,'2.930216','2.930217')
    report('exp(-gamma)',c,'0.56145948','0.56145949')
    report('D0',D0);report('U0',U0)
    report('II failure',(D0/C)**2,'1.56454','1.56455')
    report('II F margin',D0-C*sqrtq('1.56'),'0.005')
    h=Q(31,5);v=Q(11,20)
    # log(1/v)=J(1+1/v)-1
    E=(16-4*h)*(J(1+1/v)-1)+(32-4*h)*(1-v)+8*(1-v*v)
    report('II pointwise',(h*U0+E)/C,'10.0726','10.073')
    report('III classical',(16+correction(1,5))/C,'5.48670','5.48671')
    report('D',D);report('U',U);report('H',H)
    e=correction(0)
    report('III no reciprocity',(H**2+e+oldtail())/C,'4.2830','4.28315')
    report('III H bound',(H**2+e)/C,'4.16884','4.16885')
    report('delta H',dh);report('H*',HH)
    report('III extended',(HH**2+e+dh*Q(3,25))/C,'4.1643','4.16440')
    y=Q('1.3155')
    pen=penalty(y)
    report('III failure',(2*y*D+pen)/C-y*y,'1.71169','1.71170')
    report('III energy',(2*(y-1)*D+pen)/C-y*y+1,'0.09550')
    report('III F margin',D-C*sqrtq('1.56'),'0.17315')
    P=integrate(lambda t,j,_: j(0,-1)**2/t/j(),1,6,[Id])
    report('parity +',1+(2*(1-K(7))+P)/C,'1.971001','1.971003')
    report('parity -',1+(-2*(1-K(7))+P)/C,'0.605941','0.605943')
    Da=2*g((1/a+1)/2)-c
    R=R_old()
    V=vol(a,b)
    report('D(a)',Da);report('R',R);report('V',V)
    report('III signed margin',Da-R-HH*V,'0.0472140946','0.0472140947')
    cw=-K(1/a)-integrate(lambda v,f,_:f(0,-1)/v/(1-v),a,b,[Arc(1,-1,a)],Q(1,200))/2
    report('signed major constant',cw,None,'0')
if __name__=='__main__':
    old()
