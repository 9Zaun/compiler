// YOUR CODE. Every function is a TODO stub that returns -1 ("not implemented").
// Order of work (see ../README.md): naive -> the 6 loop orders -> blocked -> NEON -> threaded.
#include "kernels.h"
#include <string.h>

#ifndef BS
#define BS 104
#endif

// TODO: the textbook triple loop. Write it first; it is your correctness baseline.
int mm_naive(int M, int N, int K, const float *A, const float *B, float *C) {
    (void)M;(void)N;(void)K;(void)A;(void)B;(void)C;



    for(int i = 0; i < M; i++){
        for(int j = 0; j < N; j++){
            float result = 0;
            for(int k = 0; k < K; k++){
                result += (A[i*K+k] * B[k*N+j]);
            }
            C[i*N+j] = result;
        }
    }

    return 0;
}

// TODO: the 6 loop orders (CS:APP 6.6). Predict the order of their speeds BEFORE measuring; write the prediction down.
int mm_ijk(int M, int N, int K, const float *A, const float *B, float *C) {
    (void)M;(void)N;(void)K;(void)A;(void)B;(void)C;

    for(int i = 0; i < M; i++){
        for(int j = 0; j < N; j++){
            float result = 0;
            for(int k = 0; k < K; k++){
                result += (A[i*K+k] * B[k*N+j]);
            }
            C[i*N+j] = result;
        }
    }


    return 0;

}
int mm_ikj(int M, int N, int K, const float *A, const float *B, float *C) {
    (void)M;(void)N;(void)K;(void)A;(void)B;(void)C;
    memset(C, 0, (size_t)M * N * sizeof(float));
    for(int i = 0; i < M; i++){
        for(int k = 0; k < K; k++){
            float r = A[i*K+k];
            for(int j = 0; j < N; j++){
                C[i*N+j] += r*B[k*N+j];
            }

        }
    }

    return 0;
}
int mm_jik(int M, int N, int K, const float *A, const float *B, float *C) {
    (void)M;(void)N;(void)K;(void)A;(void)B;(void)C;

    for(int j = 0; j < N; j++){
        for(int i = 0; i < M; i++){
            float res = 0;
            for(int k = 0; k < K; k++){
                res += A[i*K+k]*B[k*N+j];
            }
            C[i*N+j] = res;
        }
    }


    return 0;
}

int mm_jki(int M, int N, int K, const float *A, const float *B, float *C) {
    (void)M;(void)N;(void)K;(void)A;(void)B;(void)C;
    memset(C, 0, (size_t)M * N * sizeof(float));
    for(int j = 0; j < N; j++){
        for(int k = 0; k < K; k++){
            float r = B[k*N+j];
            for(int i = 0; i < M; i++){
                C[i*N+j] += A[i*K+k]*r;
            }
        }
    }

    return 0;
}
int mm_kij(int M, int N, int K, const float *A, const float *B, float *C) {
    (void)M;(void)N;(void)K;(void)A;(void)B;(void)C;
    memset(C, 0, (size_t)M * N * sizeof(float));
    for(int k = 0; k < K; k++){
        for(int i = 0; i < M; i++){
            float r = A[i*K+k];
            for(int j = 0; j < N; j++){
                C[i*N+j] += r*B[k*N+j];
            }
        }
    }

    return 0;
}
int mm_kji(int M, int N, int K, const float *A, const float *B, float *C) {
    (void)M;(void)N;(void)K;(void)A;(void)B;(void)C;
    memset(C, 0, (size_t)M * N * sizeof(float));
    for(int k = 0; k < K; k++){
        for(int j = 0; j < N; j++){
            float r = B[k*N+j];
            for(int i = 0; i < M; i++){
                C[i*N+j] += A[i*K+k]*r;
            }
        }
    }

    return 0;
}

// TODO: cache blocking. Choose block sizes from your measured L1/L2 sizes (sysctl hw.l1dcachesize, hw.l2cachesize).
int mm_blocked(int M, int N, int K, const float *A, const float *B, float *C) {
        (void)M;(void)N;(void)K;(void)A;(void)B;(void)C;

        memset(C, 0, (size_t)M * N * sizeof(float));

        int b = BS;
        for(int i = 0; i < M; i+=b){
            for(int k = 0; k < K; k+=b){
                for(int j = 0; j < N; j+=b){
                    for(int i1 = i; i1 < (i+b<M ? (i+b) : (M)); i1++){
                        for(int k1 = k; k1 < (k+b<K ? (k+b) : (K)); k1++){
                            float r1 = A[i1*K+k1];
                            for(int j1 = j; j1 < (j+b<N ? (j+b) : (N)); j1++){
                                C[i1*N+j1] += r1*B[k1*N+j1];
                            }
                        }
                    }
                }

            }
        }





        return 0;
}

// TODO: NEON (arm64 only). #include <arm_neon.h>; register-block a small tile of C in float32x4_t accumulators.
int mm_neon(int M, int N, int K, const float *A, const float *B, float *C) { (void)M;(void)N;(void)K;(void)A;(void)B;(void)C; return -1; }

// TODO: threads (pthreads). Split the M dimension across threads; never split K without private accumulators.
int mm_threaded(int M, int N, int K, const float *A, const float *B, float *C) { (void)M;(void)N;(void)K;(void)A;(void)B;(void)C; return -1; }
