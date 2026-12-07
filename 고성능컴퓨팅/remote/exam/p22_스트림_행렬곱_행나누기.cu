// P22 [스트림 + 행렬곱] lec11_03/lec11_04 의 스트림 구조를 lec07_01 행렬곱에 적용
// 문제: C(m×n) = A(m×k)·B(k×n), m = 2048, k = 512, n = 1024 를
//   (1) 스트림 1개: A, B 복사 → 커널 → C 복사
//   (2) NUM_STREAM 개 스트림: B 는 먼저 통째로 복사, A 와 C 를 행 방향으로 NUM_STREAM 조각으로 나눠
//       스트림 i 가 [A 조각 H→D → 그 행들만 커널 → C 조각 D→H] 를 맡는다.
//   (2) 는 스트림별 시간도 이벤트로 재라 (lec11_04). 두 결과 모두 CPU 와 비교.
// 포인트: 행 조각 i 의 시작 = A + off*k, C + off*n  (off = i * rowsPerStream)
//         커널에는 m 자리에 rowsPerStream, 포인터는 조각 시작 주소를 넘긴다 → 커널은 lec07_01 그대로.
//         cudaMemcpyAsync 는 pinned(cudaMallocHost) 메모리여야 겹친다.
// ── 서버 (리눅스) 명령 ─────────────────────────────────────────────
//  간단히 : ~/hpc/run.sh exam/p22_스트림_행렬곱_행나누기.cu
//  직접   : cd ~/hpc/exam
//           nvcc -o p22_스트림_행렬곱_행나누기 p22_스트림_행렬곱_행나누기.cu
//           sbatch ~/hpc/job_gpu.sh ./p22_스트림_행렬곱_행나누기      ← 끝날 때까지 기다림
//           cat p22_스트림_행렬곱_행나누기.log      ← 출력 (에러는 cat job_stderr.*.log)
//           (sbatch 없는 GPU PC 면 그냥 ./p22_스트림_행렬곱_행나누기)
// ──────────────────────────────────────────────────────────────────
#include "cuda_runtime.h"
#include "device_launch_parameters.h"
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
#include <math.h>

#define BLOCK_SIZE 16
#define NUM_STREAM 4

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

int main(void)
{
    int m = 2048, k = 512, n = 1024;
    int sizeA = m * k, sizeB = k * n, sizeC = m * n;
    int rowsPerStream = m / NUM_STREAM;                 // 2048 / 4 = 512 (나누어떨어지게 잡음)
    float *A, *B, *C, *hC, *dA, *dB, *dC;
    float ms;
    cudaEvent_t start, stop, startS[NUM_STREAM], stopS[NUM_STREAM];
    cudaStream_t stream[NUM_STREAM];

    cudaMallocHost(&A, sizeof(float) * sizeA);          // pinned
    cudaMallocHost(&B, sizeof(float) * sizeB);
    cudaMallocHost(&C, sizeof(float) * sizeC);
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
    cudaEventCreate(&start);
    cudaEventCreate(&stop);
    for (int i = 0; i < NUM_STREAM; i++) {
        cudaStreamCreate(&stream[i]);
        cudaEventCreate(&startS[i]);
        cudaEventCreate(&stopS[i]);
    }

    dim3 dimBlock(BLOCK_SIZE, BLOCK_SIZE, 1);
    dim3 gridFull(ceil((float)n / BLOCK_SIZE), ceil((float)m / BLOCK_SIZE), 1);
    dim3 gridPart(ceil((float)n / BLOCK_SIZE), ceil((float)rowsPerStream / BLOCK_SIZE), 1);

    matMul <<<1, 32>>> (dA, dB, dC, m, n, k);           // 워밍업
    cudaDeviceSynchronize();

    // (1) 스트림 1개
    memset(C, 0xFF, sizeof(float) * sizeC);
    cudaEventRecord(start);
    cudaMemcpy(dA, A, sizeof(float) * sizeA, cudaMemcpyHostToDevice);
    cudaMemcpy(dB, B, sizeof(float) * sizeB, cudaMemcpyHostToDevice);
    matMul <<<gridFull, dimBlock>>> (dA, dB, dC, m, n, k);
    cudaMemcpy(C, dC, sizeof(float) * sizeC, cudaMemcpyDeviceToHost);
    cudaEventRecord(stop);
    cudaEventSynchronize(stop);
    cudaEventElapsedTime(&ms, start, stop);
    printf("(1) single stream          : %9.3f ms  %s\n", ms,
           memcmp(C, hC, sizeof(float) * sizeC) == 0 ? "OK" : "WRONG");

    // (2) 스트림 NUM_STREAM 개
    memset(C, 0xFF, sizeof(float) * sizeC);
    cudaMemset(dC, 0, sizeof(float) * sizeC);
    cudaEventRecord(start);
    cudaMemcpy(dB, B, sizeof(float) * sizeB, cudaMemcpyHostToDevice);    // B 는 모든 조각이 같이 쓴다
    for (int i = 0; i < NUM_STREAM; i++) {
        int off = i * rowsPerStream;
        cudaEventRecord(startS[i], stream[i]);
        cudaMemcpyAsync(dA + off * k, A + off * k, sizeof(float) * rowsPerStream * k,
                        cudaMemcpyHostToDevice, stream[i]);
        matMul <<<gridPart, dimBlock, 0, stream[i]>>> (dA + off * k, dB, dC + off * n, rowsPerStream, n, k);
        cudaMemcpyAsync(C + off * n, dC + off * n, sizeof(float) * rowsPerStream * n,
                        cudaMemcpyDeviceToHost, stream[i]);
        cudaEventRecord(stopS[i], stream[i]);
    }
    cudaDeviceSynchronize();
    cudaEventRecord(stop);
    cudaEventSynchronize(stop);
    cudaEventElapsedTime(&ms, start, stop);
    printf("(2) %d streams (row split)  : %9.3f ms  %s\n", NUM_STREAM, ms,
           memcmp(C, hC, sizeof(float) * sizeC) == 0 ? "OK" : "WRONG");
    for (int i = 0; i < NUM_STREAM; i++) {
        cudaEventElapsedTime(&ms, startS[i], stopS[i]);
        printf("    stream[%d] rows %4d ~ %4d : %9.3f ms\n", i, i * rowsPerStream, (i + 1) * rowsPerStream - 1, ms);
    }

    for (int i = 0; i < NUM_STREAM; i++) {
        cudaStreamDestroy(stream[i]);
        cudaEventDestroy(startS[i]);
        cudaEventDestroy(stopS[i]);
    }
    cudaEventDestroy(start);
    cudaEventDestroy(stop);
    cudaFreeHost(A); cudaFreeHost(B); cudaFreeHost(C);
    cudaFree(dA); cudaFree(dB); cudaFree(dC);
    free(hC);
    return 0;
}
