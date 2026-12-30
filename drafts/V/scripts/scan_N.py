"""Empirical scan of consecutive even N: distribution and extremes of the drafts'
pointwise quantities for true primes (F_N, L_N, Z_N - sum h Vhat, sum h Dhat, T_N).
Usage: python -B scan_N.py N0 count     (scans N0, N0+2, ..., N0+2(count-1))
Finite data only; it says nothing about whether the limsup conditions hold."""
import sys, json, math, time
import numpy as np
import finite_N as F


def main():
    N0, cnt = int(sys.argv[1]), int(sys.argv[2])
    if N0 % 2:
        N0 += 1
    Ns = [N0 + 2 * i for i in range(cnt)]
    flags = F.prime_flags(Ns[-1])
    primes = np.nonzero(flags)[0]
    rows = []
    t = time.time()
    for N in Ns:
        r = F.analyse(N, flags, primes)
        rows.append(dict(N=N, sigma=r["sigma"], F=r["F"], L=r["Lsigned"], Z=r["Z"],
                         hDhat=r["sum_hDhat"], T=r["T"], twoFL=2 * r["F"] + r["Lsigned"],
                         plus_hDhat=r["models"]["plus"]["sum_hDhat"]))
    keys = ["F", "L", "twoFL", "hDhat", "T", "plus_hDhat"]
    print(f"scan N in [{Ns[0]}, {Ns[-1]}], {cnt} even values, {time.time()-t:.0f}s, N^a={Ns[0]**0.115:.2f}")
    for k in keys:
        v = np.array([x[k] for x in rows])
        i, j = int(np.argmin(v)), int(np.argmax(v))
        print(f"  {k:11s} mean {v.mean():+.5f} sd {v.std():.5f} min {v.min():+.5f} (N={rows[i]['N']}) "
              f"max {v.max():+.5f} (N={rows[j]['N']})")
    s = np.array([x["sigma"] for x in rows])
    for k in ("L", "hDhat", "T"):
        v = np.array([x[k] for x in rows])
        print(f"  corr(sigma, {k}) = {np.corrcoef(s, v)[0,1]:+.3f}")
    print("  thresholds: hDhat<=0.0623, L<=0.07, T<=1.56 ; violations:",
          sum(x["hDhat"] > 0.0623 for x in rows), sum(x["L"] > 0.07 for x in rows),
          sum(x["T"] > 1.56 for x in rows))
    with open(f"scan_N_{Ns[0]}_{cnt}.json", "w") as fh:
        json.dump(rows, fh)


if __name__ == "__main__":
    main()
