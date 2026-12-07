// P08 [2D 인덱싱 + atomic + shared] 이미지 히스토그램
// 문제: H×W = 4000×3000 int 이미지 (값 0~255) 의 히스토그램 (bin 256개) 을 구하라.
//       블록 (32, 8), 그리드는 올림. x → col.
//   (1) global hist 에 바로 atomicAdd
//   (2) 블록마다 shared hist[256] 에 atomicAdd 후, 블록 끝에 global 로 합치기
// 포인트: 블록 스레드 수(256) 와 bin 수(256) 가 같지 않아도 되도록 for 로 초기화/합치기.
// ── 서버 (리눅스) 명령 ─────────────────────────────────────────────
//  간단히 : ~/hpc/run.sh exam/p08_히스토그램_shared_atomic.cu
//  직접   : cd ~/hpc/exam
//           nvcc -o p08_히스토그램_shared_atomic p08_히스토그램_shared_atomic.cu
//           sbatch ~/hpc/job_gpu.sh ./p08_히스토그램_shared_atomic      ← 끝날 때까지 기다림
//           cat p08_히스토그램_shared_atomic.log      ← 출력 (에러는 cat job_stderr.*.log)
//           (sbatch 없는 GPU PC 면 그냥 ./p08_히스토그램_shared_atomic)
// ──────────────────────────────────────────────────────────────────
#include "cuda_runtime.h"
#include "device_launch_parameters.h"
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
#include <math.h>

#define H 4000
#define W 3000
#define NUM_BIN 256

__global__ void histGlobal(int *img, int *hist)
{
    int col = (blockIdx.x * blockDim.x) + threadIdx.x;
    int row = (blockIdx.y * blockDim.y) + threadIdx.y;
    if ((row < H) && (col < W))
        atomicAdd(&hist[img[row * W + col]], 1);
}

__global__ void histShared(int *img, int *hist)
{
    __shared__ int sh[NUM_BIN];
    int col = (blockIdx.x * blockDim.x) + threadIdx.x;
    int row = (blockIdx.y * blockDim.y) + threadIdx.y;
    int tid = threadIdx.y * blockDim.x + threadIdx.x;     // 블록 안 1D 번호
    int nThreads = blockDim.x * blockDim.y;

    for (int b = tid; b < NUM_BIN; b += nThreads)         // 1) shared 초기화
        sh[b] = 0;
    __syncthreads();

    if ((row < H) && (col < W))                           // 2) 블록 안에서 세기
        atomicAdd(&sh[img[row * W + col]], 1);
    __syncthreads();

    for (int b = tid; b < NUM_BIN; b += nThreads)         // 3) global 로 합치기
        if (sh[b] > 0)
            atomicAdd(&hist[b], sh[b]);
}

int main(void)
{
    int *img, *hist, *hHist, *dImg, *dHist;
    float ms;
    cudaEvent_t start, stop;

    img   = (int *)malloc(sizeof(int) * H * W);
    hist  = (int *)malloc(sizeof(int) * NUM_BIN);
    hHist = (int *)malloc(sizeof(int) * NUM_BIN);
    memset(hHist, 0, sizeof(int) * NUM_BIN);
    for (int i = 0; i < H * W; i++) {
        img[i] = rand() % 256;
        hHist[img[i]]++;
    }

    cudaMalloc(&dImg, sizeof(int) * H * W);
    cudaMalloc(&dHist, sizeof(int) * NUM_BIN);
    cudaMemcpy(dImg, img, sizeof(int) * H * W, cudaMemcpyHostToDevice);
    cudaEventCreate(&start);
    cudaEventCreate(&stop);

    dim3 block(32, 8, 1);
    dim3 grid(ceil((float)W / block.x), ceil((float)H / block.y), 1);

    for (int v = 0; v < 2; v++) {
        cudaMemset(dHist, 0, sizeof(int) * NUM_BIN);
        cudaEventRecord(start);
        if (v == 0) histGlobal <<<grid, block>>> (dImg, dHist);
        else        histShared <<<grid, block>>> (dImg, dHist);
        cudaEventRecord(stop);
        cudaEventSynchronize(stop);
        cudaEventElapsedTime(&ms, start, stop);
        cudaMemcpy(hist, dHist, sizeof(int) * NUM_BIN, cudaMemcpyDeviceToHost);
        printf("%s : %9.3f ms  %s\n", v == 0 ? "(1) global atomic" : "(2) shared atomic",
               ms, memcmp(hist, hHist, sizeof(int) * NUM_BIN) == 0 ? "OK" : "WRONG");
    }
    printf("hist[0] = %d, hist[255] = %d (평균 %d 근처)\n", hist[0], hist[255], H * W / NUM_BIN);

    cudaEventDestroy(start);
    cudaEventDestroy(stop);
    cudaFree(dImg); cudaFree(dHist);
    free(img); free(hist); free(hHist);
    return 0;
}
