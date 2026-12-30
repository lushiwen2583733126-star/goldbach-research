"""Independent check of the finite certificate in draft I (goldbach.typ, pages 4, 9, 13,
appendix): the two piecewise-linear W, positivity of their Fourier transforms, the
constant B, the geometric factor 289 T0^2/868 and C_* = B * factor.

Different method from verify_goldbach.py: the cosine polynomial
    P(theta) = c_0 + 2 sum_j c_j cos(j theta)
is evaluated on a dense grid and its minimum is then bracketed with a Lipschitz bound
(|P'| <= 2 sum j |c_j|), which turns the grid minimum into a rigorous lower bound for
min P when the grid is fine enough.  B is integrated exactly with fractions.
"""
from fractions import Fraction as Fr
import math
import numpy as np

OUTER = """20196103 20042824 19597324 18889293 17951732 16819927 15529957 14116239
12612716 11053409 9470813 7892286 6338707 4826704 3368746 1973194
648611 -594456 -1748928 -2816404 -3804803 -4724249 -5586879 -6402373
-7169908 -7878809 -8514527 -9061748 -9506161 -9834223 -10033023 -10091204
-10000000 -9759569 -9383967 -8893642 -8308853 -7651224 -6942077 -6198633
-5436016 -4671175 -3923365 -3211622 -2553065 -1962440 -1450143 -1020775
-674755 -410130 -221948 -100848 -33983 -6235 0 0
0 0 -50 0 0 0 -16 0
0 -186 -206 0 0 0 0 -1803
-7792 -18665 -33149 -49137 -64088 -75041 -79714 -77716
-70337 -59407 -46459 -32841 -19935 -9214 -2394 0
0 -108 0 0 -16"""
INNER = """20310036 19982688 19284212 18267764 16986191 15521522 13940848 12282041
10587435 8890742 7227730 5651272 4235143 2991961 1875397 873436
12987 -814855 -1649994 -2474991 -3292426 -4132587 -4999443 -5859595
-6687731 -7465446 -8176601 -8803821 -9332458 -9739249 -9996583 -10088340
-10000000 -9526525 -8850872 -8020685 -7078535 -6094993 -5124978 -4189528
-3311520 -2501442 -1767867 -1135356 -649615 -320454 -111083 0
0 0 0 0 0 0 0 0
0 0 0 0 0 0 0 0
0 -66748 -156467 -258869 -366549 -461226 -530057 -573917
-592909 -592481 -579483 -554065 -507079 -435624 -350106 -258848
-156979 -84402 -34903 -8003"""
n, D = 32, 10 ** 7


def parse(s):
    return [int(x) for x in s.split()]


def B_exact(c, outer):
    """B = W(0)/2 + int_0^1 t W + [outer] int_1^{3/2} (3/2 - t) W, W piecewise linear."""
    W = lambda j: Fr(c[j], D) if j < len(c) else Fr(0)
    tot = W(0) / 2

    def seg_int(j, f):  # integral over [j/n,(j+1)/n] of f(t) * W(t), f linear: exact Simpson
        a, b = Fr(j, n), Fr(j + 1, n)
        wa, wb = W(j), W(j + 1)
        m = (a + b) / 2
        wm = (wa + wb) / 2
        # integrand is quadratic -> Simpson exact
        return (b - a) / 6 * (f(a) * wa + 4 * f(m) * wm + f(b) * wb)

    for j in range(0, n):
        tot += seg_int(j, lambda t: t)
    if outer:
        for j in range(n, n + n // 2):
            tot += seg_int(j, lambda t: Fr(3, 2) - t)
    return tot


def min_cos_poly(c, grid=2_000_000):
    """Second-order Taylor certificate on each of `grid` subintervals of [0, pi]:
    P(theta) >= P(mid) - |P'(mid)| h/2 - M2 h^2/8,  M2 = 2 sum j^2 |c_j| >= sup|P''|."""
    h = math.pi / grid
    mid = (np.arange(grid) + 0.5) * h
    P = np.full(mid.shape, float(c[0]))
    dP = np.zeros_like(mid)
    for k in range(1, len(c)):
        if c[k]:
            P += 2.0 * c[k] * np.cos(k * mid)
            dP -= 2.0 * c[k] * k * np.sin(k * mid)
    M2 = 2.0 * sum(k * k * abs(ck) for k, ck in enumerate(c))
    lower = P - np.abs(dP) * h / 2 - M2 * h * h / 8
    i = int(np.argmin(P))
    # endpoints theta=0 and theta=pi are covered by the first/last subinterval
    return P[i], mid[i], float(lower.min()), M2


def main():
    r = 2 / 17
    R = math.acos(r)
    T0 = R - r * math.sqrt(1 - r * r)
    factor = 289 * T0 ** 2 / 868
    a = 34 / 15
    Fa = a * a / 2 - (a - 1) ** 2
    print(f"T0 = {T0:.12f}, 289 T0^2/868 = {factor:.9f} (draft 0.594321), F(a)={Fa:.9f} (217/225={217/225:.9f}), F/(2a)={Fa/(2*a):.9f} (217/1020={217/1020:.9f})")
    for name, s, outer, claimB in (("outer (deg 92)", OUTER, True, Fr(1462413241, 1920000000)),
                                   ("inner (deg 83)", INNER, False, Fr(6494225783, 7680000000))):
        c = parse(s)
        assert c[32] == -D, "W(1) must be -1"
        assert all(x <= 0 for x in c[32:]), "W<=0 on [1,inf)"
        B = B_exact(c, outer)
        mn, at, lower, M2 = min_cos_poly(c)
        print(f"{name}: B = {float(B):.12f} exact {B == claimB} (claim {float(claimB):.12f}); "
              f"min P on grid {mn:.2f} at theta={at:.5f}; certified lower bound {lower:.2f} "
              f"(>0 proves FT of W >= 0 on all of R); C_* = {float(B)*factor:.6f}")
    # the hand-checkable example of draft I p.13
    print("hand example: f=(1-2|t|)_+, W=2f(t)-f(t-1)-f(t+1): B_inner=7/8, B_outer=19/24 ->",
          f"C_* {0.875*factor:.4f} and {19/24*factor:.4f} (draft <0.521, <0.471)")


if __name__ == "__main__":
    main()
