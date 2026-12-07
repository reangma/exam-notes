// lec11_01: __syncwarp (워프 첫 스레드 = 마스터)
// ── 서버 (리눅스) 명령 ─────────────────────────────────────────────
//  간단히 : ~/hpc/run.sh final/lec11_01.cu
//  직접   : cd ~/hpc/final
//           nvcc -o lec11_01 lec11_01.cu
//           sbatch ~/hpc/job_gpu.sh ./lec11_01      ← 끝날 때까지 기다림
//           cat lec11_01.log      ← 출력 (에러는 cat job_stderr.*.log)
//           (sbatch 없는 GPU PC 면 그냥 ./lec11_01)
// ──────────────────────────────────────────────────────────────────

#include "cuda_runtime.h"
#include "device_launch_parameters.h"
#include <stdio.h>

#define BLOCK_SIZE 64

__global__ void syncWarp_test()
{
    int tID = threadIdx.x;
    int warpID = (int)(tID/32);
    __shared__ int masterID[BLOCK_SIZE/32];   // 블록 내 모든 스레드가 공유

    if (tID % 32 == 0) {
        masterID[warpID] = tID;               // 각 워프의 첫 번째 스레드의 threadIdx.x 저장
    }
    __syncwarp();                             // 워프 내 모든 스레드의 작업이 끝날 때까지 대기

    printf("[threadIdx.x: %d] The master of our warp is %d\n", tID, masterID[warpID]);
}

int main(void)
{
    syncWarp_test <<< 1, BLOCK_SIZE >>> ();   // 블록 1개, 스레드 64개 → 워프 2개
    cudaDeviceSynchronize();
    return 0;
}
