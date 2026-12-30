"""Independent test of the exponent claims in draft IV (A5, A7, B1, B3, B4)
against the four conditions of Lichtman, arXiv:2309.08522v1, Proposition 5.2:

    Q1 < N x^-eps,  N^2 Q2 Q3^2 < x^(1-8eps),
    a^theta N Q1 Q2^5 Q3^2 < x^(2-15eps),  (N Q3/Q2)^(2 theta) N Q1 Q2^5 Q3^2 < x^(2-15eps)

with a = target ~ x (a^theta = x^theta), theta = 7/32; all sizes are exponents of x.
The modulus = (marked prime(s), exponent t) x (well-factorable weight of level b); the
weight may be split into three arbitrary pieces, and the mark may go in any piece.

Feasibility of a split is decided EXACTLY as a small linear programme
(maximise the smallest slack over (s1, s2), vertex enumeration), so no grid artefacts.

B3: random and adversarial Heath-Brown (k=3) slot configurations; each is accepted if
Prop 5.2 works with some single slot as the short variable N, or Prop 3.2 applies
(two free rough slots, level <= (2/3)(1-m)), or one free slot is longer than the
modulus (fundamental lemma).  A configuration accepted by none is a counterexample.
Linear inequalities only.
"""
import itertools, random

TH = 7 / 32
EPS = 1e-7


def _constraints(N, t, pos, level, eps=EPS):
    """Return list of (a1, a2, c) meaning a1*s1 + a2*s2 + c >= tau (strict slack),
    and hard constraints (a1, a2, c) >= 0.  s3 = level - s1 - s2."""
    # Q_i = s_i + t*[i==pos];  express Q1,Q2,Q3 as affine in (s1,s2)
    Q = [[1.0, 0.0, 0.0], [0.0, 1.0, 0.0], [-1.0, -1.0, level]]  # coefficients of s1,s2,const
    Q[pos] = [Q[pos][0], Q[pos][1], Q[pos][2] + t]

    def lin(*terms):
        a1 = a2 = c = 0.0
        for coef, q in terms:
            a1 += coef * q[0]
            a2 += coef * q[1]
            c += coef * q[2]
        return a1, a2, c

    soft = []
    # slack1 = N - eps - Q1
    a1, a2, c = lin((-1.0, Q[0]))
    soft.append((a1, a2, c + N - eps))
    # slack2 = 1-8eps - 2N - Q2 - 2Q3
    a1, a2, c = lin((-1.0, Q[1]), (-2.0, Q[2]))
    soft.append((a1, a2, c + 1 - 8 * eps - 2 * N))
    # slack3 = 2-15eps - theta - N - Q1 - 5Q2 - 2Q3
    a1, a2, c = lin((-1.0, Q[0]), (-5.0, Q[1]), (-2.0, Q[2]))
    soft.append((a1, a2, c + 2 - 15 * eps - TH - N))
    # slack4 = 2-15eps - 2theta(N+Q3-Q2) - N - Q1 - 5Q2 - 2Q3   (the max(0,.) branch
    # with value 0 is implied by slack3)
    a1, a2, c = lin((-1.0, Q[0]), (-5.0 + 2 * TH, Q[1]), (-2.0 - 2 * TH, Q[2]))
    soft.append((a1, a2, c + 2 - 15 * eps - N - 2 * TH * N))
    hard = [(1.0, 0.0, 0.0), (0.0, 1.0, 0.0), (-1.0, -1.0, level)]
    return soft, hard


def _solve3(rows):
    # rows: three equations a1*s1 + a2*s2 + a3*tau = b
    (a, b, c, d), (e, f, g, h), (i, j, k, l) = rows
    det = a * (f * k - g * j) - b * (e * k - g * i) + c * (e * j - f * i)
    if abs(det) < 1e-14:
        return None
    s1 = (d * (f * k - g * j) - b * (h * k - g * l) + c * (h * j - f * l)) / det
    s2 = (a * (h * k - g * l) - d * (e * k - g * i) + c * (e * l - h * i)) / det
    tau = (a * (f * l - h * j) - b * (e * l - h * i) + d * (e * j - f * i)) / det
    return s1, s2, tau


def best_slack(N, t, pos, level):
    soft, hard = _constraints(N, t, pos, level)
    eqs = [(a1, a2, -1.0, -c) for (a1, a2, c) in soft]        # a.s + c - tau = 0
    eqs += [(a1, a2, 0.0, -c) for (a1, a2, c) in hard]        # a.s + c = 0
    eqs.append((0.0, 0.0, 1.0, 1.0))                          # tau = 1 (cap)
    best = -1e9
    for tri in itertools.combinations(eqs, 3):
        sol = _solve3(tri)
        if sol is None:
            continue
        s1, s2, tau = sol
        if tau > 1 + 1e-12:
            continue
        ok = all(a1 * s1 + a2 * s2 + c >= tau - 1e-12 for (a1, a2, c) in soft) and \
            all(a1 * s1 + a2 * s2 + c >= -1e-12 for (a1, a2, c) in hard)
        if ok and tau > best:
            best = tau
    return best


def feasible(N, t, level):
    return max(best_slack(N, t, pos, level) for pos in range(3)) > 0


def bfun(v):
    mu = 25 / 128
    return (1 - v) / 2 if v <= mu else 57 / 64 - 5 * v / 2


def test_single_tag(trials=3000, eta=1e-3):
    """A5/A7 (and B1 with t = v + w <= 25/112): residual level b(t)-eta, any slot in [kappa, 0.391]."""
    rng = random.Random(1)
    bad = []
    for _ in range(trials):
        t = rng.uniform(0.0, 25 / 112)
        w = rng.uniform(0.002, 0.391)
        if not feasible(w, t, bfun(t) - eta):
            bad.append((round(t, 5), round(w, 5)))
    return bad


def d_B3(v):
    v1 = 57 / 224
    return 57 / 64 - 1.5 * v if v <= v1 else 19 / 16 - 8 * v / 3


def config_ok(v, d, mus, frees, kappa, eta):
    level = d - v - eta
    slots = mus + frees
    for w in slots:
        if w >= kappa and feasible(w, v, level):
            return "5.2"
    big_free = sorted([f for f in frees if f >= kappa], reverse=True)
    for i in range(len(big_free)):
        for j in range(i + 1, len(big_free)):
            m = 1 - big_free[i] - big_free[j]
            if d - eta <= (1 - m) * (2 / 3 - 3e-6):
                return "3.2"
    for f in frees:
        if f > d + 1e-6:
            return "trivial"
    return None


def random_config(rng):
    while True:
        n_mu = rng.randint(0, 3)
        n_free = rng.randint(1, 3)
        k = n_mu + n_free
        cuts = sorted(rng.random() for _ in range(k - 1))
        parts = [b - a for a, b in zip([0] + cuts, cuts + [1])]
        for i in range(k):
            if rng.random() < 0.3:
                parts[i] *= 1e-3
        s = sum(parts)
        parts = [p / s for p in parts]
        mus, frees = parts[:n_mu], parts[n_mu:]
        if all(m <= 1 / 3 for m in mus):
            return mus, frees


def adversarial_configs(v, d, kappa, n=40, rng=None):
    """Two slots in the gap (d/2, v) and the rest on one large slot, plus variants
    with the large slot split or with mu-slots in the gap."""
    rng = rng or random.Random(0)
    out = []
    lo, hi = d / 2, v
    for _ in range(n):
        if hi <= lo:
            break
        a = rng.uniform(lo, hi)
        b = rng.uniform(lo, hi)
        small = rng.uniform(0, 2 * kappa)
        rest = 1 - a - b - small
        if rest <= 0:
            continue
        typ = rng.randint(0, 3)
        if typ == 0:
            out.append(([a, b], [rest, small]))            # gap slots are mu-slots
        elif typ == 1:
            out.append(([], [a, b, rest + small]))         # all free
        elif typ == 2:
            out.append(([a], [b, rest, small]))
        else:
            # rest itself in the gap region or near 0.391-0.48
            out.append(([a, small], [b, rest]))
    return out


def test_B3(trials=2500, kappa=0.004, eta=1e-3, bump=0.0):
    rng = random.Random(7)
    bad, kinds = [], {}
    for _ in range(trials):
        v = rng.uniform(0.25, 33 / 128)
        d = d_B3(v) + bump
        cfgs = [random_config(rng)] + adversarial_configs(v, d_B3(v), kappa, n=3, rng=rng)
        for mus, frees in cfgs:
            k = config_ok(v, d, mus, frees, kappa, eta)
            kinds[k] = kinds.get(k, 0) + 1
            if k is None:
                bad.append((round(v, 5), [round(x, 4) for x in mus], [round(x, 4) for x in frees]))
    return bad, kinds


def test_B4(trials=2000, eta=1e-3):
    rng = random.Random(3)
    bad = []
    for _ in range(trials):
        x = rng.uniform(0.357, 1 - 0.115 - 0.357)
        d = min(1 - x, 57 / 160 + 0.6 * x) - eta
        if d < 0.569:
            continue
        if not feasible(x, 0.0, d):
            bad.append(round(x, 5))
    return bad


if __name__ == "__main__":
    bad = test_single_tag()
    print("A5/A7/B1 single (or merged double) tag t<=25/112, slot in [0.002,0.391]: failures",
          len(bad), bad[:4])
    bad, kinds = test_B3()
    print("B3 v in [1/4,33/128] at the claimed level: failures", len(bad), "methods", kinds)
    for b in bad[:6]:
        print("   ", b)
    for bump in (0.002, 0.005, 0.01):
        bad2, kinds2 = test_B3(trials=800, bump=bump)
        print(f"B3 with level raised by {bump}: failures {len(bad2)} of {sum(kinds2.values())}", bad2[:2])
    print("B4 switched sequence (d_x>=0.569): failures", len(test_B4()))
