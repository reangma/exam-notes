// P21 [전치된 입력으로 행렬곱] 커널에서 인덱스만 바꿔 C = A·Bᵀ, C = Aᵀ·B, C = Aᵀ·Bᵀ 계산
// 문제: m = 1000, k = 700, n = 1500.
//   (0) C = A·B      A: m×k,  B: k×n                    → A[row*k + o] · B[o*n + col]
//   (1) C = A·Bt^T   Bt: n×k (B 의 전치가 저장돼 있음)   → A[row*k + o] · Bt[col*k + o]
//   (2) C = At^T·B   At: k×m (A 의 전치가 저장돼 있음)   → At[o*m + row] · B[o*n + col]
//   (3) C = At^T·Bt^T                                    → At[o*m + row] · Bt[col*k + o]
//   네 결과가 모두 CPU 의 A·B 와 같은지 확인하고 시간을 비교하라.
// 포인트: "전치" 는 데이터를 옮기지 않고 읽는 인덱스만 바꾸면 된다. 저장된 행렬의 (행 수 × 열 수) 를 먼저 적고
//         [행 * 열수 + 열] 규칙을 그대로 적용. 연속으로 읽히는 쪽(같은 워프 = col 이 연속)이 바뀌므로 속도도 바뀐다.
// ── 서버 (리눅스) 명령 ─────────────────────────────────────────────
//  간단히 : ~/hpc/run.sh exam/p21_행렬곱_전치입력_ABt_AtB.cu
//  직접   : cd ~/hpc/exam
//           nvcc -o p21_행렬곱_전치입력_ABt_AtB p21_행렬곱_전치입력_ABt_AtB.cu
//           sbatch ~/hpc/job_gpu.sh ./p21_행렬곱_전치입력_ABt_AtB      ← 끝날 때까지 기다림
//           cat p21_행렬곱_전치입력_ABt_AtB.log      ← 출력 (에러는 cat job_stderr.*.log)
//           (sbatch 없는 GPU PC 면 그냥 ./p21_행렬곱_전치입력_ABt_AtB)
// ──────────────────────────────────────────────────────────────────
#include "cuda_runtime.h"
#include "device_launch_parameters.h"
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
#include <math.h>

#define BLOCK_SIZE 16

__global__ void matMulAB(float *A, float *B, float *C, int m, int n, int k)
{
    int col = (blockIdx.x * blockDim.x) + threadIdx.x;
    int row = (blockIdx.y * blockDim.y) + threadIdx.y;
    if ((row < m) && (col < n)) {
        float val = 0;
        for (int o = 0; o < k; o++)
            val += A[row * k + o] * B[o * n + col];
        C[row * n + col] = val;
    }
}

__global__ void matMulABt(float *A, float *Bt, float *C, int m, int n, int k)
{
    int col = (blockIdx.x * blockDim.x) + threadIdx.x;
    int row = (blockIdx.y * blockDim.y) + threadIdx.y;
    if ((row < m) && (col < n)) {
        float val = 0;
        for (int o = 0; o < k; o++)
            val += A[row * k + o] * Bt[col * k + o];        // Bt 는 n×k
        C[row * n + col] = val;
    }
}

__global__ void matMulAtB(float *At, float *B, float *C, int m, int n, int k)
{
    int col = (blockIdx.x * blockDim.x) + threadIdx.x;
    int row = (blockIdx.y * blockDim.y) + threadIdx.y;
    if ((row < m) && (col < n)) {
        float val = 0;
        for (int o = 0; o < k; o++)
            val += At[o * m + row] * B[o * n + col];        // At 는 k×m
        C[row * n + col] = val;
    }
}

__global__ void matMulAtBt(float *At, float *Bt, float *C, int m, int n, int k)
{
    int col = (blockIdx.x * blockDim.x) + threadIdx.x;
    int row = (blockIdx.y * blockDim.y) + threadIdx.y;
    if ((row < m) && (col < n)) {
        float val = 0;
        for (int o = 0; o < k; o++)
            val += At[o * m + row] * Bt[col * k + o];
        C[row * n + col] = val;
    }
}

int main(void)
{
    int m = 1000, k = 700, n = 1500;
    float *A, *At, *B, *Bt, *C, *hC;
    float *dA, *dAt, *dB, *dBt, *dC;
    float ms;
    cudaEvent_t start, stop;

    A  = (float *)malloc(sizeof(float) * m * k);
    At = (float *)malloc(sizeof(float) * k * m);
    B  = (float *)malloc(sizeof(float) * k * n);
    Bt = (float *)malloc(sizeof(float) * n * k);
    C  = (float *)malloc(sizeof(float) * m * n);
    hC = (float *)malloc(sizeof(float) * m * n);
    memset(hC, 0, sizeof(float) * m * n);

    for (int r = 0; r < m; r++)
        for (int c = 0; c < k; c++) {
            A[r * k + c] = rand() % 10;
            At[c * m + r] = A[r * k + c];
        }
    for (int r = 0; r < k; r++)
        for (int c = 0; c < n; c++) {
            B[r * n + c] = rand() % 10;
            Bt[c * k + r] = B[r * n + c];
        }
    for (int row = 0; row < m; row++)
        for (int col = 0; col < n; col++)
            for (int o = 0; o < k; o++)
                hC[row * n + col] += A[row * k + o] * B[o * n + col];

    cudaMalloc(&dA,  sizeof(float) * m * k);
    cudaMalloc(&dAt, sizeof(float) * k * m);
    cudaMalloc(&dB,  sizeof(float) * k * n);
    cudaMalloc(&dBt, sizeof(float) * n * k);
    cudaMalloc(&dC,  sizeof(float) * m * n);
    cudaMemcpy(dA,  A,  sizeof(float) * m * k, cudaMemcpyHostToDevice);
    cudaMemcpy(dAt, At, sizeof(float) * k * m, cudaMemcpyHostToDevice);
    cudaMemcpy(dB,  B,  sizeof(float) * k * n, cudaMemcpyHostToDevice);
    cudaMemcpy(dBt, Bt, sizeof(float) * n * k, cudaMemcpyHostToDevice);
    cudaEventCreate(&start);
    cudaEventCreate(&stop);

    dim3 dimBlock(BLOCK_SIZE, BLOCK_SIZE, 1);
    dim3 dimGrid(ceil((float)n / BLOCK_SIZE), ceil((float)m / BLOCK_SIZE), 1);   // C 는 넷 다 m×n
    const char *label[4] = {"(0) A * B", "(1) A * Bt^T", "(2) At^T * B", "(3) At^T * Bt^T"};

    matMulAB <<<dimGrid, dimBlock>>> (dA, dB, dC, m, n, k);    // 워밍업
    cudaDeviceSynchronize();

    for (int v = 0; v < 4; v++) {
        cudaMemset(dC, 0, sizeof(float) * m * n);
        cudaEventRecord(start);
        if (v == 0) matMulAB   <<<dimGrid, dimBlock>>> (dA,  dB,  dC, m, n, k);
        if (v == 1) matMulABt  <<<dimGrid, dimBlock>>> (dA,  dBt, dC, m, n, k);
        if (v == 2) matMulAtB  <<<dimGrid, dimBlock>>> (dAt, dB,  dC, m, n, k);
        if (v == 3) matMulAtBt <<<dimGrid, dimBlock>>> (dAt, dBt, dC, m, n, k);
        cudaEventRecord(stop);
        cudaEventSynchronize(stop);
        cudaEventElapsedTime(&ms, start, stop);
        cudaMemcpy(C, dC, sizeof(float) * m * n, cudaMemcpyDeviceToHost);
        printf("%-18s %9.3f ms  %s\n", label[v], ms,
               memcmp(C, hC, sizeof(float) * m * n) == 0 ? "OK" : "WRONG");
    }

    cudaEventDestroy(start);
    cudaEventDestroy(stop);
    cudaFree(dA); cudaFree(dAt); cudaFree(dB); cudaFree(dBt); cudaFree(dC);
    free(A); free(At); free(B); free(Bt); free(C); free(hC);
    return 0;
}
