// lec05_02: 1차원 배열 / 1D 그리드 + 1D 블록 (블록 여러 개 → 1024개 넘는 데이터도 처리)
// 커널·호출부는 슬라이드 그대로, main() 은 lec03_07 형식(시간 측정 + 결과 비교)으로 채움
// ── 서버 (리눅스) 명령 ─────────────────────────────────────────────
//  간단히 : ~/hpc/run.sh mid/lec05_02.cu
//  직접   : cd ~/hpc/mid
//           nvcc -o lec05_02 lec05_02.cu
//           sbatch ~/hpc/job_gpu.sh ./lec05_02      ← 끝날 때까지 기다림
//           cat lec05_02.log      ← 출력 (에러는 cat job_stderr.*.log)
//           (sbatch 없는 GPU PC 면 그냥 ./lec05_02)
// ──────────────────────────────────────────────────────────────────

#include "cuda_runtime.h"
#include "device_launch_parameters.h"
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
#include <time.h>
#include <math.h>

#define NUM_DATA 134217728              // 1024 * 1024 * 128

__global__ void vecAdd(int *da, int *db, int *dc)
{
    int index = (blockIdx.x * blockDim.x) + threadIdx.x;

    if (index < NUM_DATA)               // 범위 검사 필수 (올림으로 남는 스레드)
        dc[index] = da[index] + db[index];
}

int main(void)
{
    int *a, *b, *c, *hc;
    int *da, *db, *dc;
    size_t memsize = sizeof(int) * NUM_DATA;
    int result;
    clock_t start, end, start_total, end_total;

    a  = (int *)malloc(memsize);
    b  = (int *)malloc(memsize);
    c  = (int *)malloc(memsize);
    hc = (int *)malloc(memsize);
    memset(a, 0, memsize);
    memset(b, 0, memsize);
    memset(c, 0, memsize);
    memset(hc, 0, memsize);

    for (int i = 0; i < NUM_DATA; i++) {
        a[i] = rand() % 10;
        b[i] = rand() % 10;
    }

    // CPU 연산 (비교용)
    start = clock();
    for (int i = 0; i < NUM_DATA; i++)
        hc[i] = a[i] + b[i];
    end = clock();
    printf("Computation on host (CPU): %f ms\n", (double)(end - start) * 1000.0 / CLOCKS_PER_SEC);

    cudaMalloc(&da, memsize);
    cudaMalloc(&db, memsize);
    cudaMalloc(&dc, memsize);
    cudaMemset(da, 0, memsize);
    cudaMemset(db, 0, memsize);
    cudaMemset(dc, 0, memsize);

    start_total = clock();

    start = clock();
    cudaMemcpy(da, a, memsize, cudaMemcpyHostToDevice);
    cudaMemcpy(db, b, memsize, cudaMemcpyHostToDevice);
    end = clock();
    printf("Memory copy: host -> device: %f ms\n", (double)(end - start) * 1000.0 / CLOCKS_PER_SEC);

    // GPU 연산: 블록당 256 스레드, 블록 수는 올림
    start = clock();
    dim3 dimGrid(ceil((float)NUM_DATA / (float)256), 1, 1);
    dim3 dimBlock(256, 1, 1);
    vecAdd <<<dimGrid, dimBlock>>> (da, db, dc);
    cudaDeviceSynchronize();
    end = clock();
    printf("Computation on device (GPU): %f ms\n", (double)(end - start) * 1000.0 / CLOCKS_PER_SEC);

    start = clock();
    cudaMemcpy(c, dc, memsize, cudaMemcpyDeviceToHost);
    end = clock();
    printf("Memory copy: device -> host: %f ms\n", (double)(end - start) * 1000.0 / CLOCKS_PER_SEC);

    end_total = clock();
    printf("CUDA Total: %f ms\n", (double)(end_total - start_total) * 1000.0 / CLOCKS_PER_SEC);

    cudaFree(da);
    cudaFree(db);
    cudaFree(dc);

    result = memcmp(c, hc, memsize);
    if (result == 0)
        printf("The vector sum on the device (GPU) is the same as the host (CPU)\n");
    else
        printf("The vector sum on the device (GPU) is not the same as the host (CPU)\n");

    free(a); free(b); free(c); free(hc);
    return 0;
}
