// =====================================================================
//  t_matmul.cu ─ 행렬곱 답안용 뼈대 (lec07_01 + lec09_01 + 이벤트 측정 + 오차 비교)
//
//  복사해서 고치기:  cp ~/hpc/templates/t_matmul.cu ~/answer/q1.cu
//
//  - 커널 두 개: matMulGlobal (lec07_01), matMulShared (lec09_01 타일링)
//  - 시간: CPU 는 clock(), GPU 는 cudaEvent (H→D 복사 + 커널 + D→H 복사)
//  - 결과: memcmp(완전히 같은지) + 최대 오차(FMA 때문에 조금 다를 수 있음)
// =====================================================================
// ── 서버 (리눅스) 명령 ─────────────────────────────────────────────
//  간단히 : ~/hpc/run.sh ~/answer/q1.cu
//  직접   : cd ~/answer   (복사본에서: cp ~/hpc/templates/t_matmul.cu ~/answer/q1.cu)
//           nvcc -o q1 q1.cu
//           sbatch ~/hpc/job_gpu.sh ./q1      ← 끝날 때까지 기다림
//           cat q1.log      ← 출력 (에러는 cat job_stderr.*.log)
//           (sbatch 없는 GPU PC 면 그냥 ./q1)
// ──────────────────────────────────────────────────────────────────
#include "cuda_runtime.h"
#include "device_launch_parameters.h"
#include <time.h>
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
#include <math.h>

#define BLOCK_SIZE 16

// 1) global memory (lec07_01) ─ threadIdx.x → col 이라 coalescing 됨
__global__ void matMulGlobal(float *A, float *B, float *C, int m, int n, int k)
{
    int col = (blockIdx.x * blockDim.x) + threadIdx.x;
    int row = (blockIdx.y * blockDim.y) + threadIdx.y;
    int index = row * n + col;

    if ((row < m) && (col < n)) {
        C[index] = 0.0;
        for (int offset = 0; offset < k; offset++)
            C[index] += A[row * k + offset] * B[offset * n + col];
            //C[index] += __fmul_rn(A[row * k + offset], B[offset * n + col]);   // FMA 끄기
    }
}

// 2) shared memory 타일링 (lec09_01)
__global__ void matMulShared(float *A, float *B, float *C, int m, int n, int k)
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

        __syncthreads();    // 복사 끝날 때까지

        for (int i = 0; i < BLOCK_SIZE; i++)
            val += subA[localRow][i] * subB[i][localCol];

        __syncthreads();    // 계산 끝날 때까지 (다음 타일로 덮어쓰기 전)
    }

    if ((row < m) && (col < n))
        C[row * n + col] = val;
}

// CPU 결과와 비교: memcmp + 최대 절대 오차
void checkResult(const char *label, float *C, float *hC, int size)
{
    float maxErr = 0.0f;
    for (int i = 0; i < size; i++) {
        float e = fabsf(C[i] - hC[i]);
        if (e > maxErr) maxErr = e;
    }
    if (memcmp(C, hC, sizeof(float) * size) == 0)
        printf("[%s] same as host (CPU)\n", label);
    else
        printf("[%s] NOT same as host (CPU) | max abs error: %f\n", label, maxErr);
}

int main(void)
{
    int m = 1024;
    int n = 1024;
    int k = 1024;
    int sizeA = m * k;
    int sizeB = k * n;
    int sizeC = m * n;
    float *A, *B, *C, *hC;
    float *dA, *dB, *dC;
    float time;
    clock_t start, end;
    cudaEvent_t evStart, evStop;

    // host 메모리
    A  = (float *)malloc(sizeof(float) * sizeA);
    B  = (float *)malloc(sizeof(float) * sizeB);
    C  = (float *)malloc(sizeof(float) * sizeC);
    hC = (float *)malloc(sizeof(float) * sizeC);
    memset(A, 0, sizeof(float) * sizeA);
    memset(B, 0, sizeof(float) * sizeB);
    memset(C, 0, sizeof(float) * sizeC);
    memset(hC, 0, sizeof(float) * sizeC);

    for (int i = 0; i < sizeA; i++)
        A[i] = ((rand() % 10) + ((rand() % 100) / 100.0));
    for (int i = 0; i < sizeB; i++)
        B[i] = ((rand() % 10) + ((rand() % 100) / 100.0));

    // CPU
    start = clock();
    for (int row = 0; row < m; row++)
        for (int col = 0; col < n; col++)
            for (int offset = 0; offset < k; offset++)
                hC[row * n + col] += A[row * k + offset] * B[offset * n + col];
    end = clock();
    printf("Computation on host (CPU): %f ms\n", (double)(end - start) * 1000.0 / CLOCKS_PER_SEC);

    // device 메모리
    cudaMalloc(&dA, sizeof(float) * sizeA);
    cudaMalloc(&dB, sizeof(float) * sizeB);
    cudaMalloc(&dC, sizeof(float) * sizeC);

    dim3 dimBlock(BLOCK_SIZE, BLOCK_SIZE, 1);
    dim3 dimGrid(ceil((float)n / (float)dimBlock.x), ceil((float)m / (float)dimBlock.y), 1);

    cudaEventCreate(&evStart);
    cudaEventCreate(&evStop);

    // ---- 1) global ----
    cudaMemset(dC, 0, sizeof(float) * sizeC);
    cudaEventRecord(evStart);
    cudaMemcpy(dA, A, sizeof(float) * sizeA, cudaMemcpyHostToDevice);
    cudaMemcpy(dB, B, sizeof(float) * sizeB, cudaMemcpyHostToDevice);
    matMulGlobal <<<dimGrid, dimBlock>>> (dA, dB, dC, m, n, k);
    cudaMemcpy(C, dC, sizeof(float) * sizeC, cudaMemcpyDeviceToHost);
    cudaEventRecord(evStop);
    cudaEventSynchronize(evStop);
    cudaEventElapsedTime(&time, evStart, evStop);
    printf("GPU global (copy + kernel): %f ms\n", time);
    checkResult("global", C, hC, sizeC);

    // ---- 2) shared ----
    cudaMemset(dC, 0, sizeof(float) * sizeC);
    cudaEventRecord(evStart);
    cudaMemcpy(dA, A, sizeof(float) * sizeA, cudaMemcpyHostToDevice);
    cudaMemcpy(dB, B, sizeof(float) * sizeB, cudaMemcpyHostToDevice);
    matMulShared <<<dimGrid, dimBlock>>> (dA, dB, dC, m, n, k);
    cudaMemcpy(C, dC, sizeof(float) * sizeC, cudaMemcpyDeviceToHost);
    cudaEventRecord(evStop);
    cudaEventSynchronize(evStop);
    cudaEventElapsedTime(&time, evStart, evStop);
    printf("GPU shared (copy + kernel): %f ms\n", time);
    checkResult("shared", C, hC, sizeC);

    // 커널 에러 확인 (실행 설정이 잘못되면 여기서 보임)
    cudaError_t err = cudaGetLastError();
    if (err != cudaSuccess)
        printf("CUDA error: %s\n", cudaGetErrorString(err));

    cudaEventDestroy(evStart);
    cudaEventDestroy(evStop);
    cudaFree(dA);
    cudaFree(dB);
    cudaFree(dC);
    free(A);
    free(B);
    free(C);
    free(hC);
    return 0;
}
