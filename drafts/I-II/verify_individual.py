"""指定偶数判据的有限复算，Python 3.9+ 标准库。
运行 python verify_individual.py
本文件没有证明任何渐近估计，也没有把有限试验当作未证条件的证据。
"""
from fractions import Fraction as Q
from math import isqrt, gcd
from decimal import Decimal, localcontext


def check(ok, msg):
    if not ok:
        raise ArithmeticError(msg)


def show(x):
    with localcontext() as c:
        c.prec = 15
        return Decimal(x.numerator)/Decimal(x.denominator)


def ln(x):
    # 对 x>1 使用 log x = 2 atanh((x-1)/(x+1))。
    check(x > 1, "log domain")
    z = (x-1)/(x+1)
    n = 48
    v = 2*sum(z**(2*k+1)/(2*k+1) for k in range(n))
    return v, v + 2*z**(2*n+1)/((2*n+1)*(1-z*z))


def sqrt_bounds(x):
    s = 10**30
    r = isqrt(x.numerator*s*s//x.denominator)
    return Q(r,s), Q(r+1,s)


def buchstab(steps=100000):
    """J(u)=u omega(u), J(1..2)=1。
    在每个开单位段上有 J<=u, |J'|<=1, |J''|<=2。
    因此 (J(t)/t) 二阶导数绝对值至多 6，各端取段内单侧值。
    每小格梯形余项 <= 6/(12*steps**3)。所有量带上下界。
    """
    m=steps
    scale=10**22
    err=(scale+2*m**3-1)//(2*m**3)
    lo=[scale]*(m+1)
    hi=[scale]*(m+1)
    for start in range(1,6):
        # 已知 [start,start+1]，推到 [start+1,start+2]。
        low=[lo[-1]]
        high=[hi[-1]]
        for i in range(m):
            j=start*m+i
            d=2*j*(j+1)
            low.append(low[-1]+(lo[i]*(j+1)+lo[i+1]*j)//d-err)
            high.append(high[-1]+(hi[i]*(j+1)+hi[i+1]*j+d-1)//d+err)
        lo,hi=low,high
    return Q(lo[-1],scale),Q(hi[-1],scale)


def sieve_upper():
    # 对 log(1+t)/(2+t) 逐项相乘积分。系数绝对值 <=1。
    n=72
    val=Q(0)
    coeff=Q(0)
    for k in range(1,n+1):
        coeff=coeff/2+Q(1,2*k)
        val+=(-1)**(k-1)*coeff/((k+1)*2**(k+1))
    tail=Q(1,2**n)
    return 4*(1+val-tail),4*(1+val+tail)


def constants():
    a,b,t=Q(1,100),Q(61,250),Q(1,10000)
    rho=3*(1+t)-2/(1+t)
    first=1/b-a/b**2
    price=(1/b-1)*rho
    gap=first-price*sqrt_bounds(Q(8,5))[1]
    check(2*b+a<Q(1,2) and gap>Q(9,1000),"first margin")
    print("I. H(0.01,0.0001,1.6), conditional lower bound:",show(gap))
    print("   critical K for these parameters:",show((first/price)**2))
    c,d=(t-1 for t in buchstab())
    l,h=(4*t for t in ln(Q(5,2)))
    u,w=sieve_upper()
    check(Q(2930216,10**6)<c<d<Q(2930217,10**6),"C0")
    check(Q(4186441,10**6)<u<w<Q(4186442,10**6),"U0")
    check(Q(3665162,10**6)<l<h<Q(3665163,10**6),"D0")
    print("II. C0 between",show(c),"and",show(d))
    print("    D0, U0 approximately",show(l),show(u))
    check((l/d)**2>Q(156454,100000),"counterexample threshold")
    gap2=l-d*sqrt_bounds(Q(156,100))[1]
    share=(l/d-Q(6,5))/Q(34,5)
    check(gap2>Q(5,1000) and share>Q(7,1000),"second margin")
    k=Q(31,5)
    v=k/4-1
    check(1-4/k>Q(1,3),"tail changes to prime rows")
    e=(16-4*k)*ln(1/v)[0]+(32-4*k)*(1-v)+8*(1-v*v)
    bound=(k*w+e)/c
    check(bound<Q(10073,1000),"upper bound")
    print("    lower estimate for T under failure:",show((l/d)**2))
    print("    conditional margin at 1.56:",show(gap2))
    print("    forced mass above 1.2:",show(share))
    print("    upper estimate for T:",show(bound))


def finite_checks():
    # 精确枚举局部同余，直接核对 C_p(1,1) 及斜率平均。
    primes=[p for p in range(2,114) if all(p%k for k in range(2,isqrt(p)+1))]
    count=0
    for p in primes:
        for a in (0,1):
            if a and p==2:
                continue
            e=sum((1+Q(1-p*(j==0),p-1))**2 for j in range(p) if j!=a)/(p-1)
            sig=Q(p,p-1) if not a else Q(p*(p-2),(p-1)**2)
            check((1-Q(1,p))*e == sig,"local Euler product")
            vals=Q(0)
            for r in range(1,p):
                roots={0,a*pow(r,-1,p)%p}
                for s in range(1,p):
                    nu=len(roots|{a*pow(s,-1,p)%p})
                    vals+=Q((p-nu)*p*p,(p-1)**3)
                    count+=1
            check(vals/(p-1)**2==sig*sig,"slope average")
    # 直接核对 h_d 分解，以及 q 整除时的截断区间恒等式。
    def mu(n):
        value=1
        for p in primes:
            if n%p==0:
                if n%(p*p)==0:
                    return 0
                value=-value
        return value
    phi=[0]+[sum(gcd(i,d)==1 for i in range(1,d+1)) for d in range(1,114)]
    for R in (4,10,17,32,60):
        coeff=[Q(0)]+[Q(mu(d)*d,phi[d])*sum(Q(mu(j)**2,phi[j]) for j in range(1,R//d+1) if gcd(j,d)==1)
            for d in range(1,R+1)]
        for m in range(2,401):
            hd=[Q(0)]
            for d in range(1,R+1):
                w=Q(mu(d)**2)
                for p in primes:
                    if d%p==0:
                        w*=Q(1-p*(m%p==0),p-1)
                hd.append(w)
            check(sum(hd)==sum(coeff[k] for k in range(1,R+1) if m%k==0),"weight identity")
            for q in primes:
                if m%q==0:
                    check(sum(hd)==sum(hd[k] for k in range(R//q+1,R+1) if k%q),"cutoff")
                    count+=1
    print("    local and cutoff cases:",count)


if __name__=="__main__":
    constants()
    finite_checks()
    print("PASS: finite checks only. The two sufficient estimates are unproved.")
