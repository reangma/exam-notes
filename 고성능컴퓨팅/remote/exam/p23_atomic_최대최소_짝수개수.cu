// P23 [atomic 응용] 배열의 최댓값 · 최솟값 · 짝수 개수를 한 커널에서 (global vs shared)
// 문제: N = 2^24 개의 int (0 ~ 999999) 에서 max, min, 짝수 개수를 구하라.
//   (1) 모든 스레드가 global 변수에 atomicMax / atomicMin / atomicAdd
//   (2) 블록마다 shared 변수에 먼저 모은 뒤, 블록 대표만 global 에 (lec11_02 의 shared 방식)
//   CPU 결과와 비교하고 시간을 출력하라.
// 포인트: global 결과 변수의 초기값 — max 는 INT_MIN, min 은 INT_MAX, 개수는 0 → host 에서 cudaMemcpy 로 넣는다
//         (cudaMemset 은 바이트 단위라 INT_MAX 같은 값은 못 넣는다).
// ── 서버 (리눅스) 명령 ─────────────────────────────────────────────
//  간단히 : ~/hpc/run.sh exam/p23_atomic_최대최소_짝수개수.cu
//  직접   : cd ~/hpc/exam
//           nvcc -o p23_atomic_최대최소_짝수개수 p23_atomic_최대최소_짝수개수.cu
//           sbatch ~/hpc/job_gpu.sh ./p23_atomic_최대최소_짝수개수      ← 끝날 때까지 기다림
//           cat p23_atomic_최대최소_짝수개수.log      ← 출력 (에러는 cat job_stderr.*.log)
//           (sbatch 없는 GPU PC 면 그냥 ./p23_atomic_최대최소_짝수개수)
// ──────────────────────────────────────────────────────────────────
#include "cuda_runtime.h"
#include "device_launch_parameters.h"
#include <stdio.h>
#include <stdlib.h>
#include <limits.h>
#include <math.h>

#define N (1 << 24)
#define BLOCK 256

__global__ void statGlobal(int *a, int *res)        // res[0] = max, res[1] = min, res[2] = 짝수 개수
{
    int i = (blockIdx.x * blockDim.x) + threadIdx.x;
    if (i < N) {
        atomicMax(&res[0], a[i]);
        atomicMin(&res[1], a[i]);
        if (a[i] % 2 == 0)
            atomicAdd(&res[2], 1);
    }
}

__global__ void statShared(int *a, int *res)
{
    __shared__ int sMax, sMin, sCnt;
    int i = (blockIdx.x * blockDim.x) + threadIdx.x;

    if (threadIdx.x == 0) {
        sMax = INT_MIN;
        sMin = INT_MAX;
        sCnt = 0;
    }
    __syncthreads();

    if (i < N) {
        atomicMax(&sMax, a[i]);
        atomicMin(&sMin, a[i]);
        if (a[i] % 2 == 0)
            atomicAdd(&sCnt, 1);
    }
    __syncthreads();

    if (threadIdx.x == 0) {
        atomicMax(&res[0], sMax);
        atomicMin(&res[1], sMin);
        atomicAdd(&res[2], sCnt);
    }
}

int main(void)
{
    int *a, *da, *dres;
    int res[3], init[3] = {INT_MIN, INT_MAX, 0};
    int hMax = INT_MIN, hMin = INT_MAX, hCnt = 0;
    float ms;
    cudaEvent_t start, stop;

    a = (int *)malloc(sizeof(int) * N);
    for (int i = 0; i < N; i++) {
        a[i] = rand() % 1000000;
        if (a[i] > hMax) hMax = a[i];
        if (a[i] < hMin) hMin = a[i];
        if (a[i] % 2 == 0) hCnt++;
    }
    printf("CPU : max %d, min %d, even %d\n", hMax, hMin, hCnt);

    cudaMalloc(&da, sizeof(int) * N);
    cudaMalloc(&dres, sizeof(int) * 3);
    cudaMemcpy(da, a, sizeof(int) * N, cudaMemcpyHostToDevice);
    cudaEventCreate(&start);
    cudaEventCreate(&stop);

    int numBlock = ceil((float)N / BLOCK);
    for (int v = 0; v < 2; v++) {
        cudaMemcpy(dres, init, sizeof(int) * 3, cudaMemcpyHostToDevice);   // 매번 초기값으로
        cudaEventRecord(start);
        if (v == 0) statGlobal <<<numBlock, BLOCK>>> (da, dres);
        else        statShared <<<numBlock, BLOCK>>> (da, dres);
        cudaEventRecord(stop);
        cudaEventSynchronize(stop);
        cudaEventElapsedTime(&ms, start, stop);
        cudaMemcpy(res, dres, sizeof(int) * 3, cudaMemcpyDeviceToHost);
        printf("%s : %9.3f ms  max %d, min %d, even %d  %s\n", v == 0 ? "(1) global" : "(2) shared",
               ms, res[0], res[1], res[2],
               (res[0] == hMax && res[1] == hMin && res[2] == hCnt) ? "OK" : "WRONG");
    }

    cudaEventDestroy(start);
    cudaEventDestroy(stop);
    cudaFree(da); cudaFree(dres);
    free(a);
    return 0;
}
