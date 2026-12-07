// P10 [블록 모양 + x/y 매핑] 같은 global 행렬곱을 블록 모양과 축 매핑만 바꿔 비교
// 문제: m = n = k = 1024 행렬곱을
//   x → col 커널로 블록 (16,16) (32,8) (8,32) (32,32) (64,4) (4,64)
//   x → row 커널로 블록 (16,16) (32,32)
//   에서 실행하고 커널 시간과 정답 여부를 출력하라. 그리드는 블록 모양에 맞춰 매번 다시 계산한다.
// 예상: x → col 에서 blockDim.x 가 32 이상이면 워프 하나가 B 와 C 의 한 행을 연속으로 접근 → 빠름.
//       blockDim.x 가 4, 8 이면 워프가 여러 행에 걸쳐 쪼개져 느려지고, x → row 는 가장 느리다.
// ── 서버 (리눅스) 명령 ─────────────────────────────────────────────
//  간단히 : ~/hpc/run.sh exam/p10_행렬곱_블록모양비교.cu
//  직접   : cd ~/hpc/exam
//           nvcc -o p10_행렬곱_블록모양비교 p10_행렬곱_블록모양비교.cu
//           sbatch ~/hpc/job_gpu.sh ./p10_행렬곱_블록모양비교      ← 끝날 때까지 기다림
//           cat p10_행렬곱_블록모양비교.log      ← 출력 (에러는 cat job_stderr.*.log)
//           (sbatch 없는 GPU PC 면 그냥 ./p10_행렬곱_블록모양비교)
// ──────────────────────────────────────────────────────────────────
#include "cuda_runtime.h"
#include "device_launch_parameters.h"
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
#include <math.h>

__global__ void matMulXCol(float *A, float *B, float *C, int m, int n, int k)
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

__global__ void matMulXRow(float *A, float *B, float *C, int m, int n, int k)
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

int main(void)
{
    int m = 1024, n = 1024, k = 1024;
    float *A, *B, *C, *hC, *dA, *dB, *dC;
    float ms;
    cudaEvent_t start, stop;

    A  = (float *)malloc(sizeof(float) * m * k);
    B  = (float *)malloc(sizeof(float) * k * n);
    C  = (float *)malloc(sizeof(float) * m * n);
    hC = (float *)malloc(sizeof(float) * m * n);
    memset(hC, 0, sizeof(float) * m * n);
    for (int i = 0; i < m * k; i++) A[i] = rand() % 10;     // 정수 → 결과가 정확
    for (int i = 0; i < k * n; i++) B[i] = rand() % 10;
    for (int row = 0; row < m; row++)
        for (int col = 0; col < n; col++)
            for (int offset = 0; offset < k; offset++)
                hC[row * n + col] += A[row * k + offset] * B[offset * n + col];

    cudaMalloc(&dA, sizeof(float) * m * k);
    cudaMalloc(&dB, sizeof(float) * k * n);
    cudaMalloc(&dC, sizeof(float) * m * n);
    cudaMemcpy(dA, A, sizeof(float) * m * k, cudaMemcpyHostToDevice);
    cudaMemcpy(dB, B, sizeof(float) * k * n, cudaMemcpyHostToDevice);
    cudaEventCreate(&start);
    cudaEventCreate(&stop);

    int shapes[8][3] = {   // {bx, by, xToRow}
        {16, 16, 0}, {32, 8, 0}, {8, 32, 0}, {32, 32, 0}, {64, 4, 0}, {4, 64, 0},
        {16, 16, 1}, {32, 32, 1}
    };

    matMulXCol <<<1, 32>>> (dA, dB, dC, m, n, k);    // 워밍업
    cudaDeviceSynchronize();

    for (int s = 0; s < 8; s++) {
        dim3 block(shapes[s][0], shapes[s][1], 1);
        int xToRow = shapes[s][2];
        dim3 grid;
        if (!xToRow) grid = dim3(ceil((float)n / block.x), ceil((float)m / block.y), 1);
        else         grid = dim3(ceil((float)m / block.x), ceil((float)n / block.y), 1);

        cudaMemset(dC, 0, sizeof(float) * m * n);
        cudaEventRecord(start);
        if (!xToRow) matMulXCol <<<grid, block>>> (dA, dB, dC, m, n, k);
        else         matMulXRow <<<grid, block>>> (dA, dB, dC, m, n, k);
        cudaEventRecord(stop);
        cudaEventSynchronize(stop);
        cudaEventElapsedTime(&ms, start, stop);
        cudaMemcpy(C, dC, sizeof(float) * m * n, cudaMemcpyDeviceToHost);
        printf("%s block (%2d, %2d) grid (%3d, %3d) : %9.3f ms  %s\n",
               xToRow ? "x -> row" : "x -> col", block.x, block.y, grid.x, grid.y, ms,
               memcmp(C, hC, sizeof(float) * m * n) == 0 ? "OK" : "WRONG");
    }

    cudaEventDestroy(start);
    cudaEventDestroy(stop);
    cudaFree(dA); cudaFree(dB); cudaFree(dC);
    free(A); free(B); free(C); free(hC);
    return 0;
}
