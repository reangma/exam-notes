// =====================================================================
//  snippets.cu ─ 답안에 붙여 넣을 코드 조각 모음.  컴파일하지 않는 파일.
//  조각 목록:  grep -n "^// ──" ~/hpc/snippets.cu
//  특정 조각:  sed -n '/── 이벤트/,/── /p' ~/hpc/snippets.cu
// =====================================================================


// ── 헤더 ─────────────────────────────────────────────────────────────
#include "cuda_runtime.h"
#include "device_launch_parameters.h"
#include <time.h>
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
#include <math.h>


// ── 에러 확인 매크로 ─────────────────────────────────────────────────
#define CHECK(call) {                                                     \
    cudaError_t e = (call);                                               \
    if (e != cudaSuccess)                                                 \
        printf("%s:%d %s\n", __FILE__, __LINE__, cudaGetErrorString(e));  \
}
// CHECK(cudaMalloc(&dA, size));
// kernel<<<g, b>>>(...); CHECK(cudaGetLastError()); CHECK(cudaDeviceSynchronize());


// ── 인덱싱 ───────────────────────────────────────────────────────────
// 1D: int i   = blockIdx.x * blockDim.x + threadIdx.x;
// 2D: int col = blockIdx.x * blockDim.x + threadIdx.x;     // x → col (coalescing)
//     int row = blockIdx.y * blockDim.y + threadIdx.y;
//     int idx = row * COL_SIZE + col;
// 그리드: dim3 dimGrid(ceil((float)n / dimBlock.x), ceil((float)m / dimBlock.y), 1);
// 커널 안 범위 검사: if (row < m && col < n) { ... }


// ── 시간 측정: clock (CPU, 동기화 필수) ─────────────────────────────
clock_t start, end;
start = clock();
kernel<<<dimGrid, dimBlock>>>(...);
cudaDeviceSynchronize();                       // 없으면 커널 시간이 0에 가깝게 나옴
end = clock();
printf("%f ms\n", (double)(end - start) * 1000.0 / CLOCKS_PER_SEC);


// ── 시간 측정: clock_gettime (lec12) ─────────────────────────────────
double elapsed_time(struct timespec start, struct timespec end)
{
    return ((end.tv_sec - start.tv_sec) + (end.tv_nsec - start.tv_nsec) * 1.0e-9);
}
struct timespec ts, te;
clock_gettime(CLOCK_MONOTONIC, &ts);
/* ... */
clock_gettime(CLOCK_MONOTONIC, &te);
printf("%.6f ms\n", elapsed_time(ts, te) * 1000.0);


// ── 이벤트 (GPU 시간) ────────────────────────────────────────────────
float time;
cudaEvent_t evStart, evStop;
cudaEventCreate(&evStart);
cudaEventCreate(&evStop);
cudaEventRecord(evStart);                      // 스트림 지정: cudaEventRecord(evStart, stream[i]);
/* ... memcpy / kernel ... */
cudaEventRecord(evStop);
cudaEventSynchronize(evStop);                  // 또는 cudaDeviceSynchronize();
cudaEventElapsedTime(&time, evStart, evStop);  // ms, float
printf("%f ms\n", time);
cudaEventDestroy(evStart);
cudaEventDestroy(evStop);


// ── 결과 비교 (memcmp + 오차) ────────────────────────────────────────
if (memcmp(C, hC, sizeof(float) * sizeC) == 0) printf("same\n");
else                                           printf("not same\n");
float maxErr = 0;
for (int i = 0; i < sizeC; i++) maxErr = fmaxf(maxErr, fabsf(C[i] - hC[i]));
printf("max abs error: %f\n", maxErr);


// ── FMA / 반올림 (lec07) ─────────────────────────────────────────────
// C[index] += __fmul_rn(A[row * k + offset], B[offset * n + col]);   // 곱셈만 따로 반올림
// __fadd_rn, __fmul_rn, __fmaf_rn    (rn 가까운 값 / rz 0 방향 / ru +∞ / rd -∞)
// nvcc ... --fmad=false               GPU FMA 끄기
// nvcc ... -Xcompiler "-O3 -mfma"     CPU(gcc) 도 FMA 사용


// ── GPU 정보 (lec06) ─────────────────────────────────────────────────
int ngpus;
cudaGetDeviceCount(&ngpus);
cudaDeviceProp prop;
cudaGetDeviceProperties(&prop, 0);
printf("%s | CC %d.%d | SM %d | global %.2f MB | shared/block %zu B | regs/block %d | warp %d\n",
       prop.name, prop.major, prop.minor, prop.multiProcessorCount,
       (float)prop.totalGlobalMem / (1024 * 1024), prop.sharedMemPerBlock,
       prop.regsPerBlock, prop.warpSize);


// ── shared / constant memory (lec08) ─────────────────────────────────
__shared__ float sData[BLOCK_SIZE][BLOCK_SIZE];          // 블록 안 공유, 커널 안에서 선언
extern __shared__ float dyn[];                           // 동적: kernel<<<g, b, bytes>>>
__constant__ float cData[256];                           // 전역 범위에 선언, 읽기 전용
cudaMemcpyToSymbol(cData, hData, sizeof(float) * 256);   // host → constant


// ── 타일 복사 + 두 번의 __syncthreads (lec09) ────────────────────────
for (int bID = 0; bID < ceil((float)k / BLOCK_SIZE); bID++) {
    int stride = bID * BLOCK_SIZE;
    subA[localRow][localCol] = (row >= m || stride + localCol >= k) ? 0 : A[row * k + stride + localCol];
    subB[localRow][localCol] = (col >= n || stride + localRow >= k) ? 0 : B[(stride + localRow) * n + col];
    __syncthreads();
    for (int i = 0; i < BLOCK_SIZE; i++) val += subA[localRow][i] * subB[i][localCol];
    __syncthreads();
}


// ── 원자함수 (lec11_02) ──────────────────────────────────────────────
atomicAdd(&a, 1);           // 반환값 = 연산 전 값
// atomicSub atomicExch atomicMin atomicMax atomicInc atomicDec atomicCAS atomicAnd atomicOr atomicXor
__shared__ int sa;          // 블록 합 → 블록 대표 스레드만 global 에 한 번
if (threadIdx.x == 0 && threadIdx.y == 0) sa = 0;
__syncthreads();
atomicAdd(&sa, 1);
__syncthreads();
if (threadIdx.x == 0 && threadIdx.y == 0) atomicAdd(a, sa);


// ── 워프 동기화 (lec11_01) ───────────────────────────────────────────
int warpID = threadIdx.x / 32;
__syncwarp();               // 같은 워프 32 스레드만 기다림 (__syncthreads 는 블록 전체)


// ── 스트림 + pinned + 비동기 복사 (lec11_03) ─────────────────────────
cudaMallocHost(&in, size);                                   // pinned (cudaFreeHost 로 해제)
cudaStream_t stream[NUM_STREAM];
for (int i = 0; i < NUM_STREAM; i++) cudaStreamCreate(&stream[i]);
int chunk = ARRAY_SIZE / NUM_STREAM;
for (int i = 0; i < NUM_STREAM; i++) {
    int off = chunk * i;
    cudaMemcpyAsync(dIn + off, in + off, sizeof(int) * chunk, cudaMemcpyHostToDevice, stream[i]);
    myKernel<<<NUM_BLOCK / NUM_STREAM, NUM_THREAD, 0, stream[i]>>>(dIn + off, dOut + off);
    cudaMemcpyAsync(out + off, dOut + off, sizeof(int) * chunk, cudaMemcpyDeviceToHost, stream[i]);
}
cudaDeviceSynchronize();                                      // 또는 cudaStreamSynchronize(stream[i])
for (int i = 0; i < NUM_STREAM; i++) cudaStreamDestroy(stream[i]);   // Destroy 철자!


// ── 다중 GPU (lec11) ─────────────────────────────────────────────────
int ndev; cudaGetDeviceCount(&ndev);
for (int d = 0; d < ndev; d++) {
    cudaSetDevice(d);                       // 이후 malloc/kernel 은 d 번 GPU
    /* cudaMalloc, kernel<<<...>>> */
}
int cur; cudaGetDevice(&cur);


// ── cblas_dgemm (lec12, row-major) ───────────────────────────────────
// C(m×n) = alpha * A(m×k) * B(k×n) + beta * C          lda = k, ldb = n, ldc = n
cblas_dgemm(CblasRowMajor, CblasNoTrans, CblasNoTrans, m, n, k, alpha, A, k, B, n, beta, C, n);


// ── cublasDgemm (lec12, column-major → B, A 순서로 넣기) ────────────
#include <cublas_v2.h>                       // 링크: -lcublas
cublasHandle_t handle;
cublasCreate(&handle);
cublasDgemm(handle, CUBLAS_OP_N, CUBLAS_OP_N, n, m, k, &alpha, dB, n, dA, k, &beta, dC, n);
cublasDestroy(handle);
// alpha, beta 는 포인터(&alpha), 행렬은 device 포인터(dA, dB, dC)


// ── CuPy (lec12_02) ──────────────────────────────────────────────────
// import cupy as cp
// A = cp.random.rand(N, N, dtype=cp.float64); C = A @ B     (GPU, cuBLAS)
// cp.cuda.Device().synchronize()            ← 정확히 재려면 끝에 동기화
