# 13. 동기화와 동시 실행

{: .참고 }
> **15주차(기말 범위)**. 목차: ① 스레드 동기화(장벽·원자함수) ② CUDA 스트림과 동시 실행(pinned memory) ③ CUDA 이벤트 ④ 다중 GPU.

## 스레드 동기화 용어

| 용어 | 의미 |
|---|---|
| **공유 자원 (shared resource)** | 여러 프로세스/스레드가 **공동으로 이용**하는 변수, 메모리, 파일 |
| **경쟁 상태 (race condition)** | 여러 스레드가 공유 자원에 **동시에 읽거나 쓸 때** 발생 → **접근 순서에 따라 저장되는 값이 달라짐** |
| **임계 영역 (critical section)** | 경쟁 상태가 발생하는 영역 → **한 번에 한 스레드만** 접근해야 함 |

## 장벽 vs 상호배제

{: .시험 }
> | 방법 | 의미 | CUDA 제공 |
> |---|---|---|
> | **장벽 (barrier)** | **모든 스레드의 작업이 완료될 때까지 기다림** | `__syncthreads()` : **블록** 내 스레드 동기화<br>`__syncwarp()` : **워프** 내 연속된 32개 스레드 동기화 |
> | **상호배제 (mutual exclusion, mutex)** | 같은 데이터에 동시 접근 시 **한 번에 한 스레드씩 순차적으로** 접근 | **원자함수 (atomic function)** |

{: .중요 }
> **암묵적 동기화 (implicit barrier)**
>
> 커널이 **시작**되는 위치와 **종료**되는 위치에는 암묵적 동기화가 있어서 **그리드 내 모든 스레드**의 작업이 끝날 때까지 기다린다.

---

## 장벽: `__syncthreads()`

블록 내 모든 스레드의 작업이 완료될 때까지 기다린다. 예: [11강 lec09_01](11-shared-matmul.html)과 [12강 lec10_02](12-memory-access.html)의 두 번의 `__syncthreads()`.

```c
__global__ void matMul(float *A, float *B, float *C, int m, int n, int k)
{   // ← 커널 시작: 암묵적 동기화
    ...
    for (int bID = 0; bID < ceil((float)k / (float)BLOCK_SIZE); bID++) {
        // global → shared 복사
        ...
        __syncthreads();   // 블록 내 모든 스레드가 복사를 끝낼 때까지 대기
        for (int i = 0; i < BLOCK_SIZE; i++)
            val += subA[localRow][i] * subB[i][localCol];
        __syncthreads();   // 블록 내 모든 스레드가 계산을 끝낼 때까지 대기
    }
    ...
}   // ← 커널 종료: 암묵적 동기화
```

## 장벽: `__syncwarp()` — lec11_01.cu

각 워프의 **첫 번째 스레드의 threadIdx.x** 를 shared memory에 저장하고, 워프 단위로 동기화한 뒤 출력한다.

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

```
[threadIdx.x: 0] The master of our warp is 0
[threadIdx.x: 1] The master of our warp is 0
…
[threadIdx.x: 31] The master of our warp is 0
[threadIdx.x: 32] The master of our warp is 32
[threadIdx.x: 33] The master of our warp is 32
…
[threadIdx.x: 63] The master of our warp is 32
```

- 스레드 0~31 → 워프 0 → master **0**
- 스레드 32~63 → 워프 1 → master **32**

---

## 상호배제: 원자함수

{: .시험 }
> | 원자함수 | 연산 |
> |---|---|
> | `int atomicAdd(int* addr, int val)` | `*addr = *addr + val` |
> | `int atomicSub(int* addr, int val)` | `*addr = *addr - val` |
> | `int atomicExch(int* addr, int val)` | `*addr = val` (exchange) |
> | `int atomicMin(int* addr, int val)` | `*addr = (*addr > val ? val : *addr)` |
> | `int atomicMax(int* addr, int val)` | `*addr = (*addr > val ? *addr : val)` |
> | `unsigned int atomicInc(unsigned int* addr, unsigned int val)` | `*addr = (*addr >= val ? 0 : *addr + 1)` |
> | <code>unsigned int atomicDec(unsigned int&#42; addr, unsigned int val)</code> | <code>&#42;addr = (&#42;addr == 0 &#124;&#124; &#42;addr &gt; val ? val : &#42;addr - 1)</code> (0 에서 빼면 val 로 돌아감) |
> | `int atomicCAS(int* addr, int compare, int val)` | `*addr = (*addr == compare ? val : *addr)` (compare and swap) |

| | 내용 |
|---|---|
| **장점** | 접근 순서에 따라 값이 달라지는 문제 해결, **스레드 간 상호배제 보장** |
| **단점** | 한 번에 한 스레드씩 **순차 처리** → **병렬화 성능이 크게 저하** → **사용을 최대한 자제** |

---

## lec11_02.cu — 그리드 내 스레드 수 세기

1024×1024 개의 스레드가 각자 1씩 더해서 **총 스레드 수(1,048,576)** 를 구한다. 세 가지 방식을 비교한다.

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

```bash
nvcc -o lec11_02 lec11_02.cu
sbatch job_gpu.sh
```

```
No synchronization | result: 47 | time: 0.291000 ms
Global memory based synchronization | result: 1048576 | time: 0.041000 ms
Shared memory based synchronization | result: 1048576 | time: 0.020000 ms
```

{: .시험 }
> | 커널 | 결과 | 실행 시간 |
> |---|---|---|
> | `threadCounting_noSync` (원자함수 미사용) | **부정확** (상호배제가 없어 실행할 때마다 결과가 다름) | 느림 (0.291) |
> | `threadCounting_atomicGlobal` (global + 원자함수) | **정확** | 보통 (0.041) |
> | `threadCounting_atomicShared` (shared + 원자함수) | **정확** | **빠름** (0.020) |
>
> **shared 버전이 빠른 이유**: 블록 안에서는 빠른 shared memory의 `sa`에 원자 연산을 하고, 느린 global memory의 `a`에는 **블록당 1번만** 원자 연산 → global memory에 대한 순차 접근이 1,048,576번에서 **블록 수(4,096)번**으로 줄어든다.

---

## CUDA 스트림

**스트림(stream) = queue of tasks.** 호스트가 디바이스에 전달한, 디바이스가 처리할 task(메모리 복사, 커널 실행 등)의 큐. 디바이스는 하나 이상의 스트림을 가진다.

| | NULL 스트림 | Non-NULL 스트림 |
|---|---|---|
| 생성 | 사용자가 만들지 않아도 **기본 제공** | **사용자가 생성** |
| 개수 | **디바이스당 1개** | 디바이스당 **여러 개** |
| 비고 | 지금까지 강의 코드는 모두 NULL 스트림 사용 | 다중 스트림 구현에 사용 |

{: .시험 }
> **단일 스트림**: 스트림 내 task는 **동기적으로** 실행 → 들어온 순서대로 순차 실행 (**FIFO**)
>
> **다중 스트림**
> - **같은 스트림** 내 task → **동기적** (FIFO)
> - **서로 다른 스트림** 내 task → **비동기적** (실행 순서가 정해져 있지 않고 **동시에 병렬로 실행 가능**)
>
> → H→D 복사, 커널, D→H 복사가 스트림끼리 **겹쳐서** 실행되므로 **프로그램 실행 속도가 개선**된다.

```
단일 스트림   [ H→D ][ Kernel ][ D→H ]
다중 스트림   stream 0 [H→D][K][D→H]
              stream 1      [H→D][K][D→H]
              stream 2           [H→D][K][D→H]      → 전체 시간 단축
```

### 스트림 생성·해제

```c
cudaError_t cudaStreamCreate(cudaStream_t *pStream)   // non-NULL 스트림 생성 (스트림 변수의 주소)
cudaError_t cudaStreamDestroy(cudaStream_t stream)    // non-NULL 스트림 해제
```

{: .중요 }
> 스트림을 **너무 많이** 만들면 스트림 관리 overhead로 오히려 성능이 떨어진다 → **일반적으로 4개**가 적절.

### 호스트–디바이스 동기화

호스트는 task를 디바이스에 넘긴 뒤 **기다리지 않고 다른 작업**을 한다. 따라서 특정 시점에서 기다리는 동기화가 필요하다.

| 종류 | 함수 | 호스트가 기다리는 대상 |
|---|---|---|
| **디바이스 동기화** | `cudaDeviceSynchronize(void)` | 디바이스의 **모든 스트림의 모든 task** |
| **스트림 동기화** | `cudaStreamSynchronize(cudaStream_t stream)` | **특정 스트림**의 모든 task |
| **이벤트 동기화** | `cudaEventSynchronize(cudaEvent_t event)` | 스트림 내 **특정 이벤트** |

`cudaStreamQuery(stream)` 은 기다리지 않고 **완료 여부만 확인**: 완료 → `cudaSuccess (0)`, 미완료 → `cudaErrorNotReady (600)`.

### 커널을 넣을 스트림 지정

{: .시험 }
> ```c
> cudaStream_t stream;                                // 스트림 변수 선언
> cudaStreamCreate(&stream);                          // 스트림 생성
> myKernel <<< dimGrid, dimBlock, 0, stream >>> ();   // 4번째 인자 = 스트림
> cudaStreamDestroy(stream);                          // 스트림 해제
> ```
>
> 실행 구성 `<<< 그리드, 블록, shared memory 크기, 스트림 >>>`
> - **3번째 인자**: 동적 할당 shared memory 크기 ([10강](10-memory-hierarchy.html)) → 안 쓰면 **0**
> - **4번째 인자**: 커널을 넣을 스트림

{: .주의 }
> 슬라이드 코드에는 `cudaStreamDestory(stream);` 으로 **오타**가 있다. 올바른 함수 이름은 **`cudaStreamDestroy`**.

### 동기적 vs 비동기적 메모리 복사

```c
cudaError_t cudaMemcpyAsync(void* dst, const void* src, size_t count,
                            cudaMemcpyKind kind, cudaStream_t stream = 0)
```

| | `cudaMemcpy()` | `cudaMemcpyAsync()` |
|---|---|---|
| 용도 | **단일 스트림**, 동기적 복사 | **다중 스트림**, 비동기적 복사 |
| 호스트 | 복사가 **끝날 때까지 기다림** | 호출 후 **즉시 다음 코드 실행** |
| 실행 | 한 스트림에서 순차 | 한 스트림에선 순차, **여러 스트림끼리는 동시** |
| 인자 | dst, src, count, kind | 1~4번째는 동일 + **5번째 stream** |
| 호스트 메모리 | 일반 메모리 가능 | **pinned memory 필수** |

{: .주의 }
> `cudaMemcpyAsync` 의 5번째 인자를 생략하면 기본값 **0 (NULL 스트림)** → 단일 스트림만 쓰게 되어 **비동기 복사가 불가능**하다.

---

## 요구 페이징과 pinned memory

### 요구 페이징 (demand paging) — 배경 지식

- 프로세스의 모든 페이지를 물리 메모리에 올리지 않고, **요구하는 페이지만** 물리 메모리로 가져오고 나머지는 **swap 영역(HDD)** 에 둔다.
- 예: 포토샵을 켜면 본 프로그램 페이지만 올리고, 보정 필터 페이지는 필요할 때 가져온다.
- 장점: 메모리 절약, 적은 I/O로 응답 속도 향상
- **pre-paging**(필요할 것 같은 페이지를 미리 올림)은 예측이 틀리면 메모리 낭비가 큼 → 현대 OS는 **요구 페이징이 기본**

| 용어 | 의미 |
|---|---|
| **page fault (페이지 부재)** | 요구한 페이지가 물리 메모리에 없고 swap 영역에 있음 (**valid bit = 0**) → **swap in** |
| **페이지 교체 알고리즘** | 물리 메모리가 꽉 찼으면 **대상 페이지(victim page)** 를 swap out 하고 요구 페이지를 swap in. 목적은 낮은 page fault rate |

→ 일반 호스트 메모리는 언제든 **swap out 될 수 있다** → GPU가 DMA로 비동기 복사하는 도중에 페이지가 사라질 수 있음.

### Pinned memory

{: .시험 }
> **Pinned memory** = **물리 메모리만 사용**하여 **페이지 교체가 없는(pinned)** 메모리
>
> **정상적인 비동기 메모리 복사(`cudaMemcpyAsync`)를 위해 호스트는 pinned memory를 사용해야 한다.**
>
> ```c
> cudaError_t cudaMallocHost(void** ptr, size_t size)   // 호스트에 pinned memory 할당 (byte 단위)
> cudaError_t cudaFreeHost(void* ptr)                   // pinned memory 해제
> ```

`malloc` / `free` 대신 `cudaMallocHost` / `cudaFreeHost` 를 쓴다.

---

## lec11_03.cu — 다중 스트림으로 task 동시 실행

- **단일 스트림**(NULL 스트림)으로 순차 실행 vs **다중 스트림**(non-NULL 스트림 4개)으로 동시 실행
- 데이터를 **스트림 수만큼 분할**해서 각 스트림의 커널이 나눠 처리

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

```
Single stream: 72.297000 ms
Multiple stream: 40.248000 ms
```

- 다중 스트림이 단일 스트림보다 **약 1.7배 빠름**

{: .중요 }
> **코드 포인트**
>
> - 호스트 메모리는 **`cudaMallocHost`** (pinned) → 해제는 **`cudaFreeHost`**
> - 각 스트림은 `offset = chunkSize * i` 부터 `chunkSize` 개를 담당
> - 블록 수도 **`NUM_BLOCK / NUM_STREAM`** 으로 나눔 (스트림마다 1/4씩)
> - 복사는 `cudaMemcpyAsync(..., stream[i])`, 커널은 `<<<..., 0, stream[i]>>>`
> - 마지막에 `cudaDeviceSynchronize()` 로 전부 기다린 뒤 시간 측정

---

## CUDA 이벤트

**이벤트(event)** = 스트림 내에 기록되는 **표식(marker)**. 자료형은 `cudaEvent_t`.

{: .시험 }
> | 함수 | 기능 |
> |---|---|
> | `cudaEventCreate(cudaEvent_t* event)` | 이벤트 생성 |
> | `cudaEventDestroy(cudaEvent_t event)` | 이벤트 해제 |
> | `cudaEventRecord(cudaEvent_t event, cudaStream_t stream = 0)` | 스트림에 이벤트 **기록** (생략 시 NULL 스트림) |
> | `cudaEventSynchronize(cudaEvent_t event)` | 호스트가 특정 이벤트가 **완료될 때까지 기다림** |
> | `cudaEventQuery(cudaEvent_t event)` | 완료 여부 확인: `cudaSuccess (0)` / `cudaErrorNotReady (600)` |
> | `cudaEventElapsedTime(float* ms, cudaEvent_t start, cudaEvent_t end)` | 두 이벤트 사이 경과 시간 (**ms**) |

{: .중요 }
> 이벤트는 스트림 안의 task 흐름에 따라 **정확한 시점**에 실행되므로, `clock()` 보다 **정확하게** CUDA 프로그램의 경과 시간을 잴 수 있다.

### lec11_04.cu — 이벤트로 스트림 수행 시간 측정

lec11_03에서 `clock()` 으로 재던 부분을 **이벤트**로 바꾼 것. 커널과 메모리 할당은 동일하다 (`#include <time.h>` 는 빠짐).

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

```
Single stream : 73.318466 ms
Multiple stream[0] : 18.757759 ms
Multiple stream[1] : 25.885408 ms
Multiple stream[2] : 33.123455 ms
Multiple stream[3] : 40.676735 ms
```

- 스트림마다 **시작 시점은 거의 같지만** 끝나는 시점이 조금씩 늦어진다 → 스트림들이 **겹쳐서(동시에)** 실행되었다는 뜻
- 마지막 스트림이 끝나는 시간 **≈ 40.7 ms** → lec11_03의 Multiple stream 40.248 ms와 비슷, 단일 스트림(73.3 ms)보다 약 1.8배 빠름

---

## 다중 GPU

여러 대의 GPU로 CUDA 프로그램을 실행한다.

| 함수 | 기능 |
|---|---|
| `cudaGetDeviceCount(int* count)` | 시스템에 설치된 **GPU 수** 확인 |
| `cudaGetDeviceProperties(cudaDeviceProp* prop, int device)` | `device` 번 GPU의 **정보** 확인 ([8강 lec06_02](08-execution-model.html)) |
| `cudaSetDevice(int device)` | **사용할 GPU 선택** |
| `cudaGetDevice(int* device)` | **현재 사용 중인 GPU** 번호 확인 |

```c
cudaSetDevice(0);                // 이후 작업은 GPU 0에서
cudaMalloc(…);
cudaMemcpy(…);
kernel0 <<< … >>> (…);
cudaMemcpy(…);

cudaSetDevice(1);                // 이후 작업은 GPU 1에서
cudaMalloc(…);
cudaMemcpy(…);
kernel1 <<< … >>> (…);
cudaMemcpy(…);
```

- 각 GPU의 task(커널 실행, 메모리 복사 등)는 **각 GPU의 독립적인 CUDA 스트림**으로 처리된다.

---

## 정리

{: .시험 }
> | 주제 | 핵심 |
> |---|---|
> | 장벽 | `__syncthreads()` (블록), `__syncwarp()` (워프 32개), 커널 시작/종료 시 **암묵적 동기화** |
> | 상호배제 | **원자함수** (`atomicAdd` 등) → 정확하지만 **순차 처리라 느림**, 사용 자제 |
> | lec11_02 | noSync **47 (부정확)** / global atomic 1048576 (0.041 ms) / **shared atomic 1048576 (0.020 ms, 가장 빠름)** |
> | 스트림 | 같은 스트림 = **FIFO 동기**, 다른 스트림 = **비동기·동시**. 보통 **4개** |
> | 스트림 지정 | `<<<grid, block, smem(0), stream>>>`, `cudaMemcpyAsync(..., stream)` |
> | pinned memory | 페이지 교체 없음, **비동기 복사에 필수**, `cudaMallocHost` / `cudaFreeHost` |
> | lec11_03 | Single 72.297 ms → Multiple 40.248 ms (**약 1.7배**) |
> | 이벤트 | `Create → Record → Synchronize → ElapsedTime → Destroy`, clock()보다 정확 |
> | 다중 GPU | `cudaGetDeviceCount`, `cudaSetDevice`, `cudaGetDevice` |
