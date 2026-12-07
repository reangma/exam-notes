// P30 [shared 타일링 + 3D 그리드] split-K: blockIdx.z 로 k 방향 타일 반복을 나눠 계산 → atomicAdd 로 합치기
// 문제: A(m×k)·B(k×n) = C(m×n), m = n = 256, k = 8192 (k 가 m, n 보다 훨씬 큼).
//       lec09_01 shared 타일링 커널을 3D 그리드로 바꿔라.
//       그리드 (ceil(n/16), ceil(m/16), KSPLIT), 블록 (16,16,1).
//       blockIdx.z 번째 블록은 k 타일 중 [tBeg, tEnd) 구간만 계산하고, 부분합을 C 에 atomicAdd 한다.
//       KSPLIT = 1, 2, 4, 8, 16 으로 실행해 시간과 정답 여부를 출력하라.
// 포인트: m, n 이 작으면 2D 그리드 블록 수가 적어서 (16×16 = 256 블록) GPU 가 다 안 찬다.
//         z 로 k 를 나누면 블록 수가 256 × KSPLIT 로 늘어난다.
//         바뀌는 곳은 3군데뿐: ① for 범위 (tBeg ~ tEnd)  ② 마지막 = 대신 atomicAdd  ③ 실행 전 cudaMemset(dC, 0)
//         KSPLIT = 1 이면 lec09_01 과 같은 계산이다.
//         데이터가 0~9 정수라 합이 float 로 정확히 표현됨 (최대 8192×81 < 2^24) → 더하는 순서가 달라도 결과가 같다.
//         실수 데이터면 atomicAdd 순서가 매번 달라 오차가 생기므로 최대 오차로 비교해야 한다.
// ── 서버 (리눅스) 명령 ─────────────────────────────────────────────
//  간단히 : ~/hpc/run.sh exam/p30_행렬곱_shared_3D그리드_splitK.cu
//  직접   : cd ~/hpc/exam
//           nvcc -o p30_행렬곱_shared_3D그리드_splitK p30_행렬곱_shared_3D그리드_splitK.cu
//           sbatch ~/hpc/job_gpu.sh ./p30_행렬곱_shared_3D그리드_splitK      ← 끝날 때까지 기다림
//           cat p30_행렬곱_shared_3D그리드_splitK.log      ← 출력 (에러는 cat job_stderr.*.log)
//           (sbatch 없는 GPU PC 면 그냥 ./p30_행렬곱_shared_3D그리드_splitK)
//  한글이 안 쳐지면 : ~/hpc/run.sh exam/p30_*.cu
// ──────────────────────────────────────────────────────────────────
#include "cuda_runtime.h"
#include "device_launch_parameters.h"
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
#include <math.h>

#define BLOCK_SIZE 16

__global__ void matMulSplitK(float *A, float *B, float *C, int m, int n, int k)
{
    int col = (blockIdx.x * blockDim.x) + threadIdx.x;
    int row = (blockIdx.y * blockDim.y) + threadIdx.y;
    int localCol = threadIdx.x;
    int localRow = threadIdx.y;
    float val = 0;

    __shared__ float subA[BLOCK_SIZE][BLOCK_SIZE];
    __shared__ float subB[BLOCK_SIZE][BLOCK_SIZE];

    int nTiles = (k + BLOCK_SIZE - 1) / BLOCK_SIZE;          // k 방향 전체 타일 수
    int per    = (nTiles + gridDim.z - 1) / gridDim.z;       // z 블록 하나가 맡는 타일 수 (올림)
    int tBeg   = blockIdx.z * per;                           // 내가 맡은 첫 타일
    int tEnd   = min(tBeg + per, nTiles);                    // 내가 맡은 마지막 타일 + 1

    for (int bID = tBeg; bID < tEnd; bID++) {                // ① 바뀐 곳: 0 ~ 끝 → tBeg ~ tEnd
        int stride = bID * BLOCK_SIZE;

        // 아래는 lec09_01 그대로
        if ((row >= m) || (stride + localCol >= k))
            subA[localRow][localCol] = 0.0;
        else
            subA[localRow][localCol] = A[row * k + (stride + localCol)];

        if ((col >= n) || (stride + localRow >= k))
            subB[localRow][localCol] = 0.0;
        else
            subB[localRow][localCol] = B[(stride + localRow) * n + col];

        __syncthreads();    // tBeg, tEnd 는 블록 안 모든 스레드가 같음 → 반복 횟수 같음 → 여기서 멈추지 않음

        for (int i = 0; i < BLOCK_SIZE; i++)
            val += subA[localRow][i] * subB[i][localCol];

        __syncthreads();
    }

    if ((row < m) && (col < n))
        atomicAdd(&C[row * n + col], val);                   // ② 바뀐 곳: = 대신 atomicAdd (z 블록끼리 같은 C 에 더함)
}

int main(void)
{
    int m = 256, n = 256, k = 8192;
    int sizeA = m * k, sizeB = k * n, sizeC = m * n;
    float *A, *B, *C, *hC, *dA, *dB, *dC;
    float ms;
    cudaEvent_t start, stop;
    int ksplits[5] = {1, 2, 4, 8, 16};

    A  = (float *)malloc(sizeof(float) * sizeA);
    B  = (float *)malloc(sizeof(float) * sizeB);
    C  = (float *)malloc(sizeof(float) * sizeC);
    hC = (float *)malloc(sizeof(float) * sizeC);
    memset(hC, 0, sizeof(float) * sizeC);
    for (int i = 0; i < sizeA; i++) A[i] = rand() % 10;
    for (int i = 0; i < sizeB; i++) B[i] = rand() % 10;

    // CPU 정답 (row-offset-col 순서로 돌려서 조금 빠르게)
    for (int row = 0; row < m; row++)
        for (int o = 0; o < k; o++) {
            float a = A[row * k + o];
            for (int col = 0; col < n; col++)
                hC[row * n + col] += a * B[o * n + col];
        }

    cudaMalloc(&dA, sizeof(float) * sizeA);
    cudaMalloc(&dB, sizeof(float) * sizeB);
    cudaMalloc(&dC, sizeof(float) * sizeC);
    cudaMemcpy(dA, A, sizeof(float) * sizeA, cudaMemcpyHostToDevice);
    cudaMemcpy(dB, B, sizeof(float) * sizeB, cudaMemcpyHostToDevice);
    cudaEventCreate(&start);
    cudaEventCreate(&stop);

    dim3 block(BLOCK_SIZE, BLOCK_SIZE, 1);
    printf("m = %d, n = %d, k = %d, k 타일 수 = %d\n", m, n, k, (k + BLOCK_SIZE - 1) / BLOCK_SIZE);

    for (int t = 0; t < 5; t++) {
        dim3 grid(ceil((float)n / BLOCK_SIZE), ceil((float)m / BLOCK_SIZE), ksplits[t]);   // z = KSPLIT

        cudaMemset(dC, 0, sizeof(float) * sizeC);           // ③ 바뀐 곳: += 하니까 반드시 0 으로
        cudaEventRecord(start);
        matMulSplitK <<<grid, block>>> (dA, dB, dC, m, n, k);
        cudaEventRecord(stop);
        cudaEventSynchronize(stop);
        cudaEventElapsedTime(&ms, start, stop);

        cudaError_t err = cudaGetLastError();
        if (err != cudaSuccess) printf("error: %s\n", cudaGetErrorString(err));

        cudaMemcpy(C, dC, sizeof(float) * sizeC, cudaMemcpyDeviceToHost);
        float maxErr = 0;
        for (int i = 0; i < sizeC; i++) {
            float e = fabsf(C[i] - hC[i]);
            if (e > maxErr) maxErr = e;
        }
        printf("KSPLIT %2d  grid (%d, %d, %2d) = %5d 블록 : %8.3f ms  maxErr %g  %s\n",
               ksplits[t], grid.x, grid.y, grid.z, grid.x * grid.y * grid.z, ms, maxErr,
               maxErr == 0 ? "OK" : "WRONG");
    }

    cudaEventDestroy(start);
    cudaEventDestroy(stop);
    cudaFree(dA); cudaFree(dB); cudaFree(dC);
    free(A); free(B); free(C); free(hC);
    return 0;
}
