// [문제 코드] // TODO 자리를 채워라. 데이터 준비·CPU 정답·OK/WRONG 검사는 이미 있다. 정답: exam/p07_배열합_atomic_트리리덕션.cu
// P07 [atomic + shared 리덕션] 배열 전체 합 구하기
// 문제: N = 2^24 개의 int (0~9) 의 합을 세 가지로 구하고 시간과 정답 여부를 출력하라.
//   (1) 모든 스레드가 global 변수 하나에 atomicAdd           → 2^24 번 충돌
//   (2) 블록마다 shared 변수에 atomicAdd, 블록 대표만 global 에 atomicAdd  (lec11_02 방식)
//   (3) 블록마다 shared 배열로 트리 리덕션, 블록 대표만 global 에 atomicAdd
// ── 서버 (리눅스) 명령 ─────────────────────────────────────────────
//  간단히 : ~/hpc/run.sh exam/q/p07_배열합_atomic_트리리덕션.cu
//  직접   : cd ~/hpc/exam/q
//           nvcc -o p07_배열합_atomic_트리리덕션 p07_배열합_atomic_트리리덕션.cu
//           sbatch ~/hpc/job_gpu.sh ./p07_배열합_atomic_트리리덕션      ← 끝날 때까지 기다림
//           cat p07_배열합_atomic_트리리덕션.log      ← 출력 (에러는 cat job_stderr.*.log)
//           (sbatch 없는 GPU PC 면 그냥 ./p07_배열합_atomic_트리리덕션)
// ──────────────────────────────────────────────────────────────────
#include "cuda_runtime.h"
#include "device_launch_parameters.h"
#include <stdio.h>
#include <stdlib.h>
#include <math.h>

#define N (1 << 24)
#define BLOCK 256

__global__ void sumAtomicGlobal(int *a, int *sum)
{
    // TODO: 모든 스레드가 global sum 에 atomicAdd
}

__global__ void sumAtomicShared(int *a, int *sum)
{
    // TODO: __shared__ int blockSum: 0 으로 초기화 → 블록 안 atomicAdd → 대표 스레드가 global 에 atomicAdd (__syncthreads 위치 주의)
}

__global__ void sumTree(int *a, int *sum)
{
    // TODO: __shared__ part[BLOCK] (범위 밖은 0) → stride 를 반씩 줄이는 트리 리덕션 → tid 0 이 atomicAdd
}

int main(void)
{
    int *a, *da, *dsum;
    int sum, hsum = 0;
    float ms;
    cudaEvent_t start, stop;

    a = (int *)malloc(sizeof(int) * N);
    for (int i = 0; i < N; i++) {
        a[i] = rand() % 10;
        hsum += a[i];
    }
    printf("CPU sum = %d\n", hsum);

    cudaMalloc(&da, sizeof(int) * N);
    cudaMalloc(&dsum, sizeof(int));
    cudaMemcpy(da, a, sizeof(int) * N, cudaMemcpyHostToDevice);
    cudaEventCreate(&start);
    cudaEventCreate(&stop);

    int numBlock = 1;   // TODO
    const char *label[3] = {"(1) atomic global", "(2) atomic shared", "(3) tree + atomic"};

    for (int v = 0; v < 3; v++) {
        cudaMemset(dsum, 0, sizeof(int));          // 매번 0 으로 초기화
        cudaEventRecord(start);
        if (v == 0) sumAtomicGlobal <<<numBlock, BLOCK>>> (da, dsum);
        if (v == 1) sumAtomicShared <<<numBlock, BLOCK>>> (da, dsum);
        if (v == 2) sumTree         <<<numBlock, BLOCK>>> (da, dsum);
        cudaEventRecord(stop);
        cudaEventSynchronize(stop);
        cudaEventElapsedTime(&ms, start, stop);
        cudaMemcpy(&sum, dsum, sizeof(int), cudaMemcpyDeviceToHost);
        printf("%-20s %9.3f ms  sum = %d  %s\n", label[v], ms, sum, sum == hsum ? "OK" : "WRONG");
    }

    cudaEventDestroy(start);
    cudaEventDestroy(stop);
    cudaFree(da); cudaFree(dsum);
    free(a);
    return 0;
}
