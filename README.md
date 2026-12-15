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
 1. **Why didn't 32x more L1 misses impact the performance?** Either the sum variable in the naive loop is the limiting factor, waiting for the previous add, so L2 fetches overlap with that waiting; OR the hardware prefetcher fetches the strided column ahead of time. Tests: (1) measure one add chain directly (`peak_flops.c`, 1 accumulator), if it runs at 3.4 GFLOP/s, that's the ceiling; (2) test `ikj` order has no add chain in the inner loop.

 2. **Which cache level causes the 2048 collapse?** That would need cache associativity, which `sysctl` doesn't report. 


### What's mine
The `mm_naive` kernel, the predictions, the measurements, are mine.

The results and analysis sections were discussed and drafted with the help of AI (Claude) from my data, then edited by me. 

The benchmark harness (`bench.c`, `make_ref.py`, `Makefile`) is AI-generated scaffolding from a private practice repo.
