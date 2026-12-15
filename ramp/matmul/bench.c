// Matmul benchmark + correctness harness.  See ../README.md.
//   ./bench [-n N | -m M -n N -k K] [-r repeats] [-w warmups] [-f kernel] [-csv out.csv]
// Correctness: compared against a reference produced by numpy (make_ref.py) -> no reference matmul lives in C here.
#define _POSIX_C_SOURCE 199309L
#include <math.h>
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
#include <time.h>
#include "kernels.h"
#ifdef __APPLE__
#include <Accelerate/Accelerate.h>
static int mm_accelerate(int M, int N, int K, const float *A, const float *B, float *C) {
  cblas_sgemm(CblasRowMajor, CblasNoTrans, CblasNoTrans, M, N, K, 1.0f, A, K, B, N, 0.0f, C, N);
  return 0;
}
#endif

typedef struct { const char *name; matmul_fn fn; } kernel;
static kernel KERNELS[] = {
  {"naive", mm_naive}, {"ijk", mm_ijk}, {"ikj", mm_ikj}, {"jik", mm_jik}, {"jki", mm_jki}, {"kij", mm_kij},
  {"kji", mm_kji}, {"blocked", mm_blocked}, {"neon", mm_neon}, {"threaded", mm_threaded},
#ifdef __APPLE__
  {"accelerate", mm_accelerate},
#endif
};
#define NK (int)(sizeof(KERNELS) / sizeof(KERNELS[0]))

static double now(void) { struct timespec t; clock_gettime(CLOCK_MONOTONIC, &t); return t.tv_sec + t.tv_nsec * 1e-9; }
static int cmpd(const void *a, const void *b) { double x = *(const double *)a, y = *(const double *)b; return (x > y) - (x < y); }

static float *read_f32(const char *path, size_t n) {
  FILE *f = fopen(path, "rb");
  if (!f) return NULL;
  float *p = malloc(n * sizeof(float));
  size_t got = fread(p, sizeof(float), n, f);
  fclose(f);
  if (got != n) { free(p); return NULL; }
  return p;
}

int main(int argc, char **argv) {
  int M = 512, N = 512, K = 512, reps = 10, warm = 2;
  const char *only = NULL, *csv = NULL;
  for (int i = 1; i < argc; i++) {
    if (!strcmp(argv[i], "-n") && i + 1 < argc) { N = atoi(argv[++i]); if (M == 512) M = N; if (K == 512) K = N; }
    else if (!strcmp(argv[i], "-m") && i + 1 < argc) M = atoi(argv[++i]);
    else if (!strcmp(argv[i], "-k") && i + 1 < argc) K = atoi(argv[++i]);
    else if (!strcmp(argv[i], "-r") && i + 1 < argc) reps = atoi(argv[++i]);
    else if (!strcmp(argv[i], "-w") && i + 1 < argc) warm = atoi(argv[++i]);
    else if (!strcmp(argv[i], "-f") && i + 1 < argc) only = argv[++i];
    else if (!strcmp(argv[i], "-csv") && i + 1 < argc) csv = argv[++i];
    else { fprintf(stderr, "usage: %s [-n N] [-m M -k K] [-r reps] [-w warmups] [-f kernel] [-csv file]\n", argv[0]); return 2; }
  }
  char pa[256], pb[256], pc[256], pabs[256];
  snprintf(pa, sizeof pa, "ref/A_%d_%d_%d.f32", M, N, K); snprintf(pb, sizeof pb, "ref/B_%d_%d_%d.f32", M, N, K);
  snprintf(pc, sizeof pc, "ref/C_%d_%d_%d.f32", M, N, K); snprintf(pabs, sizeof pabs, "ref/ABS_%d_%d_%d.f32", M, N, K);
  float *A = read_f32(pa, (size_t)M * K), *B = read_f32(pb, (size_t)K * N), *R = read_f32(pc, (size_t)M * N),
        *ABS = read_f32(pabs, (size_t)M * N);
  if (!A || !B || !R || !ABS) { fprintf(stderr, "missing reference files for %dx%dx%d: run  python3 make_ref.py %d %d %d\n", M, N, K, M, N, K); return 2; }
  float *C = malloc((size_t)M * N * sizeof(float));
  double *t = malloc(sizeof(double) * (reps > 0 ? reps : 1));
  FILE *out = csv ? fopen(csv, "a") : NULL;
  double flops = 2.0 * M * N * K, bytes = 4.0 * ((double)M * K + (double)K * N + (double)M * N);
  // Tolerance: f32 dot product of length K has forward error <= gamma_K * sum|a||b|, gamma_K ~ K*eps (Higham, Thm 3.1).
  // We allow 2*K*eps*(|A||B|)_ij + 1e-6 per element (eps = 2^-24). Blocked/vectorised orders stay within this bound.
  const double eps = 5.960464477539063e-08;
  printf("M=%d N=%d K=%d  repeats=%d warmups=%d  (median time; GFLOP/s = 2MNK/t)\n", M, N, K, reps, warm);
  printf("%-11s %10s %10s %9s  %s\n", "kernel", "median_ms", "GFLOP/s", "max_err", "check");
  for (int k = 0; k < NK; k++) {
    if (only && strcmp(only, KERNELS[k].name)) continue;
    for (size_t i = 0; i < (size_t)M * N; i++) C[i] = NAN;   // stale results must not pass
    if (KERNELS[k].fn(M, N, K, A, B, C) != 0) { printf("%-11s %10s %10s %9s  not implemented\n", KERNELS[k].name, "-", "-", "-"); continue; }
    double maxerr = 0; long bad = 0;
    for (size_t i = 0; i < (size_t)M * N; i++) {
      double e = fabs((double)C[i] - (double)R[i]), tol = 2.0 * K * eps * ABS[i] + 1e-6;
      if (!(e <= tol)) bad++;               // NaN counts as bad
      if (e > maxerr || isnan(e)) maxerr = isnan(e) ? INFINITY : e;
    }
    for (int w = 0; w < warm; w++) KERNELS[k].fn(M, N, K, A, B, C);
    for (int r = 0; r < reps; r++) { double t0 = now(); KERNELS[k].fn(M, N, K, A, B, C); t[r] = now() - t0; }
    qsort(t, reps, sizeof(double), cmpd);
    double med = reps % 2 ? t[reps / 2] : 0.5 * (t[reps / 2 - 1] + t[reps / 2]);
    printf("%-11s %10.3f %10.2f %9.2e  %s\n", KERNELS[k].name, med * 1e3, flops / med / 1e9, maxerr, bad ? "FAIL" : "ok");
    if (bad) printf("            %ld elements outside tolerance\n", bad);
    if (out) fprintf(out, "%s,%d,%d,%d,%.9f,%.4f,%.4f,%s\n", KERNELS[k].name, M, N, K, med, flops / med / 1e9, flops / bytes, bad ? "FAIL" : "ok");
  }
  if (out) fclose(out);
  free(A); free(B); free(R); free(ABS); free(C); free(t);
  return 0;
}
