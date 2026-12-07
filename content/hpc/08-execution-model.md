# 8. CUDA 실행 모델

{: .참고 }
> **10주차(기말 범위)**. 스레드·워프·블록·그리드의 **소프트웨어 계층 자체**는 [6강](06-cuda-thread-hierarchy.html)에서 정리했다. 이번 강의는 그 계층이 **실제 GPU 하드웨어에서 어떻게 실행되는지**를 다룬다.

## NVIDIA GPU 아키텍처

GPU 아키텍처는 약 2년마다 새로 나온다. 세대마다 **SM 구조와 compute capability**가 달라진다.

| 아키텍처 | 출시 | 대표 제품 |
|---|---|---|
| **Blackwell** | 2024 | B100 |
| **Hopper** | 2022 | H100 |
| **Ampere** | 2020 | A100, RTX A6000 (실습 GPU RTX 3070도 Ampere) |
| **Turing** | 2018 | T4, RTX 8000 |
| **Volta** | 2017 | V100 |
| **Pascal** | 2016 | P100, P40, P4 |
| Maxwell | 2014 | |
| Kepler | 2012 | |
| Fermi | 2010 | |
| Tesla | 2008 | |

---

## SM (Streaming Multiprocessor)

**SM**: GPU를 구성하는 **연산 단위 묶음**. GPU는 여러 개의 SM으로 이루어진다.

SM 하나에 들어 있는 것:

- **CUDA core** 여러 개 (SM당 코어 수는 **32의 배수**, 워프 크기가 32이기 때문)
- **레지스터 파일 (register file)**
- **공유 메모리 (shared memory) / L1 캐시**
- **워프 스케줄러 (warp scheduler)**, **디스패치 유닛 (dispatch unit)**

### 소프트웨어 ↔ 하드웨어 대응

{: .시험 }
> | 소프트웨어 | 하드웨어 | 설명 |
> |---|---|---|
> | **스레드** | **CUDA core** | 스레드 하나를 코어 하나가 처리 |
> | **블록** | **SM** | 블록 하나는 **SM 하나에서만** 실행됨 (여러 SM에 쪼개지지 않음) |
> | **그리드** | **GPU (device)** | 그리드 하나는 **GPU 하나에서만** 실행됨 (여러 GPU에 동시 실행 불가) |

### 블록의 SM 분배

블록들은 **SM들에 균등하게 분배**된다.

```
블록 8개, SM 2개  →  SM당 블록 4개
블록 8개, SM 4개  →  SM당 블록 2개
```

{: .중요 }
> 같은 프로그램이라도 **SM이 많은 GPU에서 더 빨리 실행**된다. 코드를 고치지 않아도 블록이 더 많은 SM에 나눠 실행되기 때문이다 (**확장성, scalability**).

### 워프 스케줄러와 디스패치 유닛 (Fermi SM 예)

Fermi SM은 **CUDA core 32개를 16개씩 2그룹**으로 나눈다.

| 장치 | 역할 |
|---|---|
| **워프 스케줄러** | 다음에 실행할 **워프를 선택** |
| **디스패치 유닛** | 선택된 워프의 **명령어를 코어에 전달** |

- 각 그룹이 워프 하나씩 담당하므로 **두 워프를 동시에 실행**할 수 있다.
- 워프 하나(32 스레드)는 16개 코어 그룹에서 **두 번에 나눠** 실행된다.

---

## 컨텍스트 스위칭 (context switching)

**컨텍스트(context)**: 실행 중인 작업의 상태 정보 (레지스터 값, 프로그램 카운터 등)

{: .시험 }
> | 구분 | CPU 프로세스 | CUDA 스레드 |
> |---|---|---|
> | 컨텍스트 저장 위치 | **메인 메모리의 PCB** | **각 스레드 전용 레지스터** |
> | 전환 비용 | 저장·복원 **오버헤드 발생** | **오버헤드 거의 없음** |
>
> CUDA 스레드는 **레지스터를 미리 나눠 갖고 있기 때문에**, 다른 워프로 바꿔도 컨텍스트를 어디에 저장하거나 불러올 필요가 없다.

예: 레지스터 **5120개**를 스레드 **512개**가 나누면 → 스레드당 **10개**

{: .중요 }
> 그래서 GPU는 **코어 수보다 훨씬 많은 스레드**를 만들어 두고 번갈아 실행할 수 있다.
> 단, 스레드가 너무 많으면 **레지스터 등 자원 부족**이나 **메모리 대역폭 부족**으로 오히려 성능이 떨어질 수 있다.

---

## 워프 분기 (warp divergence)

워프 내 32개 스레드는 **같은 명령어를 동시에 실행**한다 (SIMT). 그런데 **if-else로 스레드마다 다른 경로**를 타면?

```c
__global__ void kernel_with_branch(int *_output)
{
    if (threadIdx.x % 2 == 0)
        _output[threadIdx.x] = 1;   // 짝수 스레드
    else
        _output[threadIdx.x] = 0;   // 홀수 스레드
}
```

{: .시험 }
> **워프 분기**: 한 워프 안의 스레드들이 **분기문 때문에 서로 다른 경로를 실행**하는 것
>
> - 짝수 스레드가 if 쪽을 실행하는 동안 **홀수 스레드는 대기**
> - 그다음 홀수 스레드가 else 쪽을 실행하는 동안 **짝수 스레드는 대기**
> - 결과적으로 **두 경로를 순차 실행**하게 되어 성능 저하
>
> → **커널 안의 분기문을 없애거나 줄이면** 성능이 향상된다.

---

## 메모리 지연 숨기기 (latency hiding)

GPU에서 **device memory(global memory) 접근은 매우 느리다.** 이를 감추는 방법:

1. **HBM (High Bandwidth Memory)** 등 대역폭이 큰 메모리 사용
2. **코어 수보다 많은 스레드를 실행** — 한 워프가 메모리를 기다리는 동안 **다른 워프가 연산**

{: .중요 }
> 컨텍스트 스위칭 비용이 0에 가깝기 때문에 2번이 가능하다.
>
> | 알고리즘 유형 | 많은 스레드의 효과 |
> |---|---|
> | **IO-bound** (메모리 접근이 많음) | **효과 큼** — 기다리는 시간을 다른 워프로 채움 |
> | **compute-bound** (연산이 많음) | **효과 작거나 오히려 손해** — 자원만 더 씀 |

---

## GPU 정보 확인

### cudaDeviceProp 구조체

| 멤버 | 의미 |
|---|---|
| `char name[256]` | GPU 이름 |
| `int major`, `int minor` | **compute capability** (major.minor) |
| `int multiProcessorCount` | **SM 개수** |
| `size_t totalGlobalMem` | **global memory 크기** (바이트) |

### 관련 함수

```c
cudaError_t cudaGetDeviceCount(int *count);                          // GPU 개수
cudaError_t cudaGetDeviceProperties(cudaDeviceProp *prop, int device); // device번 GPU 정보
```

### 코드 (lec06_02.cu)

`helper_cuda.h`, `helper_string.h` 파일을 같은 디렉토리에 넣어야 한다. (**`_ConvertSMVer2Cores()`** 가 들어 있음 — compute capability로 **SM당 코어 수**를 알려주는 함수)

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

### 실행 결과

```
Device 0: NVIDIA GeForce RTX 3070
	Compute capability: 8.6
	The number of streaming multiprocessors: 46
	The number of CUDA cores: 5888
	Global memory size: 8191.50 MB
```

{: .시험 }
> **CUDA core 수 = SM 수 × SM당 코어 수**
>
> RTX 3070: **46 × 128 = 5888** (compute capability 8.6 → SM당 128개)

---

## 정리

{: .시험 }
> 1. **스레드 → CUDA core, 블록 → SM, 그리드 → GPU.** 블록은 SM들에 균등 분배된다.
> 2. CUDA 스레드는 컨텍스트를 **레지스터에** 두므로 **컨텍스트 스위칭 오버헤드가 거의 없다.**
> 3. 그래서 **코어보다 많은 스레드**를 돌려 **메모리 지연을 숨길 수 있다** (IO-bound에 유리).
> 4. **워프 분기**는 경로를 순차 실행하게 만드므로 **커널 내 분기문은 줄인다.**
> 5. `cudaGetDeviceCount` / `cudaGetDeviceProperties` 로 GPU 정보를 확인한다.
