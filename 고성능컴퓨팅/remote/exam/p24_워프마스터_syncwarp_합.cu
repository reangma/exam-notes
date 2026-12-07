// P24 [__syncwarp + 워프 마스터] lec11_01 응용: 워프 단위 합 → 블록 단위 합
// 문제: N = 2^20 개의 int 를 블록 256 스레드로 처리한다.
//   1) 각 스레드가 자기 값을 shared s[tid] 에 쓴다
//   2) __syncwarp() 후 각 워프의 마스터(lane 0)가 자기 워프 32 칸을 더해 warpSum[전역 워프 번호] 에 쓰고,
//      shared ws[warpID] 에도 쓴다
//   3) __syncthreads() 후 블록의 스레드 0 이 ws 8 개를 더해 blockSum[blockIdx.x] 에 쓴다
//   warpSum (N/32 개), blockSum (N/256 개) 을 CPU 와 비교하라. 첫 블록의 마스터 번호도 lec11_01 처럼 출력.
// 포인트: 워프 안에서만 기다리면 될 때 __syncwarp, 블록 전체(다른 워프 결과)를 볼 때 __syncthreads.
// ── 서버 (리눅스) 명령 ─────────────────────────────────────────────
//  간단히 : ~/hpc/run.sh exam/p24_워프마스터_syncwarp_합.cu
//  직접   : cd ~/hpc/exam
//           nvcc -o p24_워프마스터_syncwarp_합 p24_워프마스터_syncwarp_합.cu
//           sbatch ~/hpc/job_gpu.sh ./p24_워프마스터_syncwarp_합      ← 끝날 때까지 기다림
//           cat p24_워프마스터_syncwarp_합.log      ← 출력 (에러는 cat job_stderr.*.log)
//           (sbatch 없는 GPU PC 면 그냥 ./p24_워프마스터_syncwarp_합)
// ──────────────────────────────────────────────────────────────────
#include "cuda_runtime.h"
#include "device_launch_parameters.h"
#include <stdio.h>
#include <stdlib.h>
#include <string.h>

#define N (1 << 20)
#define BLOCK_SIZE 256
#define NUM_WARP (BLOCK_SIZE / 32)

__global__ void warpBlockSum(int *a, int *warpSum, int *blockSum)
{
    __shared__ int s[BLOCK_SIZE];
    __shared__ int ws[NUM_WARP];
    int tID = threadIdx.x;
    int gID = blockIdx.x * blockDim.x + tID;
    int warpID = tID / 32;
    int lane = tID % 32;

    s[tID] = a[gID];                       // N 이 BLOCK_SIZE 의 배수라 범위 검사 생략
    __syncwarp();                          // 같은 워프 32 개가 다 쓸 때까지

    if (lane == 0) {                       // 워프 마스터
        int sum = 0;
        for (int i = 0; i < 32; i++)
            sum += s[warpID * 32 + i];
        ws[warpID] = sum;
        warpSum[blockIdx.x * NUM_WARP + warpID] = sum;
        if (blockIdx.x == 0)
            printf("block 0 | warp %d | master threadIdx.x %d | warp sum %d\n", warpID, tID, sum);
    }
    __syncthreads();                       // 다른 워프의 ws 까지 봐야 하므로 블록 전체 동기화

    if (tID == 0) {
        int sum = 0;
        for (int w = 0; w < NUM_WARP; w++)
            sum += ws[w];
        blockSum[blockIdx.x] = sum;
    }
}

int main(void)
{
    int numBlock = N / BLOCK_SIZE, numWarp = N / 32;
    int *a, *warpSum, *blockSum, *hWarp, *hBlock;
    int *da, *dWarp, *dBlock;

    a        = (int *)malloc(sizeof(int) * N);
    warpSum  = (int *)malloc(sizeof(int) * numWarp);
    blockSum = (int *)malloc(sizeof(int) * numBlock);
    hWarp    = (int *)calloc(numWarp, sizeof(int));
    hBlock   = (int *)calloc(numBlock, sizeof(int));
    for (int i = 0; i < N; i++) {
        a[i] = rand() % 10;
        hWarp[i / 32] += a[i];
        hBlock[i / BLOCK_SIZE] += a[i];
    }

    cudaMalloc(&da, sizeof(int) * N);
    cudaMalloc(&dWarp, sizeof(int) * numWarp);
    cudaMalloc(&dBlock, sizeof(int) * numBlock);
    cudaMemcpy(da, a, sizeof(int) * N, cudaMemcpyHostToDevice);
    cudaMemset(dWarp, 0, sizeof(int) * numWarp);
    cudaMemset(dBlock, 0, sizeof(int) * numBlock);

    warpBlockSum <<<numBlock, BLOCK_SIZE>>> (da, dWarp, dBlock);
    cudaDeviceSynchronize();

    cudaMemcpy(warpSum, dWarp, sizeof(int) * numWarp, cudaMemcpyDeviceToHost);
    cudaMemcpy(blockSum, dBlock, sizeof(int) * numBlock, cudaMemcpyDeviceToHost);
    printf("warp sums  (%d) : %s\n", numWarp,  memcmp(warpSum, hWarp, sizeof(int) * numWarp) == 0 ? "OK" : "WRONG");
    printf("block sums (%d) : %s\n", numBlock, memcmp(blockSum, hBlock, sizeof(int) * numBlock) == 0 ? "OK" : "WRONG");

    cudaFree(da); cudaFree(dWarp); cudaFree(dBlock);
    free(a); free(warpSum); free(blockSum); free(hWarp); free(hBlock);
    return 0;
}
