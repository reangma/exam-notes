// [문제 코드] // TODO 자리를 채워라. 데이터 준비·CPU 정답·OK/WRONG 검사는 이미 있다. 정답: exam/p04_워프번호_lane_워프수.cu
// P04 [워프 번호] 3D 블록에서 워프 나누기
// 문제: 그리드 (2, 1, 1), 블록 (8, 4, 2) 으로 커널을 실행한다.
//       각 스레드의 블록 안 번호 tid, 워프 번호 warpID = tid / 32, lane = tid % 32 를 구하고
//       각 워프의 첫 스레드(lane 0)만 "blockIdx.x, warpID, threadIdx(x, y, z)" 를 출력하라.
//       또 전체 워프 수를 atomicAdd 로 세어 host 에서 출력하라.
// 예상: 블록당 64 스레드 → 워프 2개. 워프 1 의 첫 스레드는 tid 32 = (x 0, y 0, z 1)
// ── 서버 (리눅스) 명령 ─────────────────────────────────────────────
//  간단히 : ~/hpc/run.sh exam/q/p04_워프번호_lane_워프수.cu
//  직접   : cd ~/hpc/exam/q
//           nvcc -o p04_워프번호_lane_워프수 p04_워프번호_lane_워프수.cu
//           sbatch ~/hpc/job_gpu.sh ./p04_워프번호_lane_워프수      ← 끝날 때까지 기다림
//           cat p04_워프번호_lane_워프수.log      ← 출력 (에러는 cat job_stderr.*.log)
//           (sbatch 없는 GPU PC 면 그냥 ./p04_워프번호_lane_워프수)
// ──────────────────────────────────────────────────────────────────
#include "cuda_runtime.h"
#include "device_launch_parameters.h"
#include <stdio.h>

__global__ void warpInfo(int *numWarps)
{
    // TODO: tid (블록 안 1D 번호), warpID, lane → lane 0 만 printf + atomicAdd(numWarps, 1)
}

int main(void)
{
    int numWarps = 0, *dNumWarps;
    cudaMalloc(&dNumWarps, sizeof(int));
    cudaMemset(dNumWarps, 0, sizeof(int));

    dim3 dimGrid(2, 1, 1);
    dim3 dimBlock(8, 4, 2);
    warpInfo <<<dimGrid, dimBlock>>> (dNumWarps);
    cudaDeviceSynchronize();

    cudaMemcpy(&numWarps, dNumWarps, sizeof(int), cudaMemcpyDeviceToHost);
    printf("total warps: %d (expected %d)\n", numWarps,
           dimGrid.x * dimGrid.y * dimGrid.z * ((dimBlock.x * dimBlock.y * dimBlock.z + 31) / 32));

    cudaFree(dNumWarps);
    return 0;
}
