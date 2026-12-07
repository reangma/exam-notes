// lec04_01: 내장 변수 gridDim / blockDim / blockIdx / threadIdx 출력
// ── 서버 (리눅스) 명령 ─────────────────────────────────────────────
//  간단히 : ~/hpc/run.sh mid/lec04_01.cu
//  직접   : cd ~/hpc/mid
//           nvcc -o lec04_01 lec04_01.cu
//           sbatch ~/hpc/job_gpu.sh ./lec04_01      ← 끝날 때까지 기다림
//           cat lec04_01.log      ← 출력 (에러는 cat job_stderr.*.log)
//           (sbatch 없는 GPU PC 면 그냥 ./lec04_01)
// ──────────────────────────────────────────────────────────────────

#include "cuda_runtime.h"
#include "device_launch_parameters.h"
#include <stdio.h>
#include <stdlib.h>
#include <string.h>

__global__ void checkIndex(void)
{
    printf("gridDim:(%d, %d, %d) blockDim:(%d, %d, %d) "
           "blockIdx:(%d, %d, %d) threadIdx:(%d, %d, %d)\n",
           gridDim.x,  gridDim.y,  gridDim.z,
           blockDim.x, blockDim.y, blockDim.z,
           blockIdx.x, blockIdx.y, blockIdx.z,
           threadIdx.x, threadIdx.y, threadIdx.z);
}

int main(void)
{
    dim3 dimGrid(2, 1, 1);                      // dim3 dimGrid(2); 와 동일
    dim3 dimBlock(3, 1, 1);                     // dim3 dimBlock(3); 와 동일

    checkIndex <<< dimGrid, dimBlock >>> ();    // checkIndex <<< 2, 3 >>> (); 와 동일
    cudaDeviceSynchronize();
}
