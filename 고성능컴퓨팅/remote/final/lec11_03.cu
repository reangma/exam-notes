// lec11_03: 단일 스트림 vs 다중 스트림 + pinned memory (cudaMallocHost, cudaMemcpyAsync)
// ── 서버 (리눅스) 명령 ─────────────────────────────────────────────
//  간단히 : ~/hpc/run.sh final/lec11_03.cu
//  직접   : cd ~/hpc/final
//           nvcc -o lec11_03 lec11_03.cu
//           sbatch ~/hpc/job_gpu.sh ./lec11_03      ← 끝날 때까지 기다림
//           cat lec11_03.log      ← 출력 (에러는 cat job_stderr.*.log)
//           (sbatch 없는 GPU PC 면 그냥 ./lec11_03)
// ──────────────────────────────────────────────────────────────────

#include "cuda_runtime.h"
#include "device_launch_parameters.h"
#include <time.h>
#include <stdio.h>
#include <stdlib.h>
#include <string.h>

#define NUM_BLOCK  128*1024
#define NUM_THREAD 1024
#define ARRAY_SIZE NUM_BLOCK*NUM_THREAD
#define NUM_STREAM 4
#define WORK_LOAD  256

__global__ void myKernel(int *_in, int *_out)
{
    int tID = (blockIdx.x * blockDim.x) + threadIdx.x;
    int temp = 0;
    int in = _in[tID];
    for (int i = 0; i < WORK_LOAD; i++)
        temp = (temp + in * 5) % 10;
    _out[tID] = temp;
}

int main(void)
{
    int *in = NULL, *out = NULL, *dIn = NULL, *dOut = NULL;
    clock_t start, end;

    // 호스트에 pinned memory 할당
    cudaMallocHost(&in, sizeof(int) * ARRAY_SIZE);
    memset(in, 0, sizeof(int) * ARRAY_SIZE);
    cudaMallocHost(&out, sizeof(int) * ARRAY_SIZE);
    memset(out, 0, sizeof(int) * ARRAY_SIZE);

    // 디바이스에 global memory 할당
    cudaMalloc(&dIn, sizeof(int) * ARRAY_SIZE);
    cudaMemset(dIn, 0, sizeof(int) * ARRAY_SIZE);
    cudaMalloc(&dOut, sizeof(int) * ARRAY_SIZE);
    cudaMemset(dOut, 0, sizeof(int) * ARRAY_SIZE);

    for (int i = 0; i < ARRAY_SIZE; i++)
        in[i] = rand() % 10;

    // 1. 단일 스트림(NULL 스트림) → 순차 실행
    start = clock();
    cudaMemcpy(dIn, in, sizeof(int) * ARRAY_SIZE, cudaMemcpyHostToDevice);
    myKernel <<< NUM_BLOCK, NUM_THREAD >>> (dIn, dOut);
    cudaMemcpy(out, dOut, sizeof(int) * ARRAY_SIZE, cudaMemcpyDeviceToHost);
    cudaDeviceSynchronize();
    end = clock();
    printf("Single stream: %f ms\n", (double)(end - start) * 1000.0 / CLOCKS_PER_SEC);

    // 2. 다중 스트림(non-NULL 스트림) → 동시 실행
    cudaStream_t stream[NUM_STREAM];
    for (int i = 0; i < NUM_STREAM; i++)
        cudaStreamCreate(&stream[i]);

    int chunkSize = ARRAY_SIZE / NUM_STREAM;   // 스트림마다 처리할 데이터 크기

    start = clock();
    // 비동기 메모리 복사 (H → D)
    for (int i = 0; i < NUM_STREAM; i++) {
        int offset = chunkSize * i;
        cudaMemcpyAsync(dIn + offset, in + offset, sizeof(int) * chunkSize, cudaMemcpyHostToDevice, stream[i]);
    }
    // 비동기 커널 실행
    for (int i = 0; i < NUM_STREAM; i++) {
        int offset = chunkSize * i;
        myKernel <<< NUM_BLOCK / NUM_STREAM, NUM_THREAD, 0, stream[i] >>> (dIn + offset, dOut + offset);
    }
    // 비동기 메모리 복사 (D → H)
    for (int i = 0; i < NUM_STREAM; i++) {
        int offset = chunkSize * i;
        cudaMemcpyAsync(out + offset, dOut + offset, sizeof(int) * chunkSize, cudaMemcpyDeviceToHost, stream[i]);
    }
    cudaDeviceSynchronize();   // 모든 스트림의 모든 task가 끝날 때까지 대기
    end = clock();
    printf("Multiple stream: %f ms\n", (double)(end - start) * 1000.0 / CLOCKS_PER_SEC);

    for (int i = 0; i < NUM_STREAM; i++)
        cudaStreamDestroy(stream[i]);

    cudaFreeHost(in);    // pinned memory 해제
    cudaFreeHost(out);
    cudaFree(dIn);
    cudaFree(dOut);
    return 0;
}
