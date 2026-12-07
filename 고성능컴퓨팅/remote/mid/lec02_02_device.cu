// lec02_02: 호스트/디바이스 코드 분리 - 디바이스 코드 (커널 호출은 .cu 안에서만)
// ── 서버 (리눅스) 명령 ─────────────────────────────────────────────
//  간단히 : ~/hpc/run.sh mid/lec02_02_host.cpp   (둘 중 아무 파일이나 주면 같이 컴파일)
//  직접   : cd ~/hpc/mid
//           nvcc -o lec02_02 lec02_02_device.cu lec02_02_host.cpp     ← 두 파일을 같이
//           sbatch ~/hpc/job_gpu.sh ./lec02_02      ← 끝날 때까지 기다림
//           cat lec02_02.log      ← 출력 (에러는 cat job_stderr.*.log)
//           (sbatch 없는 GPU PC 면 그냥 ./lec02_02)
// ──────────────────────────────────────────────────────────────────

#include "lec02_02_device.cuh"

__global__ void helloCUDA(void)
{
    printf("Hello CUDA from GPU!\n");
}

__host__ void helloCUDACall(void) {
    helloCUDA <<<1, 10>>> ();                   // 커널 호출은 .cu 안에서만
}
