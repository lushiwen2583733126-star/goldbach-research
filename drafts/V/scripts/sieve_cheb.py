"""Independent evaluation of the sieve functions used in drafts I-IV.

Method (deliberately different from the drafts' rational Taylor models):
Chebyshev interpolation of degree DEG on quarter-unit pieces, method of steps
for the delay equations

    J'(s) =  J(s-1)/(s-1),   K'(s) = -K(s-1)/(s-1)   (s > 2),  J = K = 1 on [1,2].

omega(s)=J(s)/s is Buchstab's function, K(s)=rho(s-1) the shifted Dickman function.
G=J+K, g=J-K;  FF(s)=G(s)/s, ff(s)=g(s)/s are exp(-gamma) times the linear sieve
upper/lower functions (FF=2/s, ff=0 for 0<s<1).

Integrals use adaptive Gauss-Legendre with explicit breakpoints.  Accuracy is
checked against closed forms (rho(2)=1-log 2, omega(3)=(1+log 2)/3,
J(s)/s -> exp(-gamma)).  Floating point only: this is a cross-check, not a
certificate.
"""
import math
import numpy as np
from numpy.polynomial import chebyshev as Ch
from numpy.polynomial import legendre as Lg

DEG = 34
STEP = 0.25
SMAX = 60.0
EULER_GAMMA = 0.57721566490153286060651209
C_EXACT = math.exp(-EULER_GAMMA)


def _build(sign):
    """Return coefficient table for J (sign=+1) or K (sign=-1) on [1, SMAX]."""
    npieces = int(round((SMAX - 1.0) / STEP))
    coefs = np.zeros((npieces, DEG + 1))
    lows = 1.0 + STEP * np.arange(npieces)
    coefs[:4, 0] = 1.0  # constant 1 on [1,2]
    for i in range(4, npieces):
        lo = lows[i]
        hi = lo + STEP
        prev = Ch.Chebyshev(coefs[i - 4], domain=[lo - 1.0, hi - 1.0])
        integrand = Ch.Chebyshev.interpolate(
            lambda t: sign * prev(t - 1.0) / (t - 1.0), DEG + 6, domain=[lo, hi])
        anti = integrand.integ(lbnd=lo)
        start = Ch.Chebyshev(coefs[i - 1], domain=[lo - STEP, lo])(lo)
        piece = anti + start
        # truncate to DEG+1 coefficients (tail is below 1e-17)
        cc = piece.coef
        out = np.zeros(DEG + 1)
        out[:min(len(cc), DEG + 1)] = cc[:DEG + 1]
        coefs[i] = out
    return lows, coefs


_LOWS, _JC = _build(+1)
_, _KC = _build(-1)


def _clenshaw(coef_rows, x):
    """Vectorised Clenshaw: coef_rows shape (n, d+1), x shape (n,) in [-1,1]."""
    b1 = np.zeros_like(x)
    b2 = np.zeros_like(x)
    for k in range(coef_rows.shape[1] - 1, 0, -1):
        b1, b2 = 2.0 * x * b1 - b2 + coef_rows[:, k], b1
    return x * b1 - b2 + coef_rows[:, 0]


def _eval(table, s):
    s = np.asarray(s, dtype=float)
    flat = s.ravel()
    out = np.empty_like(flat)
    big = flat >= SMAX - 1e-12
    small = ~big
    if np.any(small):
        ss = flat[small]
        if np.any(ss < 1.0 - 1e-15):
            raise ValueError("argument below 1")
        idx = np.clip(((ss - 1.0) / STEP).astype(int), 0, len(_LOWS) - 1)
        lo = _LOWS[idx]
        x = 2.0 * (ss - lo) / STEP - 1.0
        out[small] = _clenshaw(table[idx], x)
    if np.any(big):
        out[big] = np.nan  # filled by callers using asymptotics
    return out.reshape(s.shape)


def J(s):
    s = np.asarray(s, dtype=float)
    r = _eval(_JC, np.minimum(s, SMAX - 1e-9))
    return np.where(s >= SMAX - 1e-9, C_EXACT * s, r) if np.ndim(s) else (
        float(C_EXACT * s) if s >= SMAX - 1e-9 else float(r))


def K(s):
    s = np.asarray(s, dtype=float)
    r = _eval(_KC, np.minimum(s, SMAX - 1e-9))
    return np.where(s >= SMAX - 1e-9, 0.0, r) if np.ndim(s) else (
        0.0 if s >= SMAX - 1e-9 else float(r))


def G(s):
    s = np.asarray(s, dtype=float)
    lo = s < 1.0
    ss = np.where(lo, 1.0, s)
    val = np.asarray(J(ss)) + np.asarray(K(ss))
    return np.where(lo, 2.0, val)


def g(s):
    s = np.asarray(s, dtype=float)
    lo = s < 1.0
    ss = np.where(lo, 1.0, s)
    val = np.asarray(J(ss)) - np.asarray(K(ss))
    return np.where(lo, 0.0, val)


def FF(s):
    s = np.asarray(s, dtype=float)
    return np.where(s >= SMAX, C_EXACT, G(np.minimum(s, SMAX)) / s)


def ff(s):
    s = np.asarray(s, dtype=float)
    return np.where(s >= SMAX, C_EXACT, g(np.minimum(s, SMAX)) / s)


def omega(s):
    return np.asarray(J(s)) / np.asarray(s, dtype=float)


# ---------------------------------------------------------------- quadrature
_GL_N = 24
_GX, _GW = Lg.leggauss(_GL_N)


def _gl(f, a, b):
    m = 0.5 * (a + b)
    h = 0.5 * (b - a)
    return h * float(np.sum(_GW * np.asarray(f(m + h * _GX), dtype=float)))


def quad(f, a, b, breaks=(), tol=1e-14, maxdepth=40):
    """Adaptive Gauss-Legendre on [a,b], splitting first at the given breaks."""
    if b <= a:
        return 0.0
    pts = sorted({a, b} | {x for x in breaks if a < x < b})
    total = 0.0
    for lo, hi in zip(pts, pts[1:]):
        stack = [(lo, hi, _gl(f, lo, hi), 0)]
        while stack:
            l, r, whole, d = stack.pop()
            m = 0.5 * (l + r)
            left = _gl(f, l, m)
            right = _gl(f, m, r)
            if abs(left + right - whole) <= tol * max(1.0, abs(left + right)) or d >= maxdepth:
                total += left + right
            else:
                stack.append((l, m, left, d + 1))
                stack.append((m, r, right, d + 1))
    return total


def crossings(arg, lo, hi, levels, n=2000):
    """Points in (lo,hi) where the monotone/continuous function arg hits a level."""
    xs = np.linspace(lo, hi, n + 1)
    vals = np.array([arg(x) for x in xs])
    out = []
    for lev in levels:
        d = vals - lev
        for i in range(n):
            if d[i] == 0.0:
                out.append(xs[i])
            elif d[i] * d[i + 1] < 0:
                a, b = xs[i], xs[i + 1]
                fa = arg(a) - lev
                for _ in range(80):
                    m = 0.5 * (a + b)
                    fm = arg(m) - lev
                    if fa * fm <= 0:
                        b = m
                    else:
                        a, fa = m, fm
                out.append(0.5 * (a + b))
    return sorted(out)


INTS = list(range(1, int(SMAX) + 1))


def selftest():
    rows = []
    rows.append(("rho(2)=K(3) vs 1-log2", float(K(3.0)), 1 - math.log(2)))
    rows.append(("omega(3) vs (1+log2)/3", float(omega(3.0)), (1 + math.log(2)) / 3))
    rows.append(("J(2.5) vs 1+log1.5", float(J(2.5)), 1 + math.log(1.5)))
    rows.append(("omega(40) vs e^-gamma", float(omega(40.0)), C_EXACT))
    rows.append(("rho(5)=K(6)", float(K(6.0)), 3.5472470045603e-4))
    rows.append(("rho(7)=K(8)", float(K(8.0)), 8.7456700643e-7))
    return rows


if __name__ == "__main__":
    for name, got, ref in selftest():
        print(f"{name:28s} {got:.15g}  ref {ref:.15g}  diff {got-ref:.2e}")
