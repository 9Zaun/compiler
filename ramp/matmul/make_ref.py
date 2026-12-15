"""Write A, B, C = A@B (computed in float64, rounded to f32) and |A|@|B| for the harness's tolerance.
   python3 make_ref.py M N K      (default 512 512 512)"""
import os, sys
import numpy as np
M, N, K = (int(x) for x in sys.argv[1:4]) if len(sys.argv) >= 4 else (512, 512, 512)
rng = np.random.default_rng(0)
A = rng.uniform(-1, 1, (M, K)).astype(np.float32); B = rng.uniform(-1, 1, (K, N)).astype(np.float32)
os.makedirs("ref", exist_ok=True)
tag = f"{M}_{N}_{K}"
A.tofile(f"ref/A_{tag}.f32"); B.tofile(f"ref/B_{tag}.f32")
(A.astype(np.float64) @ B.astype(np.float64)).astype(np.float32).tofile(f"ref/C_{tag}.f32")
(np.abs(A).astype(np.float64) @ np.abs(B).astype(np.float64)).astype(np.float32).tofile(f"ref/ABS_{tag}.f32")
print(f"wrote ref/*_{tag}.f32")
