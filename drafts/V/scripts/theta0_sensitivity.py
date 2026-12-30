"""Sensitivity of the third-draft signed margin to the spectral exponent theta in
Lichtman's Proposition 5.2 (draft IV, A5/A7/A11).

theta = 7/32 (Kim-Sarnak) is what the drafts use.  theta = 0 would follow from the
Selberg eigenvalue conjecture together with Ramanujan-Petersson at the primes dividing
the residue a = N (Pascadi 2505.00653v2, Remark p.4).  Both are among the statements
claimed by the unaudited anonymous 'gln' Lean upload of 29 Dec 2026; they are NOT
established.  This script only measures what the classical (draft III type) margin
D(a) - R - H*V would become; it does not redo B1-B4.

Single-mark residual level from the first and second rows of A5:
   b(v) = min((1-v)/2, (2-theta)/2 - 5v/2)  (also subject to 2b+5v+2theta(b-v)<2),
   b0(v) = b(v) while d=b+v >= 1/2, else 1/2 - v.
"""
import math
import numpy as np
from sieve_cheb import G, g, FF, ff, quad, crossings, C_EXACT as c

A, Bx = 0.115, 0.357
INT = list(range(1, 61))


def make_b(theta):
    def b(v):
        cand = [(1 - v) / 2, (2 - theta) / 2 - 2.5 * v]
        # third condition 2b+5v+2theta(b-v) < 2  ->  b < (2 - 5v + 2 theta v)/(2+2theta)
        cand.append((2 - 5 * v + 2 * theta * v) / (2 + 2 * theta))
        return min(cand)
    def b0(v):
        # draft III/IV A11 convention: marked level only up to v = 1/4 (beyond that the
        # short-slot analysis of B3 would be needed); plain BV level 1/2 - v afterwards.
        return b(v) if v <= 0.25 else 0.5 - v
    return b, b0


def margin(theta):
    b, b0 = make_b(theta)
    # crossover mu where the two first branches meet: (1-v)/2 = (2-theta)/2 - 5v/2
    mu = (1 - theta) / 4
    H = 2 * float(G((1 / mu + 1) / 2)) - c
    Da = 2 * float(g((1 / A + 1) / 2)) - c
    br = crossings(lambda v: b0(v) / A, A, Bx, INT) + [mu, 0.25, 1 / 3]
    R = 0.5 * quad(lambda v: np.array([float(G(b0(x) / A)) / (x * b0(x)) for x in np.atleast_1d(v)]),
                   A, Bx, breaks=br)
    V = quad(lambda v: np.log((1 - v - Bx) / Bx) / (v * (1 - v)), A, 1 - 2 * Bx)
    return dict(theta=theta, mu=mu, H=H, Da=Da, R=R, V=V, margin=Da - R - H * V)


if __name__ == "__main__":
    for th in (7 / 32, 0.0):
        r = margin(th)
        print(f"theta={th:.5f}: mu*={r['mu']:.5f} H={r['H']:.10f} D(a)={r['Da']:.10f} "
              f"R={r['R']:.10f} V={r['V']:.10f} margin D(a)-R-HV={r['margin']:.10f}")
