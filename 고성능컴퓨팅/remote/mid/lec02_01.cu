// lec02_01: Hello CUDA (커널 정의·호출, cudaDeviceSynchronize)
// ── 서버 (리눅스) 명령 ─────────────────────────────────────────────
//  간단히 : ~/hpc/run.sh mid/lec02_01.cu
//  직접   : cd ~/hpc/mid
//           nvcc -o lec02_01 lec02_01.cu
//           sbatch ~/hpc/job_gpu.sh ./lec02_01      ← 끝날 때까지 기다림
//           cat lec02_01.log      ← 출력 (에러는 cat job_stderr.*.log)
//           (sbatch 없는 GPU PC 면 그냥 ./lec02_01)
// ──────────────────────────────────────────────────────────────────

#include "cuda_runtime.h"
#include "device_launch_parameters.h"
#include <stdio.h>

__global__ void helloCUDA(void)                 // 커널 정의
{
    printf("Hello CUDA from GPU!\n");
}

int main(void)
{
    printf("Hello CUDA from CPU!\n");

    helloCUDA <<<1, 10>>>();                    // 커널 호출

    cudaDeviceSynchronize();                    // 디바이스 동기화

    return 0;
}
