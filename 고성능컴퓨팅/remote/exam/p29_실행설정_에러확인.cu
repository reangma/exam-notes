// P29 [실행 설정 한계 + 에러 확인] 잘못된 <<<grid, block>>> 을 넣고 cudaGetLastError 로 잡기
// 문제: (0) 장치 정보에서 블록당 최대 스레드, 블록 각 축 최대, 그리드 각 축 최대, shared/블록, 워프 크기를 출력.
//       (1) 아래 실행 설정으로 같은 커널을 실행하고 각각 cudaGetLastError() 의 결과 문자열을 출력하라.
//           a) block 1024        b) block 2048          c) block (32, 32, 2)
//           d) block (1, 1, 128) e) grid (1, 70000, 1)  f) grid (70000, 1, 1)
//           g) shared 를 블록 최대보다 크게 요청 (동적 shared, 3 번째 인자)
//       (2) cudaMemGetInfo 로 남은/전체 메모리를 출력.
// 포인트: 블록 스레드 총합 ≤ 1024, block.z ≤ 64, grid.y/z ≤ 65535, grid.x ≤ 2^31-1.
//         잘못된 실행은 커널이 아예 안 돌고 에러만 남는다 → 결과가 틀렸는데 원인을 모를 때 제일 먼저 확인.
// ── 서버 (리눅스) 명령 ─────────────────────────────────────────────
//  간단히 : ~/hpc/run.sh exam/p29_실행설정_에러확인.cu
//  직접   : cd ~/hpc/exam
//           nvcc -o p29_실행설정_에러확인 p29_실행설정_에러확인.cu
//           sbatch ~/hpc/job_gpu.sh ./p29_실행설정_에러확인      ← 끝날 때까지 기다림
//           cat p29_실행설정_에러확인.log      ← 출력 (에러는 cat job_stderr.*.log)
//           (sbatch 없는 GPU PC 면 그냥 ./p29_실행설정_에러확인)
// ──────────────────────────────────────────────────────────────────
#include "cuda_runtime.h"
#include "device_launch_parameters.h"
#include <stdio.h>
#include <stdlib.h>

__global__ void countThreads(int *cnt)   // 동적 shared 크기는 <<<grid, block, bytes>>> 의 3 번째 (g 에서만 씀)
{
    atomicAdd(cnt, 1);
}

int *dcnt;

void tryLaunch(const char *name, dim3 grid, dim3 block, size_t shared)
{
    int cnt = 0;
    cudaMemset(dcnt, 0, sizeof(int));
    countThreads <<<grid, block, shared>>> (dcnt);
    cudaError_t launchErr = cudaGetLastError();        // 실행 설정 에러는 여기서 바로 잡힌다
    cudaError_t syncErr = cudaDeviceSynchronize();     // 커널 실행 중 에러는 여기서
    cudaMemcpy(&cnt, dcnt, sizeof(int), cudaMemcpyDeviceToHost);
    printf("%-34s grid (%5u,%5u,%u) block (%4u,%3u,%3u) -> %-32s | threads counted %d\n",
           name, grid.x, grid.y, grid.z, block.x, block.y, block.z,
           launchErr != cudaSuccess ? cudaGetErrorString(launchErr) : cudaGetErrorString(syncErr), cnt);
}

int main(void)
{
    cudaDeviceProp prop;
    size_t freeB, totalB;

    cudaGetDeviceProperties(&prop, 0);
    printf("[device 0] %s, compute capability %d.%d, SM %d\n", prop.name, prop.major, prop.minor, prop.multiProcessorCount);
    printf("  maxThreadsPerBlock     : %d\n", prop.maxThreadsPerBlock);
    printf("  maxThreadsDim (block)  : (%d, %d, %d)\n", prop.maxThreadsDim[0], prop.maxThreadsDim[1], prop.maxThreadsDim[2]);
    printf("  maxGridSize            : (%d, %d, %d)\n", prop.maxGridSize[0], prop.maxGridSize[1], prop.maxGridSize[2]);
    printf("  sharedMemPerBlock      : %zu B\n", prop.sharedMemPerBlock);
    printf("  warpSize               : %d\n", prop.warpSize);
    printf("  maxThreadsPerSM        : %d\n\n", prop.maxThreadsPerMultiProcessor);

    cudaMalloc(&dcnt, sizeof(int));

    tryLaunch("a) block 1024 (OK)",           dim3(2, 1, 1),     dim3(1024, 1, 1), 0);
    tryLaunch("b) block 2048",                dim3(2, 1, 1),     dim3(2048, 1, 1), 0);
    tryLaunch("c) block 32x32x2 = 2048",      dim3(2, 1, 1),     dim3(32, 32, 2),  0);
    tryLaunch("d) block.z = 128 (> 64)",      dim3(2, 1, 1),     dim3(1, 1, 128),  0);
    tryLaunch("e) grid.y = 70000 (> 65535)",  dim3(1, 70000, 1), dim3(32, 1, 1),   0);
    tryLaunch("f) grid.x = 70000 (OK)",       dim3(70000, 1, 1), dim3(32, 1, 1),   0);
    tryLaunch("g) shared too big",            dim3(2, 1, 1),     dim3(32, 1, 1),   prop.sharedMemPerBlock + 4096);

    cudaMemGetInfo(&freeB, &totalB);
    printf("\nmemory : free %.1f MB / total %.1f MB\n", freeB / 1048576.0, totalB / 1048576.0);

    cudaFree(dcnt);
    return 0;
}
