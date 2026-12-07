// [문제 코드] // TODO 자리를 채워라. 데이터 준비·CPU 정답·OK/WRONG 검사는 이미 있다. 정답: exam/p13_멀티GPU_행렬곱.cu
// P13 [멀티 GPU] 행렬곱을 GPU 개수만큼 행(row) 으로 나눠 계산
// 문제: C = A·B (m = n = k = 1024) 를 cudaGetDeviceCount 로 얻은 GPU 수 nGPU 로 나눠 계산하라.
//       GPU d 는 A 의 행 [rowStart, rowStart + rows) 와 B 전체를 받아 C 의 같은 행들을 만든다.
//       나머지 행은 마지막 GPU 가 맡는다. 결과를 CPU 와 비교하라.
// ── 서버 (리눅스) 명령 ─────────────────────────────────────────────
//  간단히 : ~/hpc/run.sh exam/q/p13_멀티GPU_행렬곱.cu
//  직접   : cd ~/hpc/exam/q
//           nvcc -o p13_멀티GPU_행렬곱 p13_멀티GPU_행렬곱.cu
//           sbatch --gres=gpu:2 ~/hpc/job_gpu.sh ./p13_멀티GPU_행렬곱   ← GPU 2개 요청 (명령줄이 #SBATCH 보다 우선), 끝날 때까지 기다림
//           cat p13_멀티GPU_행렬곱.log      ← 출력 (에러는 cat job_stderr.*.log)
//           (sbatch 없는 GPU PC 면 그냥 ./p13_멀티GPU_행렬곱)
// ──────────────────────────────────────────────────────────────────
#include "cuda_runtime.h"
#include "device_launch_parameters.h"
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
#include <math.h>

#define BLOCK_SIZE 16
#define MAX_GPU 8

__global__ void matMul(float *A, float *B, float *C, int m, int n, int k)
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

int main(void)
{
    int m = 1024, n = 1024, k = 1024;
    float *A, *B, *C, *hC;
    float *dA[MAX_GPU], *dB[MAX_GPU], *dC[MAX_GPU];
    int rowStart[MAX_GPU], rows[MAX_GPU];
    int nGPU;

    cudaGetDeviceCount(&nGPU);
    if (nGPU > MAX_GPU) nGPU = MAX_GPU;
    printf("GPU count: %d\n", nGPU);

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

    // TODO 1) 행 나누기: rowStart[d], rows[d] (나머지는 마지막 GPU)
    // TODO 2) GPU d 마다: cudaSetDevice(d) → dA[d], dB[d], dC[d] 할당 → A 의 해당 행들과 B 전체 복사 → matMul 실행
    //         (커널의 m 자리에 rows[d], 그리드 y 도 rows[d] 기준)
    // TODO 3) GPU d 마다: cudaSetDevice(d) → dC[d] 를 C 의 해당 위치로 복사 → cudaFree

    printf("%s\n", memcmp(C, hC, sizeof(float) * m * n) == 0 ? "OK: same as CPU" : "WRONG");
    free(A); free(B); free(C); free(hC);
    return 0;
}
