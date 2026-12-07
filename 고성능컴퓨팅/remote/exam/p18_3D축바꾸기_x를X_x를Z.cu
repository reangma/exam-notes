// P18 [3D 축 매핑] 3차원 배열에서 threadIdx.x 를 어느 축에 붙이느냐에 따른 속도 차이
// 문제: [Z][Y][X] = 64×256×256 float 배열 c = a * 2 + b 를
//   (1) thread x → X (가장 안쪽, 연속 축),  y → Y, z → Z
//   (2) thread x → Z (가장 바깥 축),        y → Y, z → X
//   로 각각 실행해 시간과 정답 여부를 출력하라. 블록은 (32, 4, 4) 로 같게 두고 그리드만 축에 맞춘다.
// 예상: (1) 은 워프 32개가 연속 128B 를 읽고, (2) 는 Y*X = 65536 칸 간격으로 흩어져 훨씬 느리다.
// ── 서버 (리눅스) 명령 ─────────────────────────────────────────────
//  간단히 : ~/hpc/run.sh exam/p18_3D축바꾸기_x를X_x를Z.cu
//  직접   : cd ~/hpc/exam
//           nvcc -o p18_3D축바꾸기_x를X_x를Z p18_3D축바꾸기_x를X_x를Z.cu
//           sbatch ~/hpc/job_gpu.sh ./p18_3D축바꾸기_x를X_x를Z      ← 끝날 때까지 기다림
//           cat p18_3D축바꾸기_x를X_x를Z.log      ← 출력 (에러는 cat job_stderr.*.log)
//           (sbatch 없는 GPU PC 면 그냥 ./p18_3D축바꾸기_x를X_x를Z)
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

__global__ void axisXtoX(float *a, float *b, float *c)
{
    int x = blockIdx.x * blockDim.x + threadIdx.x;
    int y = blockIdx.y * blockDim.y + threadIdx.y;
    int z = blockIdx.z * blockDim.z + threadIdx.z;
    if ((x < NX) && (y < NY) && (z < NZ)) {
        int idx = (z * NY + y) * NX + x;
        c[idx] = a[idx] * 2 + b[idx];
    }
}

__global__ void axisXtoZ(float *a, float *b, float *c)
{
    int z = blockIdx.x * blockDim.x + threadIdx.x;   // 스레드 x 가 Z 축
    int y = blockIdx.y * blockDim.y + threadIdx.y;
    int x = blockIdx.z * blockDim.z + threadIdx.z;   // 스레드 z 가 X 축
    if ((x < NX) && (y < NY) && (z < NZ)) {
        int idx = (z * NY + y) * NX + x;
        c[idx] = a[idx] * 2 + b[idx];
    }
}

int main(void)
{
    size_t memsize = sizeof(float) * SIZE;
    float *a, *b, *c, *hc, *da, *db, *dc;
    float ms;
    cudaEvent_t start, stop;

    a  = (float *)malloc(memsize);
    b  = (float *)malloc(memsize);
    c  = (float *)malloc(memsize);
    hc = (float *)malloc(memsize);
    for (int i = 0; i < SIZE; i++) {
        a[i] = rand() % 10;
        b[i] = rand() % 10;
        hc[i] = a[i] * 2 + b[i];
    }

    cudaMalloc(&da, memsize);
    cudaMalloc(&db, memsize);
    cudaMalloc(&dc, memsize);
    cudaMemcpy(da, a, memsize, cudaMemcpyHostToDevice);
    cudaMemcpy(db, b, memsize, cudaMemcpyHostToDevice);
    cudaEventCreate(&start);
    cudaEventCreate(&stop);

    dim3 block(32, 4, 4);                                            // 512 threads
    dim3 gridA(ceil((float)NX / block.x), ceil((float)NY / block.y), ceil((float)NZ / block.z));
    dim3 gridB(ceil((float)NZ / block.x), ceil((float)NY / block.y), ceil((float)NX / block.z));

    axisXtoX <<<gridA, block>>> (da, db, dc);    // 워밍업
    cudaDeviceSynchronize();

    for (int v = 0; v < 2; v++) {
        cudaMemset(dc, 0, memsize);
        cudaEventRecord(start);
        if (v == 0) axisXtoX <<<gridA, block>>> (da, db, dc);
        else        axisXtoZ <<<gridB, block>>> (da, db, dc);
        cudaEventRecord(stop);
        cudaEventSynchronize(stop);
        cudaEventElapsedTime(&ms, start, stop);
        cudaMemcpy(c, dc, memsize, cudaMemcpyDeviceToHost);
        dim3 g = (v == 0) ? gridA : gridB;
        printf("%s grid (%3d, %3d, %3d) : %8.3f ms  %s\n", v == 0 ? "(1) x -> X" : "(2) x -> Z",
               g.x, g.y, g.z, ms, memcmp(c, hc, memsize) == 0 ? "OK" : "WRONG");
    }

    cudaEventDestroy(start);
    cudaEventDestroy(stop);
    cudaFree(da); cudaFree(db); cudaFree(dc);
    free(a); free(b); free(c); free(hc);
    return 0;
}
