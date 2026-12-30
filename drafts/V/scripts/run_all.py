"""Run every check and write logs to ../logs/.  Usage: python -B run_all.py [--quick]"""
import subprocess, sys, os, time

HERE = os.path.dirname(os.path.abspath(__file__))
LOGS = os.path.join(HERE, "..", "logs")
os.makedirs(LOGS, exist_ok=True)
quick = "--quick" in sys.argv

jobs = [
    ("sieve_selftest", ["sieve_cheb.py"]),
    ("bruteforce_check", ["bruteforce_check.py"]),
    ("exponent_tests", ["exponent_tests.py"]),
    ("draft1_check", ["draft1_check.py"]),
    ("class_volumes", ["class_volumes.py"]),
    ("theta0_sensitivity", ["theta0_sensitivity.py"]),
    ("finite_N_1e7", ["finite_N.py", "9999998", "10000000", "9999990"]),
]
if not quick:
    jobs += [
        ("constants_independent", ["constants_independent.py"]),
        ("finite_N_1e8", ["finite_N.py", "99999982", "100000000", "99999900", "99887766",
                          "98765432", "67108864"]),
    ]

ok = True
for name, args in jobs:
    t = time.time()
    res = subprocess.run([sys.executable, "-B"] + args, cwd=HERE, capture_output=True, text=True)
    with open(os.path.join(LOGS, name + ".log"), "w", encoding="utf-8") as fh:
        fh.write(res.stdout)
        if res.stderr:
            fh.write("\n[stderr]\n" + res.stderr)
    status = "ok" if res.returncode == 0 else f"FAILED ({res.returncode})"
    ok &= res.returncode == 0
    print(f"{name:24s} {status:12s} {time.time()-t:7.1f}s")
for f in os.listdir(HERE):
    if f.endswith(".json"):
        os.replace(os.path.join(HERE, f), os.path.join(LOGS, f))
print("ALL OK" if ok else "SOME JOBS FAILED")
print("Floating-point cross-checks only. No claim of a proof of Goldbach.")
sys.exit(0 if ok else 1)
