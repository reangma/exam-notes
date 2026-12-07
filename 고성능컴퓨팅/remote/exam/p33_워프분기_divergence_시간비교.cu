// P33 [워프 분기 (warp divergence)] 같은 일을 분기 조건만 바꿔서 시간 비교
// 문제: N = 2^22 개 원소에 대해 짝수 그룹은 workA, 홀수 그룹은 workB 를 실행하는 커널을 세 가지로 만들어라.
//       (1) noBranch   : 분기 없음, 모두 workA                      (기준)
//       (2) divergent  : if (i % 2 == 0)          → 한 워프 안에 짝·홀 섞임 = 워프 분기 O
//       (3) warpUniform: if ((i / 32) % 2 == 0)   → 워프 단위로 같은 쪽   = 워프 분기 X
//       블록 256, 그리드 N / 256. 각 커널 시간을 측정하고 CPU 결과와 비교하라.
// 포인트: (2) 는 한 워프가 A 경로를 도는 동안 홀수 스레드가 쉬고, 그다음 B 경로를 도는 동안 짝수가 쉰다
//             → A + B 를 순서대로 실행 → (3) 보다 거의 두 배 느리다.
//         (3) 은 일 양은 (2) 와 같지만 워프 32개 스레드가 항상 같은 쪽 → 분기 비용 없음.
//         "워프 번호 = i / 32" (p04) 와 연결: 조건을 워프 단위로 맞추면 분기가 사라진다.
//         정수 연산만 써서 CPU 와 결과가 정확히 같다.
// ── 서버 (리눅스) 명령 ─────────────────────────────────────────────
//  간단히 : ~/hpc/run.sh exam/p33_워프분기_divergence_시간비교.cu
//  직접   : cd ~/hpc/exam
//           nvcc -o p33_워프분기_divergence_시간비교 p33_워프분기_divergence_시간비교.cu
//           sbatch ~/hpc/job_gpu.sh ./p33_워프분기_divergence_시간비교      ← 끝날 때까지 기다림
//           cat p33_워프분기_divergence_시간비교.log      ← 출력 (에러는 cat job_stderr.*.log)
//           (sbatch 없는 GPU PC 면 그냥 ./p33_워프분기_divergence_시간비교)
//  한글이 안 쳐지면 : ~/hpc/run.sh exam/p33_*.cu
// ──────────────────────────────────────────────────────────────────
#include "cuda_runtime.h"
#include "device_launch_parameters.h"
#include <stdio.h>
#include <stdlib.h>

#define N (1 << 22)
#define BLOCK 256
#define ITER 256

// CPU 와 GPU 둘 다에서 쓰는 함수 → __host__ __device__
__host__ __device__ unsigned int workA(unsigned int x)
{
    for (int i = 0; i < ITER; i++)
        x = x * 1664525u + 1013904223u;          // 곱셈·덧셈
    return x;
}

__host__ __device__ unsigned int workB(unsigned int x)
{
    for (int i = 0; i < ITER; i++) {
        x ^= x << 13;                            // 시프트·XOR (A 와 다른 명령어)
        x ^= x >> 17;
        x ^= x << 5;
    }
    return x;
}

__global__ void noBranch(unsigned int *out)
{
    int i = blockIdx.x * blockDim.x + threadIdx.x;
    if (i < N)
        out[i] = workA(i);
}

__global__ void divergent(unsigned int *out)
{
    int i = blockIdx.x * blockDim.x + threadIdx.x;
    if (i >= N) return;
    if (i % 2 == 0)                              // 워프 안 짝수 16개 / 홀수 16개 → 둘 다 실행
        out[i] = workA(i);
    else
        out[i] = workB(i);
}

__global__ void warpUniform(unsigned int *out)
{
    int i = blockIdx.x * blockDim.x + threadIdx.x;
    if (i >= N) return;
    if ((i / 32) % 2 == 0)                       // 워프 번호가 짝수/홀수 → 워프 전체가 한쪽만
        out[i] = workA(i);
    else
        out[i] = workB(i);
}

// CPU 정답과 비교 (전부 하면 오래 걸려서 61 칸마다 확인 — 짝·홀, 워프 경계가 골고루 섞임)
int check(unsigned int *h, int mode)
{
    for (int i = 0; i < N; i += 61) {
        int useA = (mode == 0) ? 1 : (mode == 1) ? (i % 2 == 0) : ((i / 32) % 2 == 0);
        unsigned int want = useA ? workA(i) : workB(i);
        if (h[i] != want) return 0;
    }
    return 1;
}

int main(void)
{
    unsigned int *h, *d;
    float ms;
    cudaEvent_t start, stop;

    h = (unsigned int *)malloc(sizeof(unsigned int) * N);
    cudaMalloc(&d, sizeof(unsigned int) * N);
    cudaEventCreate(&start);
    cudaEventCreate(&stop);

    dim3 block(BLOCK);
    dim3 grid((N + BLOCK - 1) / BLOCK);
    noBranch <<<grid, block>>> (d);              // 워밍업
    cudaDeviceSynchronize();

    const char *names[3] = {"(1) noBranch    (모두 A)         ",
                            "(2) divergent   (i % 2)          ",
                            "(3) warpUniform ((i / 32) % 2)   "};
    for (int mode = 0; mode < 3; mode++) {
        cudaMemset(d, 0, sizeof(unsigned int) * N);
        cudaEventRecord(start);
        if (mode == 0)      noBranch    <<<grid, block>>> (d);
        else if (mode == 1) divergent   <<<grid, block>>> (d);
        else                warpUniform <<<grid, block>>> (d);
        cudaEventRecord(stop);
        cudaEventSynchronize(stop);
        cudaEventElapsedTime(&ms, start, stop);
        cudaMemcpy(h, d, sizeof(unsigned int) * N, cudaMemcpyDeviceToHost);
        printf("%s", names[mode]);
        printf(": %8.3f ms  %s\n", ms, check(h, mode) ? "OK" : "WRONG");
    }

    cudaError_t err = cudaGetLastError();
    if (err != cudaSuccess) printf("error: %s\n", cudaGetErrorString(err));

    cudaEventDestroy(start);
    cudaEventDestroy(stop);
    cudaFree(d);
    free(h);
    return 0;
}
