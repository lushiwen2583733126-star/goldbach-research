"""第三稿数值证书。Python 3.9 以上，只需标准库。
python verify_nextstep.py             默认步长 1/64000
python verify_nextstep.py 128000      更细网格，约需两倍内存
这里不检验算术级数分布、筛法或极限论证。所有最终判定以整数完成。
"""
from array import array
from decimal import Decimal, localcontext
from sys import argv
from math import isqrt

S = 10**16
n = int(argv[1]) if len(argv) == 2 else 64000
if n < 64000 or n % 32000 != 0:
    raise ValueError("网格数须不小于 64000 且能被 32000 整除，使 25/128、103/256、0.115 和 0.357 均落在格点")
HORIZON = 11

def ceil(p, d):
    return -(-p // d)

def req(t, msg):
    if not t:
        raise ArithmeticError(msg)

def fmt(x):
    with localcontext() as ctx:
        ctx.prec = 28
        return format(Decimal(x) / S, ".12f")

def emit(label, lo, hi, a=None, b=None):
    req(lo <= hi, "反向区间 " + label)
    if a is not None:
        req(lo > int(Decimal(str(a))*S), "下界过窄 " + label)
    if b is not None:
        req(hi < int(Decimal(str(b))*S), "上界过窄 " + label)
    print(f"{label:31s} [{fmt(lo)}, {fmt(hi)}]")

def delay():
    # 索引 i 对应 t=i/n。J'=J(t-1)/(t-1), K'=-K(t-1)/(t-1)。
    # 开单位段内，(J/t)'' 和 (K/t)'' 均不超过 6（绝对值）。
    j0,j1,k0,k1 = [array('q',[0])*n + array('q',[S])*(n+1) for _ in range(4)]
    err = ceil(S, 2*n**3)
    for j in range(n,(HORIZON-1)*n):
        d = 2*j*(j+1)
        def trap(f):
            return (j+1)*f[j]+j*f[j+1]
        j0.append(j0[-1]+trap(j0)//d-err)
        j1.append(j1[-1]+ceil(trap(j1),d)+err)
        k0.append(max(0,k0[-1]-ceil(trap(k1),d)-err))
        k1.append(min(k1[-1],k1[-1]-trap(k0)//d+err))
    return j0,j1,k0,k1

j0,j1,k0,k1=delay()
def G0(i): return j0[i]+k0[i]
def G1(i): return j1[i]+k1[i]
def g0(i): return j0[i]-k1[i]
def g1(i): return j1[i]-k0[i]

c0,c1 = g0(HORIZON*n)//HORIZON,ceil(G1(HORIZON*n),HORIZON)
C0,C1 = j0[7*n]-S,j1[7*n]-S
D0,D1 = 2*g0(4*n)-c1,2*g1(4*n)-c0
U0,U1 = 2*G0(4*n)-c1,2*G1(4*n)-c0
H0,H1 = 2*G0(153*n//50)-c1,2*G1(153*n//50)-c0
old0,old1 = 2*G0(7*n//2),2*G1(7*n//2)
print("grid =",n,"; displayed decimals rounded. Tests use the exact endpoints.")
emit("C",C0,C1,"2.930216","2.930217")
emit("exp(-gamma)",c0,c1,"0.5614594","0.5614596")
emit("D",D0,D1,"3.832989","3.832991")
emit("U",U0,U1,"4.027422","4.027425")
emit("H",H0,H1,"3.442001","3.442003")
emit("base 4 U_old / C",4*old0*S//C1,ceil(4*old1*S,C0),"5.71485","5.71486")
emit("D^2/C^2",D0**2*S//C1**2,ceil(D1**2*S,C0**2),"1.71110","1.71111")

def integral_cells():
    # 所有被积函数均通过 t, J, K, g 的单调性逐格包围。
    # 不假定整体被积函数单调。只用整数乘除，最后除以网格数。
    par0=par1=e0=e1=base0=base1=pen0=pen1=0
    y=13155*S//10000
    for i in range(n,6*n):
        a,b=j0[i],j1[i+1]
        dl,dh=i*a,(i+1)*b
        par0+=k0[i+1]**2*n//dh
        par1+=ceil(k1[i]**2*n,dl)
        if i>=103*n//25:
            e0+=4*g0(i//2)**2*n//dh
            e1+=ceil(4*g1((i+2)//2)**2*n,dl)
            pen0+=max(0,y*a-4*S*S)**2*n//(S*S*dh)
            pen1+=ceil(max(0,y*b-4*S*S)**2*n,S*S*dl)
        if i>=5*n:
            # 经典小 q 校正。f_bar((t-1)/2) = 2g((t-1)/2)/(t-1)。
            base0+=4*g0((i-n)//2)**2*i*n//((i+1-n)**2*b)
            base1+=ceil(4*g1((i+2-n)//2)**2*(i+1)*n,(i-n)**2*a)
    return [(p//n,ceil(q,n)) for p,q in ((par0,par1),(e0,e1),(pen0,pen1),(base0,base1))]

(p0,p1),(e0,e1),(pen0,pen1),(z0,z1)=integral_cells()
emit("I_classical",z0,z1)
emit("classic bound",(16*S+z0)*S//C1,ceil((16*S+z1)*S,C0),"5.4866","5.4868")
emit("I_small",e0,e1)
emit("I_penalty",pen0,pen1)
y=13155*S//10000
def floor_cert(D,C,p,offset=0,sign=0):
    # (2(y-offset)D+p)/C - y^2 + offset^2
    z=(2*(y-offset)*D+p*S)*S+(-y**2+offset**2)*C
    return ceil(z,C*S) if sign else z//(C*S)

emit("counterexample T threshold",floor_cert(D0,C1,pen0),floor_cert(D1,C0,pen1,0,1),"1.71168","1.71170")
emit("counterexample energy",floor_cert(D0,C1,pen0,S),floor_cert(D1,C0,pen1,S,1),"0.095","0.096")
emit("parity integral",p0,p1)
emit("T(plus)",S+(2*(S-k1[7*n])+p0)*S//C1,S+ceil((2*(S-k0[7*n])+p1)*S,C0),"1.97098","1.97103")
emit("T(minus)",S+(-2*(S-k0[7*n])+p0)*S//C0,S+ceil((-2*(S-k1[7*n])+p1)*S,C1),"0.60591","0.60598")

def Fcross(i,upper):
    # s = (1-u)/(1-2u), u = i/n. F_bar(s) decreasing, tends to c.
    if i==n//2: return c1 if upper else c0
    r=(n-i)*n
    d=n-2*i
    if r >= HORIZON*n*d:
        return c1 if upper else c0
    if upper:
        a=r//d
        return ceil(G1(a)*n,a)
    a=ceil(r,d)
    return G0(a)*n//a

def tail():
    low=high=0
    for i in range(103*n//256,n//2):
        # h = G(max(3, (1-u)/mu))/(1-u) + F_bar(s) - c
        j=max(3*n,128*(n-i-1)//25)
        k=max(3*n,ceil(128*(n-i),25))
        h0=G0(j)*n//(n-i)+Fcross(i+1,False)-c1
        h1=ceil(G1(k)*n,n-i-1)+Fcross(i,True)-c0
        req(0<h0<=h1,"tail cell")
        low+=h0*max(0,h0-H1)*n//(S*(i+1)*(n-i-1))
        high+=ceil(h1*max(0,h1-H0)*n,S*i*(n-i))
    return low,high

a,b=tail()
emit("I_tail",a,b)
emit("without reciprocal sums",(H0**2+(e0+a)*S)//C1,ceil(H1**2+(e1+b)*S,C0),"4.2830","4.2833")
emit("uniform improved bound",(H0**2+e0*S)//C1,ceil(H1**2+e1*S,C0),"4.16883","4.16886")
r=isqrt(156*S*S//100)
emit("F margin if T<=1.56",D0-ceil(C1*(r+1),S),D1-C0*r//S,"0.173","0.174")
emit("minor energy target",(r-S)**2//S,ceil((r+1-S)**2,S),"0.062","0.06201")
# 补篇。A0/n=0.115，A1/n=0.357，M0/n=25/128。
A0,A1,M0 = 115*n//1000,357*n//1000,25*n//128
def residual(i,branch):
    # 返回 128 n 乘以剩余水平的指数
    return (64*(n-i), 114*n-320*i, 64*n-128*i)[branch]

def fine():
    # delta H = integral g(b(v)/v)/(b(v)*v) dv
    low=high=0
    for i in range(M0,ceil(19*n,96)):
        l,r2=residual(i+1,1),residual(i,1)
        j=max(2*n,l*n//(128*(i+1)))
        k=ceil(r2*n,128*i)
        if 96*(i+1)<=19*n:
            low+=g0(j)*128*n//(r2*(i+1))
        high+=ceil(g1(k)*128*n,l*i)
    return low, high

dl,dh=fine()
emit("delta H",dl,dh,"0.00192","0.00196")
HH0,HH1=H0-dh,H1-dl
emit("extended H",HH0,HH1,"3.44003","3.44008")
emit("extended T certificate",(HH0**2+e0*S+12*S*dl//100)//C1,
     ceil(HH1**2+e1*S+ceil(12*S*dh,100),C0),"4.16430","4.16440")

def signed():
    # G(s)=2 for s<=3. 分子和分母分别包围。
    j=(n+A0)*n//(2*A0)
    k=ceil((n+A0)*n,2*A0)
    Dlow,Dhigh=2*g0(j)-c1,2*g1(k)-c0
    low=high=0
    for start,stop,branch in [(A0,M0,0),(M0,n//4,1),(n//4,A1,2)]:
        for i in range(start,stop):
            l,r2=residual(i+1,branch),residual(i,branch)
            j=max(n,l*n//(128*A0))
            k=max(n,ceil(r2*n,128*A0))
            low+=G0(j)*64*n//(r2*(i+1))
            high+=ceil(G1(k)*64*n,l*i)
    Vlow=Vhigh=0
    for i in range(A0,n-2*A1):
        # log((1-v-B)/B) = J((1-v)/B)-1, 2 <= (1-v)/B <= 3
        j=(n-i-1)*n//A1
        k=ceil((n-i)*n,A1)
        req(2*n<=j<=k<=3*n,"log domain")
        Vlow+=max(0,j0[j]-S)*n//((i+1)*(n-i-1))
        Vhigh+=ceil((j1[k]-S)*n,i*(n-i))
    emit("D(a)",Dlow,Dhigh,"4.8678","4.8681")
    emit("half marked integral",low,high,"3.9278","3.9290")
    emit("triple mass",Vlow,Vhigh,"0.2591","0.2597")
    emit("signed margin with old H",Dlow-high-ceil(H1*Vhigh,S),
         Dhigh-low-H0*Vlow//S,"0.0458","0.0477")
    emit("signed margin with new H",Dlow-high-ceil(HH1*Vhigh,S),
         Dhigh-low-HH0*Vlow//S,"0.0467","0.0482")

signed()
print("OK")
