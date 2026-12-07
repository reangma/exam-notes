// lec12_01_cblas: CPU for vs cblas_dgemm (GNU+OpenBLAS 또는 Intel+MKL, run.sh 가 모듈 보고 고름)
// ── 서버 (리눅스) 명령 ─────────────────────────────────────────────
//  모듈   : module purge; module load gnu15 openblas;  export OMP_NUM_THREADS=8
//  간단히 : ~/hpc/run.sh final/lec12_01_cblas.c
//  직접   : cd ~/hpc/final
//           gcc -o lec12_01_cblas lec12_01_cblas.c -O3 -mfma -I$OPENBLAS_INC -L$OPENBLAS_LIB -lopenblas
//           sbatch ~/hpc/job_gpu.sh ./lec12_01_cblas      ← 끝날 때까지 기다림
//           cat lec12_01_cblas.log      ← 출력 (에러는 cat job_stderr.*.log)
//           (sbatch 없는 GPU PC 면 그냥 ./lec12_01_cblas)
//  옵션   : (Intel + MKL) module purge; module load intel
//                         source /opt/intel/oneapi/setvars.sh --force
//                         icx -o lec12_01_cblas lec12_01_cblas.c -qmkl -xCORE-AVX512
// ──────────────────────────────────────────────────────────────────

#include <time.h>
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
#include <math.h>
#if defined(__INTEL_LLVM_COMPILER)
#include <mkl.h>          // Intel 컴파일러 → MKL
#elif defined(__GNUC__)
#include <cblas.h>        // GNU 컴파일러 → OpenBLAS
#endif

double elapsed_time(struct timespec start, struct timespec end)
{
    return ((end.tv_sec - start.tv_sec) + (end.tv_nsec - start.tv_nsec) * 1.0e-9);
}

int main(void)
{
    const int m = 1024;
    const int n = 1024;
    const int k = 1024;
    const int sizeA = m * k;
    const int sizeB = k * n;
    const int sizeC = m * n;
    int result;
    double *A, *B, *C, *hC;
    double alpha = 1.0f, beta = 0.0f;
    struct timespec start, end;

    // memory allocation on host
    A = (double *)malloc(sizeof(double) * sizeA);
    B = (double *)malloc(sizeof(double) * sizeB);
    C = (double *)malloc(sizeof(double) * sizeC);
    hC = (double *)malloc(sizeof(double) * sizeC);

    // initialize
    memset(A, 0, sizeof(double) * sizeA);
    memset(B, 0, sizeof(double) * sizeB);
    memset(C, 0, sizeof(double) * sizeC);
    memset(hC, 0, sizeof(double) * sizeC);

    // set data
    for (int i = 0; i < sizeA; i++)
        A[i] = ((rand() % 10) + ((rand() % 100) / 100.0));
    for (int i = 0; i < sizeB; i++)
        B[i] = ((rand() % 10) + ((rand() % 100) / 100.0));

    // 1. Using for
    clock_gettime(CLOCK_MONOTONIC, &start);
    for (int row = 0; row < m; row++)
        for (int col = 0; col < n; col++)
            for (int offset = 0; offset < k; offset++)
                hC[row * n + col] += A[row * k + offset] * B[offset * n + col];
    clock_gettime(CLOCK_MONOTONIC, &end);
    printf("Computation on host (CPU for): %.6f ms\n", elapsed_time(start, end)*1000.0);

    // 2. Using cblas
    clock_gettime(CLOCK_MONOTONIC, &start);
    cblas_dgemm(CblasRowMajor, CblasNoTrans, CblasNoTrans, m, n, k, alpha, A, k, B, n, beta, C, n);
    clock_gettime(CLOCK_MONOTONIC, &end);
    printf("Computation on host (CPU cblas): %.6f ms\n", elapsed_time(start, end)*1000.0);

    free(A);
    free(B);
    free(C);
    free(hC);
    return 0;
}
