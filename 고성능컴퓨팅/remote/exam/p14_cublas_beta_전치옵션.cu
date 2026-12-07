// P14 [cuBLAS 변형] row-major 행렬로 cublasDgemm 네 가지 부르기
// 문제: double 행렬, m = 300, n = 500, k = 200 (전부 달라야 ld 실수가 드러난다)
//   (a) C = A·B                A: m×k, B: k×n
//   (b) C = 2·A·B + C          alpha = 2, beta = 1 (C 의 처음 값이 남아 있어야 한다)
//   (c) C = Aᵀ·B               At 가 k×m 으로 저장돼 있음
//   (d) C = A·Bᵀ               Bt 가 n×k 로 저장돼 있음
//   각각 CPU 결과와의 최대 오차를 출력하라.
// 원리: row-major X(r×c) 메모리 = column-major Xᵀ(c×r), ld = c.
//       C = op(A)·op(B) 대신 Cᵀ = op(B)ᵀ·op(A)ᵀ 를 cuBLAS 에 시키면 메모리상 C 가 row-major 로 나온다.
//       → 첫 행렬 자리에 B, 두 번째에 A, 크기는 (n, m, k), ldc = n.
// ── 서버 (리눅스) 명령 ─────────────────────────────────────────────
//  모듈   : module purge; module load gnu15 openblas cuda nvhpc
//  간단히 : ~/hpc/run.sh exam/p14_cublas_beta_전치옵션.cu
//  직접   : cd ~/hpc/exam
//           nvcc -o p14_cublas_beta_전치옵션 p14_cublas_beta_전치옵션.cu -lcublas                    ← cuBLAS 링크
//           sbatch ~/hpc/job_gpu.sh ./p14_cublas_beta_전치옵션      ← 끝날 때까지 기다림
//           cat p14_cublas_beta_전치옵션.log      ← 출력 (에러는 cat job_stderr.*.log)
//           (sbatch 없는 GPU PC 면 그냥 ./p14_cublas_beta_전치옵션)
// ──────────────────────────────────────────────────────────────────
#include "cuda_runtime.h"
#include <cublas_v2.h>
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
#include <math.h>

int m = 300, n = 500, k = 200;

double maxError(double *X, double *Y, int size)
{
    double e = 0;
    for (int i = 0; i < size; i++)
        e = fmax(e, fabs(X[i] - Y[i]));
    return e;
}

double randVal(void) { return (rand() % 10) + (rand() % 100) / 100.0; }

int main(void)
{
    double *A, *At, *B, *Bt, *C0, *C, *hC;
    double *dA, *dAt, *dB, *dBt, *dC;
    double alpha, beta;
    cublasHandle_t handle;

    A  = (double *)malloc(sizeof(double) * m * k);
    At = (double *)malloc(sizeof(double) * k * m);
    B  = (double *)malloc(sizeof(double) * k * n);
    Bt = (double *)malloc(sizeof(double) * n * k);
    C0 = (double *)malloc(sizeof(double) * m * n);   // (b) 에서 쓰는 C 의 처음 값
    C  = (double *)malloc(sizeof(double) * m * n);
    hC = (double *)malloc(sizeof(double) * m * n);

    for (int r = 0; r < m; r++)
        for (int c = 0; c < k; c++) {
            A[r * k + c] = randVal();
            At[c * m + r] = A[r * k + c];            // At(k×m) = A 의 전치
        }
    for (int r = 0; r < k; r++)
        for (int c = 0; c < n; c++) {
            B[r * n + c] = randVal();
            Bt[c * k + r] = B[r * n + c];            // Bt(n×k) = B 의 전치
        }
    for (int i = 0; i < m * n; i++) C0[i] = randVal();

    // CPU 정답: AB = A·B  (c), (d) 도 수학적으로 A·B 와 같다
    double *AB = (double *)calloc(m * n, sizeof(double));
    for (int r = 0; r < m; r++)
        for (int c = 0; c < n; c++)
            for (int o = 0; o < k; o++)
                AB[r * n + c] += A[r * k + o] * B[o * n + c];

    cudaMalloc(&dA,  sizeof(double) * m * k);
    cudaMalloc(&dAt, sizeof(double) * k * m);
    cudaMalloc(&dB,  sizeof(double) * k * n);
    cudaMalloc(&dBt, sizeof(double) * n * k);
    cudaMalloc(&dC,  sizeof(double) * m * n);
    cudaMemcpy(dA,  A,  sizeof(double) * m * k, cudaMemcpyHostToDevice);
    cudaMemcpy(dAt, At, sizeof(double) * k * m, cudaMemcpyHostToDevice);
    cudaMemcpy(dB,  B,  sizeof(double) * k * n, cudaMemcpyHostToDevice);
    cudaMemcpy(dBt, Bt, sizeof(double) * n * k, cudaMemcpyHostToDevice);
    cublasCreate(&handle);

    // (a) C = A·B
    alpha = 1.0; beta = 0.0;
    cublasDgemm(handle, CUBLAS_OP_N, CUBLAS_OP_N, n, m, k, &alpha, dB, n, dA, k, &beta, dC, n);
    cudaMemcpy(C, dC, sizeof(double) * m * n, cudaMemcpyDeviceToHost);
    printf("(a) C = A*B        max error %g\n", maxError(C, AB, m * n));

    // (b) C = 2·A·B + C0
    for (int i = 0; i < m * n; i++) hC[i] = 2.0 * AB[i] + C0[i];
    cudaMemcpy(dC, C0, sizeof(double) * m * n, cudaMemcpyHostToDevice);   // beta=1 이므로 C 를 먼저 올려야 함
    alpha = 2.0; beta = 1.0;
    cublasDgemm(handle, CUBLAS_OP_N, CUBLAS_OP_N, n, m, k, &alpha, dB, n, dA, k, &beta, dC, n);
    cudaMemcpy(C, dC, sizeof(double) * m * n, cudaMemcpyDeviceToHost);
    printf("(b) C = 2*A*B + C  max error %g\n", maxError(C, hC, m * n));

    // (c) C = Atᵀ·B : At 메모리 = column-major A(m×k), ld = m → 두 번째 자리에 OP_T
    alpha = 1.0; beta = 0.0;
    cublasDgemm(handle, CUBLAS_OP_N, CUBLAS_OP_T, n, m, k, &alpha, dB, n, dAt, m, &beta, dC, n);
    cudaMemcpy(C, dC, sizeof(double) * m * n, cudaMemcpyDeviceToHost);
    printf("(c) C = At^T * B   max error %g\n", maxError(C, AB, m * n));

    // (d) C = A·Btᵀ : Bt 메모리 = column-major B(k×n), ld = k → 첫 번째 자리에 OP_T
    cublasDgemm(handle, CUBLAS_OP_T, CUBLAS_OP_N, n, m, k, &alpha, dBt, k, dA, k, &beta, dC, n);
    cudaMemcpy(C, dC, sizeof(double) * m * n, cudaMemcpyDeviceToHost);
    printf("(d) C = A * Bt^T   max error %g\n", maxError(C, AB, m * n));

    cublasDestroy(handle);
    cudaFree(dA); cudaFree(dAt); cudaFree(dB); cudaFree(dBt); cudaFree(dC);
    free(A); free(At); free(B); free(Bt); free(C0); free(C); free(hC); free(AB);
    return 0;
}
