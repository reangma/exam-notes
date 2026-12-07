# 10. CUDA 메모리 계층

{: .참고 }
> **12주차(기말 범위)**. 어떤 변수를 **어느 메모리에 두느냐**가 CUDA 성능을 결정한다. 다음 강의(공유 메모리 행렬곱)의 이론 배경이다.

## 메모리 계층 구조

{: .중요 }
> **속도 순서 (빠름 → 느림)**
>
> ```
> register  >  shared memory / L1 cache  >  L2 cache  >  device memory (DRAM)
> └──────── SM 내부 (on-chip) ────────┘                 └─ SM 외부 (off-chip) ─┘
> ```
>
> **빠를수록 작고, 느릴수록 크다.** SM 안에 있으면 빠르고, SM 밖(device memory: GDDR, HBM)에 있으면 느리다.

메모리는 **누가 공유하느냐**에 따라 세 수준으로 나눈다.

| 수준 | 공유 범위 | 메모리 |
|---|---|---|
| **스레드 수준** (per-thread) | 스레드 **자기 혼자** | register, local memory |
| **블록 수준** (per-block) | **같은 블록** 내 스레드들 | shared memory |
| **그리드 수준** (per-grid) | 그리드 내 **모든 스레드** | global, constant, texture memory |

---

## 스레드 수준 메모리

커널 안에서 선언한 **지역 변수**가 저장되는 곳.

```c
__global__ void kernel(void)
{
    int a = 0;      // 커널 내 지역변수: register 또는 local memory에 저장됨
}
```

### Register

- **SM 내부(on-chip)** 의 register file. 블록 내 스레드들이 **나눠서 사용**
- 각 스레드가 자기 레지스터를 가지므로 **문맥 교환 오버헤드 없음** ([8강](08-execution-model.html))
- **가장 빠르지만 가장 작다**
- **SM당 64K개의 32bit register** (1K = 1024)
  - 예: 블록당 스레드 1024개 → 스레드당 **64개** (65536 / 1024)
- 스레드당 최대 레지스터 수 = **255**

```bash
$ nvcc --maxrregcount 32 -o prog prog.cu    # 스레드당 최대 레지스터 수 설정
```

### Local memory

- **레지스터에 다 못 담는 큰 지역 변수**가 저장되는 곳
- **SM 외부(off-chip)** 인 **device memory의 일부**를 사용 → **레지스터보다 느리지만 크다**
- **스레드당 최대 512KB**

{: .주의 }
> 이름이 "local"이라 빠를 것 같지만, 실제로는 **device memory(DRAM)에 있어서 느리다.** 레지스터가 모자라 지역 변수가 local memory로 밀려나면(spill) 성능이 떨어진다.

---

## 블록 수준 메모리 — Shared memory

- **같은 블록 내 스레드들만 공유** (다른 블록은 접근 불가)
- **SM 내부(on-chip)** → global memory보다 **훨씬 빠르고 작다**
- SM당 최대 **228KB** (compute capability 9.0 기준)
- **L1 캐시와 같은 공간**을 쓰지만 역할이 다르다

{: .시험 }
> | | L1 cache | Shared memory |
> |---|---|---|
> | 물리적 위치 | SM 내부, **같은 공간** | SM 내부, **같은 공간** |
> | **제어 주체** | **GPU (하드웨어)** 가 자동 관리 | **개발자** 가 직접 관리 |

### 정적 할당 (static allocation)

**컴파일할 때** 크기가 정해진다. 커널 안에서 `__shared__` 로 선언.

```c
__global__ void kernel(void)
{
    __shared__ int sharedMemory[512];       // 컴파일 시 shared memory 정적 할당
}
```

### 동적 할당 (dynamic allocation)

**커널 실행 시** 크기가 정해진다. 커널 밖에서 **`extern __shared__` + 크기 없는 `[]`** 로 선언하고, 크기는 **실행 구성의 세 번째 인자**로 준다.

```c
extern __shared__ int sharedMemory[];       // shared memory 선언 (크기 미정)

__global__ void kernel(void)
{
    sharedMemory[threadIdx.x] = 0;
}

int main(void)
{
    int size = 512;
    kernel <<<gridDim, blockDim, sizeof(int) * size>>> ();   // 세 번째 인자 = 바이트 크기
}
```

{: .시험 }
> **동적 할당은 커널당 하나만 가능하다.** 여러 배열이 필요하면 **전체 크기로 하나를 할당하고 포인터로 나눠 쓴다.**
>
> ```c
> extern __shared__ int sharedPool[];
> int   *sIntArray   = sharedPool;                        // 앞부분: int 배열
> float *sFloatArray = (float *)&sharedPool[sizeIntArr];  // 뒷부분: float 배열
>
> kernel <<<gridDim, blockDim,
>           sizeof(int) * sizeIntArr + sizeof(float) * sizeFloatArr>>> ();
> ```

### 동기화

shared memory에 여러 스레드가 읽고 쓰므로, **블록 내 모든 스레드의 작업이 끝날 때까지 기다리는** `__syncthreads()` 가 필요하다.

```c
__shared__ int mat[BLOCK_SIZE];
// ... mat[] 에 쓰기
__syncthreads();        // 블록 내 모든 스레드가 여기까지 올 때까지 대기
// ... mat[] 읽기
```

---

## 그리드 수준 메모리

그리드 내 모든 스레드가 공유. 전부 **SM 외부의 device memory(DRAM)** 공간을 사용한다.

### Global memory

- 보통 "device memory" 라고 하면 global memory를 말한다
- `cudaMalloc()` 으로 할당, `cudaMemcpy()` 로 호스트와 복사
- **L1 / L2 캐시**를 통해 접근 속도를 높일 수 있다

### Constant memory

- **읽기만 가능, 쓰기 불가** (상수 저장용)
- **전용 캐시** 사용 → 빠름
- 크기 **64KB**
- **`__constant__`** 키워드로 **전역 범위**에 선언
- 커널 실행 전에 **`cudaMemcpyToSymbol()`** 로 초기화

```c
__constant__ int constMemory[512];                  // constant memory 선언 (전역)

__global__ void kernel(void)
{
    int a = constMemory[threadIdx.x];               // 읽기 가능
    constMemory[threadIdx.x] = 0;                   // 쓰기 불가능 (에러)
}

int main(void)
{
    int table[512] = {0};
    cudaMemcpyToSymbol(constMemory, table, sizeof(int) * 512);   // 초기화
    kernel <<<gridDim, blockDim>>> ();
}
```

### Texture memory

- GPU 본래 기능인 **그래픽스 연산용**
- 읽기 전용, 전용 캐시 사용
- **CUDA 프로그램에서는 잘 사용하지 않음**

---

## 메모리 비교 정리

{: .시험 }
> | 수준 | 메모리 | 읽기/쓰기 | 속도 | 캐시 | 크기 |
> |---|---|---|---|---|---|
> | 스레드 | **Register** | R/W | **가장 빠름** | X | **가장 작음** |
> | 스레드 | **Local** | R/W | 느림 | △ (L1/L2) | device memory 일부 |
> | 블록 | **Shared** | R/W | 빠름 | X | 작음 |
> | 그리드 | **Global** | R/W | 느림 | △ (L1/L2) | **가장 큼** |
> | 그리드 | **Constant** | **R만** | 빠름 | **O (전용)** | 작음 (64KB) |
> | 그리드 | **Texture** | **R만** | 빠름 | **O (전용)** | 작음 |
>
> | 메모리 | 선언 / 할당 |
> |---|---|
> | Register / Local | 커널 안 지역 변수 (자동 결정) |
> | Shared | `__shared__` (정적) / `extern __shared__` + `<<<g, b, size>>>` (동적) |
> | Global | `cudaMalloc()` |
> | Constant | `__constant__` + `cudaMemcpyToSymbol()` |

---

## GPU 캐시

**캐시**: 빠른 register와 느린 device memory 사이의 **속도 차이로 인한 병목**을 줄이는 메모리

- **공간적 지역성 (spatial locality)**: 프로그램은 방금 쓴 데이터 **근처의 값**을 다시 참조하는 경우가 많다
- 그래서 device memory에서 **연속된 128바이트 (cache line)** 를 한 번에 캐시로 가져온다

| 용어 | 의미 |
|---|---|
| **cache hit** | 원하는 데이터가 **캐시에 있음** → 빠름 |
| **cache miss** | 캐시에 **없음** → device memory에서 다시 읽어야 함 → 느림 |

| 캐시 | 위치 |
|---|---|
| **L1 cache** | **SM마다** 하나 (shared memory와 공간 공유) |
| **L2 cache** | **모든 SM이 공유** |

### cudaFuncSetCacheConfig()

L1 캐시와 shared memory의 **크기 비율**을 커널별로 설정한다.

```c
cudaError_t cudaFuncSetCacheConfig(const void *func, cudaFuncCache cacheConfig);
```

| 값 | 설명 |
|---|---|
| `cudaFuncCachePreferNone` | 컴파일러가 자동 설정 (**기본값**) |
| `cudaFuncCachePreferShared` | **큰 shared memory** + 작은 L1 |
| `cudaFuncCachePreferL1` | **큰 L1** + 작은 shared memory |
| `cudaFuncCachePreferEqual` | **같은 크기** |

```c
__global__ void kernel(void) { ... }

int main(void)
{
    cudaFuncSetCacheConfig(kernel, cudaFuncCachePreferShared);   // host 코드에서 호출
    kernel <<<...>>> ();
}
```

---

## 활성 워프와 Occupancy

{: .시험 }
> | 용어 | 정의 |
> |---|---|
> | **활성 워프 (active warp)** | SM에 할당된 워프 중, 워프 내 **모든 스레드가 필요한 register를 다 할당받은** 워프 |
> | **활성 블록 (active block)** | SM에 할당된 블록 중, 필요한 **register와 shared memory를 다 할당받은** 블록 |
> | **Occupancy** | **활성 워프 수 / 최대 워프 수** |

활성 워프·블록이 많을수록 **동시에 실행 가능한 스레드(병렬성)** 가 늘어 성능이 좋아진다.

### 활성 워프·블록을 늘리는 방법

1. **스레드당 register 수를 줄인다** (`--maxrregcount`)
2. **블록당 shared memory 사용량을 줄인다**
3. **블록당 스레드 수를 줄인다** — 단, **너무 줄이면 오히려 활성 워프 수가 감소**

{: .주의 }
> **Occupancy가 크다고 반드시 병렬성이 높은 것은 아니다.** "성능이 개선될 **확률**이 높다" 정도로 기억할 것.

### Occupancy 측정 도구

| 도구 | 특징 |
|---|---|
| **CUDA occupancy calculator** | 스레드 수·레지스터 수·shared memory 크기를 입력하면 자동 계산 (CUDA 12부터 툴킷에 미포함, 웹 버전 사용) |
| **Nsight Compute** | CUDA 프로파일링 도구. 커널 실행 중 실제 occupancy를 측정 → **더 신뢰성 높음** |

---

## 정리

{: .시험 }
> 1. **register > shared/L1 > L2 > device memory** 순으로 빠르다. on-chip이 빠르다.
> 2. **local memory는 이름과 달리 device memory에 있어서 느리다.**
> 3. **shared memory**: 블록 내 공유, 개발자가 관리. 정적(`__shared__`) / 동적(`extern __shared__` + 세 번째 인자). **동적은 커널당 하나.**
> 4. **constant memory**: 읽기 전용, 64KB, `__constant__` + `cudaMemcpyToSymbol()`.
> 5. 캐시는 **128바이트 cache line** 단위, **공간적 지역성**을 이용한다. L1은 SM마다, L2는 공유.
> 6. **Occupancy = 활성 워프 / 최대 워프.** 크다고 항상 빠른 건 아니다.
