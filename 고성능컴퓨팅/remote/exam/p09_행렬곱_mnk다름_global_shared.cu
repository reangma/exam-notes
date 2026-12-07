// P09 [행렬곱 종합] m, n, k 가 모두 다르고 블록 크기의 배수도 아닌 행렬곱: global vs shared
// 문제: A(m×k) · B(k×n) = C(m×n), m = 1000, k = 700, n = 1500, BLOCK_SIZE 16.
//   (1) lec07_01 global memory 커널
//   (2) lec09_01 shared memory 타일링 커널 (경계 밖은 0 으로 채우기)
//   CPU 결과와 비교하고, 각 GPU 방식의 [H→D 복사 / 커널 / D→H 복사] 시간을 이벤트로 출력하라.
// 포인트: 값을 0~9 정수로 넣으면 합이 최대 700×81 = 56700 으로 float 에서 정확 → FMA 가 있어도 memcmp 일치.
//         소수(0.00~9.99)로 바꾸면 FMA 때문에 달라진다 → max error 로 확인.
// ── 서버 (리눅스) 명령 ─────────────────────────────────────────────
//  간단히 : ~/hpc/run.sh exam/p09_행렬곱_mnk다름_global_shared.cu
//  직접   : cd ~/hpc/exam
//           nvcc -o p09_행렬곱_mnk다름_global_shared p09_행렬곱_mnk다름_global_shared.cu
//           sbatch ~/hpc/job_gpu.sh ./p09_행렬곱_mnk다름_global_shared      ← 끝날 때까지 기다림
//           cat p09_행렬곱_mnk다름_global_shared.log      ← 출력 (에러는 cat job_stderr.*.log)
//           (sbatch 없는 GPU PC 면 그냥 ./p09_행렬곱_mnk다름_global_shared)
// ──────────────────────────────────────────────────────────────────
#include "cuda_runtime.h"
#include "device_launch_parameters.h"
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
#include <math.h>

#define BLOCK_SIZE 16

__global__ void matMulGlobal(float *A, float *B, float *C, int m, int n, int k)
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

    if ((row < m) && (col < n))     // 계산은 모든 스레드가 같이 하고, 쓰기만 범위 검사
        C[row * n + col] = val;
}

int main(void)
{
    int m = 1000, k = 700, n = 1500;
    int sizeA = m * k, sizeB = k * n, sizeC = m * n;
    float *A, *B, *C, *hC, *dA, *dB, *dC;
    float tH2D, tKernel, tD2H;
    cudaEvent_t e0, e1, e2, e3;

    A  = (float *)malloc(sizeof(float) * sizeA);
    B  = (float *)malloc(sizeof(float) * sizeB);
    C  = (float *)malloc(sizeof(float) * sizeC);
    hC = (float *)malloc(sizeof(float) * sizeC);
    memset(hC, 0, sizeof(float) * sizeC);
    for (int i = 0; i < sizeA; i++) A[i] = rand() % 10;
    for (int i = 0; i < sizeB; i++) B[i] = rand() % 10;

    for (int row = 0; row < m; row++)
        for (int col = 0; col < n; col++)
            for (int offset = 0; offset < k; offset++)
                hC[row * n + col] += A[row * k + offset] * B[offset * n + col];

    cudaMalloc(&dA, sizeof(float) * sizeA);
    cudaMalloc(&dB, sizeof(float) * sizeB);
    cudaMalloc(&dC, sizeof(float) * sizeC);
    cudaEventCreate(&e0); cudaEventCreate(&e1);
    cudaEventCreate(&e2); cudaEventCreate(&e3);

    dim3 dimBlock(BLOCK_SIZE, BLOCK_SIZE, 1);
    dim3 dimGrid(ceil((float)n / (float)dimBlock.x), ceil((float)m / (float)dimBlock.y), 1);
    printf("grid (%d, %d)  block (%d, %d)  -> 스레드 %d 개 중 %d 개만 C 를 계산\n",
           dimGrid.x, dimGrid.y, dimBlock.x, dimBlock.y,
           dimGrid.x * dimGrid.y * BLOCK_SIZE * BLOCK_SIZE, sizeC);

    for (int v = 0; v < 2; v++) {
        cudaMemset(dC, 0, sizeof(float) * sizeC);
        cudaEventRecord(e0);
        cudaMemcpy(dA, A, sizeof(float) * sizeA, cudaMemcpyHostToDevice);
        cudaMemcpy(dB, B, sizeof(float) * sizeB, cudaMemcpyHostToDevice);
        cudaEventRecord(e1);
        if (v == 0) matMulGlobal <<<dimGrid, dimBlock>>> (dA, dB, dC, m, n, k);
        else        matMulShared <<<dimGrid, dimBlock>>> (dA, dB, dC, m, n, k);
        cudaEventRecord(e2);
        cudaMemcpy(C, dC, sizeof(float) * sizeC, cudaMemcpyDeviceToHost);
        cudaEventRecord(e3);
        cudaEventSynchronize(e3);
        cudaEventElapsedTime(&tH2D, e0, e1);
        cudaEventElapsedTime(&tKernel, e1, e2);
        cudaEventElapsedTime(&tD2H, e2, e3);

        float maxErr = 0;
        for (int i = 0; i < sizeC; i++)
            maxErr = fmaxf(maxErr, fabsf(C[i] - hC[i]));
        printf("%s  H2D %7.3f | kernel %8.3f | D2H %7.3f ms  memcmp %s, max error %g\n",
               v == 0 ? "(1) global" : "(2) shared", tH2D, tKernel, tD2H,
               memcmp(C, hC, sizeof(float) * sizeC) == 0 ? "same" : "diff", maxErr);
    }

    cudaEventDestroy(e0); cudaEventDestroy(e1);
    cudaEventDestroy(e2); cudaEventDestroy(e3);
    cudaFree(dA); cudaFree(dB); cudaFree(dC);
    free(A); free(B); free(C); free(hC);
    return 0;
}
