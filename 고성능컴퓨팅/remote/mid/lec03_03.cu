// lec03_03: 디바이스 메모리 정보(cudaMemGetInfo) + 에러 코드(cudaGetErrorName)
// ── 서버 (리눅스) 명령 ─────────────────────────────────────────────
//  간단히 : ~/hpc/run.sh mid/lec03_03.cu
//  직접   : cd ~/hpc/mid
//           nvcc -o lec03_03 lec03_03.cu
//           sbatch ~/hpc/job_gpu.sh ./lec03_03      ← 끝날 때까지 기다림
//           cat lec03_03.log      ← 출력 (에러는 cat job_stderr.*.log)
//           (sbatch 없는 GPU PC 면 그냥 ./lec03_03)
// ──────────────────────────────────────────────────────────────────

#include "cuda_runtime.h"
#include "device_launch_parameters.h"
#include <stdio.h>

void checkDeviceMemory(void)
{
    size_t free, total;
    cudaMemGetInfo(&free, &total);
    printf("Device memory (free/total) = %ld/%ld bytes\n", free, total);
}

int main(void)
{
    int *dDataPtr;
    cudaError_t errorCode;

    checkDeviceMemory();

    errorCode = cudaMalloc(&dDataPtr, sizeof(int) * 1024 * 1024);
    printf("cudaMalloc - %s\n", cudaGetErrorName(errorCode));
    checkDeviceMemory();

    errorCode = cudaMemset(dDataPtr, 0, sizeof(int) * 1024 * 1024);
    printf("cudaMemset - %s\n", cudaGetErrorName(errorCode));

    errorCode = cudaFree(dDataPtr);
    printf("cudaFree - %s\n", cudaGetErrorName(errorCode));
    checkDeviceMemory();
}
