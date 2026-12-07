// P34 [cblas 변형] lec12_01_cblas 의 cblas_dgemm 인자 바꾸기 5가지 + for 문 결과와 오차 비교
// 문제: A(m×k)·B(k×n), m = 500, k = 300, n = 400 (row-major 1차원 배열, 실수 데이터).
//       for 문 결과 ref 와 비교해 최대 상대 오차와 시간을 출력하라.
//       (1) 기본          : C = A·B                    cblas_dgemm(RowMajor, NoTrans, NoTrans, m, n, k, 1, A, k, B, n, 0, C, n)
//       (2) alpha / beta  : C = 2·A·B + C0              alpha = 2, beta = 1 (C 에 C0 를 넣어 두고 호출)
//       (3) 전치 입력     : At (k×m 로 저장된 A 의 전치) 를 CblasTrans 로 넣어 A·B 구하기 → lda = m
//       (4) ColMajor      : CblasColMajor 로 같은 결과 → cuBLAS 와 같은 요령 (n, m 순서 + B, A 순서)
//       (5) float         : cblas_sgemm 으로 (alpha, beta 도 float) → double 보다 오차 큼
// 포인트: lda / ldb / ldc = "저장된 배열의 한 줄 길이" (RowMajor 면 열 수, ColMajor 면 행 수).
//         전치 옵션은 "저장된 모양" 기준이다: At 는 k×m 로 저장 → 한 줄 길이 m → lda = m.
//         ColMajor 로 row-major 배열을 넘기면 행렬이 전치돼 보인다 → Cᵀ = Bᵀ·Aᵀ 로 계산 = C 와 같은 메모리.
// ── 서버 (리눅스) 명령 ─────────────────────────────────────────────
//  모듈   : module purge; module load gnu15 openblas;  export OMP_NUM_THREADS=8
//  간단히 : ~/hpc/run.sh exam/p34_cblas_dgemm_sgemm_alpha_beta_전치.c
//  직접   : cd ~/hpc/exam
//           gcc -o p34_cblas_dgemm_sgemm_alpha_beta_전치 p34_cblas_dgemm_sgemm_alpha_beta_전치.c -O3 -mfma -I$OPENBLAS_INC -L$OPENBLAS_LIB -lopenblas
//           sbatch ~/hpc/job_gpu.sh ./p34_cblas_dgemm_sgemm_alpha_beta_전치      ← 끝날 때까지 기다림
//           cat p34_cblas_dgemm_sgemm_alpha_beta_전치.log      ← 출력 (에러는 cat job_stderr.*.log)
//           (sbatch 없는 PC 면 그냥 ./p34_cblas_dgemm_sgemm_alpha_beta_전치)
//  한글이 안 쳐지면 : ~/hpc/run.sh exam/p34_*.c
//  옵션   : (Intel + MKL) module purge; module load intel
//                         source /opt/intel/oneapi/setvars.sh --force
//                         icx -o p34_cblas_dgemm_sgemm_alpha_beta_전치 p34_cblas_dgemm_sgemm_alpha_beta_전치.c -qmkl -xCORE-AVX512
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

// 최대 상대 오차: max |C - want| / max |want|
double maxRelErr(const double *C, const double *want, int size)
{
    double e = 0, w = 0;
    for (int i = 0; i < size; i++) {
        if (fabs(C[i] - want[i]) > e) e = fabs(C[i] - want[i]);
        if (fabs(want[i]) > w) w = fabs(want[i]);
    }
    return e / w;
}

void report(const char *name, double ms, double err, double tol)
{
    printf("%-34s: %9.3f ms  relErr %.2e  %s\n", name, ms, err, err < tol ? "OK" : "WRONG");
}

int main(void)
{
    const int m = 500, k = 300, n = 400;
    const int sizeA = m * k, sizeB = k * n, sizeC = m * n;
    double *A, *At, *B, *C, *C0, *ref, *want;
    float *Af, *Bf, *Cf;
    double *Cfd;
    struct timespec start, end;
    double ms;

    A    = (double *)malloc(sizeof(double) * sizeA);
    At   = (double *)malloc(sizeof(double) * sizeA);
    B    = (double *)malloc(sizeof(double) * sizeB);
    C    = (double *)malloc(sizeof(double) * sizeC);
    C0   = (double *)malloc(sizeof(double) * sizeC);
    ref  = (double *)malloc(sizeof(double) * sizeC);
    want = (double *)malloc(sizeof(double) * sizeC);
    Af   = (float *)malloc(sizeof(float) * sizeA);
    Bf   = (float *)malloc(sizeof(float) * sizeB);
    Cf   = (float *)malloc(sizeof(float) * sizeC);
    Cfd  = (double *)malloc(sizeof(double) * sizeC);

    for (int i = 0; i < sizeA; i++) A[i]  = (rand() % 10) + ((rand() % 100) / 100.0);
    for (int i = 0; i < sizeB; i++) B[i]  = (rand() % 10) + ((rand() % 100) / 100.0);
    for (int i = 0; i < sizeC; i++) C0[i] = (rand() % 10) + ((rand() % 100) / 100.0);
    for (int row = 0; row < m; row++)                       // At[o][row] = A[row][o]  (k×m 로 저장)
        for (int o = 0; o < k; o++)
            At[o * m + row] = A[row * k + o];
    for (int i = 0; i < sizeA; i++) Af[i] = (float)A[i];
    for (int i = 0; i < sizeB; i++) Bf[i] = (float)B[i];

    // 정답: for 문 (lec12_01 과 같은 식)
    memset(ref, 0, sizeof(double) * sizeC);
    clock_gettime(CLOCK_MONOTONIC, &start);
    for (int row = 0; row < m; row++)
        for (int col = 0; col < n; col++)
            for (int offset = 0; offset < k; offset++)
                ref[row * n + col] += A[row * k + offset] * B[offset * n + col];
    clock_gettime(CLOCK_MONOTONIC, &end);
    printf("%-34s: %9.3f ms\n", "(0) for (정답)", elapsed_time(start, end) * 1000.0);

    // (1) 기본
    memset(C, 0, sizeof(double) * sizeC);
    clock_gettime(CLOCK_MONOTONIC, &start);
    cblas_dgemm(CblasRowMajor, CblasNoTrans, CblasNoTrans, m, n, k, 1.0, A, k, B, n, 0.0, C, n);
    clock_gettime(CLOCK_MONOTONIC, &end);
    report("(1) dgemm  C = A*B", elapsed_time(start, end) * 1000.0, maxRelErr(C, ref, sizeC), 1e-12);

    // (2) alpha = 2, beta = 1 → C = 2*A*B + C0
    memcpy(C, C0, sizeof(double) * sizeC);                  // beta 가 0 이 아니면 C 에 미리 값이 있어야 함
    clock_gettime(CLOCK_MONOTONIC, &start);
    cblas_dgemm(CblasRowMajor, CblasNoTrans, CblasNoTrans, m, n, k, 2.0, A, k, B, n, 1.0, C, n);
    clock_gettime(CLOCK_MONOTONIC, &end);
    for (int i = 0; i < sizeC; i++) want[i] = 2.0 * ref[i] + C0[i];
    report("(2) dgemm  C = 2*A*B + C0", elapsed_time(start, end) * 1000.0, maxRelErr(C, want, sizeC), 1e-12);

    // (3) At (k×m) 를 CblasTrans 로 → A*B
    memset(C, 0, sizeof(double) * sizeC);
    clock_gettime(CLOCK_MONOTONIC, &start);
    cblas_dgemm(CblasRowMajor, CblasTrans, CblasNoTrans, m, n, k, 1.0, At, m, B, n, 0.0, C, n);   // lda = m
    clock_gettime(CLOCK_MONOTONIC, &end);
    report("(3) dgemm  Trans(At)*B", elapsed_time(start, end) * 1000.0, maxRelErr(C, ref, sizeC), 1e-12);

    // (4) ColMajor 로 같은 결과: n, m, k 순서 + B, A 순서 (cuBLAS 와 같은 요령)
    memset(C, 0, sizeof(double) * sizeC);
    clock_gettime(CLOCK_MONOTONIC, &start);
    cblas_dgemm(CblasColMajor, CblasNoTrans, CblasNoTrans, n, m, k, 1.0, B, n, A, k, 0.0, C, n);
    clock_gettime(CLOCK_MONOTONIC, &end);
    report("(4) dgemm  ColMajor (n,m,k / B,A)", elapsed_time(start, end) * 1000.0, maxRelErr(C, ref, sizeC), 1e-12);

    // (5) float: cblas_sgemm
    memset(Cf, 0, sizeof(float) * sizeC);
    clock_gettime(CLOCK_MONOTONIC, &start);
    cblas_sgemm(CblasRowMajor, CblasNoTrans, CblasNoTrans, m, n, k, 1.0f, Af, k, Bf, n, 0.0f, Cf, n);
    clock_gettime(CLOCK_MONOTONIC, &end);
    for (int i = 0; i < sizeC; i++) Cfd[i] = Cf[i];
    report("(5) sgemm  float", elapsed_time(start, end) * 1000.0, maxRelErr(Cfd, ref, sizeC), 1e-4);

    free(A); free(At); free(B); free(C); free(C0); free(ref); free(want);
    free(Af); free(Bf); free(Cf); free(Cfd);
    return 0;
}
