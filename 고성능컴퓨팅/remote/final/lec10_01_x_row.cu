// lec10_01_x_row: global memory, 최적화 미적용 (x → row)
// 커널·그리드는 슬라이드 그대로, 나머지 main() 은 lec07_01.cu 와 동일
// 비교 대상: lec07_01_fmul.cu(global, 최적화 적용) / lec09_01.cu(shared, 최적화 적용)
// ── 서버 (리눅스) 명령 ─────────────────────────────────────────────
//  간단히 : ~/hpc/run.sh final/lec10_01_x_row.cu
//  직접   : cd ~/hpc/final
//           nvcc -o lec10_01_x_row lec10_01_x_row.cu
//           sbatch ~/hpc/job_gpu.sh ./lec10_01_x_row      ← 끝날 때까지 기다림
//           cat lec10_01_x_row.log      ← 출력 (에러는 cat job_stderr.*.log)
//           (sbatch 없는 GPU PC 면 그냥 ./lec10_01_x_row)
//  옵션   : nvcc -o lec10_01_x_row lec10_01_x_row.cu -Xcompiler "-O3 -mfma"   ← CPU 도 FMA → 결과 같아짐
//           nvcc -o lec10_01_x_row lec10_01_x_row.cu --fmad=false              ← GPU FMA 끄기 → 결과 같아짐
// ──────────────────────────────────────────────────────────────────

#include "cuda_runtime.h"
#include "device_launch_parameters.h"
#include <time.h>
#include <stdio.h>
#include <stdlib.h>
#include <string.h>

#define BLOCK_SIZE 16

__global__ void matMul(float *A, float *B, float *C, int m, int n, int k)
{
    // thread indexing  (x → row, y → col 로 뒤바꿈)
    int row = (blockIdx.x * blockDim.x) + threadIdx.x;
    int col = (blockIdx.y * blockDim.y) + threadIdx.y;
    int index = row * n + col;

    if ((row < m) && (col < n)) {
        C[index] = 0.0;
        for (int offset = 0; offset < k; offset++)
            //C[index] += A[row * k + offset] * B[offset * n + col];
            C[index] += __fmul_rn(A[row * k + offset], B[offset * n + col]);
    }
}

int main(void)
{
    int m = 1024;
    int n = 1024;
    int k = 1024;
    int sizeA = m * k;
    int sizeB = k * n;
    int sizeC = m * n;
    int result;
    float *A, *B, *C, *hC;
    float *dA, *dB, *dC;
    clock_t start, end, start_total, end_total;

    // memory allocation on host
    A  = (float *)malloc(sizeof(float) * sizeA);
    B  = (float *)malloc(sizeof(float) * sizeB);
    C  = (float *)malloc(sizeof(float) * sizeC);    // GPU 결과
    hC = (float *)malloc(sizeof(float) * sizeC);    // CPU 결과

    // initialize
    memset(A, 0, sizeof(float) * sizeA);
    memset(B, 0, sizeof(float) * sizeB);
    memset(C, 0, sizeof(float) * sizeC);
    memset(hC, 0, sizeof(float) * sizeC);

    // set data (0.00 ~ 9.99 사이의 실수)
    for (int i = 0; i < sizeA; i++)
        A[i] = ((rand() % 10) + ((rand() % 100) / 100.0));
    for (int i = 0; i < sizeB; i++)
        B[i] = ((rand() % 10) + ((rand() % 100) / 100.0));

    // matrix multiplication on host (CPU)
    start = clock();
    for (int row = 0; row < m; row++)
        for (int col = 0; col < n; col++)
            for (int offset = 0; offset < k; offset++)
                hC[row * n + col] += A[row * k + offset] * B[offset * n + col];
    end = clock();
    printf("Computation on host (CPU): %f ms\n", (double)(end - start) * 1000.0 / CLOCKS_PER_SEC);

    // memory allocation on device
    cudaMalloc(&dA, sizeof(float) * sizeA);
    cudaMalloc(&dB, sizeof(float) * sizeB);
    cudaMalloc(&dC, sizeof(float) * sizeC);

    // initialize
    cudaMemset(dA, 0, sizeof(float) * sizeA);
    cudaMemset(dB, 0, sizeof(float) * sizeB);
    cudaMemset(dC, 0, sizeof(float) * sizeC);

    start_total = clock();

    // memory copy (host -> device)
    start = clock();
    cudaMemcpy(dA, A, sizeof(float) * sizeA, cudaMemcpyHostToDevice);
    cudaMemcpy(dB, B, sizeof(float) * sizeB, cudaMemcpyHostToDevice);
    end = clock();
    printf("Memory copy: host -> device: %f ms\n", (double)(end - start) * 1000.0 / CLOCKS_PER_SEC);

    // kernel call (matrix multiplication on device (GPU))
    start = clock();
    dim3 dimBlock(BLOCK_SIZE, BLOCK_SIZE, 1);
    dim3 dimGrid(ceil((float)m / (float)dimBlock.x), ceil((float)n / (float)dimBlock.y), 1);    // x → row 이므로 m, n 순서
    matMul <<<dimGrid, dimBlock>>> (dA, dB, dC, m, n, k);    // 행렬C 기준의 스레드 레이아웃
    cudaDeviceSynchronize();
    end = clock();
    printf("Computation on device (GPU): %f ms\n", (double)(end - start) * 1000.0 / CLOCKS_PER_SEC);

    // memory copy (device -> host)
    start = clock();
    cudaMemcpy(C, dC, sizeof(float) * sizeC, cudaMemcpyDeviceToHost);
    end = clock();
    printf("Memory copy: device -> host: %f ms\n", (double)(end - start) * 1000.0 / CLOCKS_PER_SEC);

    end_total = clock();
    printf("CUDA Total: %f ms\n", (double)(end_total - start_total) * 1000.0 / CLOCKS_PER_SEC);

    // memory deallocation on device
    cudaFree(dA);
    cudaFree(dB);
    cudaFree(dC);

    // check results
    result = memcmp(C, hC, sizeof(float) * sizeC);
    if (result == 0)
        printf("The matrix multiplication on the device (GPU) is the same as the the host (CPU)\n");
    else
        printf("The matrix multiplication on the device (GPU) is not the same as the the host (CPU)\n");

    // memory deallocation on host
    free(A);
    free(B);
    free(C);
    free(hC);
    return 0;
}
