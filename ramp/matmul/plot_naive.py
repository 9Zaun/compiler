import csv
import matplotlib.pyplot as plt

pts = {}
for row in csv.reader(open("results.csv")):
    if row and row[0] == "naive" and row[-1] == "ok":
        pts[int(row[2])] = float(row[5])  # N -> GFLOP/s; a later run of the same N overwrites an earlier one

ns = sorted(pts)
gf = [pts[n] for n in ns]
print(list(zip(ns, gf)))  # check these match your README table

plt.figure(figsize=(8, 4.5))
plt.plot(ns, gf, "o-")
plt.xscale("log", base=2)
for x, label in [(180, "B fits L1 (~180)"), (992, "strip fits L1 (~992)"), (1774, "B fits L2 (~1774)")]:
    plt.axvline(x, ls="--", lw=0.8, color="gray")
    plt.text(x, max(gf) * 1.02, label, rotation=90, va="bottom", ha="right", fontsize=8)
plt.annotate("N = 2048", (2048, pts.get(2048, 0)), textcoords="offset points", xytext=(-60, 10))
plt.xlabel("N (square matrices)")
plt.ylabel("GFLOP/s")
plt.title("Naive ijk matmul, Apple M1, one P-core")
plt.ylim(0, max(gf) * 1.25)
plt.grid(alpha=0.3)
plt.tight_layout()
plt.savefig("naive.png", dpi=150)
