// P25 [lec11_02 를 3D 로] 3D 그리드 + 3D 블록에서 스레드 수 세기 (noSync / global atomic / shared atomic)
// 문제: 그리드 (8, 4, 2), 블록 (8, 8, 4) 로 실행한다.
//   (1) 원자함수 없이 (*a)++                    → 결과가 매번 다르고 정답보다 작다
//   (2) global 변수에 atomicAdd(a, 1)
//   (3) 블록마다 shared 변수에 모은 뒤 블록 대표만 global 에 atomicAdd
//       대표/초기화 스레드 = threadIdx.x == 0 && threadIdx.y == 0 && threadIdx.z == 0
//   (4) 전역 번호 gid < N (N = 10000) 인 스레드만 세기 (shared 방식)
//   각각 결과와 정답 (전체 스레드 수 = 64 블록 × 256 = 16384, (4) 는 10000) 을 출력하라.
// 포인트: 2D 의 (x==0 && y==0) 조건이 3D 에서는 z 까지 3 개. 전역 번호는 p03 과 같은 공식.
// ── 서버 (리눅스) 명령 ─────────────────────────────────────────────
//  간단히 : ~/hpc/run.sh exam/p25_스레드세기_3D_atomic.cu
//  직접   : cd ~/hpc/exam
//           nvcc -o p25_스레드세기_3D_atomic p25_스레드세기_3D_atomic.cu
//           sbatch ~/hpc/job_gpu.sh ./p25_스레드세기_3D_atomic      ← 끝날 때까지 기다림
//           cat p25_스레드세기_3D_atomic.log      ← 출력 (에러는 cat job_stderr.*.log)
//           (sbatch 없는 GPU PC 면 그냥 ./p25_스레드세기_3D_atomic)
// ──────────────────────────────────────────────────────────────────
#include "cuda_runtime.h"
#include "device_launch_parameters.h"
#include <stdio.h>
#include <stdlib.h>

#define N 10000

// 1. 원자함수를 사용하지 않는 경우
__global__ void threadCounting_noSync(int *a)
{
    (*a)++;
}

// 2. global memory 와 원자함수
__global__ void threadCounting_atomicGlobal(int *a)
{
    atomicAdd(a, 1);
}

// 3. shared memory 와 원자함수
__global__ void threadCounting_atomicShared(int *a)
{
    __shared__ int sa;

    if ((threadIdx.x == 0) && (threadIdx.y == 0) && (threadIdx.z == 0))
        sa = 0;
    __syncthreads();

    atomicAdd(&sa, 1);
    __syncthreads();

    if ((threadIdx.x == 0) && (threadIdx.y == 0) && (threadIdx.z == 0))
        atomicAdd(a, sa);
}

// 4. 전역 번호 < N 인 스레드만 (shared)
__global__ void threadCounting_inRange(int *a)
{
    __shared__ int sa;
    int bID = blockIdx.z * (gridDim.y * gridDim.x) + blockIdx.y * gridDim.x + blockIdx.x;
    int tID = threadIdx.z * (blockDim.y * blockDim.x) + threadIdx.y * blockDim.x + threadIdx.x;
    int gID = bID * (blockDim.x * blockDim.y * blockDim.z) + tID;

    if (tID == 0)                      // tID == 0 은 x == y == z == 0 과 같다
        sa = 0;
    __syncthreads();

    if (gID < N)
        atomicAdd(&sa, 1);
    __syncthreads();

    if (tID == 0)
        atomicAdd(a, sa);
}

int main(void)
{
    int a, *da;
    float ms;
    cudaEvent_t start, stop;

    dim3 dimGrid(8, 4, 2);
    dim3 dimBlock(8, 8, 4);
    int total = dimGrid.x * dimGrid.y * dimGrid.z * dimBlock.x * dimBlock.y * dimBlock.z;
    const char *label[4] = {"(1) no sync        ", "(2) atomic global  ",
                            "(3) atomic shared  ", "(4) shared, gid < N"};

    cudaMalloc(&da, sizeof(int));
    cudaEventCreate(&start);
    cudaEventCreate(&stop);
    printf("grid (%d, %d, %d), block (%d, %d, %d) -> total %d threads\n",
           dimGrid.x, dimGrid.y, dimGrid.z, dimBlock.x, dimBlock.y, dimBlock.z, total);

    threadCounting_atomicGlobal <<<dimGrid, dimBlock>>> (da);     // 워밍업
    cudaDeviceSynchronize();

    for (int v = 0; v < 4; v++) {
        cudaMemset(da, 0, sizeof(int));
        cudaEventRecord(start);
        if (v == 0) threadCounting_noSync       <<<dimGrid, dimBlock>>> (da);
        if (v == 1) threadCounting_atomicGlobal <<<dimGrid, dimBlock>>> (da);
        if (v == 2) threadCounting_atomicShared <<<dimGrid, dimBlock>>> (da);
        if (v == 3) threadCounting_inRange      <<<dimGrid, dimBlock>>> (da);
        cudaEventRecord(stop);
        cudaEventSynchronize(stop);
        cudaEventElapsedTime(&ms, start, stop);
        cudaMemcpy(&a, da, sizeof(int), cudaMemcpyDeviceToHost);
        int answer = (v == 3) ? N : total;
        printf("%s | result %6d (answer %6d) | %8.4f ms  %s\n", label[v], a, answer, ms,
               a == answer ? "OK" : (v == 0 ? "(race: expected)" : "WRONG"));
    }

    cudaEventDestroy(start);
    cudaEventDestroy(stop);
    cudaFree(da);
    return 0;
}
