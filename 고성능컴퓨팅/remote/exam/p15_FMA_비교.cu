// P15 [FMA] GPU 결과가 CPU 와 왜 다른가, 어떻게 같게 만드나
// 문제: 512×512 행렬곱 (값 0.00~9.99) 을 세 커널로 계산하고 CPU 와 memcmp / 최대 오차를 비교하라.
//   (1) val += a * b               기본: nvcc 가 FMA(곱+덧셈 한 번에 반올림) 로 바꾼다
//   (2) val = __fadd_rn(val, __fmul_rn(a, b))   곱과 덧셈을 따로 반올림 → FMA 금지
//   (3) val = __fmaf_rn(a, b, val)              명시적 FMA
// 실험: ./run.sh exam/p15_FMA_비교.cu                      → (2) 만 same
//       ./run.sh exam/p15_FMA_비교.cu --fmad=false         → (1) 도 same (GPU 전체 FMA 끔)
//       ./run.sh exam/p15_FMA_비교.cu -Xcompiler "-O3 -mfma" → CPU 도 FMA → (1)(3) 이 same, (2) 가 diff
// ── 서버 (리눅스) 명령 ─────────────────────────────────────────────
//  간단히 : ~/hpc/run.sh exam/p15_FMA_비교.cu
//  직접   : cd ~/hpc/exam
//           nvcc -o p15_FMA_비교 p15_FMA_비교.cu
//           sbatch ~/hpc/job_gpu.sh ./p15_FMA_비교      ← 끝날 때까지 기다림
//           cat p15_FMA_비교.log      ← 출력 (에러는 cat job_stderr.*.log)
//           (sbatch 없는 GPU PC 면 그냥 ./p15_FMA_비교)
//  옵션   : nvcc -o p15_FMA_비교 p15_FMA_비교.cu -Xcompiler "-O3 -mfma"   ← CPU 도 FMA → 결과 같아짐
//           nvcc -o p15_FMA_비교 p15_FMA_비교.cu --fmad=false              ← GPU FMA 끄기 → 결과 같아짐
// ──────────────────────────────────────────────────────────────────
#include "cuda_runtime.h"
#include "device_launch_parameters.h"
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
#include <math.h>

#define SIZE 512
#define BLOCK_SIZE 16

__global__ void mmDefault(float *A, float *B, float *C)
{
    int col = blockIdx.x * blockDim.x + threadIdx.x;
    int row = blockIdx.y * blockDim.y + threadIdx.y;
    if ((row < SIZE) && (col < SIZE)) {
        float val = 0;
        for (int o = 0; o < SIZE; o++)
            val += A[row * SIZE + o] * B[o * SIZE + col];
        C[row * SIZE + col] = val;
    }
}

__global__ void mmNoFMA(float *A, float *B, float *C)
{
    int col = blockIdx.x * blockDim.x + threadIdx.x;
    int row = blockIdx.y * blockDim.y + threadIdx.y;
    if ((row < SIZE) && (col < SIZE)) {
        float val = 0;
        for (int o = 0; o < SIZE; o++)
            val = __fadd_rn(val, __fmul_rn(A[row * SIZE + o], B[o * SIZE + col]));
        C[row * SIZE + col] = val;
    }
}

__global__ void mmFMA(float *A, float *B, float *C)
{
    int col = blockIdx.x * blockDim.x + threadIdx.x;
    int row = blockIdx.y * blockDim.y + threadIdx.y;
    if ((row < SIZE) && (col < SIZE)) {
        float val = 0;
        for (int o = 0; o < SIZE; o++)
            val = __fmaf_rn(A[row * SIZE + o], B[o * SIZE + col], val);
        C[row * SIZE + col] = val;
    }
}

int main(void)
{
    size_t memsize = sizeof(float) * SIZE * SIZE;
    float *A, *B, *C, *hC, *dA, *dB, *dC;

    A  = (float *)malloc(memsize);
    B  = (float *)malloc(memsize);
    C  = (float *)malloc(memsize);
    hC = (float *)malloc(memsize);
    for (int i = 0; i < SIZE * SIZE; i++) {
        A[i] = (rand() % 10) + ((rand() % 100) / 100.0);
        B[i] = (rand() % 10) + ((rand() % 100) / 100.0);
    }
    for (int row = 0; row < SIZE; row++)                // CPU: GPU 와 같은 순서로 float 누적
        for (int col = 0; col < SIZE; col++) {
            float val = 0;
            for (int o = 0; o < SIZE; o++)
                val += A[row * SIZE + o] * B[o * SIZE + col];
            hC[row * SIZE + col] = val;
        }

    cudaMalloc(&dA, memsize);
    cudaMalloc(&dB, memsize);
    cudaMalloc(&dC, memsize);
    cudaMemcpy(dA, A, memsize, cudaMemcpyHostToDevice);
    cudaMemcpy(dB, B, memsize, cudaMemcpyHostToDevice);

    dim3 block(BLOCK_SIZE, BLOCK_SIZE, 1);
    dim3 grid(SIZE / BLOCK_SIZE, SIZE / BLOCK_SIZE, 1);
    const char *label[3] = {"(1) a*b (default)", "(2) __fmul_rn+__fadd_rn", "(3) __fmaf_rn"};

    for (int v = 0; v < 3; v++) {
        cudaMemset(dC, 0, memsize);
        if (v == 0) mmDefault <<<grid, block>>> (dA, dB, dC);
        if (v == 1) mmNoFMA   <<<grid, block>>> (dA, dB, dC);
        if (v == 2) mmFMA     <<<grid, block>>> (dA, dB, dC);
        cudaMemcpy(C, dC, memsize, cudaMemcpyDeviceToHost);

        float maxErr = 0;
        for (int i = 0; i < SIZE * SIZE; i++)
            maxErr = fmaxf(maxErr, fabsf(C[i] - hC[i]));
        printf("%-26s memcmp %s, max error %g\n", label[v],
               memcmp(C, hC, memsize) == 0 ? "same" : "diff", maxErr);
    }

    cudaFree(dA); cudaFree(dB); cudaFree(dC);
    free(A); free(B); free(C); free(hC);
    return 0;
}
