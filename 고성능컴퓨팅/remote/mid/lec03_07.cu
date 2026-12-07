// lec03_07: lec03_06 + 구간별 시간 측정 (clock)
// NUM_DATA 를 1024 → 1048576 으로 바꿔 보면 GPU 결과가 틀려진다 (블록 1개당 스레드 최대 1024)
// ── 서버 (리눅스) 명령 ─────────────────────────────────────────────
//  간단히 : ~/hpc/run.sh mid/lec03_07.cu
//  직접   : cd ~/hpc/mid
//           nvcc -o lec03_07 lec03_07.cu
//           sbatch ~/hpc/job_gpu.sh ./lec03_07      ← 끝날 때까지 기다림
//           cat lec03_07.log      ← 출력 (에러는 cat job_stderr.*.log)
//           (sbatch 없는 GPU PC 면 그냥 ./lec03_07)
// ──────────────────────────────────────────────────────────────────

#include "cuda_runtime.h"
#include "device_launch_parameters.h"
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
#include <time.h>

#define NUM_DATA 1024

__global__ void vecAdd(int *_a, int *_b, int *_c)
{
    int tID = threadIdx.x;
    _c[tID] = _a[tID] + _b[tID];
}

int main(void)
{
    int *a, *b, *c, *hc;
    int *da, *db, *dc;
    int memsize = sizeof(int) * NUM_DATA;
    int result;
    clock_t start, end, start_total, end_total;

    // 호스트 메모리 할당
    a  = (int *)malloc(memsize);
    b  = (int *)malloc(memsize);
    c  = (int *)malloc(memsize);
    hc = (int *)malloc(memsize);

    // 호스트 메모리 초기화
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
    printf("Computation on host (CPU): %f ms\n",
           (double)(end - start) * 1000.0 / CLOCKS_PER_SEC);

    // 디바이스 메모리 할당
    cudaMalloc(&da, memsize);
    cudaMalloc(&db, memsize);
    cudaMalloc(&dc, memsize);

    // 디바이스 메모리 초기화
    cudaMemset(da, 0, memsize);
    cudaMemset(db, 0, memsize);
    cudaMemset(dc, 0, memsize);

    start_total = clock();

    // 메모리 복사 (host -> device)
    start = clock();
    cudaMemcpy(da, a, memsize, cudaMemcpyHostToDevice);
    cudaMemcpy(db, b, memsize, cudaMemcpyHostToDevice);
    end = clock();
    printf("Memory copy: host -> device: %f ms\n",
           (double)(end - start) * 1000.0 / CLOCKS_PER_SEC);

    // GPU 연산
    start = clock();
    vecAdd <<<1, NUM_DATA>>> (da, db, dc);
    cudaDeviceSynchronize();          // 없으면 커널 수행 시간이 정상 측정되지 않음
    end = clock();
    printf("Computation on device (GPU): %f ms\n",
           (double)(end - start) * 1000.0 / CLOCKS_PER_SEC);

    // 메모리 복사 (device -> host)
    start = clock();
    cudaMemcpy(c, dc, memsize, cudaMemcpyDeviceToHost);
    end = clock();
    printf("Memory copy: device -> host: %f ms\n",
           (double)(end - start) * 1000.0 / CLOCKS_PER_SEC);

    end_total = clock();
    printf("CUDA Total: %f ms\n",
           (double)(end_total - start_total) * 1000.0 / CLOCKS_PER_SEC);

    // 디바이스 메모리 해제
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
