// P27 [직사각형 행렬 덧셈 6가지 레이아웃] ROW = 3000, COL = 5000 인 C = A + B
// 문제: 다음 6 가지로 커널과 그리드를 작성하고 시간과 정답 여부를 출력하라.
//   (1) 1D 그리드·1D 블록, 스레드 하나가 한 "열" 전체를 루프   (colLoop : 스레드 수 = COL)
//   (2) 1D 그리드·1D 블록, 스레드 하나가 한 "행" 전체를 루프   (rowLoop : 스레드 수 = ROW)
//   (3) 2D 그리드 (COL/256, ROW) · 1D 블록 256                   (blockIdx.y = 행)
//   (4) 2D 그리드 · 2D 블록 (32, 8), x → col
//   (5) 2D 그리드 · 2D 블록 (32, 8), x → row
//   (6) 2D 그리드 · 2D 블록에서 2D 인덱스 대신 전역 1D 번호 (GRID_2D_TID) 로 a[tid] 접근
// 포인트: 행렬이 정사각이 아니면 ROW/COL 이 어디 들어가는지 헷갈린다.
//         인덱스는 항상 [row * COL + col], x 가 덮는 쪽 개수로 grid.x 를 계산.
//         (1) 은 이웃 스레드가 이웃 열 → coalesced, (2) 는 이웃 스레드가 COL 칸 떨어짐 → 느림.
// ── 서버 (리눅스) 명령 ─────────────────────────────────────────────
//  간단히 : ~/hpc/run.sh exam/p27_행렬덧셈_직사각형_6가지.cu
//  직접   : cd ~/hpc/exam
//           nvcc -o p27_행렬덧셈_직사각형_6가지 p27_행렬덧셈_직사각형_6가지.cu
//           sbatch ~/hpc/job_gpu.sh ./p27_행렬덧셈_직사각형_6가지      ← 끝날 때까지 기다림
//           cat p27_행렬덧셈_직사각형_6가지.log      ← 출력 (에러는 cat job_stderr.*.log)
//           (sbatch 없는 GPU PC 면 그냥 ./p27_행렬덧셈_직사각형_6가지)
// ──────────────────────────────────────────────────────────────────
#include "cuda_runtime.h"
#include "device_launch_parameters.h"
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
#include <math.h>

#define ROW 3000
#define COL 5000
#define SIZE (ROW * COL)

// (1) 스레드 = 열, 행을 루프
__global__ void matAdd_colLoop(float *a, float *b, float *c)
{
    int col = blockIdx.x * blockDim.x + threadIdx.x;
    if (col < COL)
        for (int row = 0; row < ROW; row++)
            c[row * COL + col] = a[row * COL + col] + b[row * COL + col];
}

// (2) 스레드 = 행, 열을 루프
__global__ void matAdd_rowLoop(float *a, float *b, float *c)
{
    int row = blockIdx.x * blockDim.x + threadIdx.x;
    if (row < ROW)
        for (int col = 0; col < COL; col++)
            c[row * COL + col] = a[row * COL + col] + b[row * COL + col];
}

// (3) 2D 그리드 + 1D 블록
__global__ void matAdd_G2D_B1D(float *a, float *b, float *c)
{
    int col = blockIdx.x * blockDim.x + threadIdx.x;
    int row = blockIdx.y;
    if (col < COL)
        c[row * COL + col] = a[row * COL + col] + b[row * COL + col];
}

// (4) 2D/2D, x → col
__global__ void matAdd_2D_xCol(float *a, float *b, float *c)
{
    int col = blockIdx.x * blockDim.x + threadIdx.x;
    int row = blockIdx.y * blockDim.y + threadIdx.y;
    if (row < ROW && col < COL)
        c[row * COL + col] = a[row * COL + col] + b[row * COL + col];
}

// (5) 2D/2D, x → row
__global__ void matAdd_2D_xRow(float *a, float *b, float *c)
{
    int row = blockIdx.x * blockDim.x + threadIdx.x;
    int col = blockIdx.y * blockDim.y + threadIdx.y;
    if (row < ROW && col < COL)
        c[row * COL + col] = a[row * COL + col] + b[row * COL + col];
}

// (6) 2D 그리드 · 2D 블록의 전역 1D 번호 (lec 의 GRID_2D_TID 매크로를 풀어 쓴 것)
__global__ void matAdd_2D_tid(float *a, float *b, float *c)
{
    int bID = blockIdx.y * gridDim.x + blockIdx.x;
    int tID = threadIdx.y * blockDim.x + threadIdx.x;
    int gID = bID * (blockDim.x * blockDim.y) + tID;
    if (gID < SIZE)
        c[gID] = a[gID] + b[gID];
}

int main(void)
{
    float *a, *b, *c, *hc, *da, *db, *dc;
    float ms;
    cudaEvent_t start, stop;

    a  = (float *)malloc(sizeof(float) * SIZE);
    b  = (float *)malloc(sizeof(float) * SIZE);
    c  = (float *)malloc(sizeof(float) * SIZE);
    hc = (float *)malloc(sizeof(float) * SIZE);
    for (int i = 0; i < SIZE; i++) {
        a[i] = rand() % 10;
        b[i] = rand() % 10;
        hc[i] = a[i] + b[i];
    }

    cudaMalloc(&da, sizeof(float) * SIZE);
    cudaMalloc(&db, sizeof(float) * SIZE);
    cudaMalloc(&dc, sizeof(float) * SIZE);
    cudaMemcpy(da, a, sizeof(float) * SIZE, cudaMemcpyHostToDevice);
    cudaMemcpy(db, b, sizeof(float) * SIZE, cudaMemcpyHostToDevice);
    cudaEventCreate(&start);
    cudaEventCreate(&stop);

    int T = 256;
    dim3 block2D(32, 8, 1);
    dim3 gridColLoop(ceil((float)COL / T));                                       // (1)
    dim3 gridRowLoop(ceil((float)ROW / T));                                       // (2)
    dim3 gridG2D_B1D(ceil((float)COL / T), ROW);                                  // (3)
    dim3 gridXCol(ceil((float)COL / block2D.x), ceil((float)ROW / block2D.y));    // (4) x 가 COL
    dim3 gridXRow(ceil((float)ROW / block2D.x), ceil((float)COL / block2D.y));    // (5) x 가 ROW
    dim3 grid1Dlike(ceil((float)SIZE / (block2D.x * block2D.y)), 1);              // (6) 블록 수만 맞으면 됨
    const char *label[6] = {"(1) colLoop  1D/1D", "(2) rowLoop  1D/1D", "(3) 2D grid, 1D block",
                            "(4) 2D/2D x -> col", "(5) 2D/2D x -> row", "(6) 2D/2D global tid"};

    matAdd_2D_xCol <<<gridXCol, block2D>>> (da, db, dc);     // 워밍업
    cudaDeviceSynchronize();

    for (int v = 0; v < 6; v++) {
        cudaMemset(dc, 0, sizeof(float) * SIZE);
        cudaEventRecord(start);
        if (v == 0) matAdd_colLoop <<<gridColLoop, T>>> (da, db, dc);
        if (v == 1) matAdd_rowLoop <<<gridRowLoop, T>>> (da, db, dc);
        if (v == 2) matAdd_G2D_B1D <<<gridG2D_B1D, T>>> (da, db, dc);
        if (v == 3) matAdd_2D_xCol <<<gridXCol, block2D>>> (da, db, dc);
        if (v == 4) matAdd_2D_xRow <<<gridXRow, block2D>>> (da, db, dc);
        if (v == 5) matAdd_2D_tid  <<<grid1Dlike, block2D>>> (da, db, dc);
        cudaEventRecord(stop);
        cudaEventSynchronize(stop);
        cudaEventElapsedTime(&ms, start, stop);
        cudaMemcpy(c, dc, sizeof(float) * SIZE, cudaMemcpyDeviceToHost);
        printf("%-22s %9.3f ms  %s\n", label[v], ms,
               memcmp(c, hc, sizeof(float) * SIZE) == 0 ? "OK" : "WRONG");
    }

    cudaEventDestroy(start);
    cudaEventDestroy(stop);
    cudaFree(da); cudaFree(db); cudaFree(dc);
    free(a); free(b); free(c); free(hc);
    return 0;
}
