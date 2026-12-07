// P20 [shared 타일 크기] BLOCK_SIZE 를 8 / 16 / 32 로 바꿔 lec09_01 shared 행렬곱 비교
// 문제: m = n = k = 1024 행렬곱을 타일(=블록) 크기 8, 16, 32 로 실행하고 시간과 정답 여부를 출력하라.
//       시험에서 "BLOCK_SIZE 를 32 로 바꿔라" 하면 #define 하나만 바꾸면 된다 (32×32 = 1024 스레드가 한계).
//       여기서는 세 크기를 한 파일에서 돌리려고 template 으로 만들었다 → 커널 본문은 lec09_01 과 같다.
// 포인트: 타일 하나당 shared = 2 × TS × TS × 4 B  (8 → 512 B, 16 → 2 KB, 32 → 8 KB)
//         global 읽기 횟수 = 1 / TS 로 준다.
// ── 서버 (리눅스) 명령 ─────────────────────────────────────────────
//  간단히 : ~/hpc/run.sh exam/p20_행렬곱_타일크기_8_16_32.cu
//  직접   : cd ~/hpc/exam
//           nvcc -o p20_행렬곱_타일크기_8_16_32 p20_행렬곱_타일크기_8_16_32.cu
//           sbatch ~/hpc/job_gpu.sh ./p20_행렬곱_타일크기_8_16_32      ← 끝날 때까지 기다림
//           cat p20_행렬곱_타일크기_8_16_32.log      ← 출력 (에러는 cat job_stderr.*.log)
//           (sbatch 없는 GPU PC 면 그냥 ./p20_행렬곱_타일크기_8_16_32)
// ──────────────────────────────────────────────────────────────────
#include "cuda_runtime.h"
#include "device_launch_parameters.h"
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
#include <math.h>

template <int TS>
__global__ void matMulShared(float *A, float *B, float *C, int m, int n, int k)
{
    int col = (blockIdx.x * blockDim.x) + threadIdx.x;
    int row = (blockIdx.y * blockDim.y) + threadIdx.y;
    int localCol = threadIdx.x;
    int localRow = threadIdx.y;
    float val = 0;

    __shared__ float subA[TS][TS];
    __shared__ float subB[TS][TS];

    for (int bID = 0; bID < ceil((float)k / (float)TS); bID++) {
        int stride = bID * TS;

        if ((row >= m) || (stride + localCol >= k))
            subA[localRow][localCol] = 0.0;
        else
            subA[localRow][localCol] = A[row * k + (stride + localCol)];

        if ((col >= n) || (stride + localRow >= k))
            subB[localRow][localCol] = 0.0;
        else
            subB[localRow][localCol] = B[(stride + localRow) * n + col];

        __syncthreads();
        for (int i = 0; i < TS; i++)
            val += subA[localRow][i] * subB[i][localCol];
        __syncthreads();
    }
    if ((row < m) && (col < n))
        C[row * n + col] = val;
}

float *C, *hC, *dA, *dB, *dC;
int m = 1024, n = 1024, k = 1024;
cudaEvent_t evStart, evStop;

template <int TS>
void run(void)
{
    float ms;
    dim3 dimBlock(TS, TS, 1);
    dim3 dimGrid(ceil((float)n / TS), ceil((float)m / TS), 1);

    cudaMemset(dC, 0, sizeof(float) * m * n);
    cudaEventRecord(evStart);
    matMulShared<TS> <<<dimGrid, dimBlock>>> (dA, dB, dC, m, n, k);
    cudaEventRecord(evStop);
    cudaEventSynchronize(evStop);
    cudaEventElapsedTime(&ms, evStart, evStop);
    cudaMemcpy(C, dC, sizeof(float) * m * n, cudaMemcpyDeviceToHost);
    printf("TILE %2d : block (%2d, %2d) = %4d threads, grid (%3d, %3d), shared %5d B : %9.3f ms  %s\n",
           TS, TS, TS, TS * TS, dimGrid.x, dimGrid.y, (int)(2 * TS * TS * sizeof(float)), ms,
           memcmp(C, hC, sizeof(float) * m * n) == 0 ? "OK" : "WRONG");
}

int main(void)
{
    float *A, *B;

    A  = (float *)malloc(sizeof(float) * m * k);
    B  = (float *)malloc(sizeof(float) * k * n);
    C  = (float *)malloc(sizeof(float) * m * n);
    hC = (float *)malloc(sizeof(float) * m * n);
    memset(hC, 0, sizeof(float) * m * n);
    for (int i = 0; i < m * k; i++) A[i] = rand() % 10;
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
    cudaEventCreate(&evStart);
    cudaEventCreate(&evStop);

    run<16>();          // 워밍업 겸
    run<8>();
    run<16>();
    run<32>();

    cudaEventDestroy(evStart);
    cudaEventDestroy(evStop);
    cudaFree(dA); cudaFree(dB); cudaFree(dC);
    free(A); free(B); free(C); free(hC);
    return 0;
}
