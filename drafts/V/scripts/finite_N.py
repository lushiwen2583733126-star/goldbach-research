"""Exact finite-N computation of the drafts' quantities with true primes.

For an even N this computes, with the drafts' normalisation
(L=log N, I=(N/3,N/2], X0=|I|/L, sigma = singular series):

  F_N, S(a), B_N, L_N (signed sum), Q_N, Z_N, T_N, m_1, D_diag,
  the factorisation classes (k,j) with counts V_kj(N), weighted sums, and
  D_kj = (1/(sigma X0)) sum theta(N-m) - V_kj,
  plus "refined" volumes Vhat_kj that include the local factors
  prod_{p|m, p∤N} (p-1)/(p-2) and the exclusion (m,N)>1  (Hardy-Littlewood
  expectation of theta(N-m) given m).

It checks the exact identities
  Z_N = L_N + S(a),   2F_N >= B_N - L_N - Q_N,
  T_N = m_1^2 + Var - D_diag,
  S(1/7) = F_N + (M/X0) m_1 + E_N,
and evaluates the parity models a^±(m) = E(m)(1 ± lambda(m)) at the same N.

Nothing here is asymptotic: a=0.115 at N=1e8 only removes the primes <= 7.
"""
import sys, math, json, time
import numpy as np

A_EXP, B_EXP = 0.115, 0.357


def prime_flags(n):
    flags = np.ones(n + 1, dtype=bool)
    flags[:2] = False
    flags[4::2] = False
    for p in range(3, int(n ** 0.5) + 1, 2):
        if flags[p]:
            flags[p * p::2 * p] = False
    return flags


def singular_series(N, primes):
    s = 1.0
    for p in primes:
        p = int(p)
        if N % p == 0:
            s *= p / (p - 1)
        else:
            s *= p * (p - 2) / (p - 1) ** 2
    return s


def analyse(N, flags, primes):
    t0 = time.time()
    L = math.log(N)
    lo = N // 3 + 1          # m > N/3
    hi = N // 2              # m <= N/2
    m = np.arange(lo, hi + 1, dtype=np.int64)
    n = m.size
    Ilen = N / 6.0
    X0 = Ilen / L
    sigma = singular_series(N, primes)
    za, zb = N ** A_EXP, N ** B_EXP

    rem = m.copy()
    omega = np.zeros(n, dtype=np.int16)
    jcnt = np.zeros(n, dtype=np.int16)
    lpf = np.zeros(n, dtype=np.int64)
    locf = np.ones(n, dtype=np.float64)
    shareN = np.zeros(n, dtype=bool)
    rootmax = int(math.isqrt(hi))
    for p in primes:
        p = int(p)
        if p > rootmax:
            break
        inN = (N % p == 0)
        pe = p
        e = 1
        while pe <= hi:
            start = ((lo + pe - 1) // pe) * pe - lo
            sl = slice(start, n, pe)
            omega[sl] += 1
            rem[sl] //= p
            if za <= p < zb:
                jcnt[sl] += 1
            if e == 1:
                sub = lpf[sl]
                sub[sub == 0] = p
                lpf[sl] = sub
                if inN:
                    shareN[sl] = True
                elif p > 2:
                    locf[sl] *= (p - 1) / (p - 2)
            pe *= p
            e += 1
    big = rem > 1          # remaining prime factor > sqrt(N/2)
    omega[big] += 1
    q = rem[big]
    sub = lpf[big]
    sub[sub == 0] = q[sub == 0]
    lpf[big] = sub
    if np.any(big):
        qN = (N % q == 0)
        sh = shareN[big]; sh |= qN; shareN[big] = sh
        lf = locf[big]; lf *= np.where(qN, 1.0, (q - 1) / (q - 2)); locf[big] = lf
        jb = jcnt[big]; jb += ((q >= za) & (q < zb)).astype(np.int16); jcnt[big] = jb

    lam = np.where(omega % 2 == 0, 1, -1).astype(np.int8)
    rough = lpf >= za
    isprime_m = omega == 1
    refl = N - m
    theta = np.where(flags[refl], np.log(refl.astype(np.float64)), 0.0)
    expw = np.where(shareN, 0.0, sigma * locf)  # HL expectation of theta(N-m) given m

    norm = 1.0 / (sigma * X0)
    W = np.where(rough, 1.0 - jcnt / 2.0, 0.0)
    F = norm * theta[isprime_m].sum()
    S_a = norm * theta[rough].sum()
    B = norm * (theta * W).sum()
    LL = norm * (theta * W * lam).sum()
    odd3 = rough & (omega == 3) & (jcnt == 1)
    Qn = norm * theta[odd3].sum()
    comp = rough & ~isprime_m
    Z = norm * (theta[comp] * (1.0 + lam[comp] * W[comp])).sum()

    # classes
    classes = {}
    for k in range(2, 10):
        selk = comp & (omega == k)
        if not np.any(selk):
            continue
        for j in range(0, k + 1):
            sel = selk & (jcnt == j)
            cnt = int(sel.sum())
            if cnt == 0:
                continue
            h = (2 - j / 2) if k % 2 == 0 else j / 2
            V = cnt / X0
            Vh = norm * expw[sel].sum()
            Sw = norm * theta[sel].sum()
            classes[f"{k},{j}"] = dict(k=k, j=j, h=h, count=cnt, V=V, Vhat=Vh, sum=Sw,
                                       D=Sw - V, Dhat=Sw - Vh)
    sumhV = sum(c["h"] * c["V"] for c in classes.values())
    sumhVh = sum(c["h"] * c["Vhat"] for c in classes.values())
    sumhD = sum(c["h"] * c["D"] for c in classes.values())
    sumhDh = sum(c["h"] * c["Dhat"] for c in classes.values())

    # second moment T_N over groups q in [N^(1/7), sqrt(N/3)]
    qlo, qhi = N ** (1 / 7), math.sqrt(N / 3)
    gsel = (lpf >= qlo) & (lpf <= qhi) & ~isprime_m
    gq = lpf[gsel]
    gth = theta[gsel]
    order = np.argsort(gq, kind="stable")
    gq, gth = gq[order], gth[order]
    uq, idx, cnts = np.unique(gq, return_index=True, return_counts=True)
    Aq = np.add.reduceat(gth, idx)
    A2 = np.add.reduceat(gth * gth, idx)
    M = cnts.sum()
    bq = Aq / (sigma * cnts)
    lamq = cnts / M
    m1 = float((lamq * bq).sum())
    var = float((lamq * (bq - m1) ** 2).sum())
    Ddiag = float((A2 / cnts).sum() / (sigma ** 2 * M))
    T = float(((Aq * Aq - A2) / cnts).sum() / (sigma ** 2 * M))
    E_edge = norm * theta[rough & ~isprime_m & (lpf > qhi)].sum()  # composites with lpf > sqrt(N/3)
    S17 = norm * theta[(lpf >= qlo)].sum()

    # parity models a^±(m) = E(m)(1 ± lambda(m))
    models = {}
    for sgn, name in ((1, "plus"), (-1, "minus")):
        wgt = expw * (1 + sgn * lam)
        Fm = norm * wgt[isprime_m].sum()
        Sm = norm * wgt[rough].sum()
        Bm = norm * (wgt * W).sum()
        Lm = norm * (wgt * W * lam).sum()
        Qm = norm * wgt[odd3].sum()
        Zm = norm * (wgt[comp] * (1.0 + lam[comp] * W[comp])).sum()
        hD = 0.0
        hDh = 0.0
        for c in classes.values():
            k, j = c["k"], c["j"]
            sel = comp & (omega == k) & (jcnt == j)
            ssum = norm * wgt[sel].sum()
            hD += c["h"] * (ssum - c["V"])
            hDh += c["h"] * (ssum - c["Vhat"])
        gw = wgt[gsel][order]
        Am = np.add.reduceat(gw, idx); A2m = np.add.reduceat(gw * gw, idx)
        Tm = float(((Am * Am - A2m) / cnts).sum() / (sigma ** 2 * M))
        models[name] = dict(F=Fm, S_a=Sm, B=Bm, L=Lm, Q=Qm, Z=Zm, sum_hD=hD, sum_hDhat=hDh, T=Tm,
                            check_2F=2 * Fm - (Bm - Lm - Qm))

    res = dict(N=N, L=L, sigma=sigma, X0=X0, Na=za, Nb=zb, F=F, S_a=S_a, B=B, Lsigned=LL,
               Q=Qn, Z=Z, identity_Z_minus_L_minus_S=Z - (LL + S_a),
               ineq_2F_minus_rhs=2 * F - (B - LL - Qn),
               sum_hV=sumhV, sum_hVhat=sumhVh, sum_hD=sumhD, sum_hDhat=sumhDh,
               T=T, m1=m1, var=var, Ddiag=Ddiag, identity_T=T - (m1 * m1 + var - Ddiag),
               S17=S17, S17_decomp_resid=S17 - (F + (M / X0) * m1 + E_edge), M_over_X0=M / X0,
               classes=classes, models=models, seconds=time.time() - t0)
    return res


def main():
    Ns = [int(x) for x in sys.argv[1:]] or [10 ** 6]
    top = max(Ns)
    t = time.time()
    flags = prime_flags(top)
    primes = np.nonzero(flags)[0]
    print(f"sieve to {top}: {time.time()-t:.1f}s, {primes.size} primes", flush=True)
    out = []
    for N in Ns:
        assert N % 2 == 0
        r = analyse(N, flags, primes)
        out.append(r)
        print(f"N={N} sigma={r['sigma']:.5f} F={r['F']:.4f} S(a)={r['S_a']:.4f} "
              f"B={r['B']:.4f} L={r['Lsigned']:+.4f} Q={r['Q']:.4f} Z={r['Z']:.4f} "
              f"sum_hV={r['sum_hV']:.4f} sum_hD={r['sum_hD']:+.4f} sum_hDhat={r['sum_hDhat']:+.4f} "
              f"T={r['T']:.4f} 2F+L={2*r['F']+r['Lsigned']:.4f} "
              f"[id Z:{r['identity_Z_minus_L_minus_S']:.1e} ineq:{r['ineq_2F_minus_rhs']:.3f} "
              f"idT:{r['identity_T']:.1e} S17:{r['S17_decomp_resid']:.1e}] "
              f"a+: F={r['models']['plus']['F']:.3f} L={r['models']['plus']['L']:+.3f} "
              f"Z={r['models']['plus']['Z']:.3f} hDhat={r['models']['plus']['sum_hDhat']:+.3f} "
              f"T={r['models']['plus']['T']:.3f} | a-: F={r['models']['minus']['F']:.3f} "
              f"L={r['models']['minus']['L']:+.3f} Z={r['models']['minus']['Z']:.3f} "
              f"T={r['models']['minus']['T']:.3f} ({r['seconds']:.1f}s)", flush=True)
    tag = "_".join(str(N) for N in Ns) if len(Ns) <= 3 else f"{len(Ns)}N_{min(Ns)}_{max(Ns)}"
    with open(f"finite_N_{tag}.json", "w") as fh:
        json.dump(out, fh, indent=1)


if __name__ == "__main__":
    main()
