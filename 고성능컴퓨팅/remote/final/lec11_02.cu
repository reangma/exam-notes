// lec11_02: 원자함수로 스레드 수 세기 (noSync / global atomicAdd / shared atomicAdd)
// ── 서버 (리눅스) 명령 ─────────────────────────────────────────────
//  간단히 : ~/hpc/run.sh final/lec11_02.cu
//  직접   : cd ~/hpc/final
//           nvcc -o lec11_02 lec11_02.cu
//           sbatch ~/hpc/job_gpu.sh ./lec11_02      ← 끝날 때까지 기다림
//           cat lec11_02.log      ← 출력 (에러는 cat job_stderr.*.log)
//           (sbatch 없는 GPU PC 면 그냥 ./lec11_02)
// ──────────────────────────────────────────────────────────────────

#include "cuda_runtime.h"
#include "device_launch_parameters.h"
#include <time.h>
#include <stdio.h>
#include <stdlib.h>
#include <string.h>

#define BLOCK_SIZE 16

// 1. 원자함수를 사용하지 않는 경우
__global__ void threadCounting_noSync(int *a)
{
    (*a)++;   // 모든 스레드가 동시에 접근 → 실행할 때마다 결과가 다름
}

// 2. global memory와 원자함수를 사용하는 경우
__global__ void threadCounting_atomicGlobal(int *a)
{
    atomicAdd(a, 1);   // 그리드 내 모든 스레드가 한 번에 한 스레드씩 접근
}

// 3. shared memory와 원자함수를 사용하는 경우
__global__ void threadCounting_atomicShared(int *a)
{
    __shared__ int sa;

    if ((threadIdx.x == 0) && (threadIdx.y == 0))
        sa = 0;            // 각 블록의 첫 번째 스레드가 sa를 0으로 초기화
    __syncthreads();

    atomicAdd(&sa, 1);     // 블록 내 스레드들이 shared memory의 sa에 원자 연산
    __syncthreads();

    if ((threadIdx.x == 0) && (threadIdx.y == 0))
        atomicAdd(a, sa);  // 각 블록의 첫 번째 스레드만 global memory의 a에 원자 연산
}

int main(void)
{
    int m = 1024;
    int n = 1024;
    int *a;
    int *da;
    clock_t start, end;

    a = (int *)malloc(sizeof(int));
    memset(a, 0, sizeof(int));
    cudaMalloc(&da, sizeof(int));
    cudaMemset(da, 0, sizeof(int));

    dim3 dimBlock(BLOCK_SIZE, BLOCK_SIZE, 1);
    dim3 dimGrid(ceil((float)m/(float)BLOCK_SIZE), ceil((float)n/(float)BLOCK_SIZE), 1);

    // 1. 원자함수 미사용
    start = clock();
    cudaMemset(da, 0, sizeof(int));
    threadCounting_noSync <<<dimGrid, dimBlock>>> (da);
    cudaDeviceSynchronize();
    end = clock();
    cudaMemcpy(a, da, sizeof(int), cudaMemcpyDeviceToHost);
    printf("No synchronization | result: %d | time: %f ms\n", *a, (double)(end - start) * 1000.0 / CLOCKS_PER_SEC);

    // 2. global memory + 원자함수
    start = clock();
    cudaMemset(da, 0, sizeof(int));
    threadCounting_atomicGlobal <<<dimGrid, dimBlock>>> (da);
    cudaDeviceSynchronize();
    end = clock();
    cudaMemcpy(a, da, sizeof(int), cudaMemcpyDeviceToHost);
    printf("Global memory based synchronization | result: %d | time: %f ms\n", *a, (double)(end - start) * 1000.0 / CLOCKS_PER_SEC);

    // 3. shared memory + 원자함수
    start = clock();
    cudaMemset(da, 0, sizeof(int));
    threadCounting_atomicShared <<<dimGrid, dimBlock>>> (da);
    cudaDeviceSynchronize();
    end = clock();
    cudaMemcpy(a, da, sizeof(int), cudaMemcpyDeviceToHost);
    printf("Shared memory based synchronization | result: %d | time: %f ms\n", *a, (double)(end - start) * 1000.0 / CLOCKS_PER_SEC);

    cudaFree(da);
    free(a);
    return 0;
}
