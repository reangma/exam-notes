// lec05_05: 2차원 배열 / 2D 그리드 + 2D 블록 (row, col 둘 다 스레드 번호로)
// 커널·호출부는 슬라이드 그대로, main() 은 lec03_07 형식(시간 측정 + 결과 비교)으로 채움
// ── 서버 (리눅스) 명령 ─────────────────────────────────────────────
//  간단히 : ~/hpc/run.sh mid/lec05_05.cu
//  직접   : cd ~/hpc/mid
//           nvcc -o lec05_05 lec05_05.cu
//           sbatch ~/hpc/job_gpu.sh ./lec05_05      ← 끝날 때까지 기다림
//           cat lec05_05.log      ← 출력 (에러는 cat job_stderr.*.log)
//           (sbatch 없는 GPU PC 면 그냥 ./lec05_05)
// ──────────────────────────────────────────────────────────────────

#include "cuda_runtime.h"
#include "device_launch_parameters.h"
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
#include <time.h>
#include <math.h>

#define ROW_SIZE (8192)
#define COL_SIZE (8192)
#define MAT_SIZE (ROW_SIZE * COL_SIZE)

__global__ void vecAdd(float *da, float *db, float *dc)
{
    unsigned int col = (blockIdx.x * blockDim.x) + threadIdx.x;
    unsigned int row = (blockIdx.y * blockDim.y) + threadIdx.y;
    unsigned int index = row * COL_SIZE + col;

    if ((row < ROW_SIZE) && (col < COL_SIZE))
        dc[index] = da[index] + db[index];
}

int main(void)
{
    float *a, *b, *c, *hc;
    float *da, *db, *dc;
    size_t memsize = sizeof(float) * MAT_SIZE;
    int result;
    clock_t start, end, start_total, end_total;

    // 호스트 메모리 할당 / 초기화
    a  = (float *)malloc(memsize);
    b  = (float *)malloc(memsize);
    c  = (float *)malloc(memsize);
    hc = (float *)malloc(memsize);
    memset(a, 0, memsize);
    memset(b, 0, memsize);
    memset(c, 0, memsize);
    memset(hc, 0, memsize);

    for (int i = 0; i < MAT_SIZE; i++) {
        a[i] = rand() % 10;
        b[i] = rand() % 10;
    }

    // CPU 연산 (비교용)
    start = clock();
    for (int row = 0; row < ROW_SIZE; row++) {
        for (int col = 0; col < COL_SIZE; col++) {
            hc[row * COL_SIZE + col] = a[row * COL_SIZE + col]
                                     + b[row * COL_SIZE + col];
        }
    }
    end = clock();
    printf("Computation on host (CPU): %f ms\n", (double)(end - start) * 1000.0 / CLOCKS_PER_SEC);

    // 디바이스 메모리 할당 / 초기화
    cudaMalloc(&da, memsize);
    cudaMalloc(&db, memsize);
    cudaMalloc(&dc, memsize);
    cudaMemset(da, 0, memsize);
    cudaMemset(db, 0, memsize);
    cudaMemset(dc, 0, memsize);

    start_total = clock();

    // 메모리 복사 (host -> device)
    start = clock();
    cudaMemcpy(da, a, memsize, cudaMemcpyHostToDevice);
    cudaMemcpy(db, b, memsize, cudaMemcpyHostToDevice);
    end = clock();
    printf("Memory copy: host -> device: %f ms\n", (double)(end - start) * 1000.0 / CLOCKS_PER_SEC);

    // GPU 연산
    start = clock();
    dim3 dimBlock(32, 32, 1);
    dim3 dimGrid(ceil((float)COL_SIZE / (float)dimBlock.x),
                 ceil((float)ROW_SIZE / (float)dimBlock.y), 1);
    vecAdd <<<dimGrid, dimBlock>>> (da, db, dc);
    cudaDeviceSynchronize();
    end = clock();
    printf("Computation on device (GPU): %f ms\n", (double)(end - start) * 1000.0 / CLOCKS_PER_SEC);

    // 메모리 복사 (device -> host)
    start = clock();
    cudaMemcpy(c, dc, memsize, cudaMemcpyDeviceToHost);
    end = clock();
    printf("Memory copy: device -> host: %f ms\n", (double)(end - start) * 1000.0 / CLOCKS_PER_SEC);

    end_total = clock();
    printf("CUDA Total: %f ms\n", (double)(end_total - start_total) * 1000.0 / CLOCKS_PER_SEC);

    cudaFree(da);
    cudaFree(db);
    cudaFree(dc);

    // 결과 비교
    result = memcmp(c, hc, memsize);
    if (result == 0)
        printf("The vector sum on the device (GPU) is the same as the host (CPU)\n");
    else
        printf("The vector sum on the device (GPU) is not the same as the host (CPU)\n");

    free(a); free(b); free(c); free(hc);
    return 0;
}
