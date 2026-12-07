// lec03_02: 디바이스 메모리 할당/초기화/해제 (cudaMalloc, cudaMemset, cudaFree)
// ── 서버 (리눅스) 명령 ─────────────────────────────────────────────
//  간단히 : ~/hpc/run.sh mid/lec03_02.cu
//  직접   : cd ~/hpc/mid
//           nvcc -o lec03_02 lec03_02.cu
//           sbatch ~/hpc/job_gpu.sh ./lec03_02      ← 끝날 때까지 기다림
//           cat lec03_02.log      ← 출력 (에러는 cat job_stderr.*.log)
//           (sbatch 없는 GPU PC 면 그냥 ./lec03_02)
// ──────────────────────────────────────────────────────────────────

#include "cuda_runtime.h"
#include "device_launch_parameters.h"

int main(void)
{
    int *dDataPtr;
    cudaMalloc(&dDataPtr, sizeof(int) * 32);     // 할당
    cudaMemset(dDataPtr, 0, sizeof(int) * 32);   // 초기화
    cudaFree(dDataPtr);                          // 해제
}
