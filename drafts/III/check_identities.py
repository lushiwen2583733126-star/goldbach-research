"""与积分证书独立的有限检验。运行 python check_identities.py。
只检查整数恒等式、转置计数以及有限傅里叶代数。不是素数分布的证明。
"""
from math import isqrt, gcd
from collections import Counter
from fractions import Fraction as Q

def insist(ok,msg):
    if not ok: raise ArithmeticError(msg)

def least_table(n):
    p=list(range(n+1))
    for j in range(2,isqrt(n)+1):
        if p[j]==j:
            for k in range(j*j,n+1,j):
                if p[k]==k:p[k]=j
    return p

def split(n,least):
    out=[]
    while n>1:
        out.append(least[n])
        n//=out[-1]
    return out

def threshold(N,r,s):
    # 最小的正整数 k 使 k**s >= N**r。
    x=N**r
    a,b=0,1
    while b**s < x:b*=2
    while b-a>1:
        t=(a+b)//2
        if t**s>=x:b=t
        else:a=t
    return b

def finite(N,p):
    z=threshold(N,1,7)
    za=threshold(N,23,200)
    zb=threshold(N,357,1000)
    top=isqrt(N//3)
    g={}
    parity=Counter()
    hit_count=0
    lhs=rhs=total=lost=0
    for m in range(N//3+1,N//2+1):
        fac=split(m,p); k=len(fac)
        prime=int(p[m]==m)
        eta=int(p[N-m]==N-m)
        if prime and eta:hit_count+=1
        if k>=2 and z<=fac[0]<=top:
            q=fac[0]
            g.setdefault(q,[]).append((m//q,eta))
        l=(-1)**k
        B=sum(x<zb for x in fac)
        w2=(2-B)*int(fac[0]>=za)
        # Q 的定义直接按有序三元组的大小判定，独立于符号算式。
        sector=int(k==3 and za<=fac[0]<zb<=fac[1])
        left=4*prime
        right=w2*(1-l)-2*sector
        insist(left>=right,("weighted sign",N,m,fac))
        parity[(l, (w2>0)-(w2<0), int(sector))]+=1
        lhs+=eta*left
        rhs+=eta*right
        total+=1
        lost+=int(left>right)
    insist(lhs==4*hit_count and lhs>=rhs,"signed sum")
    # 用独立的 r 扫描与按 m 分组进行对照。直接数有序非对角对，
    # 归一化先用整数命中指示，实际对数在两处相同。
    raw=Q(0);sq=Q(0);diag=Q(0)
    for q in range(z,top+1):
        if p[q]!=q:continue
        rows=[(r,int(p[N-q*r]==N-q*r)) for r in range(N//(3*q)+1,N//(2*q)+1) if p[r]>=q]
        insist(g.get(q,[])==rows,("grouping",N,q))
        if not rows:continue
        h=[r for r,x in rows if x]
        b=len(rows)
        raw+=Q(sum(1 for r in h for t in h if r!=t),b)
        sq+=Q(len(h)**2,b)
        diag+=Q(len(h),b)
    insist(raw==sq-diag,"diagonal")
    return total,lost,hit_count,len(g),parity

def frequencies():
    # 若 n>4PZ，碰撞等价于同一有理数。下列例子也覆盖合数模数。
    pairs=collisions=0
    for n,P,Z in [(121,7,4),(187,10,4),(401,12,8),(899,17,12),(10403,5,40)]:
        v=Counter(); w=Counter()
        for p in range(P,2*P):
            if gcd(p,n)>1 or any(p%t==0 for t in range(2,isqrt(p)+1)):continue
            for h in range(-Z,Z+1):
                if h==0:continue
                v[(h*pow(p,-1,n))%n]+=1
                w[Q(h,p)]+=1
        insist(n>4*P*Z and sorted(v.values())==sorted(w.values()),"ratio collision")
        if Z>P:
            insist(max(v.values())>1,"must exercise collisions")
        collisions+=sum(x*x for x in v.values())
        for d in range(2,90):
            if gcd(d,n)!=1:continue
            # 两个加性角色的互反关系，模 1 检验。
            insist((Q(pow(n,-1,d),d)+Q(pow(d,-1,n),n)-Q(1,n*d))%1==0,"reciprocity")
            pairs+=1
    return pairs,collisions

def main():
    tests=[60,128,210,420,990,2048,2310,5040,9998,30030,65536,100000,210210,360360,600600,720720,1000000]
    p=least_table(max(tests))
    sums=Counter()
    for N in tests:
        count,lost,hits,rows,pat=finite(N,p)
        sums.update(dict(positions=count,strict=lost,hits=hits,groups=rows,triples=sum(t for (_,_,tri),t in pat.items() if tri)))
    insist(sums["strict"]>0 and sums["triples"]>0,"need nontrivial tests")
    print("N samples:",len(tests),"max",max(tests))
    print(dict(sums))
    print("reciprocity samples, collision second moment:",frequencies())
    print("OK")

if __name__=="__main__":
    main()
