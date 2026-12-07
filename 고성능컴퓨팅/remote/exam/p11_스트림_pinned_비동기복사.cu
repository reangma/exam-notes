// P11 [스트림 + pinned memory] 복사와 커널 겹치기
// 문제: lec11_03 의 myKernel 로 ARRAY_SIZE 개를 처리하면서 네 가지 시간을 이벤트로 재라.
//   (1) pageable(malloc) 메모리 + cudaMemcpy + 커널 (스트림 1개)
//   (2) pinned(cudaMallocHost) 메모리 + cudaMemcpy + 커널 (스트림 1개)
//   (3) pinned + NUM_STREAM 개 스트림, 단계별 루프 3개 (H→D 전부 → 커널 전부 → D→H 전부) = lec11_03
//   (4) pinned + NUM_STREAM 개 스트림, 스트림별 루프 1개 (스트림 i: H→D → 커널 → D→H)
//   모든 방식의 결과가 CPU 결과와 같은지도 확인하라.
// 포인트: cudaMemcpyAsync 는 pinned 메모리여야 진짜 비동기. 청크 크기 = ARRAY_SIZE / NUM_STREAM.
// ── 서버 (리눅스) 명령 ─────────────────────────────────────────────
//  간단히 : ~/hpc/run.sh exam/p11_스트림_pinned_비동기복사.cu
//  직접   : cd ~/hpc/exam
//           nvcc -o p11_스트림_pinned_비동기복사 p11_스트림_pinned_비동기복사.cu
//           sbatch ~/hpc/job_gpu.sh ./p11_스트림_pinned_비동기복사      ← 끝날 때까지 기다림
//           cat p11_스트림_pinned_비동기복사.log      ← 출력 (에러는 cat job_stderr.*.log)
//           (sbatch 없는 GPU PC 면 그냥 ./p11_스트림_pinned_비동기복사)
// ──────────────────────────────────────────────────────────────────
#include "cuda_runtime.h"
#include "device_launch_parameters.h"
#include <stdio.h>
#include <stdlib.h>
#include <string.h>

#define NUM_BLOCK  (32 * 1024)
#define NUM_THREAD 1024
#define ARRAY_SIZE (NUM_BLOCK * NUM_THREAD)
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

cudaEvent_t evStart, evStop;
void tic(void) { cudaEventRecord(evStart); }
float toc(void)
{
    float ms;
    cudaDeviceSynchronize();             // 모든 스트림이 끝난 뒤에
    cudaEventRecord(evStop);
    cudaEventSynchronize(evStop);
    cudaEventElapsedTime(&ms, evStart, evStop);
    return ms;
}

int main(void)
{
    size_t memsize = sizeof(int) * ARRAY_SIZE;
    int chunk = ARRAY_SIZE / NUM_STREAM;
    int *pIn, *pOut;          // pageable
    int *in, *out;            // pinned
    int *ref, *dIn, *dOut;
    cudaStream_t stream[NUM_STREAM];

    pIn  = (int *)malloc(memsize);
    pOut = (int *)malloc(memsize);
    ref  = (int *)malloc(memsize);
    cudaMallocHost(&in, memsize);
    cudaMallocHost(&out, memsize);
    cudaMalloc(&dIn, memsize);
    cudaMalloc(&dOut, memsize);
    cudaEventCreate(&evStart);
    cudaEventCreate(&evStop);
    for (int i = 0; i < NUM_STREAM; i++)
        cudaStreamCreate(&stream[i]);

    for (int i = 0; i < ARRAY_SIZE; i++) {
        pIn[i] = in[i] = rand() % 10;
        ref[i] = (WORK_LOAD * 5 * pIn[i]) % 10;   // CPU 정답 (루프를 닫힌 식으로: 256*5 는 10 의 배수라 전부 0)
    }
    // 정답이 전부 0 이라 '안 써도 맞는' 상황을 막기 위해 결과 버퍼를 -1(0xFF..) 로 채워 두고 시작

    // (1) pageable
    cudaMemset(dOut, 0xFF, memsize);
    tic();
    cudaMemcpy(dIn, pIn, memsize, cudaMemcpyHostToDevice);
    myKernel <<<NUM_BLOCK, NUM_THREAD>>> (dIn, dOut);
    cudaMemcpy(pOut, dOut, memsize, cudaMemcpyDeviceToHost);
    printf("(1) pageable, 1 stream        : %9.3f ms  %s\n", toc(), memcmp(pOut, ref, memsize) == 0 ? "OK" : "WRONG");

    // (2) pinned, 스트림 1개
    memset(out, 0xFF, memsize);
    cudaMemset(dOut, 0xFF, memsize);
    tic();
    cudaMemcpy(dIn, in, memsize, cudaMemcpyHostToDevice);
    myKernel <<<NUM_BLOCK, NUM_THREAD>>> (dIn, dOut);
    cudaMemcpy(out, dOut, memsize, cudaMemcpyDeviceToHost);
    printf("(2) pinned, 1 stream          : %9.3f ms  %s\n", toc(), memcmp(out, ref, memsize) == 0 ? "OK" : "WRONG");

    // (3) pinned, 단계별 루프 (lec11_03)
    memset(out, 0xFF, memsize);
    cudaMemset(dOut, 0xFF, memsize);
    tic();
    for (int i = 0; i < NUM_STREAM; i++)
        cudaMemcpyAsync(dIn + chunk * i, in + chunk * i, sizeof(int) * chunk, cudaMemcpyHostToDevice, stream[i]);
    for (int i = 0; i < NUM_STREAM; i++)
        myKernel <<<NUM_BLOCK / NUM_STREAM, NUM_THREAD, 0, stream[i]>>> (dIn + chunk * i, dOut + chunk * i);
    for (int i = 0; i < NUM_STREAM; i++)
        cudaMemcpyAsync(out + chunk * i, dOut + chunk * i, sizeof(int) * chunk, cudaMemcpyDeviceToHost, stream[i]);
    printf("(3) %d streams, by stage      : %9.3f ms  %s\n", NUM_STREAM, toc(), memcmp(out, ref, memsize) == 0 ? "OK" : "WRONG");

    // (4) pinned, 스트림별 루프
    memset(out, 0xFF, memsize);
    cudaMemset(dOut, 0xFF, memsize);
    tic();
    for (int i = 0; i < NUM_STREAM; i++) {
        int offset = chunk * i;
        cudaMemcpyAsync(dIn + offset, in + offset, sizeof(int) * chunk, cudaMemcpyHostToDevice, stream[i]);
        myKernel <<<NUM_BLOCK / NUM_STREAM, NUM_THREAD, 0, stream[i]>>> (dIn + offset, dOut + offset);
        cudaMemcpyAsync(out + offset, dOut + offset, sizeof(int) * chunk, cudaMemcpyDeviceToHost, stream[i]);
    }
    printf("(4) %d streams, by stream     : %9.3f ms  %s\n", NUM_STREAM, toc(), memcmp(out, ref, memsize) == 0 ? "OK" : "WRONG");

    for (int i = 0; i < NUM_STREAM; i++)
        cudaStreamDestroy(stream[i]);
    cudaEventDestroy(evStart);
    cudaEventDestroy(evStop);
    cudaFreeHost(in); cudaFreeHost(out);
    cudaFree(dIn); cudaFree(dOut);
    free(pIn); free(pOut); free(ref);
    return 0;
}
