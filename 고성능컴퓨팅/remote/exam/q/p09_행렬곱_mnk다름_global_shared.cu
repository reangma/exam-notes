// [문제 코드] // TODO 자리를 채워라. 데이터 준비·CPU 정답·OK/WRONG 검사는 이미 있다. 정답: exam/p09_행렬곱_mnk다름_global_shared.cu
// P09 [행렬곱 종합] m, n, k 가 모두 다르고 블록 크기의 배수도 아닌 행렬곱: global vs shared
// 문제: A(m×k) · B(k×n) = C(m×n), m = 1000, k = 700, n = 1500, BLOCK_SIZE 16.
//   (1) lec07_01 global memory 커널
//   (2) lec09_01 shared memory 타일링 커널 (경계 밖은 0 으로 채우기)
//   CPU 결과와 비교하고, 각 GPU 방식의 [H→D 복사 / 커널 / D→H 복사] 시간을 이벤트로 출력하라.
// 포인트: 값을 0~9 정수로 넣으면 합이 최대 700×81 = 56700 으로 float 에서 정확 → FMA 가 있어도 memcmp 일치.
//         소수(0.00~9.99)로 바꾸면 FMA 때문에 달라진다 → max error 로 확인.
// ── 서버 (리눅스) 명령 ─────────────────────────────────────────────
//  간단히 : ~/hpc/run.sh exam/q/p09_행렬곱_mnk다름_global_shared.cu
//  직접   : cd ~/hpc/exam/q
//           nvcc -o p09_행렬곱_mnk다름_global_shared p09_행렬곱_mnk다름_global_shared.cu
//           sbatch ~/hpc/job_gpu.sh ./p09_행렬곱_mnk다름_global_shared      ← 끝날 때까지 기다림
//           cat p09_행렬곱_mnk다름_global_shared.log      ← 출력 (에러는 cat job_stderr.*.log)
//           (sbatch 없는 GPU PC 면 그냥 ./p09_행렬곱_mnk다름_global_shared)
// ──────────────────────────────────────────────────────────────────
#include "cuda_runtime.h"
#include "device_launch_parameters.h"
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
#include <math.h>

#define BLOCK_SIZE 16

__global__ void matMulGlobal(float *A, float *B, float *C, int m, int n, int k)
{
    // TODO: x → col, y → row, C[row][col] = Σ A[row][o]·B[o][col]  (A: m×k, B: k×n)
}

__global__ void matMulShared(float *A, float *B, float *C, int m, int n, int k)
{
    // TODO: subA, subB [BLOCK_SIZE][BLOCK_SIZE] 타일을 k 방향으로 이동하며: 경계 밖은 0 → __syncthreads → 부분곱 → __syncthreads. 쓰기만 범위 검사
}

int main(void)
{
    int m = 1000, k = 700, n = 1500;
    int sizeA = m * k, sizeB = k * n, sizeC = m * n;
    float *A, *B, *C, *hC, *dA, *dB, *dC;
    float tH2D, tKernel, tD2H;
    cudaEvent_t e0, e1, e2, e3;

    A  = (float *)malloc(sizeof(float) * sizeA);
    B  = (float *)malloc(sizeof(float) * sizeB);
    C  = (float *)malloc(sizeof(float) * sizeC);
    hC = (float *)malloc(sizeof(float) * sizeC);
    memset(hC, 0, sizeof(float) * sizeC);
    for (int i = 0; i < sizeA; i++) A[i] = rand() % 10;
    for (int i = 0; i < sizeB; i++) B[i] = rand() % 10;

    for (int row = 0; row < m; row++)
        for (int col = 0; col < n; col++)
            for (int offset = 0; offset < k; offset++)
                hC[row * n + col] += A[row * k + offset] * B[offset * n + col];

    cudaMalloc(&dA, sizeof(float) * sizeA);
    cudaMalloc(&dB, sizeof(float) * sizeB);
    cudaMalloc(&dC, sizeof(float) * sizeC);
    cudaEventCreate(&e0); cudaEventCreate(&e1);
    cudaEventCreate(&e2); cudaEventCreate(&e3);

    dim3 dimBlock(BLOCK_SIZE, BLOCK_SIZE, 1);
    dim3 dimGrid(1, 1, 1);   // TODO
    printf("grid (%d, %d)  block (%d, %d)  -> 스레드 %d 개 중 %d 개만 C 를 계산\n",
           dimGrid.x, dimGrid.y, dimBlock.x, dimBlock.y,
           dimGrid.x * dimGrid.y * BLOCK_SIZE * BLOCK_SIZE, sizeC);

    for (int v = 0; v < 2; v++) {
        cudaMemset(dC, 0, sizeof(float) * sizeC);
        // TODO: 이벤트 e0~e3 를 끼워 넣어 tH2D, tKernel, tD2H 를 재라
        cudaMemcpy(dA, A, sizeof(float) * sizeA, cudaMemcpyHostToDevice);
        cudaMemcpy(dB, B, sizeof(float) * sizeB, cudaMemcpyHostToDevice);
        if (v == 0) matMulGlobal <<<dimGrid, dimBlock>>> (dA, dB, dC, m, n, k);
        else        matMulShared <<<dimGrid, dimBlock>>> (dA, dB, dC, m, n, k);
        cudaMemcpy(C, dC, sizeof(float) * sizeC, cudaMemcpyDeviceToHost);
        tH2D = tKernel = tD2H = 0;

        float maxErr = 0;
        for (int i = 0; i < sizeC; i++)
            maxErr = fmaxf(maxErr, fabsf(C[i] - hC[i]));
        printf("%s  H2D %7.3f | kernel %8.3f | D2H %7.3f ms  memcmp %s, max error %g\n",
               v == 0 ? "(1) global" : "(2) shared", tH2D, tKernel, tD2H,
               memcmp(C, hC, sizeof(float) * sizeC) == 0 ? "same" : "diff", maxErr);
    }

    cudaEventDestroy(e0); cudaEventDestroy(e1);
    cudaEventDestroy(e2); cudaEventDestroy(e3);
    cudaFree(dA); cudaFree(dB); cudaFree(dC);
    free(A); free(B); free(C); free(hC);
    return 0;
}
