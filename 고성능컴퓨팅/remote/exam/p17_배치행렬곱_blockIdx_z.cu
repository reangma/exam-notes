// P17 [blockIdx.z 활용] 배치 행렬곱: 작은 행렬곱 BATCH 개를 커널 한 번에
// 문제: BATCH = 64 개의 A_b(m×k) · B_b(k×n) = C_b(m×n), m = 100, k = 80, n = 120 을 계산하라.
//       세 행렬 묶음은 각각 한 배열에 b 순서로 이어 붙여 저장한다 (A + b*m*k ...).
//       그리드 (ceil(n/16), ceil(m/16), BATCH), 블록 (16,16,1) → blockIdx.z 가 배치 번호.
//       비교용으로 for 문으로 커널을 BATCH 번 부르는 방식도 실행해 시간을 비교하라.
// ── 서버 (리눅스) 명령 ─────────────────────────────────────────────
//  간단히 : ~/hpc/run.sh exam/p17_배치행렬곱_blockIdx_z.cu
//  직접   : cd ~/hpc/exam
//           nvcc -o p17_배치행렬곱_blockIdx_z p17_배치행렬곱_blockIdx_z.cu
//           sbatch ~/hpc/job_gpu.sh ./p17_배치행렬곱_blockIdx_z      ← 끝날 때까지 기다림
//           cat p17_배치행렬곱_blockIdx_z.log      ← 출력 (에러는 cat job_stderr.*.log)
//           (sbatch 없는 GPU PC 면 그냥 ./p17_배치행렬곱_blockIdx_z)
// ──────────────────────────────────────────────────────────────────
#include "cuda_runtime.h"
#include "device_launch_parameters.h"
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
#include <math.h>

#define BATCH 64
#define BLOCK_SIZE 16

__global__ void batchMatMul(float *A, float *B, float *C, int m, int n, int k)
{
    int col = blockIdx.x * blockDim.x + threadIdx.x;
    int row = blockIdx.y * blockDim.y + threadIdx.y;
    int b   = blockIdx.z;                        // 배치 번호

    float *Ab = A + b * m * k;                   // b 번째 행렬의 시작 주소
    float *Bb = B + b * k * n;
    float *Cb = C + b * m * n;

    if ((row < m) && (col < n)) {
        float val = 0;
        for (int o = 0; o < k; o++)
            val += Ab[row * k + o] * Bb[o * n + col];
        Cb[row * n + col] = val;
    }
}

__global__ void matMul(float *A, float *B, float *C, int m, int n, int k)
{
    int col = blockIdx.x * blockDim.x + threadIdx.x;
    int row = blockIdx.y * blockDim.y + threadIdx.y;
    if ((row < m) && (col < n)) {
        float val = 0;
        for (int o = 0; o < k; o++)
            val += A[row * k + o] * B[o * n + col];
        C[row * n + col] = val;
    }
}

int main(void)
{
    int m = 100, k = 80, n = 120;
    int sizeA = BATCH * m * k, sizeB = BATCH * k * n, sizeC = BATCH * m * n;
    float *A, *B, *C, *hC, *dA, *dB, *dC;
    float ms;
    cudaEvent_t start, stop;

    A  = (float *)malloc(sizeof(float) * sizeA);
    B  = (float *)malloc(sizeof(float) * sizeB);
    C  = (float *)malloc(sizeof(float) * sizeC);
    hC = (float *)malloc(sizeof(float) * sizeC);
    memset(hC, 0, sizeof(float) * sizeC);
    for (int i = 0; i < sizeA; i++) A[i] = rand() % 10;
    for (int i = 0; i < sizeB; i++) B[i] = rand() % 10;
    for (int b = 0; b < BATCH; b++)
        for (int row = 0; row < m; row++)
            for (int col = 0; col < n; col++)
                for (int o = 0; o < k; o++)
                    hC[b * m * n + row * n + col] += A[b * m * k + row * k + o] * B[b * k * n + o * n + col];

    cudaMalloc(&dA, sizeof(float) * sizeA);
    cudaMalloc(&dB, sizeof(float) * sizeB);
    cudaMalloc(&dC, sizeof(float) * sizeC);
    cudaMemcpy(dA, A, sizeof(float) * sizeA, cudaMemcpyHostToDevice);
    cudaMemcpy(dB, B, sizeof(float) * sizeB, cudaMemcpyHostToDevice);
    cudaEventCreate(&start);
    cudaEventCreate(&stop);

    dim3 block(BLOCK_SIZE, BLOCK_SIZE, 1);
    dim3 grid3(ceil((float)n / BLOCK_SIZE), ceil((float)m / BLOCK_SIZE), BATCH);
    dim3 grid2(ceil((float)n / BLOCK_SIZE), ceil((float)m / BLOCK_SIZE), 1);

    // (1) 커널 한 번, z 축 = 배치
    cudaMemset(dC, 0, sizeof(float) * sizeC);
    cudaEventRecord(start);
    batchMatMul <<<grid3, block>>> (dA, dB, dC, m, n, k);
    cudaEventRecord(stop);
    cudaEventSynchronize(stop);
    cudaEventElapsedTime(&ms, start, stop);
    cudaMemcpy(C, dC, sizeof(float) * sizeC, cudaMemcpyDeviceToHost);
    printf("(1) grid (%d, %d, %d), 1 launch  : %8.3f ms  %s\n", grid3.x, grid3.y, grid3.z, ms,
           memcmp(C, hC, sizeof(float) * sizeC) == 0 ? "OK" : "WRONG");

    // (2) 커널 BATCH 번
    cudaMemset(dC, 0, sizeof(float) * sizeC);
    cudaEventRecord(start);
    for (int b = 0; b < BATCH; b++)
        matMul <<<grid2, block>>> (dA + b * m * k, dB + b * k * n, dC + b * m * n, m, n, k);
    cudaEventRecord(stop);
    cudaEventSynchronize(stop);
    cudaEventElapsedTime(&ms, start, stop);
    cudaMemcpy(C, dC, sizeof(float) * sizeC, cudaMemcpyDeviceToHost);
    printf("(2) grid (%d, %d, 1), %d launches : %8.3f ms  %s\n", grid2.x, grid2.y, BATCH, ms,
           memcmp(C, hC, sizeof(float) * sizeC) == 0 ? "OK" : "WRONG");

    cudaEventDestroy(start);
    cudaEventDestroy(stop);
    cudaFree(dA); cudaFree(dB); cudaFree(dC);
    free(A); free(B); free(C); free(hC);
    return 0;
}
