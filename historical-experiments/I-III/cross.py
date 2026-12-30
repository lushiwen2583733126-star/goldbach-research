from fractions import Fraction as Q
from math import factorial, comb, gcd, isqrt
from pathlib import Path
from itertools import product
import ast

def test(d,msg):
    if not d:
        raise ArithmeticError(msg)

def splitpower(a):
    # Direct substitution z=(t+1)/2 and z=(t-1)/2 into the powers. All coefficients
    # rescaled by 2**degree. Bound the variation by the sum of nonconstant magnitudes.
    n=len(a)-1
    x=[0]*(n+1)
    y=x.copy()
    for j in range(n+1):
        scale=a[j]<<(n-j)
        for i in range(j+1):
            z=scale*comb(j,i)
            x[i]+=z
            y[i]+=z if (j-i)%2==0 else -z
    return x,y

def coscheck(v):
    n=len(v)-1
    p=[v[0]]+[0]*n
    # Explicit polynomial coefficients, no recurrence.
    for j in range(1,n+1):
        for r in range(j//2+1):
            sign=1 if r%2==0 else -1
            p[j-2*r]+=v[j]*sign*(j*comb(j-r,r)*(1<<(j-2*r))//(j-r))
    test(sum(p)==2*sum(v)-v[0],"evaluation at 1")
    todo=[(p,0)]; visited=0; h=0
    while todo:
        a,k=todo.pop()
        if a[0]>sum(map(abs,a[1:])):
            visited+=1; h=max(h,k)
            continue
        test(a[0]>0 and k<40,"nonpositive or depth")
        for inner in splitpower(a):todo.append((inner,k+1))
    return visited,h

def compute(v,extra):
    # Integrate by Simpson on each linear knot interval.
    A=list(v)+[0]*70
    ans=Q(A[0],2)
    for j in range(32+extra*16):
        y0,y1=Q(A[j]),Q(A[j+1])
        u0,u1=Q(j,32),Q(j+1,32)
        if j>=32:
            u0,u1=Q(3,2)-u0,Q(3,2)-u1
        ans+=(y0*u0+(y0+y1)*(u0+u1)+y1*u1)/192
    return ans/10**7

def cosbd(t):
    upper=sum((-1)**j*t**(2*j)/factorial(2*j) for j in range(23))
    return upper-t**46/factorial(46), upper

def tbound():
    r=Q(2,17)
    a,b=Q(1),Q(3,2)
    for j in range(80):
        m=(a+b)/2
        lo,hi=cosbd(m)
        if lo>r:a=m
        elif hi<r:b=m
        else:raise ValueError('increase cosine precision')
    # Use T=angle-sin(2angle)/2 and monotonicity.
    sinlo=sum((-1)**j*(2*b)**(2*j+1)/factorial(2*j+1) for j in range(26))
    return b-sinlo/2

def test_arithmetic():
    from math import prod
    def mob(n):
        v=1
        d=2
        while d*d<=n:
            if n%d==0:
                n//=d
                if not n%d:return 0
                v=-v
            d+=1
        return v if n==1 else -v
    def tau(n):return sum(n%j==0 for j in range(1,n+1))
    def ram(r,a):
        d=gcd(a,r)
        return sum(m*mob(r//m) for m in range(1,d+1) if d%m==0)
    hits=0
    for r in range(1,40):
        units=[a for a in range(r) if gcd(a,r)==1]
        for j in range(-30,31):
            test(sum(ram(r,a+j) for a in units)==mob(r)*ram(r,j),'principal term')
            hits+=1
        for s in range(1,22):
            lcm=r*s//gcd(r,s)
            for j in [-2,0,1,5]:
                z=sum(ram(r,a)*ram(s,a+j) for a in range(lcm))
                test(z==lcm*ram(r,j)*(r==s),'orthogonality')
                hits+=1
        for H in range(1,15):
            test(sum(abs(ram(r,j)) for j in range(1,H+1))<=H*tau(r),'nonzero shift')
            hits+=1
    print("local identities",hits)

def test_grid():
    # Treat all binary subsets, including coincident summands and truncated last cells.
    n=11;k=2
    cells=[list(range(j,min(j+k,n))) for j in range(0,n,k)]
    total=0
    for lo,hi in [(5,7),(9,11),(12,14),(17,19),(3,3),(0,0),(20,20)]:
        edges=[(i,j) for i,a in enumerate(cells) for j,b in enumerate(cells)
            if a[0]+b[0]<=hi and a[-1]+b[-1]>=lo]
        for mask in range(1<<n):
            pop={j for j in range(n) if mask>>j&1}
            A=[pop.intersection(B) for B in cells]
            removed=set()
            for i,j in edges:
                removed.update(A[i] if len(A[i])<=len(A[j]) else A[j])
            P=sum(lo-2*k<=i+j<=hi+2*k for i in pop for j in pop)
            test(len(removed)**2<=P*len(edges),"ordered pair allocation")
            keep=pop-removed
            test(not any(lo<=i+j<=hi for i in keep for j in keep),"bad deletion")
            total+=1
    print("grid checks",total)

if __name__=="__main__":
    file=Path(__file__).resolve().parent.parent/'outputs'/'verify_goldbach.py'
    vals={s.targets[0].id:ast.literal_eval(s.value) for s in ast.parse(file.read_text(encoding='utf-8')).body if isinstance(s,ast.Assign) and isinstance(s.value,ast.Tuple)}
    T=tbound()
    print("T upper",float(T))
    for tag in ("WITH_TAIL","INNER_ONLY"):
        c=vals[tag]
        b=compute(c,tag=="WITH_TAIL")
        e=b*T*T*Q(289,868)
        test(e< (Q(4527,10000) if tag=="WITH_TAIL" else Q(503,1000)),"C upper")
        test(c[32]==-10**7 and max(c[32:])<=0,'knot signs')
        print(tag,coscheck(c), b,float(e))
    test_grid()
    test_arithmetic()
