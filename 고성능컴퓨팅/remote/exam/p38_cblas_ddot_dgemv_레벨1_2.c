// P38 [BLAS 레벨 1 · 2] cblas_ddot / cblas_sdot (벡터·벡터), cblas_dgemv (행렬·벡터) 를 for 문과 비교
// 문제: n = 2^22 벡터 x, y 의 내적과, A(M×K) · v (M = 3000, K = 2000) 를
//   (1) for 문 내적       vs  cblas_ddot(n, x, 1, y, 1)         (double)
//   (2) float 내적        vs  cblas_sdot(n, xf, 1, yf, 1)
//   (3) for 문 행렬·벡터  vs  cblas_dgemv(CblasRowMajor, CblasNoTrans, M, K, 1.0, A, K, v, 1, 0.0, w, 1)
//   (4) Aᵀ · u (u 길이 M) 를 전치 없이 CblasTrans 로   → 결과 길이 K
//   (5) w = 2·A·v + w0 (alpha = 2, beta = 1)
//   로 계산하고 상대 오차와 시간을 출력하라.
// 포인트: 레벨 1 = 벡터·벡터 (dot), 레벨 2 = 행렬·벡터 (gemv), 레벨 3 = 행렬·행렬 (gemm, lec12_01 / p34).
//         incX = 1 은 "벡터 원소 간격" (2 면 한 칸씩 건너뜀).
//         gemv 의 M, K 는 "저장된 A" 의 모양 그대로 — CblasTrans 를 줘도 M, K, lda 는 바꾸지 않는다
//         (gemm 은 op(A) 기준이라 다르다 → 헷갈리기 쉬움).
//         s = float, d = double (sdot 결과도 float).
// ── 서버 (리눅스) 명령 ─────────────────────────────────────────────
//  모듈   : module purge; module load gnu15 openblas;  export OMP_NUM_THREADS=8
//  간단히 : ~/hpc/run.sh exam/p38_cblas_ddot_dgemv_레벨1_2.c
//  직접   : cd ~/hpc/exam
//           gcc -o p38_cblas_ddot_dgemv_레벨1_2 p38_cblas_ddot_dgemv_레벨1_2.c -O3 -mfma -I$OPENBLAS_INC -L$OPENBLAS_LIB -lopenblas
//           sbatch ~/hpc/job_gpu.sh ./p38_cblas_ddot_dgemv_레벨1_2      ← 끝날 때까지 기다림
//           cat p38_cblas_ddot_dgemv_레벨1_2.log      ← 출력 (에러는 cat job_stderr.*.log)
//           (sbatch 없는 PC 면 그냥 ./p38_cblas_ddot_dgemv_레벨1_2)
//  한글이 안 쳐지면 : ~/hpc/run.sh exam/p38_*.c
//  옵션   : (Intel + MKL) module purge; module load intel
//                         source /opt/intel/oneapi/setvars.sh --force
//                         icx -o p38_cblas_ddot_dgemv_레벨1_2 p38_cblas_ddot_dgemv_레벨1_2.c -qmkl -xCORE-AVX512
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

#define NV (1 << 22)
#define M 3000
#define K 2000

double elapsed_ms(struct timespec s, struct timespec e)
{
    return ((e.tv_sec - s.tv_sec) + (e.tv_nsec - s.tv_nsec) * 1.0e-9) * 1000.0;
}

double maxRelErr(const double *a, const double *want, int size)
{
    double e = 0, w = 0;
    for (int i = 0; i < size; i++) {
        if (fabs(a[i] - want[i]) > e) e = fabs(a[i] - want[i]);
        if (fabs(want[i]) > w) w = fabs(want[i]);
    }
    return e / w;
}

double rnd(void) { return (rand() % 10) + ((rand() % 100) / 100.0); }

int main(void)
{
    double *x  = (double *)malloc(sizeof(double) * NV);
    double *y  = (double *)malloc(sizeof(double) * NV);
    float  *xf = (float *)malloc(sizeof(float) * NV);
    float  *yf = (float *)malloc(sizeof(float) * NV);
    double *A  = (double *)malloc(sizeof(double) * M * K);
    double *v  = (double *)malloc(sizeof(double) * K);
    double *u  = (double *)malloc(sizeof(double) * M);
    double *w  = (double *)malloc(sizeof(double) * M);
    double *w0 = (double *)malloc(sizeof(double) * M);
    double *z  = (double *)malloc(sizeof(double) * K);
    double *refW = (double *)malloc(sizeof(double) * M);
    double *refZ = (double *)malloc(sizeof(double) * K);
    double *want = (double *)malloc(sizeof(double) * M);
    struct timespec s, e;

    for (int i = 0; i < NV; i++) { x[i] = rnd(); y[i] = rnd(); xf[i] = (float)x[i]; yf[i] = (float)y[i]; }
    for (int i = 0; i < M * K; i++) A[i] = rnd();
    for (int i = 0; i < K; i++) v[i] = rnd();
    for (int i = 0; i < M; i++) { u[i] = rnd(); w0[i] = rnd(); }

    // (1) 내적 double
    double dotFor = 0;
    clock_gettime(CLOCK_MONOTONIC, &s);
    for (int i = 0; i < NV; i++) dotFor += x[i] * y[i];
    clock_gettime(CLOCK_MONOTONIC, &e);
    double tFor = elapsed_ms(s, e);
    clock_gettime(CLOCK_MONOTONIC, &s);
    double dotBlas = cblas_ddot(NV, x, 1, y, 1);
    clock_gettime(CLOCK_MONOTONIC, &e);
    double err1 = fabs(dotBlas - dotFor) / fabs(dotFor);
    printf("(1) dot  for %8.3f ms / cblas_ddot %8.3f ms  relErr %.2e  %s\n",
           tFor, elapsed_ms(s, e), err1, err1 < 1e-10 ? "OK" : "WRONG");

    // (2) 내적 float
    clock_gettime(CLOCK_MONOTONIC, &s);
    float dotF = cblas_sdot(NV, xf, 1, yf, 1);
    clock_gettime(CLOCK_MONOTONIC, &e);
    double err2 = fabs(dotF - dotFor) / fabs(dotFor);
    printf("(2) cblas_sdot (float)              %8.3f ms  relErr %.2e  %s\n",
           elapsed_ms(s, e), err2, err2 < 1e-2 ? "OK" : "WRONG");

    // (3) 행렬·벡터 w = A·v
    memset(refW, 0, sizeof(double) * M);
    clock_gettime(CLOCK_MONOTONIC, &s);
    for (int row = 0; row < M; row++)
        for (int col = 0; col < K; col++)
            refW[row] += A[row * K + col] * v[col];
    clock_gettime(CLOCK_MONOTONIC, &e);
    tFor = elapsed_ms(s, e);
    clock_gettime(CLOCK_MONOTONIC, &s);
    cblas_dgemv(CblasRowMajor, CblasNoTrans, M, K, 1.0, A, K, v, 1, 0.0, w, 1);
    clock_gettime(CLOCK_MONOTONIC, &e);
    double err3 = maxRelErr(w, refW, M);
    printf("(3) A*v  for %8.3f ms / cblas_dgemv %8.3f ms  relErr %.2e  %s\n",
           tFor, elapsed_ms(s, e), err3, err3 < 1e-12 ? "OK" : "WRONG");

    // (4) z = Aᵀ·u  (A 는 그대로 M×K, CblasTrans 만)
    memset(refZ, 0, sizeof(double) * K);
    for (int row = 0; row < M; row++)
        for (int col = 0; col < K; col++)
            refZ[col] += A[row * K + col] * u[row];
    clock_gettime(CLOCK_MONOTONIC, &s);
    cblas_dgemv(CblasRowMajor, CblasTrans, M, K, 1.0, A, K, u, 1, 0.0, z, 1);   // M, K, lda 그대로
    clock_gettime(CLOCK_MONOTONIC, &e);
    double err4 = maxRelErr(z, refZ, K);
    printf("(4) Aᵀ*u cblas_dgemv(CblasTrans)    %8.3f ms  relErr %.2e  %s\n",
           elapsed_ms(s, e), err4, err4 < 1e-12 ? "OK" : "WRONG");

    // (5) w = 2·A·v + w0
    memcpy(w, w0, sizeof(double) * M);                       // beta = 1 이면 w 에 미리 값
    cblas_dgemv(CblasRowMajor, CblasNoTrans, M, K, 2.0, A, K, v, 1, 1.0, w, 1);
    for (int i = 0; i < M; i++) want[i] = 2.0 * refW[i] + w0[i];
    double err5 = maxRelErr(w, want, M);
    printf("(5) 2*A*v + w0 (alpha 2, beta 1)              relErr %.2e  %s\n", err5, err5 < 1e-12 ? "OK" : "WRONG");

    free(x); free(y); free(xf); free(yf); free(A); free(v); free(u);
    free(w); free(w0); free(z); free(refW); free(refZ); free(want);
    return 0;
}
