// [문제 코드] // TODO 자리를 채워라. 데이터 준비·CPU 정답·OK/WRONG 검사는 이미 있다. 정답: exam/p02_행렬덧셈_레이아웃5가지.cu
// P02 [레이아웃 비교] 행렬 덧셈을 5가지 스레드 레이아웃으로 실행하고 시간 비교
// 문제: ROW×COL = 4096×4096 float 행렬 덧셈을 아래 5가지로 각각 실행하고
//       커널 시간(이벤트)과 정답 여부를 한 줄씩 출력하라.
//   (1) 1D 그리드 + 1D 블록, 스레드 하나가 원소 하나 (index = 전역 번호)
//   (2) 1D 그리드 + 1D 블록, 스레드 하나가 열 하나를 for 로 (lec05_03)
//   (3) 2D 그리드 + 1D 블록 (lec05_04)
//   (4) 2D 그리드 + 2D 블록, x → col (lec05_05)
//   (5) 2D 그리드 + 2D 블록, x → row (coalescing 깨짐)
// ── 서버 (리눅스) 명령 ─────────────────────────────────────────────
//  간단히 : ~/hpc/run.sh exam/q/p02_행렬덧셈_레이아웃5가지.cu
//  직접   : cd ~/hpc/exam/q
//           nvcc -o p02_행렬덧셈_레이아웃5가지 p02_행렬덧셈_레이아웃5가지.cu
//           sbatch ~/hpc/job_gpu.sh ./p02_행렬덧셈_레이아웃5가지      ← 끝날 때까지 기다림
//           cat p02_행렬덧셈_레이아웃5가지.log      ← 출력 (에러는 cat job_stderr.*.log)
//           (sbatch 없는 GPU PC 면 그냥 ./p02_행렬덧셈_레이아웃5가지)
// ──────────────────────────────────────────────────────────────────
#include "cuda_runtime.h"
#include "device_launch_parameters.h"
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
#include <math.h>

#define ROW_SIZE 4096
#define COL_SIZE 4096
#define MAT_SIZE (ROW_SIZE * COL_SIZE)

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

// (1) 원소 하나 = 스레드 하나, 1D
__global__ void add1D(float *a, float *b, float *c)
{
    // TODO: index = 전역 번호, 범위 검사
}

// (2) 스레드 하나가 열(col) 하나 전체
__global__ void addColLoop(float *a, float *b, float *c)
{
    // TODO: col = 전역 번호, row 를 for 로 돌며 c[row][col]
}

// (3) 2D 그리드 + 1D 블록 : row = blockIdx.y
__global__ void add2DGrid1DBlock(float *a, float *b, float *c)
{
    // TODO: col 은 x 축, row 는 blockIdx.y
}

// (4) 2D + 2D, x → col
__global__ void add2D_xcol(float *a, float *b, float *c)
{
    // TODO: x → col, y → row
}

// (5) 2D + 2D, x → row
__global__ void add2D_xrow(float *a, float *b, float *c)
{
    // TODO: x → row, y → col
}

float *c, *hc, *dc;
size_t memsize = sizeof(float) * MAT_SIZE;

void report(const char *label, float ms)
{
    cudaMemcpy(c, dc, memsize, cudaMemcpyDeviceToHost);
    printf("%-36s %9.3f ms  %s\n", label, ms, memcmp(c, hc, memsize) == 0 ? "OK" : "WRONG");
    cudaMemset(dc, 0, memsize);              // 다음 방식 검사를 위해 지움
}

int main(void)
{
    float *a, *b, *da, *db;

    a  = (float *)malloc(memsize);
    b  = (float *)malloc(memsize);
    c  = (float *)malloc(memsize);
    hc = (float *)malloc(memsize);
    for (int i = 0; i < MAT_SIZE; i++) {
        a[i] = rand() % 10;
        b[i] = rand() % 10;
    }
    for (int i = 0; i < MAT_SIZE; i++)
        hc[i] = a[i] + b[i];

    cudaMalloc(&da, memsize);
    cudaMalloc(&db, memsize);
    cudaMalloc(&dc, memsize);
    cudaMemcpy(da, a, memsize, cudaMemcpyHostToDevice);
    cudaMemcpy(db, b, memsize, cudaMemcpyHostToDevice);
    cudaMemset(dc, 0, memsize);
    cudaEventCreate(&evStart);
    cudaEventCreate(&evStop);

    add1D <<<1, 32>>> (da, db, dc);           // 워밍업 (첫 커널의 초기화 시간 제외)
    cudaDeviceSynchronize();
    cudaMemset(dc, 0, memsize);

    {   // (1)
        dim3 block(256, 1, 1);
        dim3 grid(1, 1, 1);   // TODO
        tic(); add1D <<<grid, block>>> (da, db, dc);
        report("(1) 1D grid + 1D block, 1 elem", toc());
    }
    {   // (2)
        dim3 block(32, 1, 1);
        dim3 grid(1, 1, 1);   // TODO
        tic(); addColLoop <<<grid, block>>> (da, db, dc);
        report("(2) 1D grid + 1D block, col loop", toc());
    }
    {   // (3)
        dim3 block(32, 1, 1);
        dim3 grid(1, 1, 1);   // TODO
        tic(); add2DGrid1DBlock <<<grid, block>>> (da, db, dc);
        report("(3) 2D grid + 1D block", toc());
    }
    {   // (4)
        dim3 block(32, 32, 1);
        dim3 grid(1, 1, 1);   // TODO
        tic(); add2D_xcol <<<grid, block>>> (da, db, dc);
        report("(4) 2D grid + 2D block, x -> col", toc());
    }
    {   // (5)
        dim3 block(32, 32, 1);
        dim3 grid(1, 1, 1);   // TODO: 그리드 x 축이 무엇을 덮는가?
        tic(); add2D_xrow <<<grid, block>>> (da, db, dc);
        report("(5) 2D grid + 2D block, x -> row", toc());
    }

    cudaEventDestroy(evStart);
    cudaEventDestroy(evStop);
    cudaFree(da); cudaFree(db); cudaFree(dc);
    free(a); free(b); free(c); free(hc);
    return 0;
}
