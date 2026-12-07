// P05 [2D + shared + coalescing] 행렬 전치 (정사각형이 아니고 블록 크기의 배수도 아님)
// 문제: ROWS×COLS = 3000×5000 float 행렬 in 을 전치해 out (COLS×ROWS) 에 저장하라.
//   (1) naive, x → in 의 col  : 읽기는 coalesced, 쓰기는 stride ROWS
//   (2) naive, x → in 의 row  : 쓰기는 coalesced, 읽기는 stride COLS
//   (3) shared tile 32×32     : 읽기/쓰기 모두 coalesced (블록 안에서 shared 로 뒤집기)
//   (4) shared tile 32×33     : (3) + 패딩으로 shared memory bank conflict 제거
//   네 방식의 커널 시간(이벤트)과 정답 여부를 출력하라.
// ── 서버 (리눅스) 명령 ─────────────────────────────────────────────
//  간단히 : ~/hpc/run.sh exam/p05_행렬전치_naive_shared_패딩.cu
//  직접   : cd ~/hpc/exam
//           nvcc -o p05_행렬전치_naive_shared_패딩 p05_행렬전치_naive_shared_패딩.cu
//           sbatch ~/hpc/job_gpu.sh ./p05_행렬전치_naive_shared_패딩      ← 끝날 때까지 기다림
//           cat p05_행렬전치_naive_shared_패딩.log      ← 출력 (에러는 cat job_stderr.*.log)
//           (sbatch 없는 GPU PC 면 그냥 ./p05_행렬전치_naive_shared_패딩)
// ──────────────────────────────────────────────────────────────────
#include "cuda_runtime.h"
#include "device_launch_parameters.h"
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
#include <math.h>

#define ROWS 3000
#define COLS 5000
#define TILE 32

// (1) x → col : in[row][col] 을 out[col][row] 로
__global__ void transposeNaiveRead(float *in, float *out)
{
    int col = (blockIdx.x * blockDim.x) + threadIdx.x;
    int row = (blockIdx.y * blockDim.y) + threadIdx.y;
    if ((row < ROWS) && (col < COLS))
        out[col * ROWS + row] = in[row * COLS + col];
}

// (2) x → row : 이웃 스레드가 out 의 이웃 칸에 쓴다
__global__ void transposeNaiveWrite(float *in, float *out)
{
    int row = (blockIdx.x * blockDim.x) + threadIdx.x;
    int col = (blockIdx.y * blockDim.y) + threadIdx.y;
    if ((row < ROWS) && (col < COLS))
        out[col * ROWS + row] = in[row * COLS + col];
}

// (3) shared memory 타일 (패딩 없음)
__global__ void transposeShared(float *in, float *out)
{
    __shared__ float tile[TILE][TILE];

    int col = blockIdx.x * TILE + threadIdx.x;          // in 기준 좌표
    int row = blockIdx.y * TILE + threadIdx.y;
    if ((row < ROWS) && (col < COLS))
        tile[threadIdx.y][threadIdx.x] = in[row * COLS + col];   // 가로로 읽기 (coalesced)

    __syncthreads();                                    // 타일이 다 찰 때까지 대기

    int outRow = blockIdx.x * TILE + threadIdx.y;       // out 기준 좌표: 블록 위치도 뒤집힘
    int outCol = blockIdx.y * TILE + threadIdx.x;
    if ((outRow < COLS) && (outCol < ROWS))
        out[outRow * ROWS + outCol] = tile[threadIdx.x][threadIdx.y];  // 가로로 쓰기 (coalesced)
}

// (4) 패딩: 한 열을 읽을 때 32개 스레드가 서로 다른 bank 에 접근
__global__ void transposeSharedPad(float *in, float *out)
{
    __shared__ float tile[TILE][TILE + 1];

    int col = blockIdx.x * TILE + threadIdx.x;
    int row = blockIdx.y * TILE + threadIdx.y;
    if ((row < ROWS) && (col < COLS))
        tile[threadIdx.y][threadIdx.x] = in[row * COLS + col];

    __syncthreads();

    int outRow = blockIdx.x * TILE + threadIdx.y;
    int outCol = blockIdx.y * TILE + threadIdx.x;
    if ((outRow < COLS) && (outCol < ROWS))
        out[outRow * ROWS + outCol] = tile[threadIdx.x][threadIdx.y];
}

cudaEvent_t evStart, evStop;
void tic(void) { cudaEventRecord(evStart); }
float toc(void)
{
    float ms;
    cudaEventRecord(evStop);
    cudaEventSynchronize(evStop);
    cudaEventElapsedTime(&ms, evStart, evStop);
    return ms;
}

float *out, *hOut, *dOut;
size_t memsize = sizeof(float) * ROWS * COLS;

void report(const char *label, float ms)
{
    cudaMemcpy(out, dOut, memsize, cudaMemcpyDeviceToHost);
    printf("%-28s %9.3f ms  %s\n", label, ms, memcmp(out, hOut, memsize) == 0 ? "OK" : "WRONG");
    cudaMemset(dOut, 0, memsize);
}

int main(void)
{
    float *in, *dIn;

    in   = (float *)malloc(memsize);
    out  = (float *)malloc(memsize);
    hOut = (float *)malloc(memsize);
    for (int i = 0; i < ROWS * COLS; i++)
        in[i] = rand() % 100;

    for (int r = 0; r < ROWS; r++)                      // CPU 전치
        for (int c = 0; c < COLS; c++)
            hOut[c * ROWS + r] = in[r * COLS + c];

    cudaMalloc(&dIn, memsize);
    cudaMalloc(&dOut, memsize);
    cudaMemcpy(dIn, in, memsize, cudaMemcpyHostToDevice);
    cudaMemset(dOut, 0, memsize);
    cudaEventCreate(&evStart);
    cudaEventCreate(&evStop);

    dim3 block(TILE, TILE, 1);                                           // 1024 threads
    dim3 gridX2Col(ceil((float)COLS / TILE), ceil((float)ROWS / TILE), 1);  // x 축이 COLS 를 덮음
    dim3 gridX2Row(ceil((float)ROWS / TILE), ceil((float)COLS / TILE), 1);  // x 축이 ROWS 를 덮음

    transposeNaiveRead <<<gridX2Col, block>>> (dIn, dOut);   // 워밍업
    cudaDeviceSynchronize();
    cudaMemset(dOut, 0, memsize);

    tic(); transposeNaiveRead  <<<gridX2Col, block>>> (dIn, dOut); report("(1) naive, x -> col", toc());
    tic(); transposeNaiveWrite <<<gridX2Row, block>>> (dIn, dOut); report("(2) naive, x -> row", toc());
    tic(); transposeShared     <<<gridX2Col, block>>> (dIn, dOut); report("(3) shared 32x32", toc());
    tic(); transposeSharedPad  <<<gridX2Col, block>>> (dIn, dOut); report("(4) shared 32x33 (pad)", toc());

    cudaEventDestroy(evStart);
    cudaEventDestroy(evStop);
    cudaFree(dIn); cudaFree(dOut);
    free(in); free(out); free(hOut);
    return 0;
}
