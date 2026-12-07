// lec11_04: 이벤트로 단일/다중 스트림 시간 측정
// 할당·초기화 부분은 lec11_03.cu 와 동일하게 채움
// ── 서버 (리눅스) 명령 ─────────────────────────────────────────────
//  간단히 : ~/hpc/run.sh final/lec11_04.cu
//  직접   : cd ~/hpc/final
//           nvcc -o lec11_04 lec11_04.cu
//           sbatch ~/hpc/job_gpu.sh ./lec11_04      ← 끝날 때까지 기다림
//           cat lec11_04.log      ← 출력 (에러는 cat job_stderr.*.log)
//           (sbatch 없는 GPU PC 면 그냥 ./lec11_04)
// ──────────────────────────────────────────────────────────────────

#include "cuda_runtime.h"
#include "device_launch_parameters.h"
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
    float time;
    cudaEvent_t start_ss, stop_ss, start_ms[NUM_STREAM], stop_ms[NUM_STREAM];   // 이벤트 선언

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

    // 1. 단일 스트림
    cudaEventCreate(&start_ss);
    cudaEventCreate(&stop_ss);
    cudaEventRecord(start_ss);                 // NULL 스트림에 start_ss 기록
    cudaMemcpy(dIn, in, sizeof(int) * ARRAY_SIZE, cudaMemcpyHostToDevice);
    myKernel <<< NUM_BLOCK, NUM_THREAD >>> (dIn, dOut);
    cudaMemcpy(out, dOut, sizeof(int) * ARRAY_SIZE, cudaMemcpyDeviceToHost);
    cudaEventRecord(stop_ss);                  // NULL 스트림에 stop_ss 기록
    cudaDeviceSynchronize();                   // cudaEventSynchronize(stop_ss) 를 써도 됨
    cudaEventElapsedTime(&time, start_ss, stop_ss);
    printf("Single stream : %f ms\n", time);
    cudaEventDestroy(start_ss);
    cudaEventDestroy(stop_ss);

    // 2. 다중 스트림
    cudaStream_t stream[NUM_STREAM];
    for (int i = 0; i < NUM_STREAM; i++) {
        cudaStreamCreate(&stream[i]);
        cudaEventCreate(&start_ms[i]);
        cudaEventCreate(&stop_ms[i]);
    }

    int chunkSize = ARRAY_SIZE / NUM_STREAM;

    for (int i = 0; i < NUM_STREAM; i++) {
        int offset = chunkSize * i;
        cudaEventRecord(start_ms[i], stream[i]);   // stream[i]에 start_ms[i] 기록
        cudaMemcpyAsync(dIn + offset, in + offset, sizeof(int) * chunkSize, cudaMemcpyHostToDevice, stream[i]);
    }
    for (int i = 0; i < NUM_STREAM; i++) {
        int offset = chunkSize * i;
        myKernel <<< NUM_BLOCK / NUM_STREAM, NUM_THREAD, 0, stream[i] >>> (dIn + offset, dOut + offset);
    }
    for (int i = 0; i < NUM_STREAM; i++) {
        int offset = chunkSize * i;
        cudaMemcpyAsync(out + offset, dOut + offset, sizeof(int) * chunkSize, cudaMemcpyDeviceToHost, stream[i]);
        cudaEventRecord(stop_ms[i], stream[i]);    // stream[i]에 stop_ms[i] 기록
    }
    cudaDeviceSynchronize();

    for (int i = 0; i < NUM_STREAM; i++) {
        cudaEventElapsedTime(&time, start_ms[i], stop_ms[i]);
        printf("Multiple stream[%d] : %f ms\n", i, time);
        cudaEventDestroy(start_ms[i]);
        cudaEventDestroy(stop_ms[i]);
        cudaStreamDestroy(stream[i]);
    }

    cudaFreeHost(in);
    cudaFreeHost(out);
    cudaFree(dIn);
    cudaFree(dOut);
    return 0;
}
