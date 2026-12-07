// P03 [3D 전역 번호] 1차원 배열을 3D 그리드 + 3D 블록으로 처리 (lec05_01.cuh 의 GRID_3D_TID)
// 문제: N = 2^24 개의 int 벡터합을 블록 (8, 8, 4), 그리드 (64, 32, gz) 로 처리하라.
//       gz 는 전체 스레드 수가 N 이상이 되도록 계산한다.
//       커널에서 3D 블록 안의 번호 → 3D 그리드 안의 블록 번호 → 전역 번호 순으로 구하라.
// ── 서버 (리눅스) 명령 ─────────────────────────────────────────────
//  간단히 : ~/hpc/run.sh exam/p03_3D그리드_전역스레드번호.cu
//  직접   : cd ~/hpc/exam
//           nvcc -o p03_3D그리드_전역스레드번호 p03_3D그리드_전역스레드번호.cu
//           sbatch ~/hpc/job_gpu.sh ./p03_3D그리드_전역스레드번호      ← 끝날 때까지 기다림
//           cat p03_3D그리드_전역스레드번호.log      ← 출력 (에러는 cat job_stderr.*.log)
//           (sbatch 없는 GPU PC 면 그냥 ./p03_3D그리드_전역스레드번호)
// ──────────────────────────────────────────────────────────────────
#include "cuda_runtime.h"
#include "device_launch_parameters.h"
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
#include <math.h>

#define NUM_DATA (1 << 24)

__global__ void vecAdd(int *a, int *b, int *c)
{
    // 블록 안의 번호 (BLOCK_3D_TID)
    int tidInBlock = threadIdx.z * (blockDim.y * blockDim.x)
                   + threadIdx.y * blockDim.x
                   + threadIdx.x;
    // 그리드 안의 블록 번호
    int blockId = blockIdx.z * (gridDim.y * gridDim.x)
                + blockIdx.y * gridDim.x
                + blockIdx.x;
    // 전역 번호 (GRID_3D_TID)
    int gid = blockId * (blockDim.x * blockDim.y * blockDim.z) + tidInBlock;

    if (gid < NUM_DATA)
        c[gid] = a[gid] + b[gid];
}

int main(void)
{
    size_t memsize = sizeof(int) * NUM_DATA;
    int *a, *b, *c, *hc, *da, *db, *dc;

    a  = (int *)malloc(memsize);
    b  = (int *)malloc(memsize);
    c  = (int *)malloc(memsize);
    hc = (int *)malloc(memsize);
    for (int i = 0; i < NUM_DATA; i++) {
        a[i] = rand() % 10;
        b[i] = rand() % 10;
        hc[i] = a[i] + b[i];
    }

    cudaMalloc(&da, memsize);
    cudaMalloc(&db, memsize);
    cudaMalloc(&dc, memsize);
    cudaMemcpy(da, a, memsize, cudaMemcpyHostToDevice);
    cudaMemcpy(db, b, memsize, cudaMemcpyHostToDevice);
    cudaMemset(dc, 0, memsize);

    dim3 dimBlock(8, 8, 4);                                       // 256 threads
    int threadsPerBlock = dimBlock.x * dimBlock.y * dimBlock.z;
    int gx = 64, gy = 32;
    int gz = ceil((float)NUM_DATA / (float)(threadsPerBlock * gx * gy));
    dim3 dimGrid(gx, gy, gz);
    printf("grid (%d, %d, %d)  block (%d, %d, %d)  total threads %ld (N = %d)\n",
           dimGrid.x, dimGrid.y, dimGrid.z, dimBlock.x, dimBlock.y, dimBlock.z,
           (long)gx * gy * gz * threadsPerBlock, NUM_DATA);

    vecAdd <<<dimGrid, dimBlock>>> (da, db, dc);
    cudaDeviceSynchronize();

    cudaMemcpy(c, dc, memsize, cudaMemcpyDeviceToHost);
    printf("%s\n", memcmp(c, hc, memsize) == 0 ? "OK: same as CPU" : "WRONG");

    cudaFree(da); cudaFree(db); cudaFree(dc);
    free(a); free(b); free(c); free(hc);
    return 0;
}
