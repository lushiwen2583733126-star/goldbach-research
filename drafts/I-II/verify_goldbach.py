# -*- coding: utf-8 -*-
"""短区间哥德巴赫研究笔记的有限算术证书，Python 3.9+，只用标准库。

用法  python verify_goldbach.py
可选  python verify_goldbach.py --self-test --cross-check
核验有限常数与多项式，并可抽查局部恒等式与删点计数，不核验解析引理、RH 或强猜想。
检查无外部文件、网络和浮点数依赖。系数是待检验的证书，来源见文末。
"""
from fractions import Fraction as Q
from decimal import Decimal, localcontext
from math import comb, factorial, isqrt, gcd
import sys

# W 在 j/32 处取 c[j]/10^7，未列项为零。偶延拓，相邻节点线性插值。
WITH_TAIL = (
    20196103, 20042824, 19597324, 18889293, 17951732, 16819927, 15529957, 14116239,
    12612716, 11053409, 9470813, 7892286, 6338707, 4826704, 3368746, 1973194,
    648611, -594456, -1748928, -2816404, -3804803, -4724249, -5586879, -6402373,
    -7169908, -7878809, -8514527, -9061748, -9506161, -9834223, -10033023, -10091204,
    -10000000, -9759569, -9383967, -8893642, -8308853, -7651224, -6942077, -6198633,
    -5436016, -4671175, -3923365, -3211622, -2553065, -1962440, -1450143, -1020775,
    -674755, -410130, -221948, -100848, -33983, -6235, 0, 0,
    0, 0, -50, 0, 0, 0, -16, 0,
    0, -186, -206, 0, 0, 0, 0, -1803,
    -7792, -18665, -33149, -49137, -64088, -75041, -79714, -77716,
    -70337, -59407, -46459, -32841, -19935, -9214, -2394, 0,
    0, -108, 0, 0, -16,
)
INNER_ONLY = (
    20310036, 19982688, 19284212, 18267764, 16986191, 15521522, 13940848, 12282041,
    10587435, 8890742, 7227730, 5651272, 4235143, 2991961, 1875397, 873436,
    12987, -814855, -1649994, -2474991, -3292426, -4132587, -4999443, -5859595,
    -6687731, -7465446, -8176601, -8803821, -9332458, -9739249, -9996583, -10088340,
    -10000000, -9526525, -8850872, -8020685, -7078535, -6094993, -5124978, -4189528,
    -3311520, -2501442, -1767867, -1135356, -649615, -320454, -111083, 0,
    0, 0, 0, 0, 0, 0, 0, 0,
    0, 0, 0, 0, 0, 0, 0, 0,
    0, -66748, -156467, -258869, -366549, -461226, -530057, -573917,
    -592909, -592481, -579483, -554065, -507079, -435624, -350106, -258848,
    -156979, -84402, -34903, -8003,
)
GRID = 32
SCALE = 10**7


def require(check, note):
    if not check:
        raise ArithmeticError(note)


def readable(q):
    with localcontext() as ctx:
        ctx.prec = 20
        return str(Decimal(q.numerator) / Decimal(q.denominator))


def chebyshev_power(c):
    """P(2u-1)=c0+2 sum c[j] T_j(2u-1)，返回升幂整数系数。"""
    p, now, prev = [c[0]] + [0] * (len(c) - 1), [-1, 2], [1]
    for a in c[1:]:
        for j, x in enumerate(now):
            p[j] += 2*a*x
        nxt = [0]*(len(now)+1)
        for j, x in enumerate(now):
            nxt[j] -= 2*x
            nxt[j+1] += 4*x
        for j, x in enumerate(prev):
            nxt[j] -= x
        prev, now = now, nxt
    return p


def bernstein(p):
    """[0,1] 上的 Bernstein 系数统一乘以次数的阶乘。"""
    n = len(p)-1
    scaled = [pk*factorial(k)*factorial(n-k) for k, pk in enumerate(p)]
    return [sum(comb(i,k)*scaled[k] for k in range(i+1)) for i in range(n+1)]


def bisect(poly):
    """de Casteljau 对半分割。两侧系数都已乘 2^n 以保持整数。"""
    n = len(poly)-1
    left, right = [], []
    row = list(poly)
    for j in range(n+1):
        left.append(row[0] << (n-j))
        right.append(row[-1] << (n-j))
        row = [x+y for x,y in zip(row,row[1:])]
    return left, right[::-1]


def certify_positive(c):
    """每片的 Bernstein 系数均为正才通过。深度保护只会使检查失败。"""
    poly = bernstein(chebyshev_power(c))
    pending = [(poly,0)]
    count, deepest, bound, degree = 0, 0, None, len(c)-1
    while pending:
        row, depth = pending.pop()
        low = min(row)
        if low > 0:
            q = Q(low, factorial(degree) << (degree*depth))
            bound = q if bound is None else min(bound,q)
            count += 1
            deepest = max(deepest,depth)
            continue
        require(row[0] > 0 and row[-1] > 0, "非正的端点值")
        require(depth < 36, "未能证明全区间严格为正")
        for part in bisect(row):
            pending.append((part,depth+1))
    return count, deepest, bound


def integrate_product(x,y,u,v,n):
    """宽 1/n 的一段上，两条直线端值分别是 (x,y) 和 (u,v)。"""
    return (2*x*u+x*v+y*u+2*y*v)/(6*n)


def spectral(c,n,den,outer):
    require(n%2 == 0 and len(c)>n and c[n] == -den and den>0, "W(1) 归一化失败")
    require(all(x<=0 for x in c[n:]), "W 在 [1,∞) 存在正值")
    def val(k):
        return Q(c[k],den) if k<len(c) else Q(0)
    b = val(0)/2
    for i in range(n):
        b += integrate_product(val(i),val(i+1),Q(i,n),Q(i+1,n),n)
    if outer:
        for i in range(n,3*n//2):
            b += integrate_product(val(i),val(i+1),
                                   Q(3,2)-Q(i,n),Q(3,2)-Q(i+1,n),n)
    return b


def atan_interval(q,terms=26):
    require(0<q<1 and terms%2==0, "反正切截断条件")
    partial=sum((-1)**j*q**(2*j+1)/(2*j+1) for j in range(terms))
    return partial,partial+q**(2*terms+1)/(2*terms+1)


def geometry():
    """Machin 恒等式，arcsin 正项级数的几何尾界及整平方根夹逼。"""
    al,ah=atan_interval(Q(1,5))
    bl,bh=atan_interval(Q(1,239))
    halfpi_lo,halfpi_hi=8*al-2*bh,8*ah-2*bl
    r=Q(2,17)
    n=18
    asin_lo=sum(Q(comb(2*j,j),4**j*(2*j+1))*r**(2*j+1) for j in range(n))
    asin_hi=asin_lo+r**(2*n+1)/(1-r*r)
    unit=10**34
    m=isqrt(285*unit*unit)
    tlo=halfpi_lo-asin_hi-Q(2*(m+1),289*unit)
    thi=halfpi_hi-asin_lo-Q(2*m,289*unit)
    require(0<tlo<thi and thi-tlo<Q(1,10**30),"几何常数夹逼失败")
    a=Q(34,15)
    f=a*a/2-(a-1)**2
    require(f==Q(217,225) and f/(2*a)==Q(217,1020),"系数化简失败")
    return Q(289,868)*tlo*tlo,Q(289,868)*thi*thi


def verify(name,c,n,den,outer,limit):
    leaves,depth,lower=certify_positive(c)
    b=spectral(c,n,den,outer)
    lo,hi=geometry()
    require(b>0 and hi*b<limit, "结论所需的严格上界未通过")
    print(name)
    print(f"  degree={len(c)-1}, pieces={leaves}, depth={depth}, P/scale >= {readable(lower/den)}")
    print(f"  B = {b}   (~{readable(b)})")
    print(f"  C* ~ {readable(hi*b)}  < {limit}   [exact rational check]")
    return b,hi*b


def self_test():
    # 低次恒等式、负例及随机可复现的有理点评估，独立检查基底变换。
    import random
    rng=random.Random(1742)
    for c in [(5,-2,1),WITH_TAIL,INNER_ONLY]:
        n=len(c)-1
        row=bernstein(chebyshev_power(c))
        left,right=bisect(row)
        for _ in range(10):
            u=Q(rng.randrange(201),200)
            z=2*u-1
            t0,t1=Q(1),z
            expected=Q(c[0])
            for a in c[1:]:
                expected+=2*a*t1
                t0,t1=t1,2*z*t1-t0
            coeff,v=(left,2*u) if u<=Q(1,2) else (right,2*u-1)
            check=sum(x*comb(n,i)*v**i*(1-v)**(n-i) for i,x in enumerate(coeff))
            require(check==expected*(factorial(n)<<n),"分割恒等式不符")
    for bad in [(1,1),(1,0,1),tuple([WITH_TAIL[0]-100000]+list(WITH_TAIL[1:]))]:
        try:
            certify_positive(bad)
        except ArithmeticError:
            continue
        raise ArithmeticError("反例未被拒绝")
    print("Self-test passed. Basis identities and negative controls checked.")


def splitpower(a):
    # 将 z=(t±1)/2 代入幂级数，统一乘 2**次数，以非常数项系数的绝对值和控制波动。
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
    # 使用显式多项式系数，避开切比雪夫递推。
    for j in range(1,n+1):
        for r in range(j//2+1):
            sign=1 if r%2==0 else -1
            p[j-2*r]+=v[j]*sign*(j*comb(j-r,r)*(1<<(j-2*r))//(j-r))
    require(sum(p)==2*sum(v)-v[0],"evaluation at 1")
    todo=[(p,0)]; visited=0; h=0
    while todo:
        a,k=todo.pop()
        if a[0]>sum(map(abs,a[1:])):
            visited+=1; h=max(h,k)
            continue
        require(a[0]>0 and k<40,"nonpositive or depth")
        for inner in splitpower(a):todo.append((inner,k+1))
    return visited,h

def compute(v,extra):
    # 每段用 Simpson 公式对二次多项式精确积分。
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
    # 用 T=角度-sin(2×角度)/2 的单调性给出另一套严格上界。
    sinlo=sum((-1)**j*(2*b)**(2*j+1)/factorial(2*j+1) for j in range(26))
    return b-sinlo/2

def test_arithmetic():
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
            require(sum(ram(r,a+j) for a in units)==mob(r)*ram(r,j),'principal term')
            hits+=1
        for s in range(1,22):
            lcm=r*s//gcd(r,s)
            for j in [-2,0,1,5]:
                z=sum(ram(r,a)*ram(s,a+j) for a in range(lcm))
                require(z==lcm*ram(r,j)*(r==s),'orthogonality')
                hits+=1
        for H in range(1,15):
            require(sum(abs(ram(r,j)) for j in range(1,H+1))<=H*tau(r),'nonzero shift')
            hits+=1
    print("local identities",hits)

def test_grid():
    # 穷举 11 个点的所有子集，包括重复加数和末格不满的情形。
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
            require(len(removed)**2<=P*len(edges),"ordered pair allocation")
            keep=pop-removed
            require(not any(lo<=i+j<=hi for i in keep for j in keep),"bad deletion")
            total+=1
    print("grid checks",total)

def cross_check():
    T=tbound()
    for c,tag,limit in ((WITH_TAIL,True,Q(4527,10000)),
                        (INNER_ONLY,False,Q(503,1000))):
        leaves,depth=coscheck(c)
        b=compute(c,int(tag))
        require(b==spectral(c,GRID,SCALE,tag),"两种谱积分计算不一致")
        crit=b*T*T*Q(289,868)
        require(crit < limit,"第二套常数上界未通过")
        print(f"Power bounds: {leaves} pieces, depth {depth}, B={b}, C* < {limit}")
    test_grid()
    test_arithmetic()
    print("Cross-check passed. The finite examples do not prove an asymptotic estimate.")


def main():
    if "--self-test" in sys.argv:
        self_test()
    if "--cross-check" in sys.argv:
        cross_check()
    lo,hi=geometry()
    print("Geometry factor ~",readable(hi))
    # 手算参照的多项式为 2(1-cos(2 theta))，允许取零。
    # g(t)=(1-2|t|)+, W=2g-g(t-1)-g(t+1), grid=2.
    hand=(2,0,-1)
    require(spectral(hand,2,1,False)==Q(7,8),"手算内侧")
    require(spectral(hand,2,1,True)==Q(19,24),"手算含外侧")
    print("Hand comparison B = 7/8 or 19/24.")
    verify("Inner only",INNER_ONLY,GRID,SCALE,False,Q(503,1000))
    b,crit=verify("Inner + outer",WITH_TAIL,GRID,SCALE,True,Q(4527,10000))
    kappa=Q(217,1020)*(1-2*crit)
    require(kappa>Q(1,50),"长度为半个对数平方的删点下界")
    print("At C=1/2, deletion threshold > 1/50. Lower estimate ~",readable(kappa))
    print("PASS. Finite inequalities only. No proof checker for the analytic part.")


if __name__=="__main__":
    main()
