#include <stdlib.h>
#include <stdio.h>
#include <time.h>
int main(void){
    float a[1024];
    float b[1024];

    for(int i = 0; i < 1024; i++){
        a[i] = ((float)((rand()%100)/10+1))/10;
        b[i] = ((float)((rand()%100)/10+1))/10;
    }

    struct timespec start;
    struct timespec end;


    float s = 0.0f;

    float s0 = 0;
    float s1 = 0;
    float s2 = 0;
    float s3 = 0;
    float s4 = 0;
    float s5 = 0;
    float s6 = 0;
    float s7 = 0;


    //--------------------

    s = 0;

    clock_gettime(CLOCK_MONOTONIC, &start);
    for(int i = 0; i < 50000000; i += 2){
        s0 += a[i%1024] * b[i%1024];
        s1 += a[(i+1)%1024] * b[(i+1)%1024];
    }
    s = s0 + s1;
    clock_gettime(CLOCK_MONOTONIC, &end);

    double elapsed = (end.tv_sec - start.tv_sec) + (end.tv_nsec - start.tv_nsec) / 1e9;
    printf("S0: %f\n", s0);
    printf("S1: %f\n", s1);
    printf("S: %f\n", s);
    printf("%.2f GFLOP/s\n\n\n", 2.0 * 50000000 / elapsed / 1e9);

    //--------------------

    s = 0, s0 = 0, s1 = 0;

    clock_gettime(CLOCK_MONOTONIC, &start);
    for(int i = 0; i < 50000000; i += 4){
        s0 += a[i%1024] * b[i%1024];
        s1 += a[(i+1)%1024] * b[(i+1)%1024];
        s2 += a[(i+2)%1024] * b[(i+2)%1024];
        s3 += a[(i+3)%1024] * b[(i+3)%1024];
    }
    s = s0 + s1 + s2 + s3;
    clock_gettime(CLOCK_MONOTONIC, &end);

    elapsed = (end.tv_sec - start.tv_sec) + (end.tv_nsec - start.tv_nsec) / 1e9;
    printf("S0: %f\n", s0);
    printf("S1: %f\n", s1);
    printf("S2: %f\n", s2);
    printf("S3: %f\n", s3);
    printf("S: %f\n", s);
    printf("%.2f GFLOP/s\n\n\n", 2.0 * 50000000 / elapsed / 1e9);

    //--------------------

    s = 0, s0 = 0, s1 = 0, s2 = 0, s3 = 0;

    clock_gettime(CLOCK_MONOTONIC, &start);
    for(int i = 0; i < 50000000; i += 8){
        s0 += a[i%1024] * b[i%1024];
        s1 += a[(i+1)%1024] * b[(i+1)%1024];
        s2 += a[(i+2)%1024] * b[(i+2)%1024];
        s3 += a[(i+3)%1024] * b[(i+3)%1024];
        s4 += a[(i+4)%1024] * b[(i+4)%1024];
        s5 += a[(i+5)%1024] * b[(i+5)%1024];
        s6 += a[(i+6)%1024] * b[(i+6)%1024];
        s7 += a[(i+7)%1024] * b[(i+7)%1024];
    }
    s = s0 + s1 + s2 + s3 + s4 + s5 + s6 + s7;
    clock_gettime(CLOCK_MONOTONIC, &end);

    elapsed = (end.tv_sec - start.tv_sec) + (end.tv_nsec - start.tv_nsec) / 1e9;
    printf("S0: %f\n", s0);
    printf("S1: %f\n", s1);
    printf("S2: %f\n", s2);
    printf("S3: %f\n", s3);
    printf("S4: %f\n", s4);
    printf("S5: %f\n", s5);
    printf("S6: %f\n", s6);
    printf("S7: %f\n", s7);
    printf("S: %f\n", s);
    printf("%.2f GFLOP/s\n\n\n", 2.0 * 50000000 / elapsed / 1e9);

    //--------------------

    s = 0;

    clock_gettime(CLOCK_MONOTONIC, &start);
    for(int i = 0; i < 50000000; i++){
        s += a[i%1024] * b[i%1024];
    }
    clock_gettime(CLOCK_MONOTONIC, &end);
    elapsed = (end.tv_sec - start.tv_sec) + (end.tv_nsec - start.tv_nsec) / 1e9;

    printf("S: %f\n", s);
    printf("%.2f GFLOP/s\n\n\n", 2.0 * 50000000 / elapsed / 1e9);


    return 0;
}
