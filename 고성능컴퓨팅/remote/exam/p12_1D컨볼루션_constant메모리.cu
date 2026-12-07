// P12 [constant + shared + halo] 1차원 컨볼루션
// 문제: out[i] = Σ_{j=0..MASK-1} in[i + j - R] · mask[j]   (R = MASK / 2, 범위 밖은 0)
//       N = 2^24 개의 int 에 MASK = 7 짜리 마스크를 적용하라.
//   (1) mask 를 global memory 에 두기
//   (2) mask 를 __constant__ 에 두기 (cudaMemcpyToSymbol)
//   (3) (2) + 입력을 shared memory 타일로 (블록 앞뒤로 R 칸씩 halo 를 더 읽기)
//   CPU 결과와 비교하고 커널 시간을 출력하라.
// ── 서버 (리눅스) 명령 ─────────────────────────────────────────────
//  간단히 : ~/hpc/run.sh exam/p12_1D컨볼루션_constant메모리.cu
//  직접   : cd ~/hpc/exam
//           nvcc -o p12_1D컨볼루션_constant메모리 p12_1D컨볼루션_constant메모리.cu
//           sbatch ~/hpc/job_gpu.sh ./p12_1D컨볼루션_constant메모리      ← 끝날 때까지 기다림
//           cat p12_1D컨볼루션_constant메모리.log      ← 출력 (에러는 cat job_stderr.*.log)
//           (sbatch 없는 GPU PC 면 그냥 ./p12_1D컨볼루션_constant메모리)
// ──────────────────────────────────────────────────────────────────
#include "cuda_runtime.h"
#include "device_launch_parameters.h"
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
#include <math.h>

#define N (1 << 24)
#define MASK 7
#define R (MASK / 2)
#define BLOCK 256

__constant__ int cMask[MASK];               // 전역 범위, 커널에서 읽기만

__global__ void convGlobal(int *in, int *out, int *mask)
{
    int i = (blockIdx.x * blockDim.x) + threadIdx.x;
    if (i < N) {
        int sum = 0;
        for (int j = 0; j < MASK; j++) {
            int p = i + j - R;
            if ((p >= 0) && (p < N))
                sum += in[p] * mask[j];
        }
        out[i] = sum;
    }
}

__global__ void convConst(int *in, int *out)
{
    int i = (blockIdx.x * blockDim.x) + threadIdx.x;
    if (i < N) {
        int sum = 0;
        for (int j = 0; j < MASK; j++) {
            int p = i + j - R;
            if ((p >= 0) && (p < N))
                sum += in[p] * cMask[j];      // 워프의 모든 스레드가 같은 주소 → broadcast
        }
        out[i] = sum;
    }
}

__global__ void convShared(int *in, int *out)
{
    __shared__ int tile[BLOCK + 2 * R];     // [왼쪽 halo R][본체 BLOCK][오른쪽 halo R]
    int i = (blockIdx.x * blockDim.x) + threadIdx.x;
    int t = threadIdx.x + R;                // 본체 위치

    tile[t] = (i < N) ? in[i] : 0;
    if (threadIdx.x < R) {                  // 앞쪽 R 개 스레드가 halo 를 맡는다
        int left  = i - R;
        int right = i + BLOCK;
        tile[threadIdx.x]     = (left >= 0) ? in[left] : 0;
        tile[t + BLOCK]       = (right < N) ? in[right] : 0;
    }
    __syncthreads();

    if (i < N) {
        int sum = 0;
        for (int j = 0; j < MASK; j++)
            sum += tile[threadIdx.x + j] * cMask[j];    // tile[threadIdx.x + j] = in[i + j - R]
        out[i] = sum;
    }
}

int main(void)
{
    int mask[MASK] = {1, 2, 3, 4, 3, 2, 1};
    int *in, *out, *ref, *dIn, *dOut, *dMask;
    float ms;
    cudaEvent_t start, stop;

    in  = (int *)malloc(sizeof(int) * N);
    out = (int *)malloc(sizeof(int) * N);
    ref = (int *)malloc(sizeof(int) * N);
    for (int i = 0; i < N; i++) in[i] = rand() % 10;
    for (int i = 0; i < N; i++) {
        int sum = 0;
        for (int j = 0; j < MASK; j++) {
            int p = i + j - R;
            if ((p >= 0) && (p < N))
                sum += in[p] * mask[j];
        }
        ref[i] = sum;
    }

    cudaMalloc(&dIn, sizeof(int) * N);
    cudaMalloc(&dOut, sizeof(int) * N);
    cudaMalloc(&dMask, sizeof(int) * MASK);
    cudaMemcpy(dIn, in, sizeof(int) * N, cudaMemcpyHostToDevice);
    cudaMemcpy(dMask, mask, sizeof(int) * MASK, cudaMemcpyHostToDevice);
    cudaMemcpyToSymbol(cMask, mask, sizeof(int) * MASK);     // constant memory 로 복사
    cudaEventCreate(&start);
    cudaEventCreate(&stop);

    int numBlock = ceil((float)N / BLOCK);
    const char *label[3] = {"(1) mask in global", "(2) mask in constant", "(3) constant + shared"};
    for (int v = 0; v < 3; v++) {
        cudaMemset(dOut, 0, sizeof(int) * N);
        cudaEventRecord(start);
        if (v == 0) convGlobal <<<numBlock, BLOCK>>> (dIn, dOut, dMask);
        if (v == 1) convConst  <<<numBlock, BLOCK>>> (dIn, dOut);
        if (v == 2) convShared <<<numBlock, BLOCK>>> (dIn, dOut);
        cudaEventRecord(stop);
        cudaEventSynchronize(stop);
        cudaEventElapsedTime(&ms, start, stop);
        cudaMemcpy(out, dOut, sizeof(int) * N, cudaMemcpyDeviceToHost);
        printf("%-24s %9.3f ms  %s\n", label[v], ms, memcmp(out, ref, sizeof(int) * N) == 0 ? "OK" : "WRONG");
    }

    cudaEventDestroy(start);
    cudaEventDestroy(stop);
    cudaFree(dIn); cudaFree(dOut); cudaFree(dMask);
    free(in); free(out); free(ref);
    return 0;
}
