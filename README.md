# compiler

My ML compiler and ramp work before it (CS:APP and hand-written matmul on an Apple M1). Part of a public weekly log. 

## Ramp 0: Naive matrix multiplication on an M1, predicted vs measured

**Machine**: MacBook Air M1, single performance core, on AC power
**Build**: `cc -O3 -std=c11 -Wall -Wextra -ffp-contract=off -DACCELERATE_NEW_LAPACK -mcpu=apple-m1` (Apple clang, version: 17.0.0 (clang-1700.0.13.5)). `-ffp-contract=off` stops clang from silently fusing `a*b + c` into one FMA instruction, so the machine runs exactly the code I wrote.
**Method**: square float32 matrices, C = A·B, row-major, ijk loop order. 2 warm-up runs, then the median of 5 timed runs. GFLOP/s = 2N³ / time. Every result is checked against a float64 numpy reference with a rounding-error tolerance (all passed).


## Prediction (written before running)
Running `sysctl -a | grep perflevel0` yielded

```
...
hw.perflevel0.l1icachesize: 196608
hw.perflevel0.l1dcachesize: 131072
hw.perflevel0.l2cachesize: 12582912
...
```

(Cache line size- `hw.cachelinesize: 128`)

With 3 square matrices, each containing N^2 elements of type float32 (4 bytes), that's 3* N^2 *4 bytes of space required

l1d cache, the l1 data cache, should only be able to accommodate matrices of up to around N=105 before performance drops because jumping rows overflows out of cache memory.

that'd be the first drop-off; solving N for l2 cache's size gives exactly 1024, so around N=1025 is when the second performance drop SHOULD occur 

but do all three matrices need to fit in their entirety within the cache?

cache helps access data that's reused frequently; what gets reused in matrix multiplication?

- you can reuse the entire row of matrix A for every column of matrix B before evicting it 
- C is accessed only once for each of its elements

that means load the first N elements (first row) of A and the entire matrix B, and write to the C matrix at the end 

then evict the current elements of A, load the next N elements (second row) of A, repeat

thats N^2 + N + 1 storage size requirement, as opposed to 3N^2
each store is 4 bytes big
hence, 
if we are to fetch the entire matrix B once, 4(N^2 + N + 1) = 131072, 
N <= 180
at most, the square matrix is of size 180 to fit in L1D
beyond which there'll be a performance drop

But we can also continuously discard columns of B after their use and load new columns to accommodate for greater sizes- but we are forced to pull in cache line-sized blocks of 32 floats

if N represents the size of the matrix, then in this case:

4(N + 32N + 1) = 131072
N being the row of A, 32N being the 32 columns of B, 1 being the C element
N <= 992
hence, at most we can store a matrix of size 992 within L1D cache, but there'll be a drop in performance after the 180 threshold because we'll have to load N/32 times (N/32 fetches- and each fetch is a miss to consider)

Any value of N > 992 will produce a matrix whose column strips will not even fit within L1D cache- that'll be hard performance drop off point.

| N | Predicted |
|---|---|
| ≤ 180 | Fastest: all of B in L1 |
| 180 – 992 | Moderate drop: B re-fetched once per row of A |
| > 992 | Hard drop: 32× more L1 misses |

 ### Results
 ![naive GFLOP/s vs N](ramp/matmul/naive.png)
  
 | N | 64 | 96 | 128 | 160 | 192 | 256 | 384 | 512 | 768 | 896 | 1024 | 1152 | 1536 | 1792 | 1920 | 2047 | **2048** |
 |---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
 | GFLOP/s | 3.74 | 3.21 | 3.39 | 3.30 | 3.01 | 2.61 | 2.47 | 2.40 | 2.25 | 2.24 | 2.10 | 2.17 | 2.16 | 2.13 | 2.12 | 2.14 | **0.82** |

 Run-to-run noise is about ±10% (an earlier sweep gave 2.80 vs 3.34 at N = 112, and 1.99 vs 2.16 at N = 1536). Smaller Ns are noisier, since runs take under a millisecond. 

 ### Analysis
 1. **The first drop held**, about 3.3-3.4 GFLOP/s up to N = 160 which fell to around 2.6 by N = 256. 
 2. **The hard drop past 992 did NOT happen.** What was supposed to be 32x more L1 misses only cost about 5-10% (2.24 at 896 to 2.1-2.2 up to 2047).
 3. **The collapse at 2048 can't be about capacity.** B passes the 12 MB L2 size at N = 1774 yet 1792, 1920, and 2047 all run at around 2.1 GFLOP/s. Only N = 2048 collapses, 2.6x slower than N = 2047. One row of B is then exactly 8 KB, a power of two, so it must be evicting itself as it tries to map onto a few cache sets (conflict misses- CS:APP §6.4.4). N = 1024, also a power of 2, is slightly slower than 1152, which is aligned with this perspective. 

 ### Questions to investigate next
 1. **Why didn't 32x more L1 misses impact the performance? (answered in Ramp 1)** Either the sum variable in the naive loop is the limiting factor, waiting for the previous add, so L2 fetches overlap with that waiting; OR the hardware prefetcher fetches the strided column ahead of time. Tests: (1) measure one add chain directly (`peak_flops.c`, 1 accumulator), if it runs at 3.4 GFLOP/s, that's the ceiling; (2) test `ikj` order has no add chain in the inner loop.

 2. **Which cache level causes the 2048 collapse?** That would need cache associativity, which `sysctl` doesn't report. 


 ## Ramp 1: The 6 loop orders, predicted vs measured
 
 **Machine**: same as Ramp 0
 **Build**: same as Ramp 0
 **Method**: same harness and checks (2 warm-ups, median of 5 timed runs, checked against a float64 reference; all passed). Kernels `ijk jik ikj kij jki kji` (CS:APP §6.6.2). Raw results in `ramp/matmul/loops.csv`.
 
 ## Prediction (written before running)
 As per CS:APP §6.6.2, under the assumption that the array is too large to fit in the cache, counting the number of cache misses per iteration is an effective way of measuring performance. We consider the innermost loop for this.
 
 The math to be computed, for all loops (abstracting away the implementation for now): `C[i][j] += A[i][k] * B[k][j]`
 
 `j` loops (ikj, kij) should be the most efficient (only variable that doesn't lead to N-strides), followed by `k` loops (ijk, jik) (causes N-strides in B), followed by `i` loops (kji, jki), which should be the least efficient (causes N-strides in both A and C).
 
 ### Misses per inner-loop iteration
 (128-byte lines, float32 → 32 floats per line; large-N assumption)
 
 | Class | Loops | A | B | C | Total |
 |---|---|---|---|---|---|
 | AB | ijk, jik | 1/32 (row) | 1 (column) | 0 (in a register) | 1.03 |
 | AC | jki, kji | 1 (column) | 0 (in a register) | 1 (column) | 2.0 |
 | BC | kij, ikj | 0 (in a register) | 1/32 (row) | 1/32 (row) | 0.0625 |
 
 ### What Ramp 0 already tells me
 Ramp 0's ijk lost only ~5–10% past N = 992, despite ~32× more L1 misses. Ramp 0's Question 1 gave two candidate explanations:
 - The `sum` add chain is the limit, and the L2 fetches overlap with the waiting.
 - The hardware prefetcher fetches the strided column ahead of time.
 
 The test proposed there: `ikj` has no add chain in its inner loop.s
 
 ### Results
 ![6 loop orders GFLOP/s vs N](ramp/matmul/loops.png)
 
 GFLOP/s:
 
 | N | 64 | 128 | 192 | 256 | 384 | 512 | 768 | 1024 | 1152 | 1536 |
 |---|---|---|---|---|---|---|---|---|---|---|
 | ijk | 2.96 | 3.46 | 2.98 | 2.36 | 2.47 | 2.34 | 2.26 | 1.98 | 2.15 | 2.02 |
 | jik | 2.52 | 3.44 | 2.76 | 2.48 | 2.46 | 2.32 | 2.24 | 1.88 | 2.00 | 2.12 |
 | ikj | 12.19 | 30.17 | 10.85 | 24.80 | 25.43 | 24.13 | 25.75 | 24.64 | 24.17 | 20.81 |
 | kij | 13.44 | 29.13 | 18.87 | 18.41 | 20.12 | 19.97 | 19.31 | 19.46 | 16.80 | 16.34 |
 | jki | 1.76 | 3.07 | 2.99 | 0.56 | 1.29 | 0.52 | 0.65 | 0.34 | 1.13 | 0.45 |
 | kji | 2.90 | 4.25 | 1.03 | 0.56 | 1.34 | 0.51 | 0.67 | 0.36 | 1.18 | 0.43 |
 
 Measured speed ratios, against the miss model:
 
 | | Miss model | N = 512 | N = 1024 |
 |---|---|---|---|
 | ikj vs ijk | 16.5× fewer misses | 10.3× faster | 12.4× faster |
 | ijk vs jki | 1.9× fewer misses | 4.5× faster | 5.9× faster |
 
 ### Test: the add chain (`peak_flops.c`)
 **Method**: two 1024-element float arrays (8 KB in total, so they always stay in L1). 50M multiply-adds, summed into 1, 2, 4 or 8 independent sums that are combined at the end. Same compiler flags as the harness. With no `-ffast-math`, clang can't reorder float additions, so one sum is one dependency chain: each add has to wait for the previous add's result.
 
 | Independent sums | 1 | 2 | 4 | 8 |
 |---|---|---|---|---|
 | GFLOP/s (first run) | 1.92 | 4.05 | 8.45 | 16.58 |
 
 One sum re-measured after the other blocks had run, 4 runs: 1.73, 2.01, 2.06, 2.04, so about **2.0 GFLOP/s**. Whichever block runs first in the program is unstable (two sums gave 1.94–3.95 when run first), so the core apparently needs a warm-up, as the harness already does.
 
 The 8-sum result needs more than 4 floating-point operations per cycle, so clang has probably vectorised it. I haven't checked the assembly for it.
 
 ### Analysis
 1. **The ranking held.** j-innermost (ikj, kij) ran at ~17–25 GFLOP/s, k-innermost (ijk, jik) at ~2–2.5, and i-innermost (jki, kji) at ~0.3–0.7 for N ≥ 256.
 
 2. **The ratios didn't.** ikj beat ijk by 10–12×, not 16.5×. ijk beat jki by 4.5–6×, not 1.9×. Miss counts predicted the order, but not the size of the gaps, because misses aren't the only limit on speed.
 
 3. **Answer to Ramp 0's Question 1: ijk is limited by its add chain.** Doubling the independent sums doubles the speed, so a single sum is held back by waiting on its own previous add. That chain runs at ~2.0 GFLOP/s, and ijk sits at ~2.0–2.2 past N = 992. The loads in ijk don't depend on `sum`, so the CPU can start them early, and they finish while each add is still waiting. So the extra misses past 992 cost almost nothing: they were never the slowest part. The assembly (`cc -S`) agrees: clang vectorised ijk's multiplies (`fmul.4s`), but the adds stay one chain into a single register, in order.
 
 4. **Memory still matters when it is the slowest part.** jki and kji have *no* add chain, since each iteration updates a different `C[i][j]`. Yet they run at 0.34–0.67 GFLOP/s, 3–6× below one chain. Both of their matrices are walked down columns, so for them memory is the limit.
 
 5. **ikj is fast for both reasons:** it has no add chain, and its loads go along rows. Its 24–30 GFLOP/s is above what scalar code can do on one core, so clang must have vectorised it. That's inferred from the speed; I haven't checked the assembly.
 
 6. **Pairs matched**, within noise: ijk ≈ jik and jki ≈ kji. ikj ran ~20% faster than kij at most sizes, which the miss model doesn't predict (see open questions).
 
 7. **Power-of-two sizes.** ijk dips at N = 1024 (1.98 vs 2.15 at 1152), as in Ramp 0. jki and kji run 2–3× faster at N = 384 and 1152 than at 256, 512, 768, 1024 and 1536, and N = 1024 is the slowest. All of this fits the conflict misses from Ramp 0 (§6.4.4), with strided columns mapping onto too few cache sets.
 
 ### Questions to investigate next
 1. **ijk at N = 128 (3.46) is faster than one chain (~2.0)**, even though its assembly shows a single chain. Unexplained, and parked: it doesn't affect the next kernels.
 2. **Why is ikj ~20% faster than kij** when their miss counts are equal?
 3. **Exact set mapping for the power-of-two slowdowns.** This needs L1's associativity, which `sysctl` doesn't report.
 4. **Whether early loads come from the CPU looking ahead in the loop or from the prefetcher.** The data doesn't separate them, and the M1's prefetcher can't be switched off.
 5. **Small-size outliers**: ikj at N = 64 and 192, and kji at 192. These runs take about 1 ms or less and need re-running with more repeats.


 ## Ramp 2: Tiled matmul, predicted vs measured
 
 **Machine**: same as Ramp 0
 **Build**: same as Ramp 0, plus `-DBS=<tile size>`
 **Method**: same harness and checks. `mm_blocked`, built from ikj (the fastest order in Ramp 1). One run per tile size BS = 8, 16, 32, 64, 96, 104, 128, 256 at N = 256, 512, 1024, 1536, 1792, 2000. Raw results in `ramp/matmul/blocked_<BS>.csv`.
 
 ## Prediction (written before running)
 
 ### The problem tiling solves in ikj
ikj already has good spatial locality- that was the purpose of Ramp 1. We take 1-strides through B in the innermost loop- the data required is right next to each other. 
However, the way the loop is structured may not have the best temporal locality- data may not be frequently reused once loaded. 
With this loop, each element in array B is reused only after a long time (since `i` is the first iterating variable that gets set, the next time the same `k` and `j` reoccur is after a whole round of N^2 iterations)
Tiling should solve this- each `B[k][j]` should be immediately reused for multiple `A[i][k]` elements
For this, we segregate B into several smaller blocks so the elements `B[k][j]` reoccur more frequently once they do start occurring. 
 
 ### How I tiled it

 I'll have 3 nested loops traversing in the ikj order, but taking leaps the size of each block. 
 Within this loop, i'll have 3 nested loops running through all the elements within each block in the same ikj order. This loop order keeps the A tile the same, while changing B and C. 
 
 
 ### Working set of one block
 Three tiles = 3*`BS`^2 floats = (3*`BS`^2) / 32 lines <= 1024.
 Solving for BS = 104.
 
 ### Predicted best tile
 - Largest BS that fits in L1: around 104
 - Largest BS that fits in L2: around 1024
 - Predicted best BS: around 95, since the cache will contain other data too
 - When BS is too small: Lesser efficiency, since `MNK/16B` determines the miss count- higher the B, lower the miss count
 - When BS is too large: the arrays will overflow out of the cache, access time slows down, hence efficiency slows too
 
 ### Predicted speed by size range
 | N | What fits | ikj (measured / expected) | Best blocked (predicted) |
 |---|---|---|---|
 | 256 | One matrix (256 KB) is larger than L1; all three fit in L2 | 24.8 | almost the same as ikj, a bit better maybe. ~25 |
 | 1024 | One matrix is 4 MB; all three together are about the L2 size | 24.6 | Still within L2, maybe a slight increase or the same as ikj |
 | 1536 | One matrix (9.4 MB) fits in L2; all three do not | 20.8 | An increase back to 24-25 |
 | 1792, 2000 | One matrix is larger than L2 (past N ≈ 1774) | around 17.5 (expected) | maybe ~23 |
 
 ### Results
 ![Tiled matmul GFLOP/s vs tile size](ramp/matmul/blocked.png)
 
 GFLOP/s:
 
 | BS \ N | 256 | 512 | 1024 | 1536 | 1792 | 2000 |
 |---|---|---|---|---|---|---|
 | 8 | 2.02 | 2.05 | 1.99 | 2.00 | 1.97 | 1.99 |
 | 16 | 8.63 | 8.67 | 8.40 | 8.77 | 8.58 | 8.56 |
 | 32 | 7.19 | 13.30 | 12.41 | 13.31 | 13.06 | 13.18 |
 | 64 | 13.72 | 19.09 | 16.97 | 19.16 | 19.68 | 19.53 |
 | 96 | 9.01 | 19.34 | 19.18 | 18.65 | **27.90** | 27.13 |
 | 104 | 8.58 | 17.27 | 16.62 | 16.10 | 20.25 | 20.57 |
 | 128 | 11.39 | **21.80** | **21.05** | 18.67 | 26.76 | **28.31** |
 | 256 | 11.90 | 21.09 | 19.65 | **19.05** | 18.37 | 18.95 |
 | ikj (no tiling) | **24.80** | **24.13** | **24.64** | **20.81** | 20.65 | 21.03 |
 
 ### Analysis
 1. Best tile: No single best tile size. However, for all sizes of N other than 256, the peak GFLOP/s occurred at around BS= 96 and 128, but dipped at 104. N=512,1024,1536 cluster together, and N=1792,2000 cluster together independently at BS=96,128. N=256 peaked at BS=64. BS=128 seems to be the overall best tile as the size of N increases. However, only N=1792,2000 benefitted from the blocking and had a GFLOP/s greater than untiled ikj (from ramp 1).
 
 2. Small tiles: Much lower performance for all sizes of N than 1) other tile sizes 2) untiled ikj loops. The GFLOP/s is also nearly identical for all sizes of N at lower tile sizes. 
 
 3. Large tiles: Performance varies between different N sizes, but generally increases as tile size increases. Only surpasses untiled ikj performance in large sizes of N. Smaller Ns continue to perform poorly compared to untiled ikj.

 4. Tiled vs ikj: Tiling only beat untiled at N=1792, 2000 (about 1.35x). Below the L2 size, ikj untiled was faster compared to every tiled implementation. 
 
 
 ### After the attempt: Boehm, *Fast Multidimensional Matrix Multiplication on CPU*
 1. **He tiles only the k loop, and moves it outermost:** `innerTile → row → inner → column`. One strip of T rows of B stays in cache and is reused for every row of A before he moves to the next strip. Rows of C are revisited once per strip (K/T times). My version (i, k, j tile loops) keeps the A tile instead and revisits B and C.
 2. **Splitting a loop does nothing unless part of it moves outward.** `row → innerTile → inner → column` gives exactly the same access order as plain ikj. Tiling = split a loop + move part of it outward, and the move decides which matrix is reused and which is revisited.
 3. **His inner loop runs over the full width N, not over the tile size.** That avoids the cost of short inner loops, which is why my BS = 8 and 16 were slow at every N (~2.0 and ~8.6 GFLOP/s).
 4. **His prediction missed too.** His working-set estimate gave a tile of ~3.5, but a grid search found 16 fastest. He names loop overhead, prefetching and associativity as reasons. Same lesson as my BS = 128 being fast although 3·T² doesn't fit in L1: with my inner order, one tile step needs the whole B tile but only one row each of A and C (about T² + 2T floats, so T ≤ ~180).
 5. **Tiling was his smallest gain:** loop reorder 1512 → 89 ms, tiling 89 → 70 ms (~1.27×), multithreading 70 → 16 ms. That matches my result: ~1.35× past the L2 size, nothing below it.
 6. **Multithreading:** he splits C into 256×256 blocks across 8 threads (OpenMP `collapse(2)` on the row and column tile loops). k is not split, so each thread owns its C block and no partial sums need combining.
 7. **Not directly comparable:** he compiles with `-ffast-math -march=native` on an x86 i7. I keep `-ffast-math` off.

 ### My Understanding of the Tiling Outer Loop Harness
 All tiling implementations have some order of outer loops that act as a "harness", directing where the tile in consideration should go next.
 
 **Coverage (correctness).** Each of i, j and k must be covered over its full range, in one of two ways: a harness loop plus an inner compute loop that ranges only over the tile, or an inner compute loop that ranges over the whole matrix.
 - If the inner compute loops range only over the tile, the harness must contain all three variables. This full harness ensures that every output element in C receives all the multiply and adds it is due to receive, whatever the order of the harness.
 - If an inner compute loop ranges over the whole matrix, that variable needs no harness loop.
 
 **The anchor (reuse).** It is the order of variables in this harness that determines what matrix acts as the "anchor": the matrix that is used up completely before the harness moves on, so it is never revisited. The anchor is the matrix that does not use the innermost harness variable.
 
 In the harness, say you have ijk before the inner matrix multiplication loops: since i and j are determined first, C becomes the anchor matrix; the k harness loop and the inner ijk loops go through the tiles, but the ij harness ensures that each C tile receives all its multiply and adds before the harness moves on to the next C tile.
 Hence, C is not revisited, whilst the rest are.
 And the movement across A and B is determined by the inner traversal variable, k (inner as in, A[i][*k*], B[*k*][j]).
 
 With my ikj implementation, my harness controls i, k and j in that order: meaning A is my anchor matrix and does not get revisited, as determined by i and k. j determines the traversal amongst B and C, over which the anchored A[i][k] partition gets distributed.
 
 With Boehm's implementation, his harness only controls k. His inner i and j loops range over the whole matrix, so they need no harness loops, and coverage still holds. A is his anchor (each A[i][k] is used once). B is revisited for every row, but its strip stays in the cache, so the repeats are hits. C is revisited once per k strip.
 
 **Summary:** coverage decides whether C is correct. The anchor decides how many times each matrix is loaded again, so it decides speed, not correctness.
 
 I figured out this abstraction hoping to find some objectively good harness order/technique, but it appears that all of them have tradeoffs and there's no harness combination that can exploit temporal and spatial locality better than others all the time. Situationally they can beat each other, which is probably why fast libraries don't choose one anchor: they tile at several levels and anchor a different matrix at each. C sits in registers (its running sums stay there for the whole k loop, so C is read and written once per tile and gives many independent accumulators), a block of A in L2, and a thin sliver of B in L1.
 
 ### Questions to investigate next
 1. **Why is BS = 104 slower than both 96 and 128 at every N ≥ 512?** One possibility: a row of a 104-wide tile is 416 bytes, which isn't a multiple of the 128-byte line, so tile rows don't line up with cache lines.
 2. **Why does BS = 128 dip at N = 1536** (18.67, against 26.76 at 1792)? Possibly conflict misses: one row of the matrix is 6 KB, which is 3 × 2 KB.
 3. **Why are BS = 96 and 104 so slow at N = 256** (9.0 and 8.6)? 256 isn't a multiple of either, so each pass ends with a partial edge tile.
 4. **Does the working set really follow T² + 2T rather than 3·T²?** Sweep BS = 160 and 192. The T² + 2T model predicts these still fit in L1 (T ≤ ~180), so 160 should stay fast and 192 should start to drop.
 5. **Does a different anchor help below the L2 size?** Run the CMU order (harness i, j, k, anchoring C, which is read and written) and Boehm's k-only tiling on the same harness, and compare them with my i, k, j order.
 6. **Next stage:** tiling at several levels, with a small C tile held in NEON registers (week 6). This is where tiling should beat untiled ikj at every N.

 
 ### What's mine
 The kernels (`mm_naive` and the six loop orders), `peak_flops.c`, the predictions and the measurements are mine.
 
 The results, analysis and test write-ups were discussed and drafted with the help of AI (Claude) from my data and reasoning, then edited by me. `plot_naive.py` and `plot_loops.py` are AI-written plotting tools.
 
 The benchmark harness (`bench.c`, `make_ref.py`, `Makefile`) is AI-generated scaffolding from a private practice repo.
