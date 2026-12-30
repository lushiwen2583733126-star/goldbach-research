"""Brute-force (trial division, pure Python) recomputation of the finite-N
quantities for small N, compared with finite_N.analyse (vectorised sieve).
Also replays the draft's negative control N=452, m=175."""
import math
import numpy as np
import finite_N as F

A, B = F.A_EXP, F.B_EXP


def factor(n):
    out = []
    d = 2
    while d * d <= n:
        while n % d == 0:
            out.append(d)
            n //= d
        d += 1
    if n > 1:
        out.append(n)
    return out


def isprime(n):
    return n > 1 and factor(n) == [n]


def brute(N):
    L = math.log(N)
    X0 = (N / 6) / L
    ps = [p for p in range(2, N + 1) if isprime(p)]
    sigma = F.singular_series(N, ps)
    za, zb = N ** A, N ** B
    norm = 1 / (sigma * X0)
    tot = dict(F=0.0, S_a=0.0, B=0.0, L=0.0, Q=0.0, Z=0.0)
    for m in range(N // 3 + 1, N // 2 + 1):
        fs = factor(m)
        th = math.log(N - m) if isprime(N - m) else 0.0
        rough = min(fs) >= za
        k = len(fs)
        j = sum(1 for p in fs if za <= p < zb)
        lam = (-1) ** k
        W = (1 - j / 2) if rough else 0.0
        if k == 1:
            tot["F"] += th
        if rough:
            tot["S_a"] += th
            tot["B"] += th * W
            tot["L"] += th * W * lam
            if k == 3 and j == 1:
                tot["Q"] += th
            if k >= 2:
                tot["Z"] += th * (1 + lam * W)
    return {k: v * norm for k, v in tot.items()}


if __name__ == "__main__":
    for N in (452, 1000, 2310, 5000, 30030):
        flags = F.prime_flags(N)
        primes = np.nonzero(flags)[0]
        r = F.analyse(N, flags, primes)
        bb = brute(N)
        diffs = {k: abs(r[{"L": "Lsigned"}.get(k, k)] - v) for k, v in bb.items()}
        print(N, {k: f"{v:.3e}" for k, v in diffs.items()}, "max", f"{max(diffs.values()):.2e}")
    # negative control quoted in draft IV, D4
    N, m = 452, 175
    fs = factor(m)
    za, zb = N ** A, N ** B
    j = sum(1 for p in fs if za <= p < zb)
    print("N=452, m=175:", fs, "N-m=", N - m, "prime" if isprime(N - m) else "composite",
          f"N^a={za:.3f} N^b={zb:.3f} j={j} 2W={2*(1-j/2)}")
