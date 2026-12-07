# 11. 공유 메모리 기반 행렬 곱셈

{: .참고 }
> **13주차(기말 범위)**. [9강의 lec07_01.cu](09-matmul.html)에서 **커널 `matMul`만 바꾼다.** main 함수는 완전히 같다. shared memory 이론은 [10강](10-memory-hierarchy.html) 참고.

## Global memory 기반 vs Shared memory 기반

| | Global memory 기반 (lec07_01) | Shared memory 기반 (lec09_01) |
|---|---|---|
| 데이터 가져오는 주체 | **GPU가 자동으로** global memory → L1 cache | **개발자가 직접** global memory → shared memory |
| 속도 | 느림 | **빠름** |

### 왜 빨라지나

lec07_01에서는 C의 원소 하나를 계산할 때마다 **A의 한 행(k개)과 B의 한 열(k개)을 global memory에서 읽는다.** 같은 블록의 스레드들이 **같은 A 행, 같은 B 열을 중복해서** 느린 global memory에서 읽게 된다.

{: .중요 }
> **블록 단위로 한 번만 global memory에서 읽어 shared memory에 올려두고, 블록 내 스레드들이 그걸 재사용**하면 느린 메모리 접근 횟수가 크게 준다.

---

## 데이터 블록(타일) 분할

{: .시험 }
> 1. 행렬 A와 B를 **BLOCK_SIZE × BLOCK_SIZE 크기의 데이터 블록**으로 나눈다.
> 2. **스레드 블록 크기 = 데이터 블록 크기** (BLOCK_SIZE × BLOCK_SIZE)
>    → 블록 내 스레드 하나가 **A·B 데이터 블록의 원소 하나씩**을 shared memory로 가져온다.
> 3. p가 1 → k로 진행하는 순서대로, **데이터 블록을 하나씩** shared memory에 올려 부분 곱을 누적한다.

예: A와 B를 **3개의 데이터 블록**으로 나눈 경우

```
C_ij  = Σ(p = 1      ~ k/3 ) A_ip·B_pj      ← ① 번 데이터 블록
C_ij += Σ(p = k/3+1  ~ 2k/3) A_ip·B_pj      ← ② 번 데이터 블록
C_ij += Σ(p = 2k/3+1 ~ k   ) A_ip·B_pj      ← ③ 번 데이터 블록
```

계산 순서:

1. A와 B에서 각각 **①번 데이터 블록**을 shared memory로 가져와 곱셈
2. A와 B에서 각각 **②번 데이터 블록**을 shared memory로 가져와 곱셈
3. A와 B에서 각각 **③번 데이터 블록**을 shared memory로 가져와 곱셈

A는 **같은 행에서 오른쪽으로**, B는 **같은 열에서 아래로** 데이터 블록이 이동한다.

---

## 코드 (lec09_01.cu)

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

{: .주의 }
> 슬라이드에는 지역 번호 선언이 **`int localRaw = threadIdx.y;`** 로 오타가 나 있고, 아래에서는 `localRow` 를 사용한다. 그대로 치면 **컴파일 에러**가 난다. **`localRow`** 로 쓸 것.

### 코드 읽는 법

{: .시험 }
> | 변수 | 의미 |
> |---|---|
> | `bID` | 지금 몇 번째 데이터 블록인가 (0 ~ ceil(k / BLOCK_SIZE) − 1) |
> | `stride` | 그 데이터 블록이 **k 방향으로 몇 칸 떨어져 있는가** (= `bID * BLOCK_SIZE`) |
> | `subA[localRow][localCol]` | ← `A[row][stride + localCol]` (A는 **같은 행**, 열이 stride만큼 이동) |
> | `subB[localRow][localCol]` | ← `B[stride + localRow][col]` (B는 **같은 열**, 행이 stride만큼 이동) |
> | `val` | C[row][col]의 **누적 합** (레지스터에 두고 마지막에 한 번만 global에 씀) |

{: .시험 }
> **`__syncthreads()` 가 두 번 필요한 이유**
>
> 1. **첫 번째**: 복사 → 계산 사이. 다른 스레드가 아직 subA/subB를 **다 채우기 전에 읽으면 안 되므로**
> 2. **두 번째**: 계산 → 다음 반복의 복사 사이. 다른 스레드가 아직 **계산 중인데 다음 데이터 블록으로 덮어쓰면 안 되므로**

{: .중요 }
> **범위 밖이면 0을 넣는 이유**: 행렬 크기가 BLOCK_SIZE의 배수가 아니면 마지막 데이터 블록이 행렬 밖으로 삐져나온다. 그 자리를 **0으로 채우면 곱해도 0이라 결과에 영향이 없다.**
> 그래서 for 루프 안에서는 `if` 로 **스레드를 빼지 않고** (모든 스레드가 `__syncthreads()` 에 도달해야 하므로), **마지막에 C에 쓸 때만** `(row < m) && (col < n)` 검사를 한다.

### 실행 결과

```
$ nvcc -o lec09_01 lec09_01.cu
$ ./lec09_01
Computation on host (CPU): 6798.669000 ms
Memory copy: host -> device: 0.840000 ms
Computation on device (GPU): 1.608000 ms
Memory copy: device -> host: 0.545000 ms
CUDA Total: 3.003000 ms
The matrix multiplication on the device (GPU) is not the same as the the host (CPU)
```

- GPU 연산 시간이 CPU보다 **약 2264배** 적게 소요
- **global memory 기반 행렬곱(6.5 ms)보다 2.2배 빠름** (CUDA Total 기준)
- 결과가 다른 이유는 9강과 같은 **FMA로 인한 반올림 오류**

---

## __fmul_rn 사용 — 결과 일치시키기

커널의 곱셈 부분만 바꾼다.

```c
for (int i = 0; i < BLOCK_SIZE; i++)
    val += __fmul_rn(subA[localRow][i], subB[i][localCol]);
```

```
$ nvcc -o lec09_01 lec09_01.cu
$ ./lec09_01
Computation on host (CPU): 7514.624000 ms
Memory copy: host -> device: 0.844000 ms
Computation on device (GPU): 1.611000 ms
Memory copy: device -> host: 0.568000 ms
CUDA Total: 3.023000 ms
The matrix multiplication on the device (GPU) is the same as the the host (CPU)
```

- **결과가 같아짐**, 속도는 거의 그대로

---

## 성능 비교 정리

{: .시험 }
> | 방식 | GPU 연산 (ms) | CUDA Total (ms) | 결과 일치 |
> |---|---|---|---|
> | Global memory (lec07_01, `__fmul_rn`) | 5.102 | 6.527 | O |
> | **Shared memory (lec09_01)** | **1.608** | **3.003** | X |
> | **Shared memory (lec09_01, `__fmul_rn`)** | **1.611** | **3.023** | O |
>
> **결론**
>
> 1. 데이터를 **타일 단위로 shared memory에 올려 재사용**하면 global memory 접근이 줄어 **약 2.2배** 빨라진다.
> 2. **스레드 블록 크기 = 데이터 블록 크기**로 맞춰야 스레드 하나가 원소 하나씩 복사할 수 있다.
> 3. **`__syncthreads()` 두 번** (복사 후, 계산 후)이 핵심이다.
