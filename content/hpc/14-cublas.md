# 14. cuBLAS 기반 행렬 곱셈

{: .참고 }
> **15주차(기말 범위)**. 행렬곱을 직접 짜지 않고 **라이브러리**로 계산한다. 목차: ① BLAS (CPU) ② cuBLAS (GPU) ③ CuPy (Python). 핵심은 **gemm 인자**와 **cuBLAS의 column-major 문제 → `C = BA` 트릭**.

## BLAS와 LAPACK

| 라이브러리 | 내용 |
|---|---|
| **BLAS** (Basic Linear Algebra Subprograms) | **가장 기본적인** 선형대수 연산 라이브러리 |
| **LAPACK** (Linear Algebra PACKage) | **BLAS를 기반으로** 역행렬, 선형방정식의 해, 고유값, 특이값 분해 등 **더 복잡한** 연산 제공 |

BLAS 연산 종류:

| 종류 | 예 |
|---|---|
| vector-vector | 벡터 내적 `cblas_sdot`, `cblas_ddot` |
| matrix-vector | 행렬×벡터 `cblas_sgemv`, `cblas_dgemv` |
| matrix-matrix | 행렬×행렬 `cblas_sgemm`, `cblas_dgemm` |

{: .중요 }
> - CPU: **OpenBLAS** 또는 **Intel MKL** / CUDA: **cuBLAS**
> - 내부적으로 CPU·GPU의 **멀티코어를 이용한 멀티스레딩**으로 연산 → 빠르다
> - 함수 이름: **s** = float (single), **d** = double / **gemm** = **ge**neral **m**atrix-**m**atrix 곱

---

## gemm 연산

{: .시험 }
> ```
> C = alpha * op(A) * op(B) + beta * C
> ```
>
> - op(A): **A** (`CblasNoTrans` / `CUBLAS_OP_N`) 또는 **Aᵀ** (`CblasTrans` / `CUBLAS_OP_T`)
> - 크기: op(A)는 **M×K**, op(B)는 **K×N**, C는 **M×N**
> - 그냥 `C = AB` 를 원하면 **alpha = 1, beta = 0**

**Transpose**: 행과 열을 바꾼다. A가 m×n 이면 Aᵀ는 **n×m**.

```
A = [a b c]      Aᵀ = [a d]
    [d e f]           [b e]
                      [c f]
```

| 자료형 | 정밀도 | 유효 자리수 | 크기 |
|---|---|---|---|
| float | single-precision (단정도) | **7** | 4 B |
| double | double-precision (배정도) | **15** | 8 B |

예: `float r4 = 0.1234567891011121314` → 실제로는 `0.1234568e+0`, `double r8` → `0.123456789101112e+0` (마지막 자리 반올림)

---

## cblas_dgemm 함수

```c
void cblas_dgemm(CBLAS_LAYOUT layout,
                 CBLAS_TRANSPOSE TransA, CBLAS_TRANSPOSE TransB,
                 const CBLAS_INT M, const CBLAS_INT N, const CBLAS_INT K,
                 const double alpha,
                 const double *A, const CBLAS_INT lda,
                 const double *B, const CBLAS_INT ldb,
                 const double beta,
                 double *C, const CBLAS_INT ldc)
```

`cblas_sgemm` 은 `double` 자리가 모두 `float` 인 것만 다르다.

{: .시험 }
> | 인자 | 설명 |
> |---|---|
> | `layout` | **`CblasRowMajor`** (C/C++, Java, Python) / `CblasColMajor` (Fortran) |
> | `TransA`, `TransB` | `CblasNoTrans` (op(A)=A) / `CblasTrans` (op(A)=Aᵀ) |
> | `M` | op(A) 또는 **C의 행(row) 수** |
> | `N` | op(B) 또는 **C의 열(column) 수** |
> | `K` | op(A)의 **열** 수 = op(B)의 **행** 수 |
> | `alpha`, `beta` | 스칼라 값 (**값으로** 전달) |
> | `lda`, `ldb`, `ldc` | **leading dimension** = 행렬 A, B, C의 **열(column) 수** (row-major 기준) |
>
> **lec12_01 호출**: A(m×k), B(k×n), C(m×n) 이므로 lda = **k**, ldb = **n**, ldc = **n**
>
> ```c
> cblas_dgemm(CblasRowMajor, CblasNoTrans, CblasNoTrans, m, n, k, alpha, A, k, B, n, beta, C, n);
> ```

### Row-major vs Column-major

| 구분 | 언어 |
|---|---|
| Row-major (행 우선) | C / C++ / Objective-C |
| Column-major (열 우선) | **Fortran, MATLAB, R** |

**같은 메모리** `A = {1,2,3,4,5,6}` 이라도 읽는 방식에 따라 다른 행렬이 된다.

```
Row-major로 읽으면 (2×3)      Column-major로 읽으면 (3×2)
[1 2 3]                       [1 4]
[4 5 6]                       [2 5]
                              [3 6]
```

---

## lec12_01_cblas.c — BLAS로 행렬곱

lec07_01의 CPU 행렬곱을 for문과 **BLAS** 두 가지로 계산해서 시간을 비교한다. 1024×1024 **double** 행렬.

```c
#include <time.h>
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
#include <math.h>
#if defined(__INTEL_LLVM_COMPILER)
#include <mkl.h>          // Intel 컴파일러 → MKL
#elif defined(__GNUC__)
#include <cblas.h>        // GNU 컴파일러 → OpenBLAS
#endif

double elapsed_time(struct timespec start, struct timespec end)
{
    return ((end.tv_sec - start.tv_sec) + (end.tv_nsec - start.tv_nsec) * 1.0e-9);
}

int main(void)
{
    const int m = 1024;
    const int n = 1024;
    const int k = 1024;
    const int sizeA = m * k;
    const int sizeB = k * n;
    const int sizeC = m * n;
    int result;
    double *A, *B, *C, *hC;
    double alpha = 1.0f, beta = 0.0f;
    struct timespec start, end;

    // memory allocation on host
    A = (double *)malloc(sizeof(double) * sizeA);
    B = (double *)malloc(sizeof(double) * sizeB);
    C = (double *)malloc(sizeof(double) * sizeC);
    hC = (double *)malloc(sizeof(double) * sizeC);

    // initialize
    memset(A, 0, sizeof(double) * sizeA);
    memset(B, 0, sizeof(double) * sizeB);
    memset(C, 0, sizeof(double) * sizeC);
    memset(hC, 0, sizeof(double) * sizeC);

    // set data
    for (int i = 0; i < sizeA; i++)
        A[i] = ((rand() % 10) + ((rand() % 100) / 100.0));
    for (int i = 0; i < sizeB; i++)
        B[i] = ((rand() % 10) + ((rand() % 100) / 100.0));

    // 1. Using for
    clock_gettime(CLOCK_MONOTONIC, &start);
    for (int row = 0; row < m; row++)
        for (int col = 0; col < n; col++)
            for (int offset = 0; offset < k; offset++)
                hC[row * n + col] += A[row * k + offset] * B[offset * n + col];
    clock_gettime(CLOCK_MONOTONIC, &end);
    printf("Computation on host (CPU for): %.6f ms\n", elapsed_time(start, end)*1000.0);

    // 2. Using cblas
    clock_gettime(CLOCK_MONOTONIC, &start);
    cblas_dgemm(CblasRowMajor, CblasNoTrans, CblasNoTrans, m, n, k, alpha, A, k, B, n, beta, C, n);
    clock_gettime(CLOCK_MONOTONIC, &end);
    printf("Computation on host (CPU cblas): %.6f ms\n", elapsed_time(start, end)*1000.0);

    free(A);
    free(B);
    free(C);
    free(hC);
    return 0;
}
```

- 시간 측정: `clock_gettime(CLOCK_MONOTONIC, &ts)` → `elapsed_time()` 은 **초** 단위 → `*1000.0` 해서 ms

### GNU 컴파일러 + OpenBLAS

```bash
module purge
module load gnu15 openblas
gcc -o lec12_01 lec12_01_cblas.c -O3 -mfma -I$OPENBLAS_INC -L$OPENBLAS_LIB -lopenblas

export OMP_NUM_THREADS=8      # BLAS 내부 멀티스레딩 스레드 수
sbatch job_gpu.sh
```

```
Computation on host (CPU for): 959.970919 ms
Computation on host (CPU cblas): 5.858014 ms
```

### Intel 컴파일러 + MKL

```bash
module purge
module load intel
source /opt/intel/oneapi/setvars.sh --force
icx -o lec12_01 lec12_01_cblas.c -qmkl -xCORE-AVX512

export OMP_NUM_THREADS=8
sbatch job_gpu.sh
```

```
Computation on host (CPU for): 72.452396 ms
Computation on host (CPU cblas): 25.275128 ms
```

{: .시험 }
> | 행렬곱 구현 | GNU + OpenBLAS | Intel + MKL |
> |---|---|---|
> | for문 (ms) | 959.970919 | 72.452396 |
> | BLAS (ms) | **5.858014** | 25.275128 |
> | 개선 | **약 163배** | **약 2.86배** |
>
> - BLAS는 내부적으로 **CPU 멀티코어 멀티스레딩**으로 연산 → 빠름
> - **행렬 크기가 클수록** 실행 시간 감소 효과가 더 크다

---

## cuBLAS 기본 구조

{: .시험 }
> ```c
> #include <cublas_v2.h>
>
> cublasHandle_t handle;      // 핸들 변수 선언
> cublasCreate(&handle);      // cuBLAS 컨텍스트 초기화 및 핸들 생성
> cublasDgemm(handle, …);     // cuBLAS 함수 사용
> cublasDestroy(handle);      // cuBLAS 리소스 해제
> ```
>
> 컴파일 시 **`-lcublas`** 필요.

## cublasDgemm 함수

```c
cublasStatus_t cublasDgemm(cublasHandle_t handle,
                           cublasOperation_t transa, cublasOperation_t transb,
                           int m, int n, int k,
                           const double *alpha,
                           const double *A, int lda,
                           const double *B, int ldb,
                           const double *beta,
                           double *C, int ldc)
```

`cublasSgemm` 은 float 버전.

| 인자 | 설명 |
|---|---|
| `handle` | cuBLAS 핸들 |
| `transa`, `transb` | `CUBLAS_OP_N` (op(A)=A) / `CUBLAS_OP_T` (op(A)=Aᵀ) |
| `m`, `n`, `k` | cblas와 동일 (C의 행 수, C의 열 수, 공통 차원) |
| `alpha`, `beta` | 스칼라 값의 **포인터** (`&alpha`) |
| `A`, `B`, `C` | **디바이스 메모리** 포인터 (`dA`, `dB`, `dC`) |
| `lda`, `ldb`, `ldc` | leading dimension |

{: .중요 }
> **cblas_dgemm vs cublasDgemm 차이**
>
> | | cblas_dgemm | cublasDgemm |
> |---|---|---|
> | 첫 인자 | `layout` (RowMajor 선택 가능) | `handle` (**layout 인자 없음, 항상 column-major**) |
> | transpose | `CblasNoTrans` / `CblasTrans` | `CUBLAS_OP_N` / `CUBLAS_OP_T` |
> | alpha, beta | **값** | **포인터** |
> | 행렬 | 호스트 메모리 | **디바이스 메모리** |

{: .주의 }
> 슬라이드의 cublasDgemm 인자 표는 lda를 "행렬 A의 **열(row)** 수"라고 적어 놓았다 (열/row 혼용). column-major인 cuBLAS 기준으로는 leading dimension = **행(row) 수**이고, 이걸 C의 row-major 행렬로 보면 **열 수**와 같은 값이 된다. 실제 호출에서는 아래처럼 row-major 행렬의 **열 수**를 넣는다.

---

## cuBLAS의 column-major 문제

{: .시험 }
> cuBLAS 함수는 **Fortran (column-major)** 기반으로 작성되어 있다.
> → C 언어(row-major)로 작성한 행렬 **A (m×k)** 를 cuBLAS가 읽으면 **자동으로 전치된 Aᵀ (k×m)** 로 인식한다.

예: A = {1,2,3,4,5,6}, B = {1,…,12}, **m = 2, n = 4, k = 3**

**C 언어에서 C = AB** (정답):

```
          [1  2  3  4]
[1 2 3] × [5  6  7  8]  =  [38 44  50  56]
[4 5 6]   [9 10 11 12]     [83 98 113 128]
 A(2×3)     B(3×4)            C(2×4)

메모리: C = {38, 44, 50, 56, 83, 98, 113, 128}
```

**cuBLAS에서 그대로 C = AB** → A는 (3×2), B는 (4×3) 로 인식됨 → (3×2)×(4×3) **계산 불가능** (차원이 맞지 않음)

### 해결: C = BA 로 계산

{: .시험 }
> **Cᵀ = (AB)ᵀ = BᵀAᵀ**
>
> cuBLAS 안에서 A, B는 이미 Aᵀ, Bᵀ로 보인다. 그러므로 cuBLAS에게 **B × A** 를 시키면 cuBLAS는 **BᵀAᵀ = (AB)ᵀ = Cᵀ** 를 column-major로 저장한다.
> → column-major로 저장된 Cᵀ 는 메모리상 **row-major의 C와 똑같다**.
>
> ```
> cuBLAS 내부:  Bᵀ(4×3) × Aᵀ(3×2) = Cᵀ(4×2)
>
> [1 5  9]             [38  83]
> [2 6 10]   [1 4]     [44  98]
> [3 7 11] × [2 5]  =  [50 113]
> [4 8 12]   [3 6]     [56 128]
>
> column-major 메모리: {38, 44, 50, 56, 83, 98, 113, 128}  ← C 언어의 C와 동일!
> ```
>
> **호출: A와 B 자리를 바꾸고, m과 n 자리를 바꾼다.**
>
> ```c
> cublasDgemm(handle, CUBLAS_OP_N, CUBLAS_OP_N, n, m, k, &alpha, dB, n, dA, k, &beta, dC, n);
> //                                            ↑  ↑            ↑      ↑
> //                                          m↔n 교환        B 먼저  A 나중
> ```
>
> | 자리 | 값 | 의미 |
> |---|---|---|
> | m 자리 | **n** | Cᵀ의 행 수 |
> | n 자리 | **m** | Cᵀ의 열 수 |
> | k | k | 공통 차원 |
> | A 자리, lda | **dB, n** | B의 leading dimension = n |
> | B 자리, ldb | **dA, k** | A의 leading dimension = k |
> | ldc | **n** | C의 leading dimension = n |

---

## lec12_01_cublas.cu — CUDA kernel vs cuBLAS

같은 행렬곱을 ① CPU for ② **직접 짠 CUDA 커널** (lec07_01의 double 버전) ③ **cuBLAS** 로 계산해서 비교한다. 시간은 [13강](13-sync-stream.html)의 **CUDA 이벤트**로 측정.

```c
#include <cuda_runtime.h>
#include <cublas_v2.h>
#include <time.h>
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
#include <cblas.h>

#define BLOCK_SIZE 16

double elapsed_time(struct timespec start, struct timespec end)
{
    return ((end.tv_sec - start.tv_sec) + (end.tv_nsec - start.tv_nsec) * 1.0e-9);
}

__global__ void matMul(double *A, double *B, double *C, int m, int n, int k)
{
    int col = (blockIdx.x * blockDim.x) + threadIdx.x;
    int row = (blockIdx.y * blockDim.y) + threadIdx.y;
    int index = row * n + col;

    if ((row < m) && (col < n)) {
        C[index] = 0.0;
        for (int offset = 0; offset < k; offset++) {
            C[index] += A[row * k + offset] * B[offset * n + col];
        }
    }
}

int main(void)
{
    const int m = 1024;
    const int n = 1024;
    const int k = 1024;
    const int sizeA = m * k;
    const int sizeB = k * n;
    const int sizeC = m * n;
    int result;
    double *A, *B, *C, *hC;
    double *dA, *dB, *dC, *dCT;
    double alpha = 1.0f, beta = 0.0f;
    float time;
    struct timespec start, end;
    cudaEvent_t start_ss, stop_ss;

    // memory allocation / initialize / set data (lec12_01_cblas.c와 동일)
    A = (double *)malloc(sizeof(double) * sizeA);
    B = (double *)malloc(sizeof(double) * sizeB);
    C = (double *)malloc(sizeof(double) * sizeC);
    hC = (double *)malloc(sizeof(double) * sizeC);
    memset(A, 0, sizeof(double) * sizeA);
    memset(B, 0, sizeof(double) * sizeB);
    memset(C, 0, sizeof(double) * sizeC);
    memset(hC, 0, sizeof(double) * sizeC);
    for (int i = 0; i < sizeA; i++)
        A[i] = ((rand() % 10) + ((rand() % 100) / 100.0));
    for (int i = 0; i < sizeB; i++)
        B[i] = ((rand() % 10) + ((rand() % 100) / 100.0));

    //----------------------------------------------
    // 1. CPU (GNU for)
    //----------------------------------------------
    clock_gettime(CLOCK_MONOTONIC, &start);
    for (int row = 0; row < m; row++)
        for (int col = 0; col < n; col++)
            for (int offset = 0; offset < k; offset++)
                hC[row * n + col] += A[row * k + offset] * B[offset * n + col];
    clock_gettime(CLOCK_MONOTONIC, &end);
    printf("Computation on host (CPU for): %.6f ms\n\n", elapsed_time(start, end)*1000.0);

    //----------------------------------------------
    // 2. GPU
    //----------------------------------------------
    cudaMalloc(&dA, sizeof(double) * sizeA);
    cudaMalloc(&dB, sizeof(double) * sizeB);
    cudaMalloc(&dC, sizeof(double) * sizeC);
    cudaMalloc(&dCT, sizeof(double) * sizeC);
    cudaMemset(dA, 0, sizeof(double) * sizeA);
    cudaMemset(dB, 0, sizeof(double) * sizeB);
    cudaMemset(dC, 0, sizeof(double) * sizeC);
    cudaMemset(dCT, 0, sizeof(double) * sizeC);

    //----------------------------------------------
    // 2-1. CUDA kernel
    //----------------------------------------------
    cudaEventCreate(&start_ss);
    cudaEventCreate(&stop_ss);
    cudaEventRecord(start_ss);

    cudaMemcpy(dA, A, sizeof(double) * sizeA, cudaMemcpyHostToDevice);
    cudaMemcpy(dB, B, sizeof(double) * sizeB, cudaMemcpyHostToDevice);

    dim3 dimBlock(BLOCK_SIZE, BLOCK_SIZE, 1);
    dim3 dimGrid(ceil((float)n/(float)dimBlock.x), ceil((float)m/(float)dimBlock.y), 1);
    matMul <<<dimGrid, dimBlock>>> (dA, dB, dC, m, n, k);

    cudaMemcpy(C, dC, sizeof(double) * sizeC, cudaMemcpyDeviceToHost);

    cudaEventRecord(stop_ss);
    cudaDeviceSynchronize();
    cudaEventElapsedTime(&time, start_ss, stop_ss);
    printf("CUDA kernel: %f ms\n", time);
    cudaEventDestroy(start_ss);
    cudaEventDestroy(stop_ss);

    result = memcmp(C, hC, sizeof(double) * sizeC);
    if (result == 0)
        printf("The matrix multiplication on the device (CUDA kernel) is the same as the host (CPU)\n\n");
    else
        printf("The matrix multiplication on the device (CUDA kernel) is not the same as the host (CPU)\n\n");

    //----------------------------------------------
    // 2-2. CUDA cublas
    //----------------------------------------------
    cublasHandle_t handle;
    cublasCreate(&handle);

    cudaEventCreate(&start_ss);
    cudaEventCreate(&stop_ss);
    cudaEventRecord(start_ss);

    cudaMemcpy(dA, A, sizeof(double) * sizeA, cudaMemcpyHostToDevice);
    cudaMemcpy(dB, B, sizeof(double) * sizeB, cudaMemcpyHostToDevice);

    // C = alpha * A * B + beta * C  (column-major이므로 B, A 순서)
    cublasDgemm(handle, CUBLAS_OP_N, CUBLAS_OP_N, n, m, k, &alpha, dB, n, dA, k, &beta, dC, n);

    cudaMemcpy(C, dC, sizeof(double) * sizeC, cudaMemcpyDeviceToHost);

    cudaEventRecord(stop_ss);
    cudaDeviceSynchronize();
    cudaEventElapsedTime(&time, start_ss, stop_ss);
    printf("CUDA cuBLAS: %f ms\n", time);
    cudaEventDestroy(start_ss);
    cudaEventDestroy(stop_ss);

    result = memcmp(C, hC, sizeof(double) * sizeC);
    if (result == 0)
        printf("The matrix multiplication on the device (CUDA cublas) is the same as the host (CPU)\n\n");
    else
        printf("The matrix multiplication on the device (CUDA cublas) is not the same as the host (CPU)\n\n");

    // memory deallocation
    cublasDestroy(handle);
    cudaFree(dA);
    cudaFree(dB);
    cudaFree(dC);
    cudaFree(dCT);
    free(A);
    free(B);
    free(C);
    free(hC);
    return 0;
}
```

{: .참고 }
> `dCT` 는 할당만 하고 쓰이지 않는다 (C의 전치를 따로 받으려다 `C = BA` 트릭으로 필요 없어진 흔적으로 보면 된다).

```bash
module purge
module load gnu15 openblas cuda nvhpc
nvcc -o lec12_01 lec12_01_cublas.cu -lcublas -Xcompiler "-O3 -mfma -I$OPENBLAS_INC -L$OPENBLAS_LIB -lopenblas"
sbatch job_gpu.sh
```

```
CPU for: 1041.874000 ms
CUDA kernel: 12.693056 ms
The matrix multiplication on the device (CUDA kernel) is the same as the host (CPU)
CUDA cuBLAS: 34.429729 ms
The matrix multiplication on the device (CUDA cublas) is the same as the host (CPU)
```

- `-lcublas` : cuBLAS 링크 / `-Xcompiler "..."` : 호스트 컴파일러(gcc)에 넘길 옵션
- **CUDA kernel이 cuBLAS보다 약 2.71배 빠름** (같은 슬라이드 표 기준: kernel 13.157088 ms, cuBLAS 34.474464 ms)
- **cuBLAS의 오버헤드** 때문에 행렬이 작을 때는 **커널을 직접 구현하는 것이 나을 수도** 있다
- double 연산이라 결과도 CPU와 **same**

{: .주의 }
> 실행 로그의 `CPU for: ...` 는 코드의 printf(`Computation on host (CPU for): ...`)와 문구가 다르다. 슬라이드 캡처가 다른 버전에서 나온 것이니 숫자만 기억하면 된다.

---

## CuPy

- Python에서 NVIDIA GPU 가속 연산을 하는 **오픈소스 라이브러리**
- 내부적으로 CUDA 라이브러리(**cuBLAS**, cuRAND, cuSOLVER, cuSPARSE, cuFFT, cuDNN, NCCL 등)를 사용해서 **NumPy와 비슷한 형태**로 배열 연산

### lec12_02_cupy.py

```python
# -*- coding: utf-8 -*-
import numpy as np
import cupy as cp
import time

N = 1024

# 1. NumPy를 이용한 행렬곱
A = np.random.rand(N, N).astype(np.float64)
B = np.random.rand(N, N).astype(np.float64)
start = time.perf_counter()
C = A @ B      # CPU에서 BLAS (OpenMP 기반 multi-threading)
end = time.perf_counter()
print(f"Computation on device (numpy): {(end - start)*1000:.3f} ms ")

# 2. CuPy를 이용한 행렬곱
A = cp.random.rand(N, N, dtype=cp.float64)
B = cp.random.rand(N, N, dtype=cp.float64)
start = time.perf_counter()
C = A @ B      # GPU에서 cuBLAS (CUDA 기반 multi-threading)
end = time.perf_counter()
print(f"Computation on device (cupy): {(end - start)*1000:.3f} ms ")
```

```bash
module purge
module load cuda nvhpc-byo-compiler cupy
sbatch job_gpu.sh      # job 스크립트: python lec12_02_cupy.py >& lec12_02.log
```

```
Computation on GPU (NumPy): 8.959 ms
Computation on GPU (CuPy): 38.078 ms
```

- `np` → `cp` 로 바꾸기만 하면 GPU에서 실행 (`A @ B` = 행렬곱)
- NumPy 결과는 **BLAS 이용 (5.86 ms)**, CuPy 결과는 **CUDA cuBLAS (34.47 ms)** 와 비슷 → 내부적으로 같은 라이브러리를 쓰기 때문

---

## 성능 비교 정리

{: .시험 }
> 1024×1024 **double** 행렬곱
>
> | 구현 | 사용 | 시간 (ms) |
> |---|---|---|
> | CPU for | GNU | 959.97 (lec12_01_cublas 실행 땐 1041.87) |
> | CPU for | Intel | 72.45 |
> | **BLAS** | GNU + OpenBLAS | **5.86** (for 대비 약 163배) |
> | BLAS | Intel + MKL | 25.28 (for 대비 약 2.86배) |
> | **CUDA kernel** (직접 구현) | nvcc | **12.69** (표: 13.16) |
> | cuBLAS | nvcc `-lcublas` | 34.43 (표: 34.47) → kernel이 약 2.71배 빠름 |
> | NumPy `A @ B` | CPU BLAS | 8.96 |
> | CuPy `A @ B` | GPU cuBLAS | 38.08 |
>
> **꼭 기억할 것**
>
> 1. gemm: `C = alpha·op(A)·op(B) + beta·C`, 행렬곱만 하려면 alpha = 1, beta = 0
> 2. cblas: `cblas_dgemm(CblasRowMajor, CblasNoTrans, CblasNoTrans, m, n, k, alpha, A, k, B, n, beta, C, n)`
> 3. cuBLAS는 **column-major** → **Cᵀ = BᵀAᵀ** 를 이용해 **B, A 순서 + m, n 교환**
>    `cublasDgemm(handle, CUBLAS_OP_N, CUBLAS_OP_N, n, m, k, &alpha, dB, n, dA, k, &beta, dC, n)`
> 4. cuBLAS 순서: `cublasCreate(&handle)` → `cublasDgemm` → `cublasDestroy(handle)`, 컴파일 `-lcublas`
> 5. 라이브러리가 항상 빠른 건 아니다: 작은 행렬에선 **cuBLAS 오버헤드** 때문에 직접 짠 커널이 더 빠를 수 있음
