// P06 [행렬-벡터 곱 + shared 리덕션] y = A·x  (A: M×N, x: N, y: M)
// 문제: (1) 스레드 하나가 행 하나를 맡는 커널 (1D 그리드)
//       (2) 블록 하나가 행 하나를 맡고, 블록 안 256 스레드가 나눠 더한 뒤 shared memory 로 합치는 커널
//       두 방식의 시간과 정답 여부를 출력하라. 값은 0~9 정수라 float 이어도 오차가 없다.
// 포인트: (1) 은 같은 워프의 스레드가 A 를 N 칸 간격으로 읽어 coalescing 이 깨진다.
//         (2) 는 이웃 스레드가 같은 행의 이웃 칸을 읽는다 (coalesced).
// ── 서버 (리눅스) 명령 ─────────────────────────────────────────────
//  간단히 : ~/hpc/run.sh exam/p06_행렬벡터곱_shared리덕션.cu
//  직접   : cd ~/hpc/exam
//           nvcc -o p06_행렬벡터곱_shared리덕션 p06_행렬벡터곱_shared리덕션.cu
//           sbatch ~/hpc/job_gpu.sh ./p06_행렬벡터곱_shared리덕션      ← 끝날 때까지 기다림
//           cat p06_행렬벡터곱_shared리덕션.log      ← 출력 (에러는 cat job_stderr.*.log)
//           (sbatch 없는 GPU PC 면 그냥 ./p06_행렬벡터곱_shared리덕션)
// ──────────────────────────────────────────────────────────────────
#include "cuda_runtime.h"
#include "device_launch_parameters.h"
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
#include <math.h>

#define M 8192
#define N 4096
#define BLOCK 256          // (2) 에서 2의 거듭제곱이어야 리덕션이 맞다

__global__ void matVecRow(float *A, float *x, float *y)
{
    int row = (blockIdx.x * blockDim.x) + threadIdx.x;
    if (row < M) {
        float sum = 0;
        for (int j = 0; j < N; j++)
            sum += A[row * N + j] * x[j];
        y[row] = sum;
    }
}

__global__ void matVecBlock(float *A, float *x, float *y)
{
    __shared__ float part[BLOCK];
    int row = blockIdx.x;                   // 블록 번호 = 행 번호
    int tid = threadIdx.x;

    float sum = 0;
    for (int j = tid; j < N; j += blockDim.x)   // 256 칸씩 건너뛰며 부분합
        sum += A[row * N + j] * x[j];
    part[tid] = sum;
    __syncthreads();

    for (int stride = blockDim.x / 2; stride > 0; stride /= 2) {   // 트리 리덕션
        if (tid < stride)
            part[tid] += part[tid + stride];
        __syncthreads();
    }
    if (tid == 0)
        y[row] = part[0];
}

int main(void)
{
    float *A, *x, *y, *hy, *dA, *dx, *dy;
    float ms;
    cudaEvent_t start, stop;

    A  = (float *)malloc(sizeof(float) * M * N);
    x  = (float *)malloc(sizeof(float) * N);
    y  = (float *)malloc(sizeof(float) * M);
    hy = (float *)malloc(sizeof(float) * M);
    for (int i = 0; i < M * N; i++) A[i] = rand() % 10;
    for (int j = 0; j < N; j++)     x[j] = rand() % 10;

    for (int i = 0; i < M; i++) {                 // CPU
        float sum = 0;
        for (int j = 0; j < N; j++)
            sum += A[i * N + j] * x[j];
        hy[i] = sum;
    }

    cudaMalloc(&dA, sizeof(float) * M * N);
    cudaMalloc(&dx, sizeof(float) * N);
    cudaMalloc(&dy, sizeof(float) * M);
    cudaMemcpy(dA, A, sizeof(float) * M * N, cudaMemcpyHostToDevice);
    cudaMemcpy(dx, x, sizeof(float) * N, cudaMemcpyHostToDevice);
    cudaEventCreate(&start);
    cudaEventCreate(&stop);

    // (1)
    cudaMemset(dy, 0, sizeof(float) * M);
    cudaEventRecord(start);
    matVecRow <<<ceil((float)M / BLOCK), BLOCK>>> (dA, dx, dy);
    cudaEventRecord(stop);
    cudaEventSynchronize(stop);
    cudaEventElapsedTime(&ms, start, stop);
    cudaMemcpy(y, dy, sizeof(float) * M, cudaMemcpyDeviceToHost);
    printf("(1) thread per row : %9.3f ms  %s\n", ms, memcmp(y, hy, sizeof(float) * M) == 0 ? "OK" : "WRONG");

    // (2)
    cudaMemset(dy, 0, sizeof(float) * M);
    cudaEventRecord(start);
    matVecBlock <<<M, BLOCK>>> (dA, dx, dy);
    cudaEventRecord(stop);
    cudaEventSynchronize(stop);
    cudaEventElapsedTime(&ms, start, stop);
    cudaMemcpy(y, dy, sizeof(float) * M, cudaMemcpyDeviceToHost);
    printf("(2) block per row  : %9.3f ms  %s\n", ms, memcmp(y, hy, sizeof(float) * M) == 0 ? "OK" : "WRONG");

    cudaEventDestroy(start);
    cudaEventDestroy(stop);
    cudaFree(dA); cudaFree(dx); cudaFree(dy);
    free(A); free(x); free(y); free(hy);
    return 0;
}
