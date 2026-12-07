// lec06_02: GPU 정보 (cudaGetDeviceCount, cudaGetDeviceProperties, SM 수, CUDA core 수)
// ── 서버 (리눅스) 명령 ─────────────────────────────────────────────
//  간단히 : ~/hpc/run.sh final/lec06_02.cu
//  직접   : cd ~/hpc/final
//           nvcc -o lec06_02 lec06_02.cu -I ~/hpc/common          ← helper_cuda.h 위치
//           sbatch ~/hpc/job_gpu.sh ./lec06_02      ← 끝날 때까지 기다림
//           cat lec06_02.log      ← 출력 (에러는 cat job_stderr.*.log)
//           (sbatch 없는 GPU PC 면 그냥 ./lec06_02)
// ──────────────────────────────────────────────────────────────────

#include "cuda_runtime.h"
#include "device_launch_parameters.h"
#include "helper_cuda.h"
#include <stdio.h>

#define MB (1024*1024)

int main(void)
{
    int ngpus;
    cudaGetDeviceCount(&ngpus);                     // GPU 개수

    for (int i = 0; i < ngpus; i++) {
        cudaDeviceProp devProp;
        cudaGetDeviceProperties(&devProp, i);       // i번 GPU 정보

        printf("Device %d: %s\n", i, devProp.name);
        printf("\tCompute capability: %d.%d\n", devProp.major, devProp.minor);
        printf("\tThe number of streaming multiprocessors: %d\n",
               devProp.multiProcessorCount);
        printf("\tThe number of CUDA cores: %d\n",
               devProp.multiProcessorCount * _ConvertSMVer2Cores(devProp.major, devProp.minor));
        printf("\tGlobal memory size: %.2f MB\n", (float)devProp.totalGlobalMem / MB);
    }
    return 0;
}
