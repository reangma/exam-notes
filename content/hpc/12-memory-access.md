# 12. 메모리 접근 성능 최적화

{: .참고 }
> **14주차(기말 범위)**. 이 강의는 새 기법을 추가하는 게 아니라, **9·11강 코드가 이미 최적화되어 있었다**는 것을 **일부러 망가뜨린 버전**과 비교해서 보여준다.

## GPU 캐시 복습

- device memory에서 **연속된 128바이트 (cache line)** 를 한 번에 캐시로 가져온다 ([10강](10-memory-hierarchy.html))
- **cache hit**: 원하는 데이터가 캐시에 있음
- **cache miss**: 없어서 device memory에서 다시 읽음 → 느린 메모리 접근이 늘수록 성능 저하

## Row-major vs Column-major

| 방식 | 의미 | 언어 |
|---|---|---|
| **Row-major order (행 우선)** | 배열을 **행 단위로** 메모리에 저장 | **C / C++ / Objective-C** |
| **Column-major order (열 우선)** | 배열을 **열 단위로** 메모리에 저장 | **Fortran, MATLAB, R** |

C에서는 `A[row][col]` 과 `A[row][col+1]` 이 **메모리상 바로 옆**에 있다.

---

## 워프와 메모리 접근

GPU는 SIMT 구조 → **연속된 32개 스레드(워프)** 가 **같은 명령어로 동시에** 여러 데이터에 접근한다.

{: .시험 }
> **워프를 이루는 스레드의 연속성은 x → y → z 순서로 결정된다.**
>
> 예: `blockDim.x ≥ 32` 이면 **(0,0,0) ~ (31,0,0)** 번 스레드가 하나의 워프 → **threadIdx.x 만 0~31로 다르고 y, z는 같다.**

{: .중요 }
> **최적화 원칙**
>
> 한 워프의 32개 스레드가 device memory에 접근할 때, **row-major order로 연속된 메모리 주소**에 접근하도록 한다.
> → 한 번의 cache line 읽기로 여러 스레드의 데이터를 가져옴 → **device memory 접근 횟수 감소, cache hit 증가**
>
> C 언어에서는 **threadIdx.x (워프 내에서 연속) → col (메모리에서 연속)** 으로 매핑하면 된다.

---

## 최적화 적용 vs 미적용

| | 최적화 **적용** (lec07_01, lec09_01) | 최적화 **미적용** (lec10_01_x_row, lec10_02_x_row) |
|---|---|---|
| x 차원 스레드 → | **col** (C의 같은 행을 따라 이동) | **row** (C의 같은 열을 따라 이동) |
| 워프 32개 스레드가 접근하는 C | **한 행의 연속된 32개** → 메모리 연속 | **한 열의 32개** → 메모리에서 **n칸씩 떨어짐** |

{: .시험 }
> **인덱싱만 두 줄 바뀐다.**
>
> ```c
> // 최적화 적용 (lec07_01)
> int col = (blockIdx.x * blockDim.x) + threadIdx.x;
> int row = (blockIdx.y * blockDim.y) + threadIdx.y;
>
> // 최적화 미적용 (lec10_01_x_row)
> int row = (blockIdx.x * blockDim.x) + threadIdx.x;
> int col = (blockIdx.y * blockDim.y) + threadIdx.y;
> ```
>
> 미적용 버전에서 워프 내 스레드들은 `threadIdx.x` 만 다르므로 **row가 0,1,2,…,31** 로 다르고 col은 같다.
> → `C[row * n + col]` 주소가 **n(=1024)칸씩 떨어져** 매번 다른 cache line을 읽어야 한다.

{: .주의 }
> 슬라이드 9쪽은 "x 차원 스레드가 행렬 C의 **행(column)** 에 접근", "**열(row)** 에 접근"처럼 괄호 안 영어가 반대로 적혀 있다. **변수 이름 기준**으로 기억할 것: 적용 = **x → col**, 미적용 = **x → row**.

---

## lec10_01_x_row.cu — global memory 버전, 최적화 미적용

[lec07_01.cu](09-matmul.html)에서 **인덱싱과 dimGrid만** 바꾼다.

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

커널 호출 (그리드도 x ↔ m, y ↔ n 으로 뒤바꿈):

```c
dim3 dimBlock(BLOCK_SIZE, BLOCK_SIZE, 1);
dim3 dimGrid(ceil((float)m / (float)dimBlock.x), ceil((float)n / (float)dimBlock.y), 1);
matMul <<<dimGrid, dimBlock>>> (dA, dB, dC, m, n, k);
```

### 실행 결과

```
$ nvcc -o lec10_01_x_row lec10_01_x_row.cu
$ ./lec10_01_x_row
Computation on host (CPU): 7428.524000 ms
Memory copy: host -> device: 0.832000 ms
Computation on device (GPU): 16.982000 ms
Memory copy: device -> host: 0.551000 ms
CUDA Total: 18.375000 ms
The matrix multiplication on the device (GPU) is the same as the host (CPU)
```

- 최적화가 적용된 **lec07_01 (6.556 ms)보다 2.8배 느림**

---

## lec10_02_x_row.cu — shared memory 버전, 최적화 미적용

[lec09_01.cu](11-shared-matmul.html)에서 **전역 번호와 지역 번호를 모두** x ↔ y 뒤바꾼다.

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

커널 호출은 lec10_01_x_row와 같다 (`dimGrid(ceil(m/x), ceil(n/y), 1)`).

### 실행 결과

```
$ nvcc -o lec10_02_x_row lec10_02_x_row.cu
$ ./lec10_02_x_row
Computation on host (CPU): 6949.865000 ms
Memory copy: host -> device: 0.796000 ms
Computation on device (GPU): 3.821000 ms
Memory copy: device -> host: 0.519000 ms
CUDA Total: 5.143000 ms
The matrix multiplication on the device (GPU) is the same as the host (CPU)
```

- 최적화가 적용된 **lec09_01 (3.023 ms)보다 1.7배 느림**

{: .참고 }
> shared memory 버전은 느려지는 폭이 **1.7배로 global 버전(2.8배)보다 작다.** global memory에 접근하는 횟수 자체가 이미 shared memory로 줄어 있기 때문이다.

---

## 성능 비교 정리

{: .시험 }
> | 프로그램 | 메모리 | x 차원 → | CUDA Total (ms) | 비교 |
> |---|---|---|---|---|
> | lec07_01 | global | **col** (적용) | **6.556** | 기준 |
> | lec10_01_x_row | global | row (미적용) | 18.375 | **2.8배 느림** |
> | lec09_01 | shared | **col** (적용) | **3.023** | 기준 |
> | lec10_02_x_row | shared | row (미적용) | 5.143 | **1.7배 느림** |
>
> **결론**
>
> 1. 워프는 **threadIdx.x 순서**로 묶인다.
> 2. C는 **row-major** → 메모리에서 연속인 것은 **col 방향**.
> 3. 그러므로 **threadIdx.x → col** 로 매핑해야 워프가 **연속 주소**에 접근하고 **cache hit**가 늘어난다.
