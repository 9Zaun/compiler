import csv
import matplotlib.pyplot as plt

pts = {}
for row in csv.reader(open("loops.csv")):
    if row and row[-1] == "ok":
        pts.setdefault(row[0], {})[int(row[2])] = float(row[5])  # kernel -> N -> GFLOP/s

plt.figure(figsize=(8, 4.5))
for k in ["ijk", "jik", "ikj", "kij", "jki", "kji"]:
    if k in pts:
        ns = sorted(pts[k])
        plt.plot(ns, [pts[k][n] for n in ns], "o-", label=k)
        print(k, [(n, pts[k][n]) for n in ns])
for x, label in [(180, "B fits L1 (~180)"), (992, "strip fits L1 (~992)")]:
    plt.axvline(x, ls="--", lw=0.8, color="gray")
    plt.text(x, plt.ylim()[1], label, rotation=90, va="top", ha="right", fontsize=8)
plt.xscale("log", base=2)
plt.xlabel("N (square matrices)")
plt.ylabel("GFLOP/s")
plt.title("6 loop orders, Apple M1, one P-core")
plt.legend()
plt.grid(alpha=0.3)
plt.tight_layout()
plt.savefig("loops.png", dpi=150)
