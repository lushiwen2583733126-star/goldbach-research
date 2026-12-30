"""Asymptotic volumes V_kj of the factorisation classes of draft IV, page 33, and the
limits of the drafts' quantities for the parity models a^± (draft IV, A11).

m in I=(N/3,N/2], m = p_1...p_k with N^a <= p_1 <= ... <= p_k (multiplicity),
j = #{i : p_i < N^b}.  In exponent units (v_i = log p_i / log N, sum v_i = 1) the
normalised count (divided by X0 = |I|/log N) tends to

  V_kj = int_{a<=v1<=...<=v_{k-1}<=v_k} prod_{i<k} dv_i/v_i * (1/v_k),   v_k = 1 - sum_{i<k} v_i,

(prime number theorem for the last prime).  Computed by nested Gauss-Legendre with
explicit kink points; independent of the drafts' programs.

Parity models: a^±(m) = E(m)(1 ± lambda(m)), where E(m) is the HL expectation
(asymptotically sigma on a-rough m).  Hence on class (k,j) the model mass is
(1 ± (-1)^k) V_kj, and the drafts' quantities follow by linearity.
"""
import math, json
import numpy as np
from numpy.polynomial import legendre as Lg
from sieve_cheb import J, K
from functools import lru_cache

A, B = 0.115, 0.357
KMAX = 8
_nodes = {n: Lg.leggauss(n) for n in (4, 6, 8, 12, 16, 24)}


def _pieces(lo, hi, x):
    cand = [B, x / 3, x / 4, x / 5, x - B, x - 2 * B, (x - B) / 2, (x - B) / 3,
            (x - 2 * B) / 2, (x - A) / 2, x - A]
    pts = sorted({lo, hi} | {c for c in cand if lo < c < hi})
    return list(zip(pts, pts[1:]))


def _n_for(length, depth):
    if depth == 0:
        return 24
    if depth == 1:
        return 16
    if length > 0.05:
        return 12
    if length > 0.01:
        return 8
    return 6


@lru_cache(maxsize=None)
def rec(x, y, kleft, depth):
    """dict {(k,j): density} for 'numbers' of exponent-size x, all prime factors >= y
    (nondecreasing), at most kleft factors."""
    out = {}
    if x >= y - 1e-15:
        j = 1 if x < B else 0
        out[(1, j)] = out.get((1, j), 0.0) + 1.0 / x
    if kleft >= 2 and x / 2 > y:
        for lo, hi in _pieces(y, x / 2, x):
            n = _n_for(hi - lo, depth)
            xs, ws = _nodes[n]
            mid, half = 0.5 * (lo + hi), 0.5 * (hi - lo)
            for t, w in zip(xs, ws):
                v = mid + half * t
                wt = w * half / v
                jv = 1 if v < B else 0
                sub = rec(round(x - v, 15), round(v, 15), kleft - 1, depth + 1)
                for (k, j), val in sub.items():
                    key = (k + 1, j + jv)
                    out[key] = out.get(key, 0.0) + wt * val
    return out


def main():
    V = rec(1.0, A, KMAX, 0)
    V = {k: v for k, v in V.items() if v > 0}
    tot = sum(V.values())
    rough = float(J(1 / A))
    signed = sum(((-1) ** k) * v for (k, j), v in V.items())
    W = lambda j: 1 - j / 2
    h = lambda k, j: (2 - j / 2) if k % 2 == 0 else j / 2
    CW = sum(((-1) ** k) * W(j) * v for (k, j), v in V.items())
    sumhV = sum(h(k, j) * v for (k, j), v in V.items() if k >= 2)
    print(f"sum V_kj (all k)          = {tot:.10f}   J(1/a) = {rough:.10f}   diff {tot-rough:+.2e}")
    print(f"sum (-1)^k V_kj          = {signed:.3e}   -K(1/a) = {-float(K(1/A)):.3e}")
    print(f"C_W = sum (-1)^k W V     = {CW:.10f}   (draft -0.0001052222)")
    print(f"sum_{{k>=2}} h_kj V_kj     = {sumhV:.10f}   (draft 4.8821511566)")
    print("\nclass volumes:")
    for key in sorted(V):
        k, j = key
        print(f"  k={k} j={j}  V={V[key]:.10f}  W={W(j):+.1f}  h={h(k,j) if k>=2 else float('nan'):.1f}")
    # parity models
    res = {}
    for sgn, name in ((+1, "a+"), (-1, "a-")):
        mass = {key: (1 + sgn * (-1) ** key[0]) * v for key, v in V.items()}
        F = mass.get((1, 0), 0.0)
        S = sum(mass.values())
        Bn = sum(W(j) * m for (k, j), m in mass.items())
        Ln = sum(((-1) ** k) * W(j) * m for (k, j), m in mass.items())
        Q = mass.get((3, 1), 0.0)
        Z = sum((1 + ((-1) ** k) * W(j)) * m for (k, j), m in mass.items() if k >= 2)
        Rpart = 0.5 * sum(j * m for (k, j), m in mass.items())
        hD = sum(h(k, j) * (mass[(k, j)] - V[(k, j)]) for (k, j) in V if k >= 2)
        res[name] = dict(F=F, S_a=S, B=Bn, L=Ln, Q=Q, Z=Z, R_part=Rpart, sum_hD=hD,
                         two_F_plus_L=2 * F + Ln)
        print(f"\n{name}: F={F:.6f} S(a)={S:.6f} R-part={Rpart:.6f} B={Bn:.6f} L={Ln:+.6f} "
              f"Q={Q:.6f} Z={Z:.6f} 2F+L={2*F+Ln:.6f} sum_hD={hD:+.6f}")
    # draft IV bounds must hold for both models (they satisfy (E))
    Dpa, Upa, Rp, Qcap = 4.8743025517838, 4.8902216991985, 3.9234597837468, 0.8805664376389
    print("\nconsistency of draft IV sieve bounds with the parity models (necessary conditions):")
    for name, r in res.items():
        print(f"  {name}: D'_a <= S <= U'_a : {Dpa:.4f} <= {r['S_a']:.4f} <= {Upa:.4f} -> "
              f"{Dpa <= r['S_a'] <= Upa};  R-part <= R' : {r['R_part']:.4f} <= {Rp:.4f} -> {r['R_part'] <= Rp};"
              f"  Q <= cap : {r['Q']:.4f} <= {Qcap:.4f} -> {r['Q'] <= Qcap}")
    print(f"\nthreshold checks: margin 0.0702763 <= 2F+L for a+ ({res['a+']['two_F_plus_L']:.4f}) and a- "
          f"({res['a-']['two_F_plus_L']:.4f});  Z threshold 4.94458 vs Z(a+)={res['a+']['Z']:.4f}")
    with open("class_volumes.json", "w") as fh:
        json.dump(dict(V={f"{k},{j}": v for (k, j), v in V.items()}, models=res, sum_hV=sumhV, C_W=CW), fh, indent=1)


if __name__ == "__main__":
    main()
