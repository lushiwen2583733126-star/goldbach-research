"""Independent recomputation of the constants claimed in drafts II-IV.

Every integral is re-derived from its definition in the drafts' text (not from
the closed forms used by rigorous.py / twotag.py / signed.py).  In particular
the two-mark gains of draft IV, B1-B2, are computed as genuine double integrals
over (v, w), and the triple-factor gain of B4 as a 2-D integral over the
unordered pair of large exponents, taking the better of the two choices.

Floating point (double) with adaptive Gauss-Legendre; target ~1e-11.
"""
import math, sys, json
import numpy as np
from sieve_cheb import J, K, G, g, FF, ff, omega, quad, crossings, C_EXACT as c

R = {}
def rep(name, val, claim=None):
    R[name] = val
    if claim is None:
        print(f"{name:34s} {val:.13f}")
    else:
        print(f"{name:34s} {val:.13f}   draft {claim:.13f}   diff {val-claim:+.2e}")

f = float
mu = 25/128          # mu_*
astar = 19/96        # a_*
a = 0.115
b = 0.357
l2, r2 = 3/50, 1/7   # B1 range [l, r]
INT = list(range(1, 61))

# ------------------------------------------------------------ classical part
C = f(J(7.0)) - 1
rep("C=J(7)-1", C, 2.9302163648263)
rep("exp(-gamma)", c, 0.5614594835668)
D0 = 2*f(g(3.5)); U0 = 2*f(G(3.5))
rep("D0=2g(7/2)", D0, 3.6651629274966)
rep("U0=2G(7/2)", U0, 4.1864411748256)
rep("II failure (D0/C)^2", (D0/C)**2, 1.5645418738161)

def Dlow(aa):  return 2*f(g((1/aa+1)/2)) - c
def Uup(aa):   return 2*f(G((1/aa+1)/2)) - c
D = Dlow(1/7); U = Uup(1/7); H = Uup(mu)
rep("D=D(1/7)", D, 3.8329896711055)
rep("U=U(1/7)", U, 4.0274232242700)
rep("H=U(mu*)", H, 3.4420017170353)

def bfun(v):
    """residual well-factorable level with one marked prime, A7 (v<=1/4)."""
    return (1-v)/2 if v <= mu else 57/64 - 5*v/2

# Delta H = int_{mu*}^{a*} ff(b(v)/v) dv/v^2
argH = lambda v: bfun(v)/v
brH = crossings(argH, mu, astar, INT)
dH = quad(lambda v: np.asarray(ff(np.array([bfun(x)/x for x in np.atleast_1d(v)])))/np.atleast_1d(v)**2,
          mu, astar, breaks=brH)
rep("Delta H", dH, 0.0019431301626)
Hs = H - dH
rep("H*", Hs, 3.4400585868728)

# R (draft III/IV, A11): 1/2 int_a^b G(b0(v)/a)/(v b0(v)) dv,  b0=b(v) (v<=1/4), 1/2-v after
def b0(v): return bfun(v) if v <= 0.25 else 0.5 - v
brR = crossings(lambda v: b0(v)/a, a, b, INT) + [mu, 0.25]
Rold = 0.5*quad(lambda v: np.array([f(G(b0(x)/a))/(x*b0(x)) for x in np.atleast_1d(v)]), a, b, breaks=brR)
rep("R (A11)", Rold, 3.9284508661470)

# V = int_a^{1-2b} log((1-v-b)/b)/(v(1-v)) dv   (three-factor, j=1 class volume)
Vt = quad(lambda v: np.log((1-v-b)/b)/(v*(1-v)), a, 1-2*b)
rep("V (3-factor j=1 volume)", Vt, 0.2593854765797)
Da = Dlow(a)
rep("D(a)", Da, 4.8679661967984)
rep("III signed margin D(a)-R-H*V", Da - Rold - Hs*Vt, 0.0472140946329)

# C_W = -K(1/a) - 1/2 int_a^b K((1-v)/a)/(v(1-v)) dv
brK = crossings(lambda v: (1-v)/a, a, b, INT)
IK = quad(lambda v: np.asarray(K((1-v)/a))/(v*(1-v)), a, b, breaks=brK)
CW = -f(K(1/a)) - 0.5*IK
rep("C_W", CW, -0.0001052222222)
rep("J(1/a)+C_W (Z unreflected)", f(J(1/a)) + CW, 4.8821511566099)
IGa = quad(lambda v: np.asarray(G((1-v)/a))/(v*(1-v)), a, b, breaks=brK)
rep("E lower B = g(1/a)-1/2 int G", f(g(1/a)) - 0.5*IGa, 2.1168320260051)

# ------------------------------------------------------------ draft IV, B1-B2
def mfun(v):  return min(v, 25/96 - 4*v/3)

def delta_pm(v, sign):
    """sign=+1: delta_+ = int_0^m [ff(b(v+w)/w) - ff((B-w)/w)] dw/w^2
       sign=-1: delta_- = int_0^m [FF((B-w)/w) - FF(b(v+w)/w)] dw/w^2"""
    B = (1-v)/2
    m = mfun(v)
    lo = B/58.0  # below this both arguments exceed 57: difference < 1e-60
    lo = min(lo, m)
    def integrand(w):
        w = np.atleast_1d(w)
        new = np.array([bfun(v+x)/x for x in w])
        old = (B - w)/w
        if sign > 0:
            return (np.asarray(ff(new)) - np.asarray(ff(old)))/w**2
        return (np.asarray(FF(old)) - np.asarray(FF(new)))/w**2
    br = crossings(lambda w: bfun(v+w)/w, lo, m, INT, n=400) + \
         crossings(lambda w: (B-w)/w, lo, m, INT, n=400)
    if mu - v > lo and mu - v < m:
        br.append(mu - v)
    return quad(integrand, lo, m, breaks=br, tol=1e-13)

def outer(sign, lo, hi):
    br = [x for x in (mu/2, 25/224) if lo < x < hi]
    return quad(lambda v: np.array([delta_pm(x, sign)/x for x in np.atleast_1d(v)]), lo, hi,
                breaks=br, tol=1e-12)

Ip = outer(+1, l2, r2);  rep("I_+ (D increment)", Ip, 0.0076740368204)
Im = outer(-1, l2, r2);  rep("I_- (U,H decrease)", Im, 0.0075915908001)
Ipa = outer(+1, l2, a);  rep("int_l^a delta_+ dv/v", Ipa, 0.0063363549854)
Ipr = 0.5*outer(+1, a, r2); rep("1/2 int_a^r delta_+ dv/v", Ipr, 0.0006688409175)

Dp = D + Ip; Up = U - Im; Hp = Hs - Im
rep("D'", Dp, 3.8406637079259)
rep("H' = H*-I_-", Hp, 3.4324669960725)

# E_* = int_{mu*}^{a*} ff(b(v)/v)^2/(v^2 omega(1/v-1)) dv
Es = quad(lambda v: np.array([f(ff(bfun(x)/x))**2/(x**2*f(omega(1/x-1))) for x in np.atleast_1d(v)]),
          mu, astar, breaks=brH + crossings(lambda v: 1/v-1, mu, astar, INT))
rep("E_* extra square integral", Es, 0.0001318007156)

# E_0 = int_{t*}^6 ell(t)^2 omega(t) dt, ell(t)=2g(t/2)/J(t)
tstar = 103/25
E0 = quad(lambda t: (2*np.asarray(g(t/2))/np.asarray(J(t)))**2*np.asarray(omega(t)), tstar, 6.0,
          breaks=[4.0, 5.0])
rep("E_0", E0)
rep("III H bound (H^2+E0)/C", (H**2 + E0)/C, 4.1688449410200)
rep("IV T bound (H'^2+E0+E*)/C", (Hp**2 + E0 + Es)/C, 4.1465208761432)

def Py(y):
    kfun = lambda t: 4/np.asarray(J(t))
    return quad(lambda t: np.maximum(y - kfun(t), 0.0)**2*np.asarray(omega(t)), tstar, 6.0,
                breaks=[4.0, 5.0] + crossings(lambda t: y - 4/float(J(t)), tstar, 6.0, [0.0]))
for y, claim in ((1.3155, None), (1.3185, 1.7185897006123)):
    rep(f"IV failure y={y}", (2*y*Dp + Py(y))/C - y*y, claim)
rep("III failure y=1.3155", (2*1.3155*D + Py(1.3155))/C - 1.3155**2, 1.7116915119727)

# parity constants (A10)
P = quad(lambda t: np.asarray(K(t))**2/(t*np.asarray(J(t))), 1.0, 6.0, breaks=[2.0, 3.0, 4.0, 5.0])
rep("T_+", 1 + (2*(1-f(K(7.0))) + P)/C, 1.9710022266081)
rep("T_-", 1 + (-2*(1-f(K(7.0))) + P)/C, 0.6059421412066)

# ------------------------------------------------------------ draft IV, B3
v1, v2 = 57/224, 33/128
def dB3(v): return 57/64 - 1.5*v if v <= v1 else 19/16 - 8*v/3
extraR = quad(lambda v: (1/(0.5-v) - 1/(np.array([dB3(x) for x in np.atleast_1d(v)]) - v))/v,
              0.25, v2, breaks=[v1])
rep("B3 extra R saving", extraR, 0.0043222414827)
# sanity: residual sieve parameter in [2,3] on this range (FF = 2/s there)
smin = min((dB3(x)-x)/a for x in np.linspace(0.25, v2, 2001))
smax = max((0.5-x)/a for x in np.linspace(0.25, v2, 2001))
print(f"   B3 residual sieve parameters in [{smin:.4f}, {smax:.4f}] (must lie in [2,3])")

# ------------------------------------------------------------ draft IV, B4
def dx(x): return min(1-x, 57/160 + 0.6*x)
def jsave(x):
    d = dx(x)
    if d < 0.569:
        return 0.0
    return max(f(FF(d/(2*d-1))) - c - Im, 0.0)

def inner_y(x):
    # unordered pair {x,y}, both >= b, v=1-x-y in [a, b); gain = max(j(x), j(y))
    lo_y, hi_y = b, 1 - a - x
    if hi_y <= lo_y:
        return 0.0
    jx = jsave(x)
    br = crossings(lambda y: dx(y), lo_y, hi_y, [0.569], n=400) + [103/256]
    br += crossings(lambda y: dx(y) - dx(x), lo_y, hi_y, [0.0], n=400)
    def h(y):
        y = np.atleast_1d(y)
        gy = np.array([jsave(t) for t in y])
        return np.maximum(jx, gy)/(y*(1-x-y))
    return quad(h, lo_y, hi_y, breaks=br, tol=1e-12)

brx = crossings(lambda x: dx(x), b, 1-a-b, [0.569], n=400) + [103/256]
dQ = 0.5*quad(lambda x: np.array([inner_y(t)/t for t in np.atleast_1d(x)]), b, 1-a-b,
              breaks=brx, tol=1e-11)
rep("B4 Delta Q (better of two, unordered)", dQ, 0.0097656499817)

# ------------------------------------------------------------ draft IV, B5 assembly
Dap = Da + Ipa
Rp = Rold - Ipr - extraR
Qcap = Hp*Vt - dQ
rep("D'_a", Dap, 4.8743025517838)
rep("R'", Rp, 3.9234597837468)
rep("B_N lower D'_a-R'", Dap - Rp, 0.9508427680370)
rep("Q_N upper H'V-dQ", Qcap, 0.8805664376389)
margin = Dap - Rp - Qcap
rep("signed margin 2F+L >=", margin, 0.0702763303981)
rep("upper S(a)=U(a)-int_l^a delta_-", Uup(a) - outer(-1, l2, a), 4.8902216991985)
rep("Z threshold D'_a+margin", Dap + margin, 4.9445788821819)
rep("composite margin 4.9445-(J(1/a)+C_W)", 4.9445 - (f(J(1/a)) + CW))

with open("constants_independent.json", "w") as fh:
    json.dump(R, fh, indent=1)
