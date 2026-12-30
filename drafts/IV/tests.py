"""Finite adversarial checks. These do not prove asymptotic claims."""
from fractions import Fraction as Q
from math import gcd,isqrt
from collections import Counter
def check(ok,msg):
    if not ok: raise ArithmeticError(msg)
def sieve(n):
    a=list(range(n+1))
    for p in range(2,isqrt(n)+1):
        if a[p]==p:
            for j in range(p*p,n+1,p):
                if a[j]==j:a[j]=p
    return a
def factors(v,small):
    a=[]
    while v>1:
        p=small[v];a.append(p);v//=p
    return a
def shapes():
    # Discrete exponent multisets crossing a and b. Use sum <1, necessary for m<=N/2.
    pool=[115,116,120,143,190,240,285,286,287,298,310,333,334,356,357,358,375,400,428,480,588,640,700,875]
    count=zero=minus=0
    for k in range(2,9):
        def grow(pos,rem,t):
            nonlocal count,zero,minus
            if len(t)==k:
                if rem>=11:return
                count+=1
                j=sum(x<357 for x in t)
                w2=2-j
                loss=int(k==3 and t[1]>=357 and t[0]<357)
                check((1-(-1)**k)*w2<=2*loss,'signed comparison')
                check(k!=3 or j>0,'three large factors')
                check(k<5 or j>=3,'five factors')
                zero+=int(w2==0);minus+=int(w2<0)
                return
            for i in range(pos,len(pool)):
                x=pool[i]
                if x*(k-len(t))>=rem:break
                grow(i,rem-x,t+(x,))
        grow(0,1000,())
    check(min(zero,minus)>0,'coverage')
    print('factor shapes, zero and negative W:',count,zero,minus)
def finite():
    Nlist=[450,1008,4096,8190,32768,46656,99990,131072,196608,300030]
    small=sieve(max(Nlist))
    npos=0;strict=0;classes=0;witness=None
    def ceil_root(t,k):
        lo=0; hi=1
        while hi**k<t:hi*=2
        while hi>lo+1:
            mid=(lo+hi)//2
            if mid**k<t:lo=mid
            else:hi=mid
        return hi
    for N in Nlist:
        A=ceil_root(N**23,200);B=ceil_root(N**357,1000)
        check((A-1)**200<N**23<=A**200 and (B-1)**1000<N**357<=B**1000,'threshold')
        z=7 # finite illustration of the zero pattern, not the asymptotic cutoff
        for m in range(N//3+1,N//2+1):
            npos+=1
            f=factors(m,small)
            prime=int(len(f)==1);sg=(-1)**len(f)
            j=sum(p<B for p in f)
            rough=int(f[0]>=A)
            wt=rough*(2-j)
            loss=rough*int(len(f)==3 and f[0]<B<=f[1])
            diff=4*prime+2*loss-wt*(1-sg)
            check(diff>=0,'sign on integer')
            check(prime*(2+sg*wt)==0,'prime cancellation')
            direct=0 if prime or not rough else (j if len(f)%2 else 4-j)
            check(2*rough+sg*wt==direct,'Z')
            if diff:strict+=1
            if len(f)>=2 and j!=len(set(p for p in f if p<B)) and diff and witness is None:
                witness=N,m,f
            right=N-m
            if small[right]>z and gcd(m,N)==1:
                classes+=1
                check(not(prime and sg==1),'adversarial model fails')
    check(strict>0 and witness is not None,'missing witnesses')
    print('integer positions, strict, surrogate support universe:',npos,strict,classes)
    print('repeated-factor witness (N,m,factors):',witness)
def lift():
    # Check reduced denominators and the exceptional-character multiplicities.
    seen=set();n=0
    for q in [11,13,17,19,23]:
        for d in range(1,11):
            for a in range(d):
                if gcd(a,d)>1:continue
                points=[Q(a+h*d,q*d) for h in range(q)]
                check(sum(x.denominator==d for x in points)==1,'ordinary lift')
                extra=[x for x in points if x.denominator!=d]
                check(all(x.denominator==q*d and x not in seen for x in extra),'extra lift')
                seen.update(extra)
    for s in range(1,35):
        for a in range(s):
            if gcd(a,s)>1:continue
            for r in range(1,39):
                u=gcd(s,r)
                red=Counter(gcd(a*(r//u)+h*(s//u),s*r//u) for h in range(r))
                for d,k in red.items():
                    check(r%d==0 and k<=r//d,'fraction multiplicity')
                    n+=k
    print('distinct extra lifts, reduced-fraction samples:',len(seen),n)
def negative_controls():
    # A signed negative weight cannot be replaced by its absolute value.
    # At a triple with all exponents small, such a replacement gives 2W=1 without loss.
    w2=2-3
    check(w2<=0<abs(w2),'negative control')
    # In the limiting third-slot branch of B3 the formal two-bin split can be impossible.
    eps=Q(1,1000); d=Q(1,2); w=d-eps/2
    check(d-eps-w+eps/100<0 and 2*w<1 and d-eps<w-eps/100,'third slot guard')
    small=sieve(452)
    check(small[452-175]==277 and factors(175,small)==[5,5,7] and
          5**200>=452**23 and 7**1000<452**357,'reflected witness')
    print('negative controls: wrong absolute value (N=452,m=175), negative bin exponent detected')
if __name__=='__main__':
    shapes();finite();lift();negative_controls()
