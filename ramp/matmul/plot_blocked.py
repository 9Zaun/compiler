import csv, glob, re
import matplotlib.pyplot as plt

data = {}  # N -> {BS: GFLOP/s}
for f in glob.glob("blocked_*.csv"):
    bs = int(re.search(r"blocked_(\d+)\.csv", f).group(1))
    for row in csv.reader(open(f)):
        if row and row[-1] == "ok":
            data.setdefault(int(row[2]), {})[bs] = float(row[5])

ikj = {}
for row in csv.reader(open("loops.csv")):
    if row and row[0] == "ikj" and row[-1] == "ok":
        ikj[int(row[2])] = float(row[5])

plt.figure(figsize=(8, 4.5))
for n in sorted(data):
    bss = sorted(data[n])
    line, = plt.plot(bss, [data[n][b] for b in bss], "o-", label=f"N = {n}")
    if n in ikj:
        plt.axhline(ikj[n], ls="--", lw=0.8, color=line.get_color())
plt.xscale("log", base=2)
plt.xticks([8, 16, 32, 64, 96, 128, 256], ["8", "16", "32", "64", "96", "128", "256"])
plt.xlabel("Tile size BS")
plt.ylabel("GFLOP/s")
plt.title("Tiled ikj matmul, Apple M1, one P-core (dashed = untiled ikj)")
plt.legend(fontsize=8)
plt.grid(alpha=0.3)
plt.tight_layout()
plt.savefig("blocked.png", dpi=150)
