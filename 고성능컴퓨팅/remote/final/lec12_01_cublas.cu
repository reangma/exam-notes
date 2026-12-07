// lec12_01_cublas: CUDA kernel vs cublasDgemm (column-major → B, A 순서) / module load gnu15 openblas cuda nvhpc
// ── 서버 (리눅스) 명령 ─────────────────────────────────────────────
//  모듈   : module purge; module load gnu15 openblas cuda nvhpc
//  간단히 : ~/hpc/run.sh final/lec12_01_cublas.cu
//  직접   : cd ~/hpc/final
//           nvcc -o lec12_01_cublas lec12_01_cublas.cu -lcublas -Xcompiler "-O3 -mfma -I$OPENBLAS_INC -L$OPENBLAS_LIB -lopenblas"
//           sbatch ~/hpc/job_gpu.sh ./lec12_01_cublas      ← 끝날 때까지 기다림
//           cat lec12_01_cublas.log      ← 출력 (에러는 cat job_stderr.*.log)
//           (sbatch 없는 GPU PC 면 그냥 ./lec12_01_cublas)
// ──────────────────────────────────────────────────────────────────

#include <cuda_runtime.h>
#include <cublas_v2.h>
#include <time.h>
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
#include <cblas.h>

#define BLOCK_SIZE 16

double elapsed_time(struct timespec start, struct timespec end)
{
    return ((end.tv_sec - start.tv_sec) + (end.tv_nsec - start.tv_nsec) * 1.0e-9);
}

__global__ void matMul(double *A, double *B, double *C, int m, int n, int k)
{
    int col = (blockIdx.x * blockDim.x) + threadIdx.x;
    int row = (blockIdx.y * blockDim.y) + threadIdx.y;
    int index = row * n + col;

    if ((row < m) && (col < n)) {
        C[index] = 0.0;
        for (int offset = 0; offset < k; offset++) {
            C[index] += A[row * k + offset] * B[offset * n + col];
        }
    }
}

int main(void)
{
    const int m = 1024;
    const int n = 1024;
    const int k = 1024;
    const int sizeA = m * k;
    const int sizeB = k * n;
    const int sizeC = m * n;
    int result;
    double *A, *B, *C, *hC;
    double *dA, *dB, *dC, *dCT;
    double alpha = 1.0f, beta = 0.0f;
    float time;
    struct timespec start, end;
    cudaEvent_t start_ss, stop_ss;

    // memory allocation / initialize / set data (lec12_01_cblas.c와 동일)
    A = (double *)malloc(sizeof(double) * sizeA);
    B = (double *)malloc(sizeof(double) * sizeB);
    C = (double *)malloc(sizeof(double) * sizeC);
    hC = (double *)malloc(sizeof(double) * sizeC);
    memset(A, 0, sizeof(double) * sizeA);
    memset(B, 0, sizeof(double) * sizeB);
    memset(C, 0, sizeof(double) * sizeC);
    memset(hC, 0, sizeof(double) * sizeC);
    for (int i = 0; i < sizeA; i++)
        A[i] = ((rand() % 10) + ((rand() % 100) / 100.0));
    for (int i = 0; i < sizeB; i++)
        B[i] = ((rand() % 10) + ((rand() % 100) / 100.0));

    //----------------------------------------------
    // 1. CPU (GNU for)
    //----------------------------------------------
    clock_gettime(CLOCK_MONOTONIC, &start);
    for (int row = 0; row < m; row++)
        for (int col = 0; col < n; col++)
            for (int offset = 0; offset < k; offset++)
                hC[row * n + col] += A[row * k + offset] * B[offset * n + col];
    clock_gettime(CLOCK_MONOTONIC, &end);
    printf("Computation on host (CPU for): %.6f ms\n\n", elapsed_time(start, end)*1000.0);

    //----------------------------------------------
    // 2. GPU
    //----------------------------------------------
    cudaMalloc(&dA, sizeof(double) * sizeA);
    cudaMalloc(&dB, sizeof(double) * sizeB);
    cudaMalloc(&dC, sizeof(double) * sizeC);
    cudaMalloc(&dCT, sizeof(double) * sizeC);
    cudaMemset(dA, 0, sizeof(double) * sizeA);
    cudaMemset(dB, 0, sizeof(double) * sizeB);
    cudaMemset(dC, 0, sizeof(double) * sizeC);
    cudaMemset(dCT, 0, sizeof(double) * sizeC);

    //----------------------------------------------
    // 2-1. CUDA kernel
    //----------------------------------------------
    cudaEventCreate(&start_ss);
    cudaEventCreate(&stop_ss);
    cudaEventRecord(start_ss);

    cudaMemcpy(dA, A, sizeof(double) * sizeA, cudaMemcpyHostToDevice);
    cudaMemcpy(dB, B, sizeof(double) * sizeB, cudaMemcpyHostToDevice);

    dim3 dimBlock(BLOCK_SIZE, BLOCK_SIZE, 1);
    dim3 dimGrid(ceil((float)n/(float)dimBlock.x), ceil((float)m/(float)dimBlock.y), 1);
    matMul <<<dimGrid, dimBlock>>> (dA, dB, dC, m, n, k);

    cudaMemcpy(C, dC, sizeof(double) * sizeC, cudaMemcpyDeviceToHost);

    cudaEventRecord(stop_ss);
    cudaDeviceSynchronize();
    cudaEventElapsedTime(&time, start_ss, stop_ss);
    printf("CUDA kernel: %f ms\n", time);
    cudaEventDestroy(start_ss);
    cudaEventDestroy(stop_ss);

    result = memcmp(C, hC, sizeof(double) * sizeC);
    if (result == 0)
        printf("The matrix multiplication on the device (CUDA kernel) is the same as the host (CPU)\n\n");
    else
        printf("The matrix multiplication on the device (CUDA kernel) is not the same as the host (CPU)\n\n");

    //----------------------------------------------
    // 2-2. CUDA cublas
    //----------------------------------------------
    cublasHandle_t handle;
    cublasCreate(&handle);

    cudaEventCreate(&start_ss);
    cudaEventCreate(&stop_ss);
    cudaEventRecord(start_ss);

    cudaMemcpy(dA, A, sizeof(double) * sizeA, cudaMemcpyHostToDevice);
    cudaMemcpy(dB, B, sizeof(double) * sizeB, cudaMemcpyHostToDevice);

    // C = alpha * A * B + beta * C  (column-major이므로 B, A 순서)
    cublasDgemm(handle, CUBLAS_OP_N, CUBLAS_OP_N, n, m, k, &alpha, dB, n, dA, k, &beta, dC, n);

    cudaMemcpy(C, dC, sizeof(double) * sizeC, cudaMemcpyDeviceToHost);

    cudaEventRecord(stop_ss);
    cudaDeviceSynchronize();
    cudaEventElapsedTime(&time, start_ss, stop_ss);
    printf("CUDA cuBLAS: %f ms\n", time);
    cudaEventDestroy(start_ss);
    cudaEventDestroy(stop_ss);

    result = memcmp(C, hC, sizeof(double) * sizeC);
    if (result == 0)
        printf("The matrix multiplication on the device (CUDA cublas) is the same as the host (CPU)\n\n");
    else
        printf("The matrix multiplication on the device (CUDA cublas) is not the same as the host (CPU)\n\n");

    // memory deallocation
    cublasDestroy(handle);
    cudaFree(dA);
    cudaFree(dB);
    cudaFree(dC);
    cudaFree(dCT);
    free(A);
    free(B);
    free(C);
    free(hC);
    return 0;
}
