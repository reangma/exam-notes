# 코드 모음

실습에 나온 **API 레퍼런스와 전체 소스코드**만 모은 페이지입니다. 설명은 각 강의 페이지에, 여기는 **칠 것**만 있습니다.

## API 레퍼런스

### 헤더

```c
#include "cuda_runtime.h"              // CUDA runtime API
#include "device_launch_parameters.h"
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
#include <time.h>
```

### 함수 실행 위치 키워드

```c
__host__    void f(void);     // host에서 호출, host에서 실행 (기본값, 생략 가능)
__device__  void f(void);     // device에서 호출, device에서 실행
__global__  void f(void);     // host에서 호출, device에서 실행 → 커널(kernel)
```

### 커널 호출

```c
kernel <<< 그리드차원크기, 블록차원크기 >>> (인자);

kernel <<< 1, n >>> ();               // 블록 1개, 스레드 n개
kernel <<< n, m >>> ();               // 블록 n개, 블록당 스레드 m개

dim3 dimGrid(3, 2, 1);                // dim3 자료형 사용
dim3 dimBlock(6, 4, 2);
kernel <<< dimGrid, dimBlock >>> ();

dim3 dimGrid(4);                      // 차원 크기가 1이면 생략 가능
dim3 dimBlock(8);                     // = dim3 dimBlock(8,1,1);
```

### 동기화

```c
cudaDeviceSynchronize();              // 호스트가 디바이스의 커널 수행 완료까지 대기
```

### 메모리 API

```c
cudaError_t cudaMalloc(void **ptr, size_t size);
cudaError_t cudaFree(void *ptr);
cudaError_t cudaMemset(void *ptr, int value, size_t size);
cudaError_t cudaMemcpy(void *dst, const void *src, size_t size,
                       enum cudaMemcpyKind kind);
cudaError_t cudaMemGetInfo(size_t *free, size_t *total);
const char* cudaGetErrorName(cudaError_t error);
```

| 함수 | 설명 |
|---|---|
| `cudaMalloc()` | 디바이스 메모리(global memory) 할당 |
| `cudaFree()` | 디바이스 메모리 해제 |
| `cudaMemset()` | 디바이스 메모리 초기화 |
| `cudaMemcpy()` | 호스트와 디바이스 사이의 메모리 복사 |
| `cudaMemGetInfo()` | 디바이스 메모리 총 크기 / 사용 가능 크기 |
| `cudaGetErrorName()` | 에러 코드를 문자열로 변환 |

성공 시 **`cudaSuccess` (0)** 반환, 실패 시 0 이외의 값 반환.

**cudaMemcpyKind 열거형**

```c
cudaMemcpyHostToHost
cudaMemcpyHostToDevice      // 호스트 → 디바이스
cudaMemcpyDeviceToHost      // 디바이스 → 호스트
cudaMemcpyDeviceToDevice
cudaMemcpyDefault           // 통합 메모리 지원 시 자동 판단
```

### 내장 변수

```c
gridDim.x,   gridDim.y,   gridDim.z      // 그리드 내 각 차원의 블록 수
blockIdx.x,  blockIdx.y,  blockIdx.z     // 그리드 내 블록 번호
blockDim.x,  blockDim.y,  blockDim.z     // 블록 내 각 차원의 스레드 수
threadIdx.x, threadIdx.y, threadIdx.z    // 블록 내 스레드 번호
```

### 인덱싱 공식

```c
// 1차원 배열, 1차원 그리드 + 1차원 블록
index = (blockIdx.x * blockDim.x) + threadIdx.x;

// 2차원 배열 공통
index = row * COL_SIZE + col;

// 2차원 배열, 조합별 col / row
col = (blockIdx.x * blockDim.x) + threadIdx.x;   // 세 조합 모두 동일
row = /* 1D grid + 1D block */  for 루프로 순회
row = /* 2D grid + 1D block */  blockIdx.y;
row = /* 2D grid + 2D block */  (blockIdx.y * blockDim.y) + threadIdx.y;
```

### 시간 측정

```c
#include <time.h>
clock_t start, end;

start = clock();
kernel <<<dimGrid, dimBlock>>> (...);
cudaDeviceSynchronize();          // 반드시 end 앞에
end = clock();

printf("%f ms\n", (double)(end - start) * 1000.0 / CLOCKS_PER_SEC);
```

### GPU 정보 (8강)

```c
int ngpus;
cudaGetDeviceCount(&ngpus);                 // GPU 수
cudaDeviceProp devProp;
cudaGetDeviceProperties(&devProp, 0);       // 0번 GPU 정보
devProp.name / major / minor / multiProcessorCount / totalGlobalMem
_ConvertSMVer2Cores(major, minor)           // SM당 CUDA core 수 (helper_cuda.h)
```

### 반올림 지정 연산 (9강)

```c
__fmul_rn(x, y)     // float 곱셈, round to nearest even (FMA로 합쳐지지 않음)
__fadd_rn(x, y)     // float 덧셈
__dmul_rn(x, y)     // double 곱셈
// 접미사: _rn (nearest even) / _rz (zero) / _ru (+∞) / _rd (-∞)
```

### Shared / Constant memory (10강)

```c
__shared__ float sub[BLOCK_SIZE][BLOCK_SIZE];      // 정적 할당 (커널 안)
extern __shared__ int smem[];                      // 동적 할당 (커널 밖)
kernel <<<grid, block, sizeof(int) * size>>> ();   // 3번째 인자 = 동적 shared 크기

__constant__ int constMem[512];                    // 전역 선언, 커널에서 읽기 전용
cudaMemcpyToSymbol(constMem, table, sizeof(int) * 512);   // 호스트에서 초기화

cudaFuncSetCacheConfig(kernel, cudaFuncCachePreferShared);  // PreferNone / Shared / L1 / Equal
```

### 동기화 · 원자함수 (13강)

```c
__syncthreads();                      // 블록 내 스레드 장벽
__syncwarp();                         // 워프(32개) 내 스레드 장벽

atomicAdd(int* addr, int val);        // *addr += val
atomicSub / atomicExch / atomicMin / atomicMax
atomicInc / atomicDec (unsigned int)
atomicCAS(int* addr, int compare, int val);   // compare and swap
```

### 스트림 · pinned memory (13강)

```c
cudaStream_t stream[4];
cudaStreamCreate(&stream[i]);
kernel <<<grid, block, 0, stream[i]>>> (...);       // 4번째 인자 = 스트림
cudaMemcpyAsync(dst, src, bytes, kind, stream[i]);  // 비동기 복사 (pinned 필수)
cudaStreamSynchronize(stream[i]);                   // 특정 스트림 대기
cudaStreamQuery(stream[i]);                         // cudaSuccess / cudaErrorNotReady
cudaStreamDestroy(stream[i]);

cudaMallocHost(&ptr, bytes);          // pinned memory 할당
cudaFreeHost(ptr);                    // pinned memory 해제
```

### 이벤트 (13강)

```c
cudaEvent_t start, stop;
float time;
cudaEventCreate(&start);
cudaEventCreate(&stop);
cudaEventRecord(start);               // 2번째 인자 생략 = NULL 스트림
/* ... H2D, kernel, D2H ... */
cudaEventRecord(stop);
cudaEventSynchronize(stop);           // 또는 cudaDeviceSynchronize()
cudaEventElapsedTime(&time, start, stop);   // ms
cudaEventDestroy(start);
cudaEventDestroy(stop);
```

### 다중 GPU (13강)

```c
cudaGetDeviceCount(&count);
cudaSetDevice(1);                     // 이후 작업은 1번 GPU
cudaGetDevice(&dev);                  // 현재 GPU 번호
```

### BLAS / cuBLAS (14강)

```c
// CPU BLAS (#include <cblas.h> 또는 <mkl.h>) — C = alpha*A*B + beta*C
cblas_dgemm(CblasRowMajor, CblasNoTrans, CblasNoTrans,
            m, n, k, alpha, A, k, B, n, beta, C, n);

// cuBLAS (#include <cublas_v2.h>) — column-major이므로 B, A 순서 + m, n 교환
cublasHandle_t handle;
cublasCreate(&handle);
cublasDgemm(handle, CUBLAS_OP_N, CUBLAS_OP_N,
            n, m, k, &alpha, dB, n, dA, k, &beta, dC, n);
cublasDestroy(handle);
```

### 시간 측정 (clock_gettime, 14강)

```c
double elapsed_time(struct timespec start, struct timespec end)
{
    return ((end.tv_sec - start.tv_sec) + (end.tv_nsec - start.tv_nsec) * 1.0e-9);
}

struct timespec start, end;
clock_gettime(CLOCK_MONOTONIC, &start);
/* ... */
clock_gettime(CLOCK_MONOTONIC, &end);
printf("%.6f ms\n", elapsed_time(start, end) * 1000.0);
```

---

## 전체 소스코드

### lec02_01.cu — Hello CUDA

```c
#include "cuda_runtime.h"
#include "device_launch_parameters.h"
#include <stdio.h>

__global__ void helloCUDA(void)                 // 커널 정의
{
    printf("Hello CUDA from GPU!\n");
}

int main(void)
{
    printf("Hello CUDA from CPU!\n");

    helloCUDA <<<1, 10>>>();                    // 커널 호출

    cudaDeviceSynchronize();                    // 디바이스 동기화

    return 0;
}
```

### lec02_02 — 호스트/디바이스 코드 분리

**lec02_02_device.cuh**

```c
#include "cuda_runtime.h"
#include "device_launch_parameters.h"
#include <stdio.h>

__global__ void helloCUDA(void);
__host__ void helloCUDACall(void);              // __host__ 생략 가능
```

**lec02_02_device.cu**

```c
#include "lec02_02_device.cuh"

__global__ void helloCUDA(void)
{
    printf("Hello CUDA from GPU!\n");
}

__host__ void helloCUDACall(void) {
    helloCUDA <<<1, 10>>> ();                   // 커널 호출은 .cu 안에서만
}
```

**lec02_02_host.cpp**

```cpp
#include "lec02_02_device.cuh"

int main(void)
{
    printf("Hello CUDA from CPU!\n");
    helloCUDACall();
    cudaDeviceSynchronize();
    return 0;
}
```

```bash
$ nvcc -o lec02_02 lec02_02_device.cu lec02_02_host.cpp
```

### lec03_02.cu — 디바이스 메모리 할당/초기화/해제

```c
#include "cuda_runtime.h"
#include "device_launch_parameters.h"

int main(void)
{
    int *dDataPtr;
    cudaMalloc(&dDataPtr, sizeof(int) * 32);     // 할당
    cudaMemset(dDataPtr, 0, sizeof(int) * 32);   // 초기화
    cudaFree(dDataPtr);                          // 해제
}
```

### lec03_03.cu — 메모리 정보 + 에러 코드 확인

```c
#include "cuda_runtime.h"
#include "device_launch_parameters.h"
#include <stdio.h>

void checkDeviceMemory(void)
{
    size_t free, total;
    cudaMemGetInfo(&free, &total);
    printf("Device memory (free/total) = %ld/%ld bytes\n", free, total);
}

int main(void)
{
    int *dDataPtr;
    cudaError_t errorCode;

    checkDeviceMemory();

    errorCode = cudaMalloc(&dDataPtr, sizeof(int) * 1024 * 1024);
    printf("cudaMalloc - %s\n", cudaGetErrorName(errorCode));
    checkDeviceMemory();

    errorCode = cudaMemset(dDataPtr, 0, sizeof(int) * 1024 * 1024);
    printf("cudaMemset - %s\n", cudaGetErrorName(errorCode));

    errorCode = cudaFree(dDataPtr);
    printf("cudaFree - %s\n", cudaGetErrorName(errorCode));
    checkDeviceMemory();
}
```

### lec03_04.cu — cudaMemcpy

```c
#include "cuda_runtime.h"
#include "device_launch_parameters.h"
#include <stdio.h>

__global__ void printData(int *_dDataPtr)
{
    printf("%d", _dDataPtr[threadIdx.x]);
}

__global__ void setData(int *_dDataPtr)
{
    _dDataPtr[threadIdx.x] = 2;
}

int main(void)
{
    int data[10] = {0};
    for (int i = 0; i < 10; i++)
        data[i] = 1;

    int *dDataPtr;
    cudaMalloc(&dDataPtr, sizeof(int) * 10);
    cudaMemset(dDataPtr, 0, sizeof(int) * 10);

    printf("Data in device: ");
    printData <<<1, 10>>> (dDataPtr);

    cudaMemcpy(dDataPtr, data, sizeof(int) * 10, cudaMemcpyHostToDevice);
    printf("\nHost -> Device: ");
    printData <<<1, 10>>> (dDataPtr);

    setData <<<1, 10>>> (dDataPtr);

    cudaMemcpy(data, dDataPtr, sizeof(int) * 10, cudaMemcpyDeviceToHost);
    printf("\nDevice -> Host: ");
    for (int i = 0; i < 10; i++)
        printf("%d", data[i]);
    printf("\n");

    cudaFree(dDataPtr);
}
```

### lec03_05.cu — CPU 벡터합

```c
#include <stdio.h>
#include <stdlib.h>
#include <string.h>

#define NUM_DATA 1024

int main(void)
{
    int *a, *b, *c;
    int memsize = sizeof(int) * NUM_DATA;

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

    for (int i = 0; i < NUM_DATA; i++)
        c[i] = a[i] + b[i];

    free(a); free(b); free(c);
    return 0;
}
```

### lec03_06.cu — GPU 벡터합

```c
#include "cuda_runtime.h"
#include "device_launch_parameters.h"
#include <stdio.h>
#include <stdlib.h>
#include <string.h>

#define NUM_DATA 1024

__global__ void vecAdd(int *_a, int *_b, int *_c)
{
    int tID = threadIdx.x;
    _c[tID] = _a[tID] + _b[tID];
}

int main(void)
{
    int *a, *b, *c, *hc;
    int *da, *db, *dc;
    int memsize = sizeof(int) * NUM_DATA;
    int result;

    // 호스트 메모리 할당
    a  = (int *)malloc(memsize);
    b  = (int *)malloc(memsize);
    c  = (int *)malloc(memsize);
    hc = (int *)malloc(memsize);

    // 호스트 메모리 초기화
    memset(a, 0, memsize);
    memset(b, 0, memsize);
    memset(c, 0, memsize);
    memset(hc, 0, memsize);

    for (int i = 0; i < NUM_DATA; i++) {
        a[i] = rand() % 10;
        b[i] = rand() % 10;
    }

    // CPU 연산 (비교용)
    for (int i = 0; i < NUM_DATA; i++)
        hc[i] = a[i] + b[i];

    // 디바이스 메모리 할당
    cudaMalloc(&da, memsize);
    cudaMalloc(&db, memsize);
    cudaMalloc(&dc, memsize);

    // 디바이스 메모리 초기화
    cudaMemset(da, 0, memsize);
    cudaMemset(db, 0, memsize);
    cudaMemset(dc, 0, memsize);

    // 메모리 복사 (host -> device)
    cudaMemcpy(da, a, memsize, cudaMemcpyHostToDevice);
    cudaMemcpy(db, b, memsize, cudaMemcpyHostToDevice);

    // GPU 연산
    vecAdd <<<1, NUM_DATA>>> (da, db, dc);
    cudaDeviceSynchronize();

    // 메모리 복사 (device -> host)
    cudaMemcpy(c, dc, memsize, cudaMemcpyDeviceToHost);

    // 디바이스 메모리 해제
    cudaFree(da);
    cudaFree(db);
    cudaFree(dc);

    // 결과 비교
    result = memcmp(c, hc, memsize);
    if (result == 0)
        printf("The vector sum on the device (GPU) is the same as the host (CPU)\n");
    else
        printf("The vector sum on the device (GPU) is not the same as the host (CPU)\n");

    free(a); free(b); free(c); free(hc);
    return 0;
}
```

### lec03_07.cu — 시간 측정 (커널 호출 부분)

```c
start_total = clock();

// 메모리 복사 (host -> device)
start = clock();
cudaMemcpy(da, a, memsize, cudaMemcpyHostToDevice);
cudaMemcpy(db, b, memsize, cudaMemcpyHostToDevice);
end = clock();
printf("Memory copy: host -> device: %f ms\n",
       (double)(end - start) * 1000.0 / CLOCKS_PER_SEC);

// GPU 연산
start = clock();
vecAdd <<<1, NUM_DATA>>> (da, db, dc);
cudaDeviceSynchronize();          // 없으면 커널 수행 시간이 정상 측정되지 않음
end = clock();
printf("Computation on device (GPU): %f ms\n",
       (double)(end - start) * 1000.0 / CLOCKS_PER_SEC);

// 메모리 복사 (device -> host)
start = clock();
cudaMemcpy(c, dc, memsize, cudaMemcpyDeviceToHost);
end = clock();
printf("Memory copy: device -> host: %f ms\n",
       (double)(end - start) * 1000.0 / CLOCKS_PER_SEC);

end_total = clock();
printf("CUDA Total: %f ms\n",
       (double)(end_total - start_total) * 1000.0 / CLOCKS_PER_SEC);
```

### lec04_01.cu — 내장 변수 확인

```c
#include "cuda_runtime.h"
#include "device_launch_parameters.h"
#include <stdio.h>
#include <stdlib.h>
#include <string.h>

__global__ void checkIndex(void)
{
    printf("gridDim:(%d, %d, %d) blockDim:(%d, %d, %d) "
           "blockIdx:(%d, %d, %d) threadIdx:(%d, %d, %d)\n",
           gridDim.x,  gridDim.y,  gridDim.z,
           blockDim.x, blockDim.y, blockDim.z,
           blockIdx.x, blockIdx.y, blockIdx.z,
           threadIdx.x, threadIdx.y, threadIdx.z);
}

int main(void)
{
    dim3 dimGrid(2, 1, 1);                      // dim3 dimGrid(2); 와 동일
    dim3 dimBlock(3, 1, 1);                     // dim3 dimBlock(3); 와 동일

    checkIndex <<< dimGrid, dimBlock >>> ();    // checkIndex <<< 2, 3 >>> (); 와 동일
    cudaDeviceSynchronize();
}
```

### lec05_01.cuh — 스레드 전역 번호 매크로 헤더

```c
// grid dimension
#define GDIM_X gridDim.x
#define GDIM_Y gridDim.y
#define GDIM_Z gridDim.z

// block index
#define BID_X blockIdx.x
#define BID_Y blockIdx.y
#define BID_Z blockIdx.z

// block dimension
#define BDIM_X blockDim.x
#define BDIM_Y blockDim.y
#define BDIM_Z blockDim.z

// thread index
#define TID_X threadIdx.x
#define TID_Y threadIdx.y
#define TID_Z threadIdx.z

// the number of threads in a block
#define NUM_THREAD_IN_BLOCK BDIM_X * BDIM_Y * BDIM_Z

// thread global id in block
#define BLOCK_2D_TID TID_Y * BDIM_X + TID_X
#define BLOCK_3D_TID TID_Z * (BDIM_Y * BDIM_X) + BLOCK_2D_TID

// thread global id in grid
#define GRID_1D_TID BID_X * NUM_THREAD_IN_BLOCK + BLOCK_3D_TID
#define GRID_2D_TID BID_Y * (GDIM_X * NUM_THREAD_IN_BLOCK) + GRID_1D_TID
#define GRID_3D_TID BID_Z * (GDIM_Y * GDIM_X * NUM_THREAD_IN_BLOCK) + GRID_2D_TID
```

### lec05_02.cu — 1차원 배열 / 1D 그리드 + 1D 블록

```c
#define NUM_DATA 134217728              // 1024 * 1024 * 128

__global__ void vecAdd(int *da, int *db, int *dc)
{
    int index = (blockIdx.x * blockDim.x) + threadIdx.x;

    if (index < NUM_DATA)
        dc[index] = da[index] + db[index];
}
```

커널 호출:

```c
dim3 dimGrid(ceil((float)NUM_DATA / (float)256), 1, 1);
dim3 dimBlock(256, 1, 1);
vecAdd <<<dimGrid, dimBlock>>> (da, db, dc);
cudaDeviceSynchronize();
```

### lec05_06.cu — 1차원 배열 / 2D 그리드 + 2D 블록

```c
#include "lec05_01.cuh"

#define ROW_SIZE (8192)
#define COL_SIZE (8192)
#define MAT_SIZE (ROW_SIZE * COL_SIZE)

__global__ void vecAdd(float *da, float *db, float *dc)
{
    unsigned int index = GRID_2D_TID;

    if (index < MAT_SIZE)
        dc[index] = da[index] + db[index];
}
```

커널 호출:

```c
dim3 dimBlock(32, 32, 1);
dim3 dimGrid(ceil((float)COL_SIZE / (float)dimBlock.x),
             ceil((float)ROW_SIZE / (float)dimBlock.y), 1);
vecAdd <<<dimGrid, dimBlock>>> (da, db, dc);
```

### lec05_03.cu — 2차원 배열 / 1D 그리드 + 1D 블록

```c
__global__ void vecAdd(float *da, float *db, float *dc)
{
    unsigned int col = (blockIdx.x * blockDim.x) + threadIdx.x;

    if (col < COL_SIZE) {
        for (int row = 0; row < ROW_SIZE; row++) {
            int index = row * COL_SIZE + col;
            dc[index] = da[index] + db[index];
        }
    }
}
```

커널 호출:

```c
dim3 dimBlock(32, 1, 1);
dim3 dimGrid(ceil((float)COL_SIZE / (float)dimBlock.x), 1, 1);
vecAdd <<<dimGrid, dimBlock>>> (da, db, dc);
```

### lec05_04.cu — 2차원 배열 / 2D 그리드 + 1D 블록

```c
__global__ void vecAdd(float *da, float *db, float *dc)
{
    unsigned int col = (blockIdx.x * blockDim.x) + threadIdx.x;
    unsigned int row = blockIdx.y;
    unsigned int index = row * COL_SIZE + col;

    if ((row < ROW_SIZE) && (col < COL_SIZE))
        dc[index] = da[index] + db[index];
}
```

커널 호출:

```c
dim3 dimBlock(32, 1, 1);
dim3 dimGrid(ceil((float)COL_SIZE / (float)dimBlock.x), ROW_SIZE, 1);
vecAdd <<<dimGrid, dimBlock>>> (da, db, dc);
```

### lec05_05.cu — 2차원 배열 / 2D 그리드 + 2D 블록

```c
__global__ void vecAdd(float *da, float *db, float *dc)
{
    unsigned int col = (blockIdx.x * blockDim.x) + threadIdx.x;
    unsigned int row = (blockIdx.y * blockDim.y) + threadIdx.y;
    unsigned int index = row * COL_SIZE + col;

    if ((row < ROW_SIZE) && (col < COL_SIZE))
        dc[index] = da[index] + db[index];
}
```

커널 호출:

```c
dim3 dimBlock(32, 32, 1);
dim3 dimGrid(ceil((float)COL_SIZE / (float)dimBlock.x),
             ceil((float)ROW_SIZE / (float)dimBlock.y), 1);
vecAdd <<<dimGrid, dimBlock>>> (da, db, dc);
```

### 2차원 배열 CPU 연산 (비교용)

```c
for (int row = 0; row < ROW_SIZE; row++) {
    for (int col = 0; col < COL_SIZE; col++) {
        hc[row * COL_SIZE + col] = a[row * COL_SIZE + col]
                                 + b[row * COL_SIZE + col];
    }
}
```


---

## 기말 소스코드

### lec06_02.cu — GPU 정보 확인

```c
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
```

### lec07_01.cu — 행렬 곱셈 (global memory)

이후 모든 행렬곱 코드의 **뼈대**.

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

`__fmul_rn` 버전 커널 (FMA 차이 제거):

```c
C[index] += __fmul_rn(A[row * k + offset], B[offset * n + col]);
```

### lec09_01.cu — 행렬 곱셈 (shared memory 타일링)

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
    int col = (blockIdx.x * blockDim.x) + threadIdx.x;  // 스레드의 전역 번호 (global ID)
    int row = (blockIdx.y * blockDim.y) + threadIdx.y;
    int localCol = threadIdx.x;                         // 블록 내 스레드의 지역 번호 (local ID)
    int localRow = threadIdx.y;
    float val = 0;                                      // 지역변수: register 또는 local memory

    __shared__ float subA[BLOCK_SIZE][BLOCK_SIZE];      // 행렬 A의 데이터 블록 (shared memory)
    __shared__ float subB[BLOCK_SIZE][BLOCK_SIZE];      // 행렬 B의 데이터 블록 (shared memory)

    for (int bID = 0; bID < ceil((float)k / (float)BLOCK_SIZE); bID++) {
        int stride = bID * BLOCK_SIZE;

        // 1) global memory의 A, B 데이터 블록을 shared memory로 복사
        if ((row >= m) || (stride + localCol >= k))
            subA[localRow][localCol] = 0.0;
        else
            subA[localRow][localCol] = A[row * k + (stride + localCol)];

        if ((col >= n) || (stride + localRow >= k))
            subB[localRow][localCol] = 0.0;
        else
            subB[localRow][localCol] = B[(stride + localRow) * n + col];

        __syncthreads();    // 블록 내 모든 스레드가 복사를 끝낼 때까지 대기

        // 2) shared memory의 데이터 블록으로 부분 곱 누적
        for (int i = 0; i < BLOCK_SIZE; i++)
            val += subA[localRow][i] * subB[i][localCol];

        __syncthreads();    // 모든 스레드가 계산을 끝낼 때까지 대기 (다음 블록으로 덮어쓰기 전)
    }

    if ((row < m) && (col < n))
        C[row * n + col] = val;
}

// main()은 lec07_01.cu와 동일
```

### lec10_01_x_row.cu — global, 최적화 미적용 (x → row)

```c
#define BLOCK_SIZE 16

__global__ void matMul(float *A, float *B, float *C, int m, int n, int k)
{
    // thread indexing  (x → row, y → col 로 뒤바꿈)
    int row = (blockIdx.x * blockDim.x) + threadIdx.x;
    int col = (blockIdx.y * blockDim.y) + threadIdx.y;
    int index = row * n + col;

    if ((row < m) && (col < n)) {
        C[index] = 0.0;
        for (int offset = 0; offset < k; offset++)
            //C[index] += A[row * k + offset] * B[offset * n + col];
            C[index] += __fmul_rn(A[row * k + offset], B[offset * n + col]);
    }
}
```

```c
dim3 dimBlock(BLOCK_SIZE, BLOCK_SIZE, 1);
dim3 dimGrid(ceil((float)m / (float)dimBlock.x), ceil((float)n / (float)dimBlock.y), 1);
matMul <<<dimGrid, dimBlock>>> (dA, dB, dC, m, n, k);
```

### lec10_02_x_row.cu — shared, 최적화 미적용 (x → row)

```c
#define BLOCK_SIZE 16

__global__ void matMul(float *A, float *B, float *C, int m, int n, int k)
{
    int row = (blockIdx.x * blockDim.x) + threadIdx.x;  // 전역 번호 (x → row)
    int col = (blockIdx.y * blockDim.y) + threadIdx.y;
    int localRow = threadIdx.x;                         // 지역 번호 (x → localRow)
    int localCol = threadIdx.y;
    float val = 0;

    __shared__ float subA[BLOCK_SIZE][BLOCK_SIZE];
    __shared__ float subB[BLOCK_SIZE][BLOCK_SIZE];

    for (int bID = 0; bID < ceil((float)k / (float)BLOCK_SIZE); bID++) {
        int stride = bID * BLOCK_SIZE;

        if ((row >= m) || (stride + localCol >= k))
            subA[localRow][localCol] = 0.0;
        else
            subA[localRow][localCol] = A[row * k + (stride + localCol)];

        if ((col >= n) || (stride + localRow >= k))
            subB[localRow][localCol] = 0.0;
        else
            subB[localRow][localCol] = B[(stride + localRow) * n + col];

        __syncthreads();

        for (int i = 0; i < BLOCK_SIZE; i++)
            val += subA[localRow][i] * subB[i][localCol];

        __syncthreads();
    }

    if ((row < m) && (col < n))
        C[row * n + col] = val;
}
```

### lec11_01.cu — __syncwarp

```c
#include "cuda_runtime.h"
#include "device_launch_parameters.h"
#include <stdio.h>

#define BLOCK_SIZE 64

__global__ void syncWarp_test()
{
    int tID = threadIdx.x;
    int warpID = (int)(tID/32);
    __shared__ int masterID[BLOCK_SIZE/32];   // 블록 내 모든 스레드가 공유

    if (tID % 32 == 0) {
        masterID[warpID] = tID;               // 각 워프의 첫 번째 스레드의 threadIdx.x 저장
    }
    __syncwarp();                             // 워프 내 모든 스레드의 작업이 끝날 때까지 대기

    printf("[threadIdx.x: %d] The master of our warp is %d\n", tID, masterID[warpID]);
}

int main(void)
{
    syncWarp_test <<< 1, BLOCK_SIZE >>> ();   // 블록 1개, 스레드 64개 → 워프 2개
    cudaDeviceSynchronize();
    return 0;
}
```

### lec11_02.cu — 원자함수로 스레드 수 세기

```c
#include "cuda_runtime.h"
#include "device_launch_parameters.h"
#include <time.h>
#include <stdio.h>
#include <stdlib.h>
#include <string.h>

#define BLOCK_SIZE 16

// 1. 원자함수를 사용하지 않는 경우
__global__ void threadCounting_noSync(int *a)
{
    (*a)++;   // 모든 스레드가 동시에 접근 → 실행할 때마다 결과가 다름
}

// 2. global memory와 원자함수를 사용하는 경우
__global__ void threadCounting_atomicGlobal(int *a)
{
    atomicAdd(a, 1);   // 그리드 내 모든 스레드가 한 번에 한 스레드씩 접근
}

// 3. shared memory와 원자함수를 사용하는 경우
__global__ void threadCounting_atomicShared(int *a)
{
    __shared__ int sa;

    if ((threadIdx.x == 0) && (threadIdx.y == 0))
        sa = 0;            // 각 블록의 첫 번째 스레드가 sa를 0으로 초기화
    __syncthreads();

    atomicAdd(&sa, 1);     // 블록 내 스레드들이 shared memory의 sa에 원자 연산
    __syncthreads();

    if ((threadIdx.x == 0) && (threadIdx.y == 0))
        atomicAdd(a, sa);  // 각 블록의 첫 번째 스레드만 global memory의 a에 원자 연산
}

int main(void)
{
    int m = 1024;
    int n = 1024;
    int *a;
    int *da;
    clock_t start, end;

    a = (int *)malloc(sizeof(int));
    memset(a, 0, sizeof(int));
    cudaMalloc(&da, sizeof(int));
    cudaMemset(da, 0, sizeof(int));

    dim3 dimBlock(BLOCK_SIZE, BLOCK_SIZE, 1);
    dim3 dimGrid(ceil((float)m/(float)BLOCK_SIZE), ceil((float)n/(float)BLOCK_SIZE), 1);

    // 1. 원자함수 미사용
    start = clock();
    cudaMemset(da, 0, sizeof(int));
    threadCounting_noSync <<<dimGrid, dimBlock>>> (da);
    cudaDeviceSynchronize();
    end = clock();
    cudaMemcpy(a, da, sizeof(int), cudaMemcpyDeviceToHost);
    printf("No synchronization | result: %d | time: %f ms\n", *a, (double)(end - start) * 1000.0 / CLOCKS_PER_SEC);

    // 2. global memory + 원자함수
    start = clock();
    cudaMemset(da, 0, sizeof(int));
    threadCounting_atomicGlobal <<<dimGrid, dimBlock>>> (da);
    cudaDeviceSynchronize();
    end = clock();
    cudaMemcpy(a, da, sizeof(int), cudaMemcpyDeviceToHost);
    printf("Global memory based synchronization | result: %d | time: %f ms\n", *a, (double)(end - start) * 1000.0 / CLOCKS_PER_SEC);

    // 3. shared memory + 원자함수
    start = clock();
    cudaMemset(da, 0, sizeof(int));
    threadCounting_atomicShared <<<dimGrid, dimBlock>>> (da);
    cudaDeviceSynchronize();
    end = clock();
    cudaMemcpy(a, da, sizeof(int), cudaMemcpyDeviceToHost);
    printf("Shared memory based synchronization | result: %d | time: %f ms\n", *a, (double)(end - start) * 1000.0 / CLOCKS_PER_SEC);

    cudaFree(da);
    free(a);
    return 0;
}
```

### lec11_03.cu — 다중 스트림 + pinned memory

```c
#include "cuda_runtime.h"
#include "device_launch_parameters.h"
#include <time.h>
#include <stdio.h>
#include <stdlib.h>
#include <string.h>

#define NUM_BLOCK  128*1024
#define NUM_THREAD 1024
#define ARRAY_SIZE NUM_BLOCK*NUM_THREAD
#define NUM_STREAM 4
#define WORK_LOAD  256

__global__ void myKernel(int *_in, int *_out)
{
    int tID = (blockIdx.x * blockDim.x) + threadIdx.x;
    int temp = 0;
    int in = _in[tID];
    for (int i = 0; i < WORK_LOAD; i++)
        temp = (temp + in * 5) % 10;
    _out[tID] = temp;
}

int main(void)
{
    int *in = NULL, *out = NULL, *dIn = NULL, *dOut = NULL;
    clock_t start, end;

    // 호스트에 pinned memory 할당
    cudaMallocHost(&in, sizeof(int) * ARRAY_SIZE);
    memset(in, 0, sizeof(int) * ARRAY_SIZE);
    cudaMallocHost(&out, sizeof(int) * ARRAY_SIZE);
    memset(out, 0, sizeof(int) * ARRAY_SIZE);

    // 디바이스에 global memory 할당
    cudaMalloc(&dIn, sizeof(int) * ARRAY_SIZE);
    cudaMemset(dIn, 0, sizeof(int) * ARRAY_SIZE);
    cudaMalloc(&dOut, sizeof(int) * ARRAY_SIZE);
    cudaMemset(dOut, 0, sizeof(int) * ARRAY_SIZE);

    for (int i = 0; i < ARRAY_SIZE; i++)
        in[i] = rand() % 10;

    // 1. 단일 스트림(NULL 스트림) → 순차 실행
    start = clock();
    cudaMemcpy(dIn, in, sizeof(int) * ARRAY_SIZE, cudaMemcpyHostToDevice);
    myKernel <<< NUM_BLOCK, NUM_THREAD >>> (dIn, dOut);
    cudaMemcpy(out, dOut, sizeof(int) * ARRAY_SIZE, cudaMemcpyDeviceToHost);
    cudaDeviceSynchronize();
    end = clock();
    printf("Single stream: %f ms\n", (double)(end - start) * 1000.0 / CLOCKS_PER_SEC);

    // 2. 다중 스트림(non-NULL 스트림) → 동시 실행
    cudaStream_t stream[NUM_STREAM];
    for (int i = 0; i < NUM_STREAM; i++)
        cudaStreamCreate(&stream[i]);

    int chunkSize = ARRAY_SIZE / NUM_STREAM;   // 스트림마다 처리할 데이터 크기

    start = clock();
    // 비동기 메모리 복사 (H → D)
    for (int i = 0; i < NUM_STREAM; i++) {
        int offset = chunkSize * i;
        cudaMemcpyAsync(dIn + offset, in + offset, sizeof(int) * chunkSize, cudaMemcpyHostToDevice, stream[i]);
    }
    // 비동기 커널 실행
    for (int i = 0; i < NUM_STREAM; i++) {
        int offset = chunkSize * i;
        myKernel <<< NUM_BLOCK / NUM_STREAM, NUM_THREAD, 0, stream[i] >>> (dIn + offset, dOut + offset);
    }
    // 비동기 메모리 복사 (D → H)
    for (int i = 0; i < NUM_STREAM; i++) {
        int offset = chunkSize * i;
        cudaMemcpyAsync(out + offset, dOut + offset, sizeof(int) * chunkSize, cudaMemcpyDeviceToHost, stream[i]);
    }
    cudaDeviceSynchronize();   // 모든 스트림의 모든 task가 끝날 때까지 대기
    end = clock();
    printf("Multiple stream: %f ms\n", (double)(end - start) * 1000.0 / CLOCKS_PER_SEC);

    for (int i = 0; i < NUM_STREAM; i++)
        cudaStreamDestroy(stream[i]);

    cudaFreeHost(in);    // pinned memory 해제
    cudaFreeHost(out);
    cudaFree(dIn);
    cudaFree(dOut);
    return 0;
}
```

### lec11_04.cu — 이벤트로 스트림 시간 측정 (main)

커널·헤더·define은 lec11_03과 동일 (`<time.h>` 제외).

```c
int main(void)
{
    int *in = NULL, *out = NULL, *dIn = NULL, *dOut = NULL;
    float time;
    cudaEvent_t start_ss, stop_ss, start_ms[NUM_STREAM], stop_ms[NUM_STREAM];   // 이벤트 선언

    // ... pinned memory / global memory 할당, 데이터 초기화 (lec11_03과 동일) ...

    // 1. 단일 스트림
    cudaEventCreate(&start_ss);
    cudaEventCreate(&stop_ss);
    cudaEventRecord(start_ss);                 // NULL 스트림에 start_ss 기록
    cudaMemcpy(dIn, in, sizeof(int) * ARRAY_SIZE, cudaMemcpyHostToDevice);
    myKernel <<< NUM_BLOCK, NUM_THREAD >>> (dIn, dOut);
    cudaMemcpy(out, dOut, sizeof(int) * ARRAY_SIZE, cudaMemcpyDeviceToHost);
    cudaEventRecord(stop_ss);                  // NULL 스트림에 stop_ss 기록
    cudaDeviceSynchronize();                   // cudaEventSynchronize(stop_ss) 를 써도 됨
    cudaEventElapsedTime(&time, start_ss, stop_ss);
    printf("Single stream : %f ms\n", time);
    cudaEventDestroy(start_ss);
    cudaEventDestroy(stop_ss);

    // 2. 다중 스트림
    cudaStream_t stream[NUM_STREAM];
    for (int i = 0; i < NUM_STREAM; i++) {
        cudaStreamCreate(&stream[i]);
        cudaEventCreate(&start_ms[i]);
        cudaEventCreate(&stop_ms[i]);
    }

    int chunkSize = ARRAY_SIZE / NUM_STREAM;

    for (int i = 0; i < NUM_STREAM; i++) {
        int offset = chunkSize * i;
        cudaEventRecord(start_ms[i], stream[i]);   // stream[i]에 start_ms[i] 기록
        cudaMemcpyAsync(dIn + offset, in + offset, sizeof(int) * chunkSize, cudaMemcpyHostToDevice, stream[i]);
    }
    for (int i = 0; i < NUM_STREAM; i++) {
        int offset = chunkSize * i;
        myKernel <<< NUM_BLOCK / NUM_STREAM, NUM_THREAD, 0, stream[i] >>> (dIn + offset, dOut + offset);
    }
    for (int i = 0; i < NUM_STREAM; i++) {
        int offset = chunkSize * i;
        cudaMemcpyAsync(out + offset, dOut + offset, sizeof(int) * chunkSize, cudaMemcpyDeviceToHost, stream[i]);
        cudaEventRecord(stop_ms[i], stream[i]);    // stream[i]에 stop_ms[i] 기록
    }
    cudaDeviceSynchronize();

    for (int i = 0; i < NUM_STREAM; i++) {
        cudaEventElapsedTime(&time, start_ms[i], stop_ms[i]);
        printf("Multiple stream[%d] : %f ms\n", i, time);
        cudaEventDestroy(start_ms[i]);
        cudaEventDestroy(stop_ms[i]);
        cudaStreamDestroy(stream[i]);
    }

    cudaFreeHost(in);
    cudaFreeHost(out);
    cudaFree(dIn);
    cudaFree(dOut);
    return 0;
}
```

### lec12_01_cblas.c — BLAS 행렬곱 (CPU)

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

### lec12_01_cublas.cu — CUDA kernel vs cuBLAS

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

### lec12_02_cupy.py — NumPy vs CuPy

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

---

## job_gpu.sh — Slurm Job 스크립트

```bash
#!/bin/sh
#SBATCH -J job_name               # Job name
#SBATCH -p gpu                    # Partition (queue) name
#SBATCH --wait
#SBATCH --nodes=1                 # number of nodes
#SBATCH --ntasks-per-node=1       # number of mpi tasks (processes) per a node
#SBATCH --gres=gpu:1              # number of GPUs
#SBATCH -t 01:30:00               # Run time (hh:mm:ss)
#SBATCH -o job_stdout.%j.log      # Name of stdout output file (%j expands to jobId)
#SBATCH -e job_stderr.%j.log      # Name of stderr output file

cd $SLURM_SUBMIT_DIR
./lec02_01 >& lec02_01.log
```

---

## 명령어

```bash
$ nvcc -o prog prog.cu                       # 컴파일
$ nvcc -o prog dev.cu host.cpp               # 분리 컴파일
$ ./prog                                     # 실행

$ nvcc --version                             # NVCC 버전
$ nvidia-smi                                 # GPU 상태
$ watch -n 1 -d "nvidia-smi"                 # 1초마다 GPU 상태

$ sbatch job_gpu.sh                          # Slurm job 제출
$ cat prog.log                               # 결과 확인
$ tail -f prog.log

$ passwd                                     # 비밀번호 변경
$ quota -s                                   # 디스크 할당량 확인
```

기말 컴파일 옵션 / 모듈:

```bash
$ nvcc -o lec07_01 lec07_01.cu -Xcompiler "-O3 -mfma"     # CPU(gcc)도 FMA 사용
$ nvcc -o lec07_01 lec07_01.cu --fmad=false               # GPU FMA 끄기
$ nvcc -o prog prog.cu --maxrregcount 32                  # 스레드당 레지스터 수 제한

$ module purge
$ module load gnu15 openblas                              # GNU + OpenBLAS
$ gcc -o lec12_01 lec12_01_cblas.c -O3 -mfma -I$OPENBLAS_INC -L$OPENBLAS_LIB -lopenblas

$ module purge
$ module load intel                                       # Intel + MKL
$ source /opt/intel/oneapi/setvars.sh --force
$ icx -o lec12_01 lec12_01_cblas.c -qmkl -xCORE-AVX512

$ module purge
$ module load gnu15 openblas cuda nvhpc                   # cuBLAS
$ nvcc -o lec12_01 lec12_01_cublas.cu -lcublas -Xcompiler "-O3 -mfma -I$OPENBLAS_INC -L$OPENBLAS_LIB -lopenblas"

$ module purge
$ module load cuda nvhpc-byo-compiler cupy                # CuPy (job: python lec12_02_cupy.py >& lec12_02.log)

$ export OMP_NUM_THREADS=8                                # BLAS 멀티스레드 수
$ sbatch job_gpu.sh
```

CUDA 개발 환경 설치 (Ubuntu):

```bash
$ sudo apt update
$ sudo apt list nvidia-utils*
$ sudo apt install nvidia-utils-550
$ sudo apt install nvidia-cuda-toolkit
```
