// P26 [cuBLAS vs 직접 만든 커널] float 행렬곱을 global 커널 · shared 커널 · cublasSgemm 으로 비교
// 문제: A(m×k)·B(k×n), m = 1000, k = 700, n = 1500, float.
//   (1) global 커널 (lec07_01)   (2) shared 커널 (lec09_01)   (3) cublasSgemm (lec12_01 의 float 판)
//   이벤트로 시간을 재고, CPU 결과와의 최대 오차를 출력하라.
// 포인트: row-major 그대로 넘기려면 C^T = B^T·A^T 로 생각해서 B 를 먼저:
//         cublasSgemm(h, CUBLAS_OP_N, CUBLAS_OP_N, n, m, k, &alpha, dB, n, dA, k, &beta, dC, n)
//         float → Sgemm, double → Dgemm. alpha/beta 도 같은 타입의 "포인터" 로 넘긴다.
//         파일 이름에 cublas 가 있으면 run.sh 가 -lcublas 를 붙인다.
// ── 서버 (리눅스) 명령 ─────────────────────────────────────────────
//  모듈   : module purge; module load gnu15 openblas cuda nvhpc
//  간단히 : ~/hpc/run.sh exam/p26_cublas_Sgemm_vs_커널.cu
//  직접   : cd ~/hpc/exam
//           nvcc -o p26_cublas_Sgemm_vs_커널 p26_cublas_Sgemm_vs_커널.cu -lcublas                    ← cuBLAS 링크
//           sbatch ~/hpc/job_gpu.sh ./p26_cublas_Sgemm_vs_커널      ← 끝날 때까지 기다림
//           cat p26_cublas_Sgemm_vs_커널.log      ← 출력 (에러는 cat job_stderr.*.log)
//           (sbatch 없는 GPU PC 면 그냥 ./p26_cublas_Sgemm_vs_커널)
// ──────────────────────────────────────────────────────────────────
#include "cuda_runtime.h"
#include "device_launch_parameters.h"
#include "cublas_v2.h"
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
#include <math.h>

#define BLOCK_SIZE 16

__global__ void matMul(float *A, float *B, float *C, int m, int n, int k)
{
    int col = (blockIdx.x * blockDim.x) + threadIdx.x;
    int row = (blockIdx.y * blockDim.y) + threadIdx.y;
    if ((row < m) && (col < n)) {
        float val = 0;
        for (int offset = 0; offset < k; offset++)
            val += A[row * k + offset] * B[offset * n + col];
        C[row * n + col] = val;
    }
}

__global__ void matMulShared(float *A, float *B, float *C, int m, int n, int k)
{
    int col = (blockIdx.x * blockDim.x) + threadIdx.x;
    int row = (blockIdx.y * blockDim.y) + threadIdx.y;
    int localCol = threadIdx.x;
    int localRow = threadIdx.y;
    float val = 0;

    __shared__ float subA[BLOCK_SIZE][BLOCK_SIZE];
    __shared__ float subB[BLOCK_SIZE][BLOCK_SIZE];

    for (int bID = 0; bID < ceil((float)k / (float)BLOCK_SIZE); bID++) {
        int stride = bID * BLOCK_SIZE;

        if ((row >= m) || (stride + localCol >= k))
            subA[localRow][localCol] = 0.0;
        else
            subA[localRow][localCol] = A[row * k + (stride + localCol)];

        if ((col >= n) || (stride + localRow >= k))
            subB[localRow][localCol] = 0.0;
        else
            subB[localRow][localCol] = B[(stride + localRow) * n + col];

        __syncthreads();
        for (int i = 0; i < BLOCK_SIZE; i++)
            val += subA[localRow][i] * subB[i][localCol];
        __syncthreads();
    }
    if ((row < m) && (col < n))
        C[row * n + col] = val;
}

int main(void)
{
    int m = 1000, k = 700, n = 1500;
    float *A, *B, *C, *hC, *dA, *dB, *dC;
    float alpha = 1.0f, beta = 0.0f;
    float ms;
    cudaEvent_t start, stop;
    cublasHandle_t handle;

    A  = (float *)malloc(sizeof(float) * m * k);
    B  = (float *)malloc(sizeof(float) * k * n);
    C  = (float *)malloc(sizeof(float) * m * n);
    hC = (float *)malloc(sizeof(float) * m * n);
    memset(hC, 0, sizeof(float) * m * n);
    for (int i = 0; i < m * k; i++) A[i] = rand() % 10;
    for (int i = 0; i < k * n; i++) B[i] = rand() % 10;
    for (int row = 0; row < m; row++)
        for (int col = 0; col < n; col++)
            for (int offset = 0; offset < k; offset++)
                hC[row * n + col] += A[row * k + offset] * B[offset * n + col];

    cudaMalloc(&dA, sizeof(float) * m * k);
    cudaMalloc(&dB, sizeof(float) * k * n);
    cudaMalloc(&dC, sizeof(float) * m * n);
    cudaMemcpy(dA, A, sizeof(float) * m * k, cudaMemcpyHostToDevice);
    cudaMemcpy(dB, B, sizeof(float) * k * n, cudaMemcpyHostToDevice);
    cudaEventCreate(&start);
    cudaEventCreate(&stop);
    cublasCreate(&handle);

    dim3 dimBlock(BLOCK_SIZE, BLOCK_SIZE, 1);
    dim3 dimGrid(ceil((float)n / BLOCK_SIZE), ceil((float)m / BLOCK_SIZE), 1);
    const char *label[3] = {"(1) global kernel", "(2) shared kernel", "(3) cublasSgemm  "};

    // 워밍업 (cuBLAS 는 첫 호출이 특히 느리다)
    matMul <<<dimGrid, dimBlock>>> (dA, dB, dC, m, n, k);
    cublasSgemm(handle, CUBLAS_OP_N, CUBLAS_OP_N, n, m, k, &alpha, dB, n, dA, k, &beta, dC, n);
    cudaDeviceSynchronize();

    for (int v = 0; v < 3; v++) {
        cudaMemset(dC, 0, sizeof(float) * m * n);
        cudaEventRecord(start);
        if (v == 0) matMul       <<<dimGrid, dimBlock>>> (dA, dB, dC, m, n, k);
        if (v == 1) matMulShared <<<dimGrid, dimBlock>>> (dA, dB, dC, m, n, k);
        if (v == 2) cublasSgemm(handle, CUBLAS_OP_N, CUBLAS_OP_N, n, m, k,
                                &alpha, dB, n, dA, k, &beta, dC, n);
        cudaEventRecord(stop);
        cudaEventSynchronize(stop);
        cudaEventElapsedTime(&ms, start, stop);
        cudaMemcpy(C, dC, sizeof(float) * m * n, cudaMemcpyDeviceToHost);

        float maxErr = 0;
        for (int i = 0; i < m * n; i++)
            if (fabsf(C[i] - hC[i]) > maxErr) maxErr = fabsf(C[i] - hC[i]);
        printf("%s : %9.3f ms  max error %g  %s\n", label[v], ms, maxErr, maxErr == 0 ? "OK" : "WRONG");
    }

    cublasDestroy(handle);
    cudaEventDestroy(start);
    cudaEventDestroy(stop);
    cudaFree(dA); cudaFree(dB); cudaFree(dC);
    free(A); free(B); free(C); free(hC);
    return 0;
}
