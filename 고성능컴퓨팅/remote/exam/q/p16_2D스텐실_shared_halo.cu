// [문제 코드] // TODO 자리를 채워라. 데이터 준비·CPU 정답·OK/WRONG 검사는 이미 있다. 정답: exam/p16_2D스텐실_shared_halo.cu
// P16 [2D + shared + halo] 5점 스텐실 (상하좌우 + 자기 자신의 합)
// 문제: H×W = 3001×4001 int 격자에서 out[r][c] = in[r][c] + in[r-1][c] + in[r+1][c] + in[r][c-1] + in[r][c+1]
//       (격자 밖은 0). 블록 16×16, 그리드 올림.
//   (1) global memory 에서 바로 5번 읽기
//   (2) (16+2)×(16+2) shared tile 에 본체 + 테두리(halo) 를 올린 뒤 계산
//   CPU 결과와 비교하고 커널 시간을 출력하라.
// 포인트: 크기가 16 의 배수가 아니므로 범위 밖 스레드도 tile 은 채우고(0), 쓰기만 막는다.
//         __syncthreads() 앞에서 return 하면 안 된다.
// ── 서버 (리눅스) 명령 ─────────────────────────────────────────────
//  간단히 : ~/hpc/run.sh exam/q/p16_2D스텐실_shared_halo.cu
//  직접   : cd ~/hpc/exam/q
//           nvcc -o p16_2D스텐실_shared_halo p16_2D스텐실_shared_halo.cu
//           sbatch ~/hpc/job_gpu.sh ./p16_2D스텐실_shared_halo      ← 끝날 때까지 기다림
//           cat p16_2D스텐실_shared_halo.log      ← 출력 (에러는 cat job_stderr.*.log)
//           (sbatch 없는 GPU PC 면 그냥 ./p16_2D스텐실_shared_halo)
// ──────────────────────────────────────────────────────────────────
#include "cuda_runtime.h"
#include "device_launch_parameters.h"
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
#include <math.h>

#define H 3001
#define W 4001
#define B 16

__device__ int get(int *in, int r, int c)
{
    return ((r >= 0) && (r < H) && (c >= 0) && (c < W)) ? in[r * W + c] : 0;
}

__global__ void stencilGlobal(int *in, int *out)
{
    // TODO: x → c, y → r, 범위 안이면 get() 5번으로 합
}

__global__ void stencilShared(int *in, int *out)
{
    // TODO: __shared__ tile[B+2][B+2]: 본체 tile[ty+1][tx+1], 블록 가장자리 스레드가 상하좌우 halo 를 get() 으로 채움 → __syncthreads → 쓰기만 범위 검사
}

int main(void)
{
    size_t memsize = sizeof(int) * H * W;
    int *in, *out, *ref, *dIn, *dOut;
    float ms;
    cudaEvent_t start, stop;

    in  = (int *)malloc(memsize);
    out = (int *)malloc(memsize);
    ref = (int *)malloc(memsize);
    for (int i = 0; i < H * W; i++) in[i] = rand() % 100;
    for (int r = 0; r < H; r++)
        for (int c = 0; c < W; c++) {
            int s = in[r * W + c];
            if (r > 0)     s += in[(r - 1) * W + c];
            if (r < H - 1) s += in[(r + 1) * W + c];
            if (c > 0)     s += in[r * W + c - 1];
            if (c < W - 1) s += in[r * W + c + 1];
            ref[r * W + c] = s;
        }

    cudaMalloc(&dIn, memsize);
    cudaMalloc(&dOut, memsize);
    cudaMemcpy(dIn, in, memsize, cudaMemcpyHostToDevice);
    cudaEventCreate(&start);
    cudaEventCreate(&stop);

    dim3 block(B, B, 1);
    dim3 grid(ceil((float)W / B), ceil((float)H / B), 1);
    printf("grid (%d, %d)  block (%d, %d)\n", grid.x, grid.y, block.x, block.y);

    for (int v = 0; v < 2; v++) {
        cudaMemset(dOut, 0, memsize);
        cudaEventRecord(start);
        if (v == 0) stencilGlobal <<<grid, block>>> (dIn, dOut);
        else        stencilShared <<<grid, block>>> (dIn, dOut);
        cudaEventRecord(stop);
        cudaEventSynchronize(stop);
        cudaEventElapsedTime(&ms, start, stop);
        cudaMemcpy(out, dOut, memsize, cudaMemcpyDeviceToHost);
        printf("%s : %9.3f ms  %s\n", v == 0 ? "(1) global" : "(2) shared",
               ms, memcmp(out, ref, memsize) == 0 ? "OK" : "WRONG");
    }

    cudaEventDestroy(start);
    cudaEventDestroy(stop);
    cudaFree(dIn); cudaFree(dOut);
    free(in); free(out); free(ref);
    return 0;
}
