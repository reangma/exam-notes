# 9. CUDA 기반 행렬 곱셈

{: .참고 }
> **11주차(기말 범위)**. 이 강의의 `lec07_01.cu` 가 이후 **10·11·12강 모든 행렬곱 코드의 뼈대**다. main 함수 흐름을 확실히 외워둘 것.

## 행렬 곱셈 (matrix multiplication)

```
행렬 C (m × n) = 행렬 A (m × k) × 행렬 B (k × n)
```

{: .중요 }
> C의 원소 하나 = **A의 i행**과 **B의 j열**의 내적
>
> ```
> C_ij = Σ(p=1~k) A_ip × B_pj
>      = A_i1·B_1j + A_i2·B_2j + ... + A_ik·B_kj
> ```
>
> **A의 열 수 = B의 행 수 = k** 여야 곱할 수 있다.

### 1차원 배열로 쓰면

메모리에는 차원이 없으므로 ([7강](07-cuda-thread-indexing.html)) 모두 row-major 1차원 배열로 저장한다.

| 원소 | 1차원 인덱스 | 이유 |
|---|---|---|
| `C[row][col]` | `C[row * n + col]` | C의 한 행 길이 = **n** |
| `A[row][offset]` | `A[row * k + offset]` | A의 한 행 길이 = **k** |
| `B[offset][col]` | `B[offset * n + col]` | B의 한 행 길이 = **n** |

### CPU 행렬곱

```c
for (int row = 0; row < m; row++)
    for (int col = 0; col < n; col++)
        for (int offset = 0; offset < k; offset++)
            hC[row * n + col] += A[row * k + offset] * B[offset * n + col];
```

---

## GPU 행렬곱 — 행렬 C 기준 스레드 레이아웃

{: .시험 }
> **스레드 하나가 C의 원소 하나를 계산**한다. (= CPU 코드의 **바깥 두 for문(row, col)을 스레드로 펼친 것**)
>
> - **2D 그리드 + 2D 블록**, `col` ← **x 차원**, `row` ← **y 차원**
> - 남은 가장 안쪽 for문(offset, k번)만 커널 안에서 돈다.

### 코드 (lec07_01.cu)

```c
#include "cuda_runtime.h"
#include "device_launch_parameters.h"
#include <time.h>
#include <stdio.h>
#include <stdlib.h>
#include <string.h>

#define BLOCK_SIZE 16

__global__ void matMul(float *A, float *B, float *C, int m, int n, int k)
{
    // thread indexing
    int col = (blockIdx.x * blockDim.x) + threadIdx.x;
    int row = (blockIdx.y * blockDim.y) + threadIdx.y;
    int index = row * n + col;

    if ((row < m) && (col < n)) {
        C[index] = 0.0;
        for (int offset = 0; offset < k; offset++)
            C[index] += A[row * k + offset] * B[offset * n + col];
            //C[index] += __fmul_rn(A[row * k + offset], B[offset * n + col]);
    }
}

int main(void)
{
    int m = 1024;
    int n = 1024;
    int k = 1024;
    int sizeA = m * k;
    int sizeB = k * n;
    int sizeC = m * n;
    int result;
    float *A, *B, *C, *hC;
    float *dA, *dB, *dC;
    clock_t start, end, start_total, end_total;

    // memory allocation on host
    A  = (float *)malloc(sizeof(float) * sizeA);
    B  = (float *)malloc(sizeof(float) * sizeB);
    C  = (float *)malloc(sizeof(float) * sizeC);    // GPU 결과
    hC = (float *)malloc(sizeof(float) * sizeC);    // CPU 결과

    // initialize
    memset(A, 0, sizeof(float) * sizeA);
    memset(B, 0, sizeof(float) * sizeB);
    memset(C, 0, sizeof(float) * sizeC);
    memset(hC, 0, sizeof(float) * sizeC);

    // set data (0.00 ~ 9.99 사이의 실수)
    for (int i = 0; i < sizeA; i++)
        A[i] = ((rand() % 10) + ((rand() % 100) / 100.0));
    for (int i = 0; i < sizeB; i++)
        B[i] = ((rand() % 10) + ((rand() % 100) / 100.0));

    // matrix multiplication on host (CPU)
    start = clock();
    for (int row = 0; row < m; row++)
        for (int col = 0; col < n; col++)
            for (int offset = 0; offset < k; offset++)
                hC[row * n + col] += A[row * k + offset] * B[offset * n + col];
    end = clock();
    printf("Computation on host (CPU): %f ms\n", (double)(end - start) * 1000.0 / CLOCKS_PER_SEC);

    // memory allocation on device
    cudaMalloc(&dA, sizeof(float) * sizeA);
    cudaMalloc(&dB, sizeof(float) * sizeB);
    cudaMalloc(&dC, sizeof(float) * sizeC);

    // initialize
    cudaMemset(dA, 0, sizeof(float) * sizeA);
    cudaMemset(dB, 0, sizeof(float) * sizeB);
    cudaMemset(dC, 0, sizeof(float) * sizeC);

    start_total = clock();

    // memory copy (host -> device)
    start = clock();
    cudaMemcpy(dA, A, sizeof(float) * sizeA, cudaMemcpyHostToDevice);
    cudaMemcpy(dB, B, sizeof(float) * sizeB, cudaMemcpyHostToDevice);
    end = clock();
    printf("Memory copy: host -> device: %f ms\n", (double)(end - start) * 1000.0 / CLOCKS_PER_SEC);

    // kernel call (matrix multiplication on device (GPU))
    start = clock();
    dim3 dimBlock(BLOCK_SIZE, BLOCK_SIZE, 1);
    dim3 dimGrid(ceil((float)n / (float)dimBlock.x), ceil((float)m / (float)dimBlock.y), 1);
    matMul <<<dimGrid, dimBlock>>> (dA, dB, dC, m, n, k);    // 행렬C 기준의 스레드 레이아웃
    cudaDeviceSynchronize();
    end = clock();
    printf("Computation on device (GPU): %f ms\n", (double)(end - start) * 1000.0 / CLOCKS_PER_SEC);

    // memory copy (device -> host)
    start = clock();
    cudaMemcpy(C, dC, sizeof(float) * sizeC, cudaMemcpyDeviceToHost);
    end = clock();
    printf("Memory copy: device -> host: %f ms\n", (double)(end - start) * 1000.0 / CLOCKS_PER_SEC);

    end_total = clock();
    printf("CUDA Total: %f ms\n", (double)(end_total - start_total) * 1000.0 / CLOCKS_PER_SEC);

    // memory deallocation on device
    cudaFree(dA);
    cudaFree(dB);
    cudaFree(dC);

    // check results
    result = memcmp(C, hC, sizeof(float) * sizeC);
    if (result == 0)
        printf("The matrix multiplication on the device (GPU) is the same as the the host (CPU)\n");
    else
        printf("The matrix multiplication on the device (GPU) is not the same as the the host (CPU)\n");

    // memory deallocation on host
    free(A);
    free(B);
    free(C);
    free(hC);
    return 0;
}
```

{: .시험 }
> **dimGrid에서 x는 n(열), y는 m(행)**
>
> ```c
> dim3 dimGrid(ceil((float)n / dimBlock.x),    // x = col 방향 = C의 열 수 n
>              ceil((float)m / dimBlock.y), 1); // y = row 방향 = C의 행 수 m
> ```
>
> 커널에서 `col`을 x로, `row`를 y로 계산했으니 그리드도 **x ↔ n, y ↔ m** 으로 맞춘다.
> 범위 검사는 **`(row < m) && (col < n)`**.

{: .참고 }
> **`memcmp(C, hC, size)`**: 두 메모리 영역을 바이트 단위로 비교. **같으면 0**을 반환한다. GPU 결과와 CPU 결과가 **비트 하나까지 똑같은지** 검사하는 것.

### 실행 결과 (기본 컴파일)

```
$ nvcc -o lec07_01 lec07_01.cu
$ ./lec07_01
Computation on host (CPU): 7403.915000 ms
Memory copy: host -> device: 0.854000 ms
Computation on device (GPU): 5.126000 ms
Memory copy: device -> host: 0.567000 ms
CUDA Total: 6.556000 ms
The matrix multiplication on the device (GPU) is not the same as the the host (CPU)
```

- **GPU 연산 시간은 CPU보다 약 1000배 적게 소요**
- **그런데 GPU 결과와 CPU 결과가 다르다** → 원인: **실수 연산의 반올림 오류(rounding error)**

{: .주의 }
> 슬라이드의 일부 Slurm 예제에는 job 제출 명령이 **`qsub job_gpu.sh`** 로 적혀 있지만, 실습 환경은 Slurm이므로 **`sbatch job_gpu.sh`** 가 맞다. (`qsub` 는 PBS 명령어)

---

## 반올림 오류 (rounding error)

실수(부동소수점) 연산은 **한정된 정밀도(finite-precision)** 를 쓰기 때문에 반올림 오류가 생긴다.

| 자료형 | 정밀도 | 유효자리수 | 크기 |
|---|---|---|---|
| `float` | single-precision (단정도) | **7자리** | **4바이트** |
| `double` | double-precision (배정도) | **15자리** | **8바이트** |

예:

```
float  r4 = 0.1234567891011121314   →  실제 값 0.1234568e+0         (7자리)
double r8 = 0.1234567891011121314   →  실제 값 0.123456789101112e+0 (15자리)

float  r4 = 10000.123456789101112   →  1.000012e+4
double r8 = 10000.123456789101112   →  1.00001234567891e+4
```

{: .시험 }
> **반올림 오류는 연산을 거칠수록 누적**된다. 그래서 실수 연산은 **결합법칙이 성립하지 않을 수 있다.**
>
> ```
> (a + b) + c  ≠  a + (b + c)
> ```
>
> 같은 식이라도 **계산 순서나 방식**이 다르면 결과가 달라진다.

### 해결 방법

1. **`float` 대신 `double`** 사용 → 오차는 줄지만 **여전히 반올림 오류는 존재**
2. **CUDA 반올림 함수**로 반올림 방식을 직접 지정

| 연산 | float | double |
|---|---|---|
| 덧셈 <code>x + y</code> | <code>&#95;&#95;fadd&#95;&#91;rn&#124;rz&#124;ru&#124;rd&#93;&#40;x, y&#41;</code> | <code>&#95;&#95;dadd&#95;&#91;rn&#124;rz&#124;ru&#124;rd&#93;&#40;x, y&#41;</code> |
| 곱셈 <code>x &#42; y</code> | <code>&#95;&#95;fmul&#95;&#91;rn&#124;rz&#124;ru&#124;rd&#93;&#40;x, y&#41;</code> | <code>&#95;&#95;dmul&#95;&#91;rn&#124;rz&#124;ru&#124;rd&#93;&#40;x, y&#41;</code> |
| FMA <code>x&#42;y+z</code> | <code>&#95;&#95;fmaf&#95;&#91;rn&#124;rz&#124;ru&#124;rd&#93;&#40;x, y, z&#41;</code> | <code>&#95;&#95;fma&#95;&#91;rn&#124;rz&#124;ru&#124;rd&#93;&#40;x, y, z&#41;</code> |
| 역수 <code>1.0/x</code> | <code>&#95;&#95;frcp&#95;&#91;rn&#124;rz&#124;ru&#124;rd&#93;&#40;x&#41;</code> | <code>&#95;&#95;drcp&#95;&#91;rn&#124;rz&#124;ru&#124;rd&#93;&#40;x&#41;</code> |
| 나눗셈 <code>x / y</code> | <code>&#95;&#95;fdiv&#95;&#91;rn&#124;rz&#124;ru&#124;rd&#93;&#40;x, y&#41;</code> | <code>&#95;&#95;ddiv&#95;&#91;rn&#124;rz&#124;ru&#124;rd&#93;&#40;x, y&#41;</code> |
| 제곱근 <code>√x</code> | <code>&#95;&#95;fsqrt&#95;&#91;rn&#124;rz&#124;ru&#124;rd&#93;&#40;x&#41;</code> | <code>&#95;&#95;dsqrt&#95;&#91;rn&#124;rz&#124;ru&#124;rd&#93;&#40;x&#41;</code> |

{: .시험 }
> **반올림 방식 4가지**
>
> | 접미사 | 이름 | 방향 |
> |---|---|---|
> | **`rn`** | round-to-nearest | **가장 가까운 값**으로 |
> | **`rz`** | round-towards-zero | **0 쪽**으로 (절삭) — 양수는 내림, 음수는 올림 |
> | **`ru`** | round up | **+∞ 쪽**으로 (올림) |
> | **`rd`** | round down | **−∞ 쪽**으로 (내림) |
>
> `rz` 예: `1.21000004f → 1.2100000f`, `-1.21000004f → -1.2100000f`
>
> 이름 규칙: **`__` + (f=float / d=double) + 연산 + `_` + 방식**. 단, float FMA만 **`__fmaf_`**, double FMA는 **`__fma_`**.

---

## FMA (fused multiply-add) 연산

`a × b + c` 를 계산하는 두 가지 방법:

| 방식 | 계산 과정 | 반올림 횟수 |
|---|---|---|
| **일반** | ① `m = a × b` → **반올림** ② `s = m + c` → **반올림** | **2번** |
| **FMA** | `a × b + c` 를 **명령어 하나로** 계산 → **반올림** | **1번** |

{: .중요 }
> **FMA 장점**: ① 반올림이 1번이라 **오차 누적이 적다** ② 명령어 하나로 처리해 **더 빠르다**

### CPU와 GPU의 FMA 기본 설정

{: .시험 }
> | | FMA 기본 사용? | 바꾸는 법 |
> |---|---|---|
> | **CPU (Intel, AMD)** | **사용 안 함** | `gcc -O3 -mfma code.c` |
> | **NVCC의 host 코드** (내부적으로 GCC 사용) | **사용 안 함** | `nvcc ... -Xcompiler "-O3 -mfma"` |
> | **NVCC의 device 코드** | **사용함** | `nvcc ... --fmad=false` 또는 커널에서 `__fmul_rn` 사용 |
>
> **lec07_01의 결과가 달랐던 진짜 이유**: CPU(host)는 FMA를 **안 쓰고**, GPU(device)는 FMA를 **써서** `C += A*B` 의 반올림 횟수가 달랐다.
> → **둘 중 한쪽에 맞추면** 결과가 같아진다.

### 해결 1 — CPU도 FMA 사용 (`-Xcompiler "-O3 -mfma"`)

```
$ nvcc -o lec07_01 lec07_01.cu -Xcompiler "-O3 -mfma"
$ ./lec07_01
Computation on host (CPU): 514.156000 ms
Memory copy: host -> device: 0.824000 ms
Computation on device (GPU): 5.135000 ms
Memory copy: device -> host: 1.631000 ms
CUDA Total: 7.598000 ms
The matrix multiplication on the device (GPU) is the same as the the host (CPU)
```

- **결과가 같아짐**
- `-O3` 최적화 덕분에 **CPU 연산 속도도 크게 향상** (7403 → 514 ms)
- 그래도 **GPU가 CPU보다 약 60배** 빠름

### 해결 2 — GPU도 FMA 미사용 (`--fmad=false`)

```
$ nvcc -o lec07_01 lec07_01.cu --fmad=false
$ ./lec07_01
Computation on host (CPU): 6919.059000 ms
Memory copy: host -> device: 0.830000 ms
Computation on device (GPU): 5.095000 ms
Memory copy: device -> host: 0.566000 ms
CUDA Total: 6.500000 ms
The matrix multiplication on the device (GPU) is the same as the the host (CPU)
```

- **결과가 같아짐**, GPU가 CPU보다 **약 1000배** 빠름

### 해결 3 — 커널에서 `__fmul_rn` 사용

곱셈만 따로 계산하고 반올림하게 해서, 컴파일러가 곱셈과 덧셈을 FMA로 합치지 못하게 한다.

```c
__global__ void matMul(float *A, float *B, float *C, int m, int n, int k)
{
    int col = (blockIdx.x * blockDim.x) + threadIdx.x;
    int row = (blockIdx.y * blockDim.y) + threadIdx.y;
    int index = row * n + col;

    if ((col < n) && (row < n)) {
        C[index] = 0;
        for (int offset = 0; offset < k; offset++)
            C[index] += __fmul_rn(A[row * k + offset], B[offset * n + col]);
    }
}
```

```
$ nvcc -o lec07_01 lec07_01.cu
$ ./lec07_01
Computation on host (CPU): 7247.040000 ms
Memory copy: host -> device: 0.844000 ms
Computation on device (GPU): 5.102000 ms
Memory copy: device -> host: 0.572000 ms
CUDA Total: 6.527000 ms
The matrix multiplication on the device (GPU) is the same as the the host (CPU)
```

{: .주의 }
> 슬라이드의 `__fmul_rn` 버전 커널은 범위 검사가 **`(col < n) && (row < n)`** 로 적혀 있다. m = n = 1024 라서 결과는 같지만, 원래는 **`row < m`** 이 맞다.

---

## 성능 비교 정리

{: .시험 }
> | 방법 | CPU (ms) | GPU 연산 (ms) | CUDA Total (ms) | GPU 대 CPU | 결과 일치 |
> |---|---|---|---|---|---|
> | 기본 컴파일 | 7403.915 | 5.126 | 6.556 | **약 1000배** | **X** |
> | `-Xcompiler "-O3 -mfma"` | 514.156 | 5.135 | 7.598 | **약 60배** | O |
> | `--fmad=false` | 6919.059 | 5.095 | 6.500 | **약 1000배** | O |
> | `__fmul_rn` | 7247.040 | 5.102 | 6.527 | **약 1000배** | O |
>
> **결론**
>
> 1. **스레드 하나 = C 원소 하나**로 펼치면 GPU가 CPU보다 **약 1000배** 빠르다.
> 2. 결과 불일치의 원인은 **FMA 사용 여부 차이로 인한 반올림 오류**다.
> 3. 해결은 **host에 FMA를 켜거나(`-mfma`)**, **device의 FMA를 끄거나(`--fmad=false`, `__fmul_rn`)**.
