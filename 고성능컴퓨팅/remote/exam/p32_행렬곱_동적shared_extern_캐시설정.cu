// P32 [동적 shared memory + cudaFuncSetCacheConfig] lec09_01 을 extern __shared__ 로 바꾸기
// 문제: m = n = k = 512 행렬곱을
//       (1) lec09_01 그대로 (정적 __shared__ float subA[16][16])
//       (2) 동적 할당: extern __shared__ float sPool[] 하나를 subA / subB 로 나눠 쓰고,
//           타일 크기 TS = blockDim.x 를 실행 시 정한다 (TS = 8, 16, 32).
//           shared 크기는 실행 구성의 세 번째 인자 2 * TS * TS * sizeof(float) 로 준다.
//       (3) TS = 16 동적 커널에 cudaFuncSetCacheConfig 로 PreferNone / PreferShared / PreferL1 / PreferEqual
//       각각의 시간과 정답 여부를 출력하라.
// 포인트: 동적 shared 는 커널당 "하나" → 전체 크기로 하나 잡고 포인터로 나눈다 (subB = sPool + TS*TS).
//         크기가 실행 시 정해지므로 2차원 [ ][ ] 를 못 쓰고 1차원 [행 * TS + 열] 로 쓴다.
//         세 번째 인자를 안 주면 크기 0 → 잘못된 메모리 접근 에러.
//         cudaFuncSetCacheConfig 는 L1 / shared 비율 "희망" 이라 최신 GPU 에서는 시간 차이가 거의 없을 수 있다.
// ── 서버 (리눅스) 명령 ─────────────────────────────────────────────
//  간단히 : ~/hpc/run.sh exam/p32_행렬곱_동적shared_extern_캐시설정.cu
//  직접   : cd ~/hpc/exam
//           nvcc -o p32_행렬곱_동적shared_extern_캐시설정 p32_행렬곱_동적shared_extern_캐시설정.cu
//           sbatch ~/hpc/job_gpu.sh ./p32_행렬곱_동적shared_extern_캐시설정      ← 끝날 때까지 기다림
//           cat p32_행렬곱_동적shared_extern_캐시설정.log      ← 출력 (에러는 cat job_stderr.*.log)
//           (sbatch 없는 GPU PC 면 그냥 ./p32_행렬곱_동적shared_extern_캐시설정)
//  한글이 안 쳐지면 : ~/hpc/run.sh exam/p32_*.cu
// ──────────────────────────────────────────────────────────────────
#include "cuda_runtime.h"
#include "device_launch_parameters.h"
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
#include <math.h>

#define BLOCK_SIZE 16

// (1) lec09_01 그대로 (정적 할당)
__global__ void matMul(float *A, float *B, float *C, int m, int n, int k)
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

// (2) 동적 할당
extern __shared__ float sPool[];                 // 크기 없는 [] — 크기는 <<< , , 바이트 >>> 로

__global__ void matMulDyn(float *A, float *B, float *C, int m, int n, int k)
{
    int TS = blockDim.x;                         // 타일 크기 = 블록 한 변 (실행 시 결정)
    float *subA = sPool;                         // 앞쪽 TS*TS 개
    float *subB = sPool + TS * TS;               // 뒤쪽 TS*TS 개

    int col = (blockIdx.x * blockDim.x) + threadIdx.x;
    int row = (blockIdx.y * blockDim.y) + threadIdx.y;
    int localCol = threadIdx.x;
    int localRow = threadIdx.y;
    float val = 0;

    for (int bID = 0; bID < (k + TS - 1) / TS; bID++) {
        int stride = bID * TS;

        if ((row >= m) || (stride + localCol >= k))
            subA[localRow * TS + localCol] = 0.0;                        // [r][c] → [r * TS + c]
        else
            subA[localRow * TS + localCol] = A[row * k + (stride + localCol)];

        if ((col >= n) || (stride + localRow >= k))
            subB[localRow * TS + localCol] = 0.0;
        else
            subB[localRow * TS + localCol] = B[(stride + localRow) * n + col];

        __syncthreads();

        for (int i = 0; i < TS; i++)
            val += subA[localRow * TS + i] * subB[i * TS + localCol];

        __syncthreads();
    }

    if ((row < m) && (col < n))
        C[row * n + col] = val;
}

int main(void)
{
    int m = 512, n = 512, k = 512;
    int sizeA = m * k, sizeB = k * n, sizeC = m * n;
    float *A, *B, *C, *hC, *dA, *dB, *dC;
    float ms;
    cudaEvent_t start, stop;

    A  = (float *)malloc(sizeof(float) * sizeA);
    B  = (float *)malloc(sizeof(float) * sizeB);
    C  = (float *)malloc(sizeof(float) * sizeC);
    hC = (float *)malloc(sizeof(float) * sizeC);
    memset(hC, 0, sizeof(float) * sizeC);
    for (int i = 0; i < sizeA; i++) A[i] = rand() % 10;      // 정수 → 결과가 정확히 같음
    for (int i = 0; i < sizeB; i++) B[i] = rand() % 10;
    for (int row = 0; row < m; row++)
        for (int o = 0; o < k; o++)
            for (int col = 0; col < n; col++)
                hC[row * n + col] += A[row * k + o] * B[o * n + col];

    cudaMalloc(&dA, sizeof(float) * sizeA);
    cudaMalloc(&dB, sizeof(float) * sizeB);
    cudaMalloc(&dC, sizeof(float) * sizeC);
    cudaMemcpy(dA, A, sizeof(float) * sizeA, cudaMemcpyHostToDevice);
    cudaMemcpy(dB, B, sizeof(float) * sizeB, cudaMemcpyHostToDevice);
    cudaEventCreate(&start);
    cudaEventCreate(&stop);

    dim3 block16(BLOCK_SIZE, BLOCK_SIZE, 1);
    dim3 grid16(ceil((float)n / BLOCK_SIZE), ceil((float)m / BLOCK_SIZE), 1);
    matMul <<<grid16, block16>>> (dA, dB, dC, m, n, k);       // 워밍업 (첫 실행은 느림)
    cudaDeviceSynchronize();

    // (1) 정적
    cudaMemset(dC, 0, sizeof(float) * sizeC);
    cudaEventRecord(start);
    matMul <<<grid16, block16>>> (dA, dB, dC, m, n, k);
    cudaEventRecord(stop);
    cudaEventSynchronize(stop);
    cudaEventElapsedTime(&ms, start, stop);
    cudaMemcpy(C, dC, sizeof(float) * sizeC, cudaMemcpyDeviceToHost);
    printf("(1) static  TS 16                 : %8.3f ms  %s\n", ms,
           memcmp(C, hC, sizeof(float) * sizeC) == 0 ? "OK" : "WRONG");

    // (2) 동적, TS = 8 / 16 / 32
    int tss[3] = {8, 16, 32};
    for (int t = 0; t < 3; t++) {
        int TS = tss[t];
        size_t sharedBytes = 2 * TS * TS * sizeof(float);    // subA + subB
        dim3 block(TS, TS, 1);
        dim3 grid(ceil((float)n / TS), ceil((float)m / TS), 1);

        cudaMemset(dC, 0, sizeof(float) * sizeC);
        cudaEventRecord(start);
        matMulDyn <<<grid, block, sharedBytes>>> (dA, dB, dC, m, n, k);   // ← 세 번째 인자
        cudaEventRecord(stop);
        cudaEventSynchronize(stop);
        cudaEventElapsedTime(&ms, start, stop);
        cudaError_t err = cudaGetLastError();
        if (err != cudaSuccess) printf("error: %s\n", cudaGetErrorString(err));
        cudaMemcpy(C, dC, sizeof(float) * sizeC, cudaMemcpyDeviceToHost);
        printf("(2) dynamic TS %2d  shared %5zu B  : %8.3f ms  %s\n", TS, sharedBytes, ms,
               memcmp(C, hC, sizeof(float) * sizeC) == 0 ? "OK" : "WRONG");
    }

    // (3) 캐시 설정 4가지 (TS = 16 동적 커널)
    cudaFuncCache cfgs[4]  = {cudaFuncCachePreferNone, cudaFuncCachePreferShared,
                              cudaFuncCachePreferL1, cudaFuncCachePreferEqual};
    const char *names[4]   = {"PreferNone  ", "PreferShared", "PreferL1    ", "PreferEqual "};
    size_t sharedBytes16 = 2 * BLOCK_SIZE * BLOCK_SIZE * sizeof(float);
    for (int c = 0; c < 4; c++) {
        cudaFuncSetCacheConfig(matMulDyn, cfgs[c]);           // host 에서, 커널 실행 전에
        cudaMemset(dC, 0, sizeof(float) * sizeC);
        cudaEventRecord(start);
        matMulDyn <<<grid16, block16, sharedBytes16>>> (dA, dB, dC, m, n, k);
        cudaEventRecord(stop);
        cudaEventSynchronize(stop);
        cudaEventElapsedTime(&ms, start, stop);
        cudaMemcpy(C, dC, sizeof(float) * sizeC, cudaMemcpyDeviceToHost);
        printf("(3) cache %s           : %8.3f ms  %s\n", names[c], ms,
               memcmp(C, hC, sizeof(float) * sizeC) == 0 ? "OK" : "WRONG");
    }

    cudaEventDestroy(start);
    cudaEventDestroy(stop);
    cudaFree(dA); cudaFree(dB); cudaFree(dC);
    free(A); free(B); free(C); free(hC);
    return 0;
}
