# CUDA 치트시트

시험장에서 **머리에서 바로 꺼내 써야 하는 것**만 모았습니다.

## 1. CUDA 프로그램 전체 템플릿

```c
#include "cuda_runtime.h"
#include "device_launch_parameters.h"
#include <stdio.h>
#include <stdlib.h>
#include <string.h>

#define NUM_DATA 1024

__global__ void vecAdd(int *da, int *db, int *dc)
{
    int index = (blockIdx.x * blockDim.x) + threadIdx.x;
    if (index < NUM_DATA)
        dc[index] = da[index] + db[index];
}

int main(void)
{
    int *a, *b, *c;
    int *da, *db, *dc;
    int memsize = sizeof(int) * NUM_DATA;

    // 1) 호스트 메모리 할당 + 초기화
    a = (int *)malloc(memsize);
    b = (int *)malloc(memsize);
    c = (int *)malloc(memsize);
    memset(a, 0, memsize);
    memset(b, 0, memsize);
    memset(c, 0, memsize);
    for (int i = 0; i < NUM_DATA; i++) {
        a[i] = rand() % 10;
        b[i] = rand() % 10;
    }

    // 2) 디바이스 메모리 할당 + 초기화
    cudaMalloc(&da, memsize);
    cudaMalloc(&db, memsize);
    cudaMalloc(&dc, memsize);
    cudaMemset(da, 0, memsize);
    cudaMemset(db, 0, memsize);
    cudaMemset(dc, 0, memsize);

    // 3) 메모리 복사 (host -> device)
    cudaMemcpy(da, a, memsize, cudaMemcpyHostToDevice);
    cudaMemcpy(db, b, memsize, cudaMemcpyHostToDevice);

    // 4) 커널 실행 + 동기화
    dim3 dimBlock(256, 1, 1);
    dim3 dimGrid(ceil((float)NUM_DATA / (float)dimBlock.x), 1, 1);
    vecAdd <<<dimGrid, dimBlock>>> (da, db, dc);
    cudaDeviceSynchronize();

    // 5) 메모리 복사 (device -> host)
    cudaMemcpy(c, dc, memsize, cudaMemcpyDeviceToHost);

    // 6) 해제
    cudaFree(da); cudaFree(db); cudaFree(dc);
    free(a); free(b); free(c);
    return 0;
}
```

{: .중요 }
> 순서: **호스트 할당 → 디바이스 할당 → H2D 복사 → 커널 → 동기화 → D2H 복사 → 해제**

---

## 2. 메모리 API

```c
cudaError_t cudaMalloc(void **ptr, size_t size);
cudaError_t cudaFree(void *ptr);
cudaError_t cudaMemset(void *ptr, int value, size_t size);
cudaError_t cudaMemcpy(void *dst, const void *src, size_t size, cudaMemcpyKind kind);
cudaError_t cudaMemGetInfo(size_t *free, size_t *total);
const char* cudaGetErrorName(cudaError_t error);
```

| 복사 방향 | 열거형 |
|---|---|
| 호스트 → 디바이스 | `cudaMemcpyHostToDevice` |
| 디바이스 → 호스트 | `cudaMemcpyDeviceToHost` |
| 디바이스 → 디바이스 | `cudaMemcpyDeviceToDevice` |
| 자동 판단 | `cudaMemcpyDefault` |

- 성공 = `cudaSuccess` (0)
- `cudaMalloc`의 첫 인자는 **`&포인터`** (포인터의 포인터)
- `cudaMemcpy`의 인자 순서는 **`dst, src`**

---

## 3. 인덱싱 공식

### 1차원 배열

```c
index = (blockIdx.x * blockDim.x) + threadIdx.x;
```

### 2차원 배열

```c
index = row * COL_SIZE + col;
```

| 조합 | `col` | `row` |
|---|---|---|
| 1D grid + 1D block | `blockIdx.x * blockDim.x + threadIdx.x` | for 루프 |
| 2D grid + 1D block | `blockIdx.x * blockDim.x + threadIdx.x` | `blockIdx.y` |
| 2D grid + 2D block | `blockIdx.x * blockDim.x + threadIdx.x` | `blockIdx.y * blockDim.y + threadIdx.y` |

### 전역 번호 (일반형)

```
NUM_THREAD_IN_BLOCK = blockDim.x * blockDim.y * blockDim.z

BLOCK_2D_TID = threadIdx.y * blockDim.x + threadIdx.x
BLOCK_3D_TID = threadIdx.z * (blockDim.y * blockDim.x) + BLOCK_2D_TID

GRID_1D_TID = blockIdx.x * NUM_THREAD_IN_BLOCK + BLOCK_3D_TID
GRID_2D_TID = blockIdx.y * (gridDim.x * NUM_THREAD_IN_BLOCK) + GRID_1D_TID
GRID_3D_TID = blockIdx.z * (gridDim.y * gridDim.x * NUM_THREAD_IN_BLOCK) + GRID_2D_TID
```

---

## 4. 숫자로 외울 것

| 항목 | 값 |
|---|---|
| **워프 크기** | **32** |
| **블록당 최대 스레드 수** | **1024** |
| `blockDim.x`, `blockDim.y` 최대 | **1024** |
| `blockDim.z` 최대 | **64** |
| `gridDim.x` 최대 | **2³¹ − 1** |
| `gridDim.y`, `gridDim.z` 최대 | **65535** |
| 그리드·블록 최대 차원 | **3** |
| 스레드당 최대 32-bit 레지스터 | **255** |
| 스레드당 최대 local memory | **512KB** |
| Constant memory size | **64KB** |
| Perf 등급 | **P0 ~ P12** (작을수록 좋음) |
| MIG 최대 분할 | **7개** |

---

## 5. 계층 대응

| 소프트웨어 | 하드웨어 |
|---|---|
| **스레드(thread)** | **CUDA core** |
| **블록(block)** | **SM (Streaming Multiprocessor)** |
| **그리드(grid)** | **GPU (device)** |

---

## 6. 키워드 / 확장자

| 키워드 | 호출 | 실행 |
|---|---|---|
| `__host__` (기본값) | host | host |
| `__device__` | device | device |
| `__global__` (커널) | **host** | **device** |

| | 호스트 | 디바이스 |
|---|---|---|
| 소스 | `.c` / `.cpp` | **`.cu`** |
| 헤더 | `.h` | **`.cuh`** |

---

## 7. 컴파일 / 실행 명령어

```bash
$ nvcc -o prog prog.cu                      # 컴파일
$ nvcc -o prog dev.cu host.cpp              # 분리 컴파일
$ ./prog

$ nvcc --version                            # NVCC 버전
$ nvidia-smi                                # GPU 상태
$ watch -n 1 -d "nvidia-smi"                # 1초마다 갱신

$ sbatch job_gpu.sh                         # Slurm job 제출
$ cat prog.log                              # 결과 확인
$ tail -f prog.log

$ quota -s                                  # 디스크 할당량 확인
$ passwd                                    # 비밀번호 변경
```

### Slurm job 스크립트

```bash
#!/bin/sh
#SBATCH -J job_name
#SBATCH -p gpu
#SBATCH --wait
#SBATCH --nodes=1
#SBATCH --ntasks-per-node=1
#SBATCH --gres=gpu:1
#SBATCH -t 01:30:00
#SBATCH -o job_stdout.%j.log
#SBATCH -e job_stderr.%j.log

cd $SLURM_SUBMIT_DIR
./prog >& prog.log
```

---

## 8. 시간 측정

```c
#include <time.h>
clock_t start, end;

start = clock();
kernel <<<dimGrid, dimBlock>>> (...);
cudaDeviceSynchronize();          // 반드시 end 앞에!
end = clock();

printf("%f ms\n", (double)(end - start) * 1000.0 / CLOCKS_PER_SEC);
```

**CUDA Total = 메모리 복사 시간 + GPU 연산 시간**

---

## 9. 자주 틀리는 것

{: .주의 }
> - **`cudaDeviceSynchronize()` 빠뜨림** → `printf` 안 나옴, 시간 측정 엉뚱해짐
> - `cudaMalloc`에 **`&` 빠뜨림**
> - `cudaMemcpy` 인자 순서 (**`dst` 먼저**)
> - **`ceil()` 쓰면 커널 안 `if` 범위 검사 필수** (둘은 항상 세트)
> - **블록당 스레드 1024 초과** → 결과가 조용히 틀림
> - `<<< >>>` 를 **`.cpp` 파일에 쓰면 컴파일 에러** (`.cu`에만 가능)
> - **`Dim`은 개수, `Idx`는 번호** / **`grid-`는 블록용, `block-`은 스레드용**
> - **SIMT(GPU, 스레드) vs SIMD(CPU, 데이터)**
> - quota 표에서 **`quota` 열 = soft, `limit` 열 = hard**

---

## 10. [기말] 실행 모델 대응

| SW | HW | 비고 |
|---|---|---|
| 스레드 | **CUDA core** | 컨텍스트를 **레지스터**에 둠 → 스위칭 오버헤드 거의 없음 |
| 워프 (32 스레드) | 워프 스케줄러 | **SIMT**, 분기하면 경로를 **순차** 실행 (워프 분기) |
| 블록 | **SM** | 블록은 SM들에 **균등 분배** |
| 그리드 | **GPU** | |

- 코어보다 많은 스레드 → 메모리 대기 중인 워프 대신 다른 워프 실행 → **지연 숨기기 (latency hiding)**
- RTX 3070: CC **8.6**, SM **46**개 × SM당 **128** core = **5888** core, 8191.50 MB

---

## 11. [기말] 행렬곱 커널 (외울 것)

```c
// lec07_01 — global memory
__global__ void matMul(float *A, float *B, float *C, int m, int n, int k)
{
    int col = (blockIdx.x * blockDim.x) + threadIdx.x;    // x → col (최적화!)
    int row = (blockIdx.y * blockDim.y) + threadIdx.y;
    int index = row * n + col;
    if ((row < m) && (col < n)) {
        C[index] = 0.0;
        for (int offset = 0; offset < k; offset++)
            C[index] += A[row * k + offset] * B[offset * n + col];
    }
}

dim3 dimBlock(BLOCK_SIZE, BLOCK_SIZE, 1);
dim3 dimGrid(ceil((float)n / (float)dimBlock.x), ceil((float)m / (float)dimBlock.y), 1);   // x ↔ n, y ↔ m
matMul <<<dimGrid, dimBlock>>> (dA, dB, dC, m, n, k);
```

```c
// lec09_01 — shared memory 타일링 (커널만 교체)
int localCol = threadIdx.x, localRow = threadIdx.y;
float val = 0;
__shared__ float subA[BLOCK_SIZE][BLOCK_SIZE];
__shared__ float subB[BLOCK_SIZE][BLOCK_SIZE];

for (int bID = 0; bID < ceil((float)k / (float)BLOCK_SIZE); bID++) {
    int stride = bID * BLOCK_SIZE;
    subA[localRow][localCol] = ((row >= m) || (stride + localCol >= k)) ? 0.0 : A[row * k + (stride + localCol)];
    subB[localRow][localCol] = ((col >= n) || (stride + localRow >= k)) ? 0.0 : B[(stride + localRow) * n + col];
    __syncthreads();                       // ① 복사 끝날 때까지
    for (int i = 0; i < BLOCK_SIZE; i++)
        val += subA[localRow][i] * subB[i][localCol];
    __syncthreads();                       // ② 계산 끝날 때까지 (덮어쓰기 전)
}
if ((row < m) && (col < n))
    C[row * n + col] = val;
```

(슬라이드는 `if/else`로 씀. 위는 줄인 표기)

---

## 12. [기말] FMA · 반올림

| | FMA 기본값 |
|---|---|
| CPU (gcc) | **사용 안 함** |
| NVCC host 코드 | **사용 안 함** |
| NVCC device 코드 | **사용함** |

→ GPU만 `a*b+c` 를 한 번에 반올림 → CPU와 결과가 **"not the same"**

| 해결 | 방법 |
|---|---|
| CPU도 FMA | `nvcc ... -Xcompiler "-O3 -mfma"` |
| GPU FMA 끄기 | `nvcc ... --fmad=false` |
| 커널에서 막기 | `C[index] += __fmul_rn(a, b);` |

- float 유효 7자리 / 4B, double 15자리 / 8B, **(a+b)+c ≠ a+(b+c)**

---

## 13. [기말] 메모리 계층

| 메모리 | 범위 | 위치 | 속도 | 선언 |
|---|---|---|---|---|
| Register | 스레드 | on-chip | **가장 빠름** | 지역 변수 |
| Local | 스레드 | **off-chip** (device) | 느림 | 레지스터 넘친 지역 변수 |
| Shared | **블록** | on-chip | 빠름 | `__shared__` / `extern __shared__` |
| Global | 그리드 | off-chip | 느림 | `cudaMalloc` |
| Constant | 그리드 | off-chip + 전용 캐시 | 빠름, **읽기 전용** | `__constant__` + `cudaMemcpyToSymbol` |
| Texture | 그리드 | off-chip + 전용 캐시 | 빠름, 읽기 전용 | |

| 숫자 | 값 |
|---|---|
| SM당 레지스터 | **64K** (블록 1024 스레드면 스레드당 64개), 스레드당 최대 **255** |
| SM당 L1 + shared | **228 KB** |
| constant memory | **64 KB** |
| cache line | **128 B** |
| 워프 | **32** 스레드 |

- 캐시: **L1은 SM마다**, **L2는 모든 SM이 공유** / `cudaFuncSetCacheConfig(kernel, cudaFuncCachePreferShared)`
- **Occupancy = 활성 워프 수 / SM당 최대 워프 수**

---

## 14. [기말] 메모리 접근 최적화 (coalescing)

- C는 **row-major** → 메모리에서 연속인 방향 = **col**
- 워프는 **threadIdx.x 순서**로 묶임 (x → y → z)
- 그러므로 **threadIdx.x → col** 매핑 = 워프 32개가 **연속 주소** 접근 = cache hit ↑

| | x → col (적용) | x → row (미적용) |
|---|---|---|
| global | lec07_01 **6.556 ms** | lec10_01_x_row 18.375 ms (**2.8배 느림**) |
| shared | lec09_01 **3.023 ms** | lec10_02_x_row 5.143 ms (**1.7배 느림**) |

---

## 15. [기말] 동기화 · 원자함수

| | 함수 |
|---|---|
| 블록 장벽 | `__syncthreads()` |
| 워프 장벽 | `__syncwarp()` |
| 커널 시작·종료 | **암묵적 동기화** |
| 상호배제 | `atomicAdd(addr, val)`, `atomicSub`, `atomicExch`, `atomicMin/Max`, `atomicInc/Dec`, `atomicCAS` |

lec11_02 (1024×1024 스레드 세기): noSync **47 (틀림)** / global atomic 1048576, 0.041 ms / **shared atomic 1048576, 0.020 ms**

```c
__shared__ int sa;
if (threadIdx.x == 0 && threadIdx.y == 0) sa = 0;
__syncthreads();
atomicAdd(&sa, 1);                           // 블록 안: shared에 원자 연산
__syncthreads();
if (threadIdx.x == 0 && threadIdx.y == 0)
    atomicAdd(a, sa);                        // 블록당 1번만 global에
```

---

## 16. [기말] 스트림 · 이벤트 템플릿

```c
cudaMallocHost(&in, bytes);                  // pinned memory (비동기 복사 필수)
cudaStream_t stream[NUM_STREAM];             // 보통 4개
for (int i = 0; i < NUM_STREAM; i++) cudaStreamCreate(&stream[i]);

int chunkSize = ARRAY_SIZE / NUM_STREAM;
for (int i = 0; i < NUM_STREAM; i++) {
    int offset = chunkSize * i;
    cudaMemcpyAsync(dIn + offset, in + offset, sizeof(int) * chunkSize, cudaMemcpyHostToDevice, stream[i]);
}
for (int i = 0; i < NUM_STREAM; i++) {
    int offset = chunkSize * i;
    myKernel <<<NUM_BLOCK / NUM_STREAM, NUM_THREAD, 0, stream[i]>>> (dIn + offset, dOut + offset);
}
for (int i = 0; i < NUM_STREAM; i++) {
    int offset = chunkSize * i;
    cudaMemcpyAsync(out + offset, dOut + offset, sizeof(int) * chunkSize, cudaMemcpyDeviceToHost, stream[i]);
}
cudaDeviceSynchronize();
for (int i = 0; i < NUM_STREAM; i++) cudaStreamDestroy(stream[i]);
cudaFreeHost(in);
```

```c
cudaEvent_t start, stop;  float time;
cudaEventCreate(&start);  cudaEventCreate(&stop);
cudaEventRecord(start);                      // (event, stream = 0)
/* ... */
cudaEventRecord(stop);
cudaEventSynchronize(stop);
cudaEventElapsedTime(&time, start, stop);    // ms
cudaEventDestroy(start);  cudaEventDestroy(stop);
```

- 같은 스트림 = **FIFO 순차**, 다른 스트림 = **비동기 동시**
- 동기화: `cudaDeviceSynchronize` (전부) / `cudaStreamSynchronize` (스트림) / `cudaEventSynchronize` (이벤트)
- lec11_03: Single **72.297** → Multiple **40.248 ms** (약 1.7배)
- 다중 GPU: `cudaGetDeviceCount`, `cudaSetDevice(i)`, `cudaGetDevice`

---

## 17. [기말] BLAS / cuBLAS

```
C = alpha * op(A) * op(B) + beta * C        (곱만 하려면 alpha = 1, beta = 0)
```

```c
// CPU — row-major 그대로
cblas_dgemm(CblasRowMajor, CblasNoTrans, CblasNoTrans, m, n, k, alpha, A, k, B, n, beta, C, n);

// GPU — cuBLAS는 column-major → Cᵀ = BᵀAᵀ 이용: B, A 순서 + m, n 교환
cublasHandle_t handle;
cublasCreate(&handle);
cublasDgemm(handle, CUBLAS_OP_N, CUBLAS_OP_N, n, m, k, &alpha, dB, n, dA, k, &beta, dC, n);
cublasDestroy(handle);
```

| 인자 | 의미 |
|---|---|
| M / N / K | C의 행 수 / C의 열 수 / 공통 차원 |
| lda / ldb / ldc | leading dimension = (row-major) 각 행렬의 **열 수** |
| cblas alpha·beta | **값** / cublas alpha·beta: **포인터** |

| 1024² double | 시간 (ms) |
|---|---|
| CPU for (GNU) | 959.97 |
| OpenBLAS | **5.86** (약 163배) |
| for (Intel) / MKL | 72.45 / 25.28 (약 2.86배) |
| CUDA kernel | **12.69** |
| cuBLAS | 34.43 (kernel이 약 2.71배 빠름, **오버헤드**) |
| NumPy / CuPy | 8.96 / 38.08 |

- 컴파일: `-lcublas`, OpenBLAS `-lopenblas`, MKL `-qmkl`, `export OMP_NUM_THREADS=8`

---

## 18. [기말] 자주 틀리는 것

{: .주의 }
> - 행렬곱 `dimGrid` 는 **x ↔ n (열), y ↔ m (행)** 순서
> - **threadIdx.x → col** 이어야 빠르다 (row로 하면 2.8배/1.7배 느려짐)
> - shared 타일링에서 **`__syncthreads()` 두 번** 다 필요, 루프 안에서 `if` 로 스레드를 빼면 안 됨 (범위 밖은 **0으로 채움**)
> - 슬라이드 오타: `localRaw` → **`localRow`**, `cudaStreamDestory` → **`cudaStreamDestroy`**, `qsub` → **`sbatch`**
> - **local memory는 off-chip** (느림), constant memory는 **커널에서 쓰기 불가**
> - `cudaMemcpyAsync` 는 **pinned memory** (`cudaMallocHost`) + **5번째 인자 스트림** 필수, 안 주면 NULL 스트림
> - 실행 구성 3번째 인자 = **동적 shared memory 크기** (안 쓰면 0), 4번째 = **스트림**
> - 원자함수는 정확하지만 **순차 처리라 느림** → shared에서 먼저 모으고 global엔 블록당 1번
> - cuBLAS는 **column-major** → `cublasDgemm(..., n, m, k, &alpha, dB, n, dA, k, &beta, dC, n)`, alpha/beta는 **`&`**
> - FMA 때문에 GPU 결과가 "not the same" → `-mfma` / `--fmad=false` / `__fmul_rn`
