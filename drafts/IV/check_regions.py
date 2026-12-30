"""Exact rational vertex checks for the ranges in A5-A7 and B1-B4.
No imported solver, no sampling. Variables are (v,w,eta), plus a constant term.
Checks affine inequalities. Does not prove the external analytic theorem.
"""
from fractions import Fraction as Q
from itertools import combinations
from math import prod
def require(flag,reason):
    if not flag: raise ArithmeticError(reason)
class Lin:
    def __init__(self,*args):
        if len(args)==1:args=(0,0,0,args[0])
        require(len(args)==4,'linear form')
        self.b=tuple(map(Q,args))
    def __add__(self,y):
        if not isinstance(y,Lin):y=Lin(y)
        return Lin(*(a+b for a,b in zip(self.b,y.b)))
    __radd__=__add__
    def __sub__(self,y):return self+(-y)
    def __rsub__(self,y):return -self+y
    def __mul__(self,y):return Lin(*(a*y for a in self.b))
    __rmul__=__mul__
    def __neg__(self):return self*(-1)
    def __truediv__(self,y):return self*Q(1,y)
    def __call__(self,x):return sum(u*v for u,v in zip(self.b,x+(1,)))
def point(eqs):
    m=[list(eq.b) for eq in eqs]
    for i in range(3):
        p=next((j for j in range(i,3) if m[j][i]),None)
        if p is None:return None
        m[i],m[p]=m[p],m[i]
        m[i]=[u/m[i][i] for u in m[i]]
        for j in range(3):
            if i!=j and m[j][i]:m[j]=[x-m[j][i]*y for x,y in zip(m[j],m[i])]
    return tuple(-m[i][-1] for i in range(3))
def corners(constraints):
    ans=set()
    for sub in combinations(constraints,3):
        p=point(sub)
        if p is not None and all(c(p)>=0 for c in constraints):ans.add(p)
    return sorted(ans)
v=Lin(1,0,0,0);w=Lin(0,1,0,0);eta=Lin(0,0,1,0);zero=Lin(0)
zeta=eta/100
theta=Q(7,32)
mu=Q(25,128); V1=Q(57,224);V2=Q(33,128);xpeak=Q(103,256)
small=Q(391,1000)
domains=0;points=0
def inspect(label,domain,d,parts,extra=()):
    global domains,points
    # domain consists entirely of closed half spaces, each bounded section compact
    pts=corners(list(domain)+[eta,Q(1,1000)-eta,w-zeta])
    require(any(x[2]>0 for x in pts),label+' unexpected empty domain')
    q,r,s=parts
    E=w+q+5*r+2*s
    conditions=[q,r,s,w-q-zeta,1-2*w-r-2*s-zeta,
                2-theta-E-zeta,2-2*theta*(w+s-r)-E-zeta,
                d-eta-q-r-s,q+r+s-d+eta,*extra]
    for p in pts:
        for j,c in enumerate(conditions):
            require(c(p)>=0,f'{label}: condition {j} violated at {p} ({c(p)})')
    domains+=1;points+=len(pts)
    print(label.ljust(39),len(pts),'vertices')
def run():
    global domains,points
    domains=points=0
    # In the tag-first case a product of one or two prime tags is put in q.
    dlow=(1+v)/2
    dmid=Q(57,64)-3*v/2
    dhi=Q(19,16)-8*v/3
    first=lambda d:(w-zeta,v,d-v-eta-w+zeta)
    whole=lambda d:(d-v-eta,v,zero)
    split=lambda d:(w-zeta,d-w-eta+zeta,zero)
    for name,l,r,d in [('A.low',0,mu,dlow),('A.mid',mu,Q(1,4),dmid)]:
        dom=[v-l,r-v,small-w];b=d-v
        inspect(name+'/tag 2',dom+[b-eta-w],d,first(d))
        if l==mu:
            inspect(name+'/tag 1',dom+[w-b+eta],d,split(d),[w-zeta-v])
    # B3 first segment. Covers w <= b-eta, w < v+2*zeta otherwise, then the complement.
    d=dmid;b=d-v
    dom=[v-Q(1,4),V1-v,small-w]
    inspect('B3a/standard',dom+[b-eta-w],d,first(d))
    inspect('B3a/critical left',dom+[w-b+eta,v+2*zeta-w,b-eta+zeta-w],d,first(d))
    inspect('B3a/critical right',dom+[w-b+eta-zeta,v+2*zeta-w],d,whole(d))
    inspect('B3a/tag 1',dom+[w-b+eta,w-v-2*zeta],d,split(d),[w-zeta-v])
    # B3 second segment. In the uncovered gap one must use the HB slot analysis.
    d=dhi;b=d-v
    dom=[v-V1,V2-v]
    inspect('B3b/short 1',dom+[d/2+eta/4-w,b-eta+zeta-w],d,first(d))
    inspect('B3b/short 2',dom+[d/2+eta/4-w,w-b+eta-zeta],d,whole(d))
    inspect('B3b/medium',dom+[small-w,w-v-2*zeta],d,split(d),[w-zeta-v])
    # 0.45 instead of 0.50 absorbs dyadic endpoint errors for large N.
    dom3=dom+[w-Q(48,100),1-d-Q(45,100)*eta-w]
    inspect('B3b/third slot split',dom3+[d-eta+zeta-w],d,split(d),[w-zeta-v])
    inspect('B3b/third slot full modulus',dom3+[w-d+eta-zeta],d,(d-eta,zero,zero))
    # B4 directly uses the well-factorable weight, with no external tag.
    for tag,l,r,d in [('left',Q(357,1000),xpeak,Q(57,160)+3*w/5),
                      ('right',xpeak,Q(431,1000),1-w)]:
        inspect('B4/'+tag,[w-l,r-w,v,1-v],d,split(d))
    require(2*small+Q(1,4)>1 and 1-2*V2-Q(1,1000)>Q(48,100),'HB3 cutoff')
    require(1-V2-Q(1,1000)>Q(73,100) and 3*V2+Q(1,1000)<1,'HB2 cutoff')
    require(2*Q(23,200)<Q(31,128),'sieve limit')
    require(Q(25,112)+Q(1,10)+Q(9,1000)<Q(39,100),'reciprocity')
    require(2*Q(1,7)<(1-Q(1,7))/2-Q(1,1000),'place second tag after m')
    print('OK:',domains,'domains,',points,'domain-vertex pairs')
if __name__=='__main__':run()
