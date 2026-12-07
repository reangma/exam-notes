// P28 [float vs double] 같은 행렬곱 커널을 float / double 로 돌려 시간과 오차 비교
// 문제: m = n = k = 1024, 원소는 0 ~ 1 사이 실수 (rand() / RAND_MAX).
//   CPU 에서 double 로 정답을 구하고, GPU 에서 float 버전과 double 버전을 실행해
//   시간과 정답 대비 최대 오차를 출력하라. 커널은 lec07_01 을 타입만 바꾼 것.
// 포인트: 실수 값이면 float 결과는 정답과 조금 다르다 (memcmp 대신 최대 오차로 비교).
//         소비자용 GPU 는 double 연산 유닛이 적어서 double 이 훨씬 느릴 수 있다 (lec12 의 Dgemm 과 같은 이야기).
//         한 커널로 두 타입을 쓰려고 template 을 썼다. 시험에서는 float 을 double 로 바꿔 적기만 하면 된다.
// ── 서버 (리눅스) 명령 ─────────────────────────────────────────────
//  간단히 : ~/hpc/run.sh exam/p28_float_vs_double_행렬곱.cu
//  직접   : cd ~/hpc/exam
//           nvcc -o p28_float_vs_double_행렬곱 p28_float_vs_double_행렬곱.cu
//           sbatch ~/hpc/job_gpu.sh ./p28_float_vs_double_행렬곱      ← 끝날 때까지 기다림
//           cat p28_float_vs_double_행렬곱.log      ← 출력 (에러는 cat job_stderr.*.log)
//           (sbatch 없는 GPU PC 면 그냥 ./p28_float_vs_double_행렬곱)
// ──────────────────────────────────────────────────────────────────
#include "cuda_runtime.h"
#include "device_launch_parameters.h"
#include <stdio.h>
#include <stdlib.h>
#include <math.h>

#define BLOCK_SIZE 16

template <typename T>
__global__ void matMul(T *A, T *B, T *C, int m, int n, int k)
{
    int col = (blockIdx.x * blockDim.x) + threadIdx.x;
    int row = (blockIdx.y * blockDim.y) + threadIdx.y;
    if ((row < m) && (col < n)) {
        T val = 0;
        for (int offset = 0; offset < k; offset++)
            val += A[row * k + offset] * B[offset * n + col];
        C[row * n + col] = val;
    }
}

int m = 1024, n = 1024, k = 1024;
double *A, *B, *hC;                      // 원본 데이터와 CPU 정답 (double)

template <typename T>
void run(const char *name)
{
    T *a, *b, *c, *da, *db, *dc;
    float ms;
    cudaEvent_t start, stop;

    a = (T *)malloc(sizeof(T) * m * k);
    b = (T *)malloc(sizeof(T) * k * n);
    c = (T *)malloc(sizeof(T) * m * n);
    for (int i = 0; i < m * k; i++) a[i] = (T)A[i];      // float 이면 여기서 반올림된다
    for (int i = 0; i < k * n; i++) b[i] = (T)B[i];

    cudaMalloc(&da, sizeof(T) * m * k);
    cudaMalloc(&db, sizeof(T) * k * n);
    cudaMalloc(&dc, sizeof(T) * m * n);
    cudaMemcpy(da, a, sizeof(T) * m * k, cudaMemcpyHostToDevice);
    cudaMemcpy(db, b, sizeof(T) * k * n, cudaMemcpyHostToDevice);
    cudaEventCreate(&start);
    cudaEventCreate(&stop);

    dim3 dimBlock(BLOCK_SIZE, BLOCK_SIZE, 1);
    dim3 dimGrid(ceil((float)n / BLOCK_SIZE), ceil((float)m / BLOCK_SIZE), 1);

    matMul<T> <<<dimGrid, dimBlock>>> (da, db, dc, m, n, k);      // 워밍업
    cudaDeviceSynchronize();

    cudaEventRecord(start);
    matMul<T> <<<dimGrid, dimBlock>>> (da, db, dc, m, n, k);
    cudaEventRecord(stop);
    cudaEventSynchronize(stop);
    cudaEventElapsedTime(&ms, start, stop);
    cudaMemcpy(c, dc, sizeof(T) * m * n, cudaMemcpyDeviceToHost);

    double maxErr = 0;
    for (int i = 0; i < m * n; i++)
        if (fabs((double)c[i] - hC[i]) > maxErr) maxErr = fabs((double)c[i] - hC[i]);
    printf("%-6s (%d B) : %9.3f ms  max error %.3e  (C[0] = %.10f, answer %.10f)\n",
           name, (int)sizeof(T), ms, maxErr, (double)c[0], hC[0]);

    cudaEventDestroy(start);
    cudaEventDestroy(stop);
    cudaFree(da); cudaFree(db); cudaFree(dc);
    free(a); free(b); free(c);
}

int main(void)
{
    A  = (double *)malloc(sizeof(double) * m * k);
    B  = (double *)malloc(sizeof(double) * k * n);
    hC = (double *)calloc(m * n, sizeof(double));
    for (int i = 0; i < m * k; i++) A[i] = (double)rand() / RAND_MAX;
    for (int i = 0; i < k * n; i++) B[i] = (double)rand() / RAND_MAX;
    for (int row = 0; row < m; row++)
        for (int col = 0; col < n; col++)
            for (int offset = 0; offset < k; offset++)
                hC[row * n + col] += A[row * k + offset] * B[offset * n + col];

    run<float>("float");
    run<double>("double");

    free(A); free(B); free(hC);
    return 0;
}
