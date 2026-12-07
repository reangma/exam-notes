// P19 [global/shared × x→col/x→row] lec07_01 · lec09_01 · lec10_01 · lec10_02 네 커널을 m≠n≠k 에서 한 번에
// 문제: A(m×k)·B(k×n), m = 1000, k = 700, n = 1500, BLOCK_SIZE 16.
//   (1) global, x → col  (lec07_01)      (2) global, x → row  (lec10_01_x_row)
//   (3) shared, x → col  (lec09_01)      (4) shared, x → row  (lec10_02_x_row)
//   그리드는 x 축이 덮는 것(col 이면 n, row 면 m)에 맞춰 다시 계산. 시간과 정답 여부 출력.
// 포인트: x → row 로 바꿀 때 커널에서 바뀌는 건 row/col (와 localRow/localCol) 두 줄씩, 그리드의 m·n 자리뿐.
// ── 서버 (리눅스) 명령 ─────────────────────────────────────────────
//  간단히 : ~/hpc/run.sh exam/p19_행렬곱_x행_x열_global_shared.cu
//  직접   : cd ~/hpc/exam
//           nvcc -o p19_행렬곱_x행_x열_global_shared p19_행렬곱_x행_x열_global_shared.cu
//           sbatch ~/hpc/job_gpu.sh ./p19_행렬곱_x행_x열_global_shared      ← 끝날 때까지 기다림
//           cat p19_행렬곱_x행_x열_global_shared.log      ← 출력 (에러는 cat job_stderr.*.log)
//           (sbatch 없는 GPU PC 면 그냥 ./p19_행렬곱_x행_x열_global_shared)
// ──────────────────────────────────────────────────────────────────
#include "cuda_runtime.h"
#include "device_launch_parameters.h"
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
#include <math.h>

#define BLOCK_SIZE 16

// (1) global, x → col
__global__ void matMulGlobalXCol(float *A, float *B, float *C, int m, int n, int k)
{
    int col = (blockIdx.x * blockDim.x) + threadIdx.x;
    int row = (blockIdx.y * blockDim.y) + threadIdx.y;
    if ((row < m) && (col < n)) {
        float val = 0;
        for (int offset = 0; offset < k; offset++)
            val += A[row * k + offset] * B[offset * n + col];
        C[row * n + col] = val;
    }
}

// (2) global, x → row : 위 커널에서 두 줄만 바뀜
__global__ void matMulGlobalXRow(float *A, float *B, float *C, int m, int n, int k)
{
    int row = (blockIdx.x * blockDim.x) + threadIdx.x;
    int col = (blockIdx.y * blockDim.y) + threadIdx.y;
    if ((row < m) && (col < n)) {
        float val = 0;
        for (int offset = 0; offset < k; offset++)
            val += A[row * k + offset] * B[offset * n + col];
        C[row * n + col] = val;
    }
}

// (3) shared, x → col (lec09_01)
__global__ void matMulSharedXCol(float *A, float *B, float *C, int m, int n, int k)
{
    int col = (blockIdx.x * blockDim.x) + threadIdx.x;
    int row = (blockIdx.y * blockDim.y) + threadIdx.y;
    int localCol = threadIdx.x;
    int localRow = threadIdx.y;
    float val = 0;

    __shared__ float subA[BLOCK_SIZE][BLOCK_SIZE];
    __shared__ float subB[BLOCK_SIZE][BLOCK_SIZE];

    for (int bID = 0; bID < ceil((float)k / (float)BLOCK_SIZE); bID++) {
        int stride = bID * BLOCK_SIZE;

        if ((row >= m) || (stride + localCol >= k))
            subA[localRow][localCol] = 0.0;
        else
            subA[localRow][localCol] = A[row * k + (stride + localCol)];

        if ((col >= n) || (stride + localRow >= k))
            subB[localRow][localCol] = 0.0;
        else
            subB[localRow][localCol] = B[(stride + localRow) * n + col];

        __syncthreads();
        for (int i = 0; i < BLOCK_SIZE; i++)
            val += subA[localRow][i] * subB[i][localCol];
        __syncthreads();
    }
    if ((row < m) && (col < n))
        C[row * n + col] = val;
}

// (4) shared, x → row (lec10_02) : 앞 네 줄만 바뀜
__global__ void matMulSharedXRow(float *A, float *B, float *C, int m, int n, int k)
{
    int row = (blockIdx.x * blockDim.x) + threadIdx.x;
    int col = (blockIdx.y * blockDim.y) + threadIdx.y;
    int localRow = threadIdx.x;
    int localCol = threadIdx.y;
    float val = 0;

    __shared__ float subA[BLOCK_SIZE][BLOCK_SIZE];
    __shared__ float subB[BLOCK_SIZE][BLOCK_SIZE];

    for (int bID = 0; bID < ceil((float)k / (float)BLOCK_SIZE); bID++) {
        int stride = bID * BLOCK_SIZE;

        if ((row >= m) || (stride + localCol >= k))
            subA[localRow][localCol] = 0.0;
        else
            subA[localRow][localCol] = A[row * k + (stride + localCol)];

        if ((col >= n) || (stride + localRow >= k))
            subB[localRow][localCol] = 0.0;
        else
            subB[localRow][localCol] = B[(stride + localRow) * n + col];

        __syncthreads();
        for (int i = 0; i < BLOCK_SIZE; i++)
            val += subA[localRow][i] * subB[i][localCol];
        __syncthreads();
    }
    if ((row < m) && (col < n))
        C[row * n + col] = val;
}

int main(void)
{
    int m = 1000, k = 700, n = 1500;
    int sizeA = m * k, sizeB = k * n, sizeC = m * n;
    float *A, *B, *C, *hC, *dA, *dB, *dC;
    float ms;
    cudaEvent_t start, stop;

    A  = (float *)malloc(sizeof(float) * sizeA);
    B  = (float *)malloc(sizeof(float) * sizeB);
    C  = (float *)malloc(sizeof(float) * sizeC);
    hC = (float *)malloc(sizeof(float) * sizeC);
    memset(hC, 0, sizeof(float) * sizeC);
    for (int i = 0; i < sizeA; i++) A[i] = rand() % 10;     // 정수 → GPU 결과가 정확히 같다
    for (int i = 0; i < sizeB; i++) B[i] = rand() % 10;
    for (int row = 0; row < m; row++)
        for (int col = 0; col < n; col++)
            for (int offset = 0; offset < k; offset++)
                hC[row * n + col] += A[row * k + offset] * B[offset * n + col];

    cudaMalloc(&dA, sizeof(float) * sizeA);
    cudaMalloc(&dB, sizeof(float) * sizeB);
    cudaMalloc(&dC, sizeof(float) * sizeC);
    cudaMemcpy(dA, A, sizeof(float) * sizeA, cudaMemcpyHostToDevice);
    cudaMemcpy(dB, B, sizeof(float) * sizeB, cudaMemcpyHostToDevice);
    cudaEventCreate(&start);
    cudaEventCreate(&stop);

    dim3 dimBlock(BLOCK_SIZE, BLOCK_SIZE, 1);
    dim3 gridXCol(ceil((float)n / BLOCK_SIZE), ceil((float)m / BLOCK_SIZE), 1);   // x 축 = n (열)
    dim3 gridXRow(ceil((float)m / BLOCK_SIZE), ceil((float)n / BLOCK_SIZE), 1);   // x 축 = m (행)
    const char *label[4] = {"(1) global, x -> col", "(2) global, x -> row",
                            "(3) shared, x -> col", "(4) shared, x -> row"};

    matMulGlobalXCol <<<gridXCol, dimBlock>>> (dA, dB, dC, m, n, k);   // 워밍업
    cudaDeviceSynchronize();

    for (int v = 0; v < 4; v++) {
        cudaMemset(dC, 0, sizeof(float) * sizeC);
        cudaEventRecord(start);
        if (v == 0) matMulGlobalXCol <<<gridXCol, dimBlock>>> (dA, dB, dC, m, n, k);
        if (v == 1) matMulGlobalXRow <<<gridXRow, dimBlock>>> (dA, dB, dC, m, n, k);
        if (v == 2) matMulSharedXCol <<<gridXCol, dimBlock>>> (dA, dB, dC, m, n, k);
        if (v == 3) matMulSharedXRow <<<gridXRow, dimBlock>>> (dA, dB, dC, m, n, k);
        cudaEventRecord(stop);
        cudaEventSynchronize(stop);
        cudaEventElapsedTime(&ms, start, stop);
        cudaMemcpy(C, dC, sizeof(float) * sizeC, cudaMemcpyDeviceToHost);
        printf("%-22s %9.3f ms  %s\n", label[v], ms,
               memcmp(C, hC, sizeof(float) * sizeC) == 0 ? "OK" : "WRONG");
    }

    cudaEventDestroy(start);
    cudaEventDestroy(stop);
    cudaFree(dA); cudaFree(dB); cudaFree(dC);
    free(A); free(B); free(C); free(hC);
    return 0;
}
