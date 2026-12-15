// Matmul kernels you write. Row-major, single precision:  C[M x N] = A[M x K] * B[K x N]
// C is NOT zeroed by the harness before each call; each kernel must fully overwrite C.
#ifndef KERNELS_H
#define KERNELS_H
typedef int (*matmul_fn)(int M, int N, int K, const float *A, const float *B, float *C);
// return 0 on success, -1 for "not implemented yet" (the harness then skips the kernel)
int mm_naive(int M, int N, int K, const float *A, const float *B, float *C);
int mm_ijk(int M, int N, int K, const float *A, const float *B, float *C);
int mm_ikj(int M, int N, int K, const float *A, const float *B, float *C);
int mm_jik(int M, int N, int K, const float *A, const float *B, float *C);
int mm_jki(int M, int N, int K, const float *A, const float *B, float *C);
int mm_kij(int M, int N, int K, const float *A, const float *B, float *C);
int mm_kji(int M, int N, int K, const float *A, const float *B, float *C);
int mm_blocked(int M, int N, int K, const float *A, const float *B, float *C);
int mm_neon(int M, int N, int K, const float *A, const float *B, float *C);
int mm_threaded(int M, int N, int K, const float *A, const float *B, float *C);
#endif
