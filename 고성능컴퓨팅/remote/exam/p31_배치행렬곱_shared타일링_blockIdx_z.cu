// P31 [shared 타일링 + 3D 그리드] 배치 행렬곱: p17 (global) 에 lec09_01 shared 타일링을 합친 버전
// 문제: BATCH = 64 개의 A_b(m×k) · B_b(k×n) = C_b(m×n), m = 100, k = 80, n = 120 을 계산하라.
//       세 행렬 묶음은 각각 한 배열에 b 순서로 이어 붙여 저장한다 (A + b*m*k ...).
//       그리드 (ceil(n/16), ceil(m/16), BATCH), 블록 (16,16,1) → blockIdx.z 가 배치 번호.
//       (1) global 배치 커널 (p17)  (2) shared 타일링 배치 커널  두 가지의 시간과 정답 여부를 출력하라.
// 포인트: shared 커널은 lec09_01 커널 맨 앞에 "포인터 옮기기 3줄" 만 추가하면 된다.
//         블록 하나는 한 배치 안에서만 일한다 → shared 타일도 그 배치의 A_b, B_b 만 담는다.
//         m, k, n 이 16 의 배수가 아니어도 (100, 80, 120) 타일 바깥은 0 으로 채우므로 맞다.
// ── 서버 (리눅스) 명령 ─────────────────────────────────────────────
//  간단히 : ~/hpc/run.sh exam/p31_배치행렬곱_shared타일링_blockIdx_z.cu
//  직접   : cd ~/hpc/exam
//           nvcc -o p31_배치행렬곱_shared타일링_blockIdx_z p31_배치행렬곱_shared타일링_blockIdx_z.cu
//           sbatch ~/hpc/job_gpu.sh ./p31_배치행렬곱_shared타일링_blockIdx_z      ← 끝날 때까지 기다림
//           cat p31_배치행렬곱_shared타일링_blockIdx_z.log      ← 출력 (에러는 cat job_stderr.*.log)
//           (sbatch 없는 GPU PC 면 그냥 ./p31_배치행렬곱_shared타일링_blockIdx_z)
//  한글이 안 쳐지면 : ~/hpc/run.sh exam/p31_*.cu
// ──────────────────────────────────────────────────────────────────
#include "cuda_runtime.h"
#include "device_launch_parameters.h"
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
#include <math.h>

#define BATCH 64
#define BLOCK_SIZE 16

// (1) p17 과 같은 global 배치 커널
__global__ void batchMatMul(float *A, float *B, float *C, int m, int n, int k)
{
    int col = blockIdx.x * blockDim.x + threadIdx.x;
    int row = blockIdx.y * blockDim.y + threadIdx.y;
    int b   = blockIdx.z;                        // 배치 번호

    float *Ab = A + b * m * k;
    float *Bb = B + b * k * n;
    float *Cb = C + b * m * n;

    if ((row < m) && (col < n)) {
        float val = 0;
        for (int o = 0; o < k; o++)
            val += Ab[row * k + o] * Bb[o * n + col];
        Cb[row * n + col] = val;
    }
}

// (2) shared 타일링 배치 커널 = lec09_01 커널 + 맨 앞 3줄
__global__ void batchMatMulShared(float *A, float *B, float *C, int m, int n, int k)
{
    A += blockIdx.z * m * k;                     // ← 추가: b 번째 행렬로 포인터 옮기기
    B += blockIdx.z * k * n;                     // ← 추가
    C += blockIdx.z * m * n;                     // ← 추가

    // 아래는 lec09_01 그대로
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
    for (int i = 0; i < sizeA; i++) A[i] = rand() % 10;      // 정수 → 결과가 정확히 같아 memcmp 가능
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
    dim3 grid(ceil((float)n / BLOCK_SIZE), ceil((float)m / BLOCK_SIZE), BATCH);   // z = 배치

    // (1) global
    cudaMemset(dC, 0, sizeof(float) * sizeC);
    cudaEventRecord(start);
    batchMatMul <<<grid, block>>> (dA, dB, dC, m, n, k);
    cudaEventRecord(stop);
    cudaEventSynchronize(stop);
    cudaEventElapsedTime(&ms, start, stop);
    cudaMemcpy(C, dC, sizeof(float) * sizeC, cudaMemcpyDeviceToHost);
    printf("(1) global batch  grid (%d, %d, %d) : %8.3f ms  %s\n", grid.x, grid.y, grid.z, ms,
           memcmp(C, hC, sizeof(float) * sizeC) == 0 ? "OK" : "WRONG");

    // (2) shared
    cudaMemset(dC, 0, sizeof(float) * sizeC);
    cudaEventRecord(start);
    batchMatMulShared <<<grid, block>>> (dA, dB, dC, m, n, k);
    cudaEventRecord(stop);
    cudaEventSynchronize(stop);
    cudaEventElapsedTime(&ms, start, stop);
    cudaMemcpy(C, dC, sizeof(float) * sizeC, cudaMemcpyDeviceToHost);
    printf("(2) shared batch  grid (%d, %d, %d) : %8.3f ms  %s\n", grid.x, grid.y, grid.z, ms,
           memcmp(C, hC, sizeof(float) * sizeC) == 0 ? "OK" : "WRONG");

    cudaError_t err = cudaGetLastError();
    if (err != cudaSuccess) printf("error: %s\n", cudaGetErrorString(err));

    cudaEventDestroy(start);
    cudaEventDestroy(stop);
    cudaFree(dA); cudaFree(dB); cudaFree(dC);
    free(A); free(B); free(C); free(hC);
    return 0;
}
