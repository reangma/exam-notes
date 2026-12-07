// [문제 코드] // TODO 자리를 채워라. 데이터 준비·CPU 정답·OK/WRONG 검사는 이미 있다. 정답: exam/p01_3D그리드_3D블록_배열덧셈.cu
// P01 [3D 인덱싱] 3차원 배열 덧셈: 3D 그리드 + 3D 블록
// 문제: NX×NY×NZ = 256×256×64 float 배열 a, b 를 더해 c 에 저장하라.
//       블록은 (8, 8, 8), 그리드는 각 축을 올림으로 계산. x 가 가장 안쪽(연속) 축.
//       CPU 결과와 비교하고 커널 시간(이벤트)을 출력하라.
// ── 서버 (리눅스) 명령 ─────────────────────────────────────────────
//  간단히 : ~/hpc/run.sh exam/q/p01_3D그리드_3D블록_배열덧셈.cu
//  직접   : cd ~/hpc/exam/q
//           nvcc -o p01_3D그리드_3D블록_배열덧셈 p01_3D그리드_3D블록_배열덧셈.cu
//           sbatch ~/hpc/job_gpu.sh ./p01_3D그리드_3D블록_배열덧셈      ← 끝날 때까지 기다림
//           cat p01_3D그리드_3D블록_배열덧셈.log      ← 출력 (에러는 cat job_stderr.*.log)
//           (sbatch 없는 GPU PC 면 그냥 ./p01_3D그리드_3D블록_배열덧셈)
// ──────────────────────────────────────────────────────────────────
#include "cuda_runtime.h"
#include "device_launch_parameters.h"
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
#include <math.h>

#define NX 256
#define NY 256
#define NZ 64
#define SIZE (NX * NY * NZ)

__global__ void add3D(float *a, float *b, float *c)
{
    // TODO: 3D 전역 좌표 (x, y, z) → 범위 검사 → [z][y][x] 1차원 index 로 c = a + b
}

int main(void)
{
    size_t memsize = sizeof(float) * SIZE;
    float *a, *b, *c, *hc;
    float *da, *db, *dc;
    float ms;
    cudaEvent_t start, stop;

    a  = (float *)malloc(memsize);
    b  = (float *)malloc(memsize);
    c  = (float *)malloc(memsize);
    hc = (float *)malloc(memsize);
    for (int i = 0; i < SIZE; i++) {
        a[i] = rand() % 10;
        b[i] = rand() % 10;
    }

    // CPU: z → y → x 순서 3중 루프
    for (int z = 0; z < NZ; z++)
        for (int y = 0; y < NY; y++)
            for (int x = 0; x < NX; x++) {
                int idx = z * (NY * NX) + y * NX + x;
                hc[idx] = a[idx] + b[idx];
            }

    cudaMalloc(&da, memsize);
    cudaMalloc(&db, memsize);
    cudaMalloc(&dc, memsize);
    cudaMemcpy(da, a, memsize, cudaMemcpyHostToDevice);
    cudaMemcpy(db, b, memsize, cudaMemcpyHostToDevice);

    // TODO: 블록 (8, 8, 8), 그리드는 각 축을 올림으로
    dim3 dimBlock(1, 1, 1);
    dim3 dimGrid(1, 1, 1);
    printf("grid (%d, %d, %d)  block (%d, %d, %d)  total threads %d\n",
           dimGrid.x, dimGrid.y, dimGrid.z, dimBlock.x, dimBlock.y, dimBlock.z,
           dimGrid.x * dimGrid.y * dimGrid.z * dimBlock.x * dimBlock.y * dimBlock.z);

    cudaEventCreate(&start);
    cudaEventCreate(&stop);
    cudaEventRecord(start);
    add3D <<<dimGrid, dimBlock>>> (da, db, dc);
    cudaEventRecord(stop);
    cudaEventSynchronize(stop);
    cudaEventElapsedTime(&ms, start, stop);
    printf("kernel: %f ms\n", ms);

    cudaMemcpy(c, dc, memsize, cudaMemcpyDeviceToHost);
    printf("%s\n", memcmp(c, hc, memsize) == 0 ? "OK: same as CPU" : "WRONG");

    cudaEventDestroy(start);
    cudaEventDestroy(stop);
    cudaFree(da); cudaFree(db); cudaFree(dc);
    free(a); free(b); free(c); free(hc);
    return 0;
}
