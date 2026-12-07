# 예상 문제 모음

중간(1~7강)과 기말(8~14강)을 합쳐 **시험에 나올 만한 것**을 세 유형으로 만들었습니다. 시험이 **프로그래밍 문제**이므로 Part 3 이 본게임이고, Part 1·2 는 그걸 풀기 위한 계산·암기 연습입니다. **"정답 보기"를 누르기 전에 먼저 직접 풀어 보세요.**

| 유형 | 문항 | 연습 목적 |
|---|---|---|
| [Part 1 · 계산·출력 예측](#part-1-계산출력-예측-22문항) | C1~C22 | 인덱스·그리드·워프 수를 손으로 계산하기 |
| [Part 2 · 코드 빈칸·버그 찾기](#part-2-코드-빈칸버그-찾기-16문항) | B1~B16 | API 인자 순서, 자주 틀리는 줄 고치기 |
| [Part 3 · 실습 코딩](#part-3-실습-코딩-18문항) | P1~P18 | 여러 기법을 합친 완성 프로그램 짜기 |

{: .참고 }
> - 문제 옆 `[n강]` 은 해당 내용이 있는 강입니다. 틀리면 그 강으로 돌아가세요.
> - Part 3 의 정답 코드는 전부 서버에서 바로 돌릴 수 있는 파일로 [GitHub `remote/exam`](https://github.com/reangma/exam-notes/tree/main/%EA%B3%A0%EC%84%B1%EB%8A%A5%EC%BB%B4%ED%93%A8%ED%8C%85/remote/exam) 에 있습니다. `~/hpc/run.sh exam/p05_transpose.cu` 처럼 실행하면 CPU 결과와 비교해 `OK` / `WRONG` 을 찍습니다.
> - 정답 코드는 로컬에 nvcc 가 없어 **컴파일 확인을 못 했습니다.** 서버에서 처음 돌릴 때 에러가 나면 그 줄을 고치면서 공부하면 됩니다.

---

## Part 1 · 계산·출력 예측 (22문항)

**C1.** `kernel<<<4, 128>>>()` 에서 `blockIdx.x = 2`, `threadIdx.x = 5` 인 스레드의 전역 번호와, 실행되는 전체 스레드 수는? `[7강]`

<details markdown="1"><summary>정답 보기</summary>

**전역 번호 261, 전체 512개** — `blockIdx.x * blockDim.x + threadIdx.x = 2 × 128 + 5 = 261`, 전체 = `gridDim.x × blockDim.x = 4 × 128 = 512`.

</details>

**C2.** 원소가 N = 1000 개인 벡터합을 블록당 256 스레드로 돌린다. (1) 필요한 블록 수 (2) 실제로 생기는 스레드 수 (3) 놀고 있는 스레드 수 (4) 그리드를 `N / 256` 으로 계산하면 생기는 문제는? `[5강·7강]`

<details markdown="1"><summary>정답 보기</summary>

1. `ceil(1000 / 256) = 4` 블록 (정수 공식 `(N + 255) / 256 = 4` 도 같음)
2. `4 × 256 = 1024` 개
3. `1024 − 1000 = 24` 개 → 커널에 **`if (i < N)`** 가 없으면 배열 밖에 쓰기 때문에 반드시 필요
4. `1000 / 256 = 3` (정수 나눗셈) → 768 개만 계산되고 **뒤 232 개가 계산되지 않는다.** 그래서 슬라이드는 항상 `ceil((float)N / blockDim.x)` 를 쓴다.

</details>

**C3.** 블록 `(16, 16)`, 그리드 `(4, 3)`, x → col 매핑으로 폭(열 수) W = 64 인 row-major 행렬을 처리한다. `blockIdx = (2, 1)`, `threadIdx = (3, 5)` 인 스레드의 row, col, 1차원 인덱스는? 이 그리드가 덮는 영역의 크기는? `[7강]`

<details markdown="1"><summary>정답 보기</summary>

- `col = 2 × 16 + 3 = 35`, `row = 1 × 16 + 5 = 21`
- 인덱스 = `row × W + col = 21 × 64 + 35 = 1379`
- 덮는 영역: 열 `4 × 16 = 64`, 행 `3 × 16 = 48` → **48 행 × 64 열**

</details>

**C4.** ROW × COL = **1000 × 1500** 행렬을 블록 `(32, 32)` 로 처리한다. (1) x → col 일 때 그리드 (2) x → row 일 때 그리드 (3) 전체 스레드 수와 노는 스레드 수 (4) 블록당 워프 수는? `[7강·12강]`

<details markdown="1"><summary>정답 보기</summary>

1. x 가 열(1500) 을 덮음: `dim3(ceil(1500/32), ceil(1000/32)) = (47, 32)`
2. x 가 행(1000) 을 덮음: `dim3(ceil(1000/32), ceil(1500/32)) = (32, 47)` — **축을 바꾸면 그리드도 같이 바꿔야** 한다
3. 블록 `47 × 32 = 1504` 개 × 1024 = **1,540,096** 개, 노는 스레드 `1,540,096 − 1,500,000 = 40,096` 개
4. `1024 / 32 = 32` 워프

</details>

**C5.** 블록 `(8, 4, 2)` 안에서 `threadIdx = (5, 3, 1)` 인 스레드의 블록 내 번호, 워프 번호, 워프 내 번호(lane)는? 워프 1 의 첫 스레드의 `threadIdx` 는? `[6강·8강]`

<details markdown="1"><summary>정답 보기</summary>

- 블록 내 번호 = `z × (Y × X) + y × X + x = 1 × 32 + 3 × 8 + 5 = 61`
- 워프 번호 = `61 / 32 = 1`, lane = `61 % 32 = 29`
- 워프 1 의 첫 스레드 = 번호 32 → `z = 32 / 32 = 1`, 나머지 0 → **`(0, 0, 1)`**
- 워프는 **x 가 가장 빨리 변하는 순서**(x → y → z)로 32 개씩 묶인다. 직접 확인: [p04_warp_id.cu](https://github.com/reangma/exam-notes/blob/main/%EA%B3%A0%EC%84%B1%EB%8A%A5%EC%BB%B4%ED%93%A8%ED%8C%85/remote/exam/p04_warp_id.cu)

</details>

**C6.** 그리드 `(4, 3, 2)`, 블록 `(8, 8, 4)` 에서 `blockIdx = (1, 2, 1)`, `threadIdx = (2, 3, 1)` 인 스레드의 전역 번호(`GRID_3D_TID`)와 전체 스레드 수는? `[7강]`

<details markdown="1"><summary>정답 보기</summary>

- 블록당 스레드 = `8 × 8 × 4 = 256`
- 블록 번호 = `bz × (GY × GX) + by × GX + bx = 1 × 12 + 2 × 4 + 1 = 21`
- 블록 내 번호 = `tz × (BY × BX) + ty × BX + tx = 1 × 64 + 3 × 8 + 2 = 90`
- 전역 번호 = `21 × 256 + 90 = 5466`
- 전체 = `(4 × 3 × 2) × 256 = 24 × 256 = 6144`

</details>

**C7.** 블록 `(10, 10)` 으로 50 개 블록을 실행한다. 블록당 워프 수, 마지막 워프의 활성 스레드 수, 그리드 전체에서 낭비되는 lane 수는? 어떻게 고치면 좋은가? `[8강]`

<details markdown="1"><summary>정답 보기</summary>

- 블록당 100 스레드 → `ceil(100 / 32) = 4` 워프, 마지막 워프는 `100 − 96 = 4` 개만 활성 (28 lane 낭비)
- 그리드 전체: 워프 `4 × 50 = 200` 개, 낭비 lane `28 × 50 = 1400` 개
- 블록 스레드 수를 **32 의 배수**로 (예: `(32, 4)`, `(16, 16)`). 2D 라면 **`blockDim.x` 를 32 의 배수**로 두면 워프가 한 행에 맞는다.

</details>

**C8.** 다음 실행 구성 중 **실행이 실패하는 것**을 모두 고르면? `[6강]`

1. 블록 `(1024, 1, 1)`
2. 블록 `(32, 32, 2)`
3. 블록 `(16, 16, 4)`
4. 블록 `(1, 1, 65)`
5. 그리드 `(100000, 1, 1)`
6. 그리드 `(1, 70000, 1)`

<details markdown="1"><summary>정답 보기</summary>

**정답 ②, ④, ⑥**

- ② 2048 스레드 > 블록당 최대 **1024**
- ④ 스레드 수는 65 개뿐이지만 **blockDim.z 최대 64** 초과
- ⑥ **gridDim.y 최대 65535** 초과 (gridDim.x 는 2³¹−1 까지라 ⑤ 는 가능)
- 블록 최대 크기 `(1024, 1024, 64)` + 곱 ≤ 1024 / 그리드 최대 `(2³¹−1, 65535, 65535)`. 실패하면 커널이 **조용히 안 돌고** 결과가 0 → `cudaGetLastError()` 로 확인.

</details>

**C9.** lec05_04 방식(2D 그리드 + 1D 블록 32, `row = blockIdx.y`) 으로 ROW × COL = **100000 × 256** 행렬을 더하려 한다. 그리드는? 무엇이 문제이고 어떻게 고치나? `[7강]`

<details markdown="1"><summary>정답 보기</summary>

- 그리드 `(ceil(256 / 32), 100000) = (8, 100000)` → **gridDim.y 가 65535 를 넘어 실행 실패**
- 고치는 법: ① 2D 블록 `(32, 32)` 를 써서 `gridDim.y = ceil(100000 / 32) = 3125` 로 줄이기 (lec05_05), ② 1D 그리드 + 1D 블록으로 전체를 1차원 인덱스로 처리, ③ 커널 안에서 `for (row = blockIdx.y; row < ROW; row += gridDim.y)` 처럼 그리드 크기만큼 건너뛰며 반복

</details>

**C10.** 블록 크기 128 (1D) 커널에서 다음 조건문 각각에 대해 **분기(divergence)가 생기는 워프 수**는? `[8강]`

1. `if (threadIdx.x % 2 == 0)`
2. `if (threadIdx.x < 64)`
3. `if (threadIdx.x < 48)`
4. `if ((threadIdx.x / 32) % 2 == 0)`

<details markdown="1"><summary>정답 보기</summary>

1. **4 개 전부** — 모든 워프 안에 짝수·홀수 스레드가 섞임 → 두 경로를 차례로 실행
2. **0 개** — 워프 0·1 은 전부 참, 워프 2·3 은 전부 거짓
3. **1 개** — 워프 1 (스레드 32~63) 만 32~47 참 / 48~63 거짓으로 갈림
4. **0 개** — 조건이 워프 단위로만 바뀜

핵심: 분기는 **같은 워프 안**에서 갈릴 때만 손해. 조건을 워프(32) 단위로 맞추면 사라진다.

</details>

**C11.** 블록 `(16, 16)` 일 때 워프 0 과 워프 3 에 들어가는 스레드는? x → col 행렬 커널에서 워프 0 이 C 에 쓰는 주소는 몇 개의 연속 구간으로 나뉘나? 블록 `(32, 8)` 이면? `[8강·12강]`

<details markdown="1"><summary>정답 보기</summary>

- 블록 내 번호 = `ty × 16 + tx` → 워프 0 = `ty = 0, 1` 의 `tx = 0~15` (32 개), 워프 3 = `ty = 6, 7`
- 워프 0 은 **두 행**에 16 개씩 → 64 B 연속 구간 **2 개**
- `(32, 8)` 이면 워프 하나 = 한 행의 연속 32 칸 → 128 B **1 구간** (가장 좋은 coalescing)
- 그래서 `blockDim.x` 를 32 이상으로 두는 게 유리 → [p10_matmul_blockshape.cu](https://github.com/reangma/exam-notes/blob/main/%EA%B3%A0%EC%84%B1%EB%8A%A5%EC%BB%B4%ED%93%A8%ED%8C%85/remote/exam/p10_matmul_blockshape.cu) 로 직접 측정

</details>

**C12.** 다음 코드에서 ①~⑥ 이 놓이는 메모리 공간은? `[10강]`

```c
__constant__ float cK[64];             // ⑤
__device__   float gTable[256];        // ⑥
__global__ void k(float *p)
{
    int i = blockIdx.x * blockDim.x + threadIdx.x;   // ①
    float big[1000];                                   // ②
    __shared__ float s[256];                           // ③
    p[i] = s[threadIdx.x] + big[i % 1000] + cK[0];     // ④ p 가 가리키는 곳
}
```

<details markdown="1"><summary>정답 보기</summary>

| | 공간 | 범위 / 수명 |
|---|---|---|
| ① `i` | **register** | 스레드 / 스레드 |
| ② `big[1000]` | **local memory** (레지스터에 안 들어가는 큰 배열·동적 인덱스, 실제로는 DRAM) | 스레드 / 스레드 |
| ③ `s` | **shared memory** | 블록 / 블록 |
| ④ `*p` | **global memory** (`cudaMalloc`) | 그리드 전체 + host / 앱 |
| ⑤ `cK` | **constant memory** (64 KB, 커널에서는 읽기만, host 가 `cudaMemcpyToSymbol` 로 씀) | 그리드 전체 / 앱 |
| ⑥ `gTable` | **global memory** (`__device__` 전역 변수) | 그리드 전체 / 앱 |

</details>

**C13.** lec09_01 타일링 행렬곱에서 (1) BLOCK_SIZE 16, float 일 때 블록당 shared memory 크기 (2) BLOCK_SIZE 32, double 이면? (3) k = 700, BLOCK_SIZE 16 일 때 `bID` 루프 반복 수와 마지막 타일에서 0 으로 채워지는 칸 수(한 행 기준)는? `[11강]`

<details markdown="1"><summary>정답 보기</summary>

1. `subA + subB = 2 × 16 × 16 × 4 B = 2048 B = 2 KB`
2. `2 × 32 × 32 × 8 B = 16384 B = 16 KB`
3. `ceil(700 / 16) = 44` 번, 마지막 타일 시작 `43 × 16 = 688` → 유효 `700 − 688 = 12` 칸, **0 으로 채움 4 칸**. 0 으로 안 채우면 쓰레기 값이 곱해져 결과가 틀린다.

</details>

**C14.** m = n = k = 1024 행렬곱에서 global memory 읽기 횟수(원소 단위)를 비교하라. (1) lec07_01 global 커널 (2) BLOCK_SIZE 16 타일링 커널 `[11강]`

<details markdown="1"><summary>정답 보기</summary>

1. 스레드 하나가 A 한 행(k)과 B 한 열(k) → `2k = 2048` 번, 스레드 `m × n` 개 → `2 × 1024³ = 2³¹ ≈ 21억` 번
2. 스레드 하나가 타일마다 A·B 에서 1 개씩, 타일 `1024 / 16 = 64` 개 → `128` 번 → 전체 `2³¹ / 16 = 2²⁷ ≈ 1.3억` 번
- **BLOCK_SIZE 배 (16 배) 줄어든다.** 나머지는 빠른 shared memory 에서 읽음.

</details>

**C15.** 블록 `(16, 16)`, 그리드 `(64, 64)` 로 lec11_02 의 세 커널을 돌린다. (1) 전체 스레드 수 (2) `(*a)++` 결과가 그보다 훨씬 작은 이유 (3) 커널 2 와 3 에서 global 변수에 대한 원자 연산 횟수는? `[13강]`

<details markdown="1"><summary>정답 보기</summary>

1. `64 × 64 × 256 = 1,048,576`
2. `(*a)++` 는 **읽기 → 더하기 → 쓰기** 세 단계. 여러 스레드가 같은 옛 값을 동시에 읽어 +1 한 값을 덮어쓰므로 대부분이 사라진다 (경쟁 상태, 강의 예시는 47). 실행할 때마다 값이 다르다.
3. 커널 2 (global atomic): **1,048,576 번** / 커널 3 (shared atomic 후 블록 대표만): **블록 수 = 4096 번** → 그래서 3 이 빠르다

</details>

**C16.** lec11_03 (`NUM_BLOCK 128*1024`, `NUM_THREAD 1024`, `NUM_STREAM 4`, int) 에서 (1) 전체 배열 크기(byte) (2) 스트림 하나가 맡는 원소 수와 byte (3) 스트림 하나의 커널 블록 수는? `[13강]`

<details markdown="1"><summary>정답 보기</summary>

1. `128 × 1024 × 1024 = 134,217,728` 개 × 4 B = **512 MiB**
2. `/ 4 = 33,554,432` 개 = **128 MiB**
3. `NUM_BLOCK / NUM_STREAM = 131072 / 4 = 32768` 블록 (스레드 1024 는 그대로)

</details>

**C17.** 다음 측정 코드의 문제는? 고치는 방법 2 가지는? `[5강·13강]`

```c
start = clock();
matMul <<<dimGrid, dimBlock>>> (dA, dB, dC, m, n, k);
end = clock();
```

<details markdown="1"><summary>정답 보기</summary>

- 커널 호출은 **비동기**라 바로 반환된다 → 커널 실행 시간이 아니라 **실행 요청 시간(수 μs)** 만 잰다.
- ① `end = clock();` 앞에 **`cudaDeviceSynchronize();`** (lec07_01 방식)
- ② **CUDA 이벤트**: `cudaEventRecord(start)` → 커널 → `cudaEventRecord(stop)` → **`cudaEventSynchronize(stop)`** → `cudaEventElapsedTime(&ms, start, stop)` (단위 ms)

</details>

**C18.** lec07_01 을 실행하면 "is not the same" 이 나온다. (1) 이유 (2) GPU 쪽을 바꿔서 같게 만드는 방법 2 가지 (3) CPU 쪽을 바꿔서 같게 만드는 방법은? `[9강]`

<details markdown="1"><summary>정답 보기</summary>

1. GPU 컴파일러가 `C += A * B` 를 **FMA**(곱과 덧셈을 한 번에, 반올림 1 번)로 바꾸고, CPU 는 곱하고 반올림 → 더하고 반올림(2 번) → 마지막 비트가 다르다.
2. 커널에서 **`__fmul_rn(a, b)`** 로 곱하기(FMA 로 합쳐지지 않음) / 컴파일 옵션 **`--fmad=false`**
3. **`-Xcompiler "-O3 -mfma"`** 로 CPU 도 FMA 를 쓰게 한다
- 값을 0~9 정수로 넣으면 결과가 float 에서 정확히 표현돼 FMA 여부와 상관없이 같다. 직접 확인: [p15_fma.cu](https://github.com/reangma/exam-notes/blob/main/%EA%B3%A0%EC%84%B1%EB%8A%A5%EC%BB%B4%ED%93%A8%ED%8C%85/remote/exam/p15_fma.cu)

</details>

**C19.** 행렬 덧셈 커널 두 개의 속도를 비교하라. 왜 그런가? `[12강]`

```c
// (A) x → col
int col = blockIdx.x * blockDim.x + threadIdx.x;
int row = blockIdx.y * blockDim.y + threadIdx.y;
c[row * COL + col] = a[row * COL + col] + b[row * COL + col];

// (B) x → row
int row = blockIdx.x * blockDim.x + threadIdx.x;
int col = blockIdx.y * blockDim.y + threadIdx.y;
c[row * COL + col] = a[row * COL + col] + b[row * COL + col];
```

<details markdown="1"><summary>정답 보기</summary>

**(A) 가 빠르다.** 워프는 `threadIdx.x` 가 연속인 32 스레드. (A) 는 이웃 스레드가 같은 행의 **이웃 열 = 연속 주소** → 한 번에 모아 읽음(coalesced). (B) 는 이웃 스레드가 이웃 **행** → 주소가 `COL × 4 B` 씩 떨어져 32 번 따로 읽음. 강의 결과도 x → row 가 더 느렸다 (lec10). 행렬곱도 같다.

</details>

**C20.** `[Z][Y][X] = 64 × 256 × 256` 3차원 배열을 1차원으로 저장했다. `(x, y, z) = (10, 3, 2)` 의 인덱스는? 이 배열을 블록 `(8, 8, 8)` 로 덮을 때 그리드는? `[7강]`

<details markdown="1"><summary>정답 보기</summary>

- 인덱스 = `z × (Y × X) + y × X + x = (2 × 256 + 3) × 256 + 10 = 515 × 256 + 10 = 131,850`
- 그리드 = `(256/8, 256/8, 64/8) = (32, 32, 8)` (x 가 X, z 가 Z 를 덮을 때)

</details>

**C21.** 다음 중 `ceil(n / b)` 와 **같은 값을 주지 않는** 것은? (n, b 는 양의 int) `[5강]`

1. `ceil((float)n / b)`
2. `(n + b - 1) / b`
3. `n / b + (n % b != 0)`
4. `ceil(n / b)`

<details markdown="1"><summary>정답 보기</summary>

**정답 ④** — `n / b` 가 먼저 **정수 나눗셈**으로 버림된 뒤 ceil 이 적용되므로 올림이 안 된다. 예: n = 1000, b = 16 → ④ 는 62, 나머지는 63.

</details>

**C22.** p03 처럼 N = 2²⁴ 개를 블록 `(8, 8, 4)`, 그리드 `(64, 32, gz)` 로 처리할 때 gz 의 최솟값은? `[7강]`

<details markdown="1"><summary>정답 보기</summary>

블록당 256 = 2⁸, 그리드 xy 블록 `64 × 32 = 2048 = 2¹¹` → 한 z 층 = `2¹⁹` 스레드 → `gz = 2²⁴ / 2¹⁹ = 32`. 나누어떨어지지 않으면 올림.

</details>

---

## Part 2 · 코드 빈칸·버그 찾기 (16문항)

**B1.** lec07_01 행렬곱 커널의 빈칸을 채워라. A 는 m×k, B 는 k×n, C 는 m×n. `[9강]`

```c
__global__ void matMul(float *A, float *B, float *C, int m, int n, int k)
{
    int col = ____(1)____;
    int row = ____(2)____;
    int index = ____(3)____;
    if (____(4)____) {
        C[index] = 0.0;
        for (int offset = 0; offset < k; offset++)
            C[index] += A[____(5)____] * B[____(6)____];
    }
}
```

<details markdown="1"><summary>정답 보기</summary>

1. `(blockIdx.x * blockDim.x) + threadIdx.x`
2. `(blockIdx.y * blockDim.y) + threadIdx.y`
3. `row * n + col`
4. `(row < m) && (col < n)`
5. `row * k + offset`
6. `offset * n + col`

</details>

**B2.** 위 커널을 **x → row** 로 바꿨다 (`row` 가 `blockIdx.x` 쪽). 출력이 m × n 일 때 그리드를 채워라. `[12강]`

```c
dim3 dimBlock(BLOCK_SIZE, BLOCK_SIZE, 1);
dim3 dimGrid(ceil((float)____ / dimBlock.x), ceil((float)____ / dimBlock.y), 1);
```

<details markdown="1"><summary>정답 보기</summary>

`ceil((float)m / dimBlock.x), ceil((float)n / dimBlock.y)` — **x 축이 덮는 것(row → m)으로 나눈다.** 정사각 행렬에서는 바꾸지 않아도 우연히 맞지만, m ≠ n 이면 일부 원소가 계산되지 않는다.

</details>

**B3.** lec09_01 타일링 커널의 빈칸을 채워라. `[11강]`

```c
for (int bID = 0; bID < ____(1)____; bID++) {
    int stride = bID * BLOCK_SIZE;
    if ((row >= m) || (stride + localCol >= k))  subA[localRow][localCol] = 0.0;
    else  subA[localRow][localCol] = A[____(2)____];
    if ((col >= n) || (stride + localRow >= k))  subB[localRow][localCol] = 0.0;
    else  subB[localRow][localCol] = B[____(3)____];
    ____(4)____;
    for (int i = 0; i < BLOCK_SIZE; i++)
        val += subA[____(5)____] * subB[____(6)____];
    ____(7)____;
}
```

<details markdown="1"><summary>정답 보기</summary>

1. `ceil((float)k / (float)BLOCK_SIZE)`
2. `row * k + (stride + localCol)`
3. `(stride + localRow) * n + col`
4. `__syncthreads()` — 타일 복사가 **다 끝난 뒤** 계산
5. `localRow][i` (즉 `subA[localRow][i]`)
6. `i][localCol` (즉 `subB[i][localCol]`)
7. `__syncthreads()` — 모두 계산을 끝내기 전에 **다음 타일로 덮어쓰지 않도록**

</details>

**B4.** shared memory 원자 연산으로 스레드 수를 세는 커널(lec11_02 3번)을 완성하라. `[13강]`

```c
__global__ void count(int *a)
{
    ____(1)____ int sa;
    if ((threadIdx.x == 0) && (threadIdx.y == 0))  sa = 0;
    ____(2)____;
    ____(3)____;
    ____(4)____;
    if ((threadIdx.x == 0) && (threadIdx.y == 0))  ____(5)____;
}
```

<details markdown="1"><summary>정답 보기</summary>

1. `__shared__`
2. `__syncthreads()` (초기화가 끝난 뒤 더하기)
3. `atomicAdd(&sa, 1)`
4. `__syncthreads()` (블록 전체가 다 더한 뒤 대표가 읽기)
5. `atomicAdd(a, sa)`

</details>

**B5.** 다중 스트림 코드의 빈칸을 채워라 (pinned 메모리 `in`, 청크 `chunk`). `[13강]`

```c
cudaStream_t stream[NS];
for (int i = 0; i < NS; i++) ____(1)____;
for (int i = 0; i < NS; i++) {
    int off = chunk * i;
    cudaMemcpyAsync(____(2)____, ____(3)____, sizeof(int) * chunk, cudaMemcpyHostToDevice, ____(4)____);
    myKernel <<< NB / NS, NT, ____(5)____, ____(6)____ >>> (dIn + off, dOut + off);
    cudaMemcpyAsync(out + off, dOut + off, sizeof(int) * chunk, cudaMemcpyDeviceToHost, stream[i]);
}
____(7)____;
```

<details markdown="1"><summary>정답 보기</summary>

1. `cudaStreamCreate(&stream[i])`
2. `dIn + off` (목적지가 먼저)
3. `in + off`
4. `stream[i]`
5. `0` (동적 shared memory 크기)
6. `stream[i]`
7. `cudaDeviceSynchronize()` — 그리고 끝에 `cudaStreamDestroy`. host 메모리는 **`cudaMallocHost`(pinned)** 여야 진짜 비동기.

</details>

**B6.** 이벤트로 커널 시간을 재는 코드를 순서대로 채워라. `[13강]`

```c
cudaEvent_t start, stop;  float ms;
____(1)____;  ____(2)____;
____(3)____;
kernel <<<grid, block>>> (...);
____(4)____;
____(5)____;
____(6)____;
printf("%f ms\n", ms);
```

<details markdown="1"><summary>정답 보기</summary>

1. `cudaEventCreate(&start)`
2. `cudaEventCreate(&stop)`
3. `cudaEventRecord(start)`
4. `cudaEventRecord(stop)`
5. `cudaEventSynchronize(stop)` — 이게 없으면 stop 이 아직 안 찍혔을 수 있음
6. `cudaEventElapsedTime(&ms, start, stop)` — **ms**, 인자 순서 (결과, 시작, 끝)

</details>

**B7.** row-major 행렬 A(m×k), B(k×n) 로 C(m×n) = A·B 를 cuBLAS 로 구하라. 다음으로 Aᵀ 가 k×m 행렬 `dAt` 로 저장돼 있을 때 C = (dAt)ᵀ·B 를 구하라. `[14강]`

```c
cublasDgemm(handle, ____, ____, ____, ____, ____, &alpha, ____, ____, ____, ____, &beta, dC, ____);
```

<details markdown="1"><summary>정답 보기</summary>

```c
// C = A·B  (column-major 로는 Cᵀ = Bᵀ·Aᵀ 를 계산 → B 를 먼저, 크기 (n, m, k))
cublasDgemm(handle, CUBLAS_OP_N, CUBLAS_OP_N, n, m, k, &alpha, dB, n, dA, k, &beta, dC, n);

// C = Atᵀ·B : dAt 메모리를 column-major 로 보면 A(m×k), ld = m → 두 번째 자리에 OP_T
cublasDgemm(handle, CUBLAS_OP_N, CUBLAS_OP_T, n, m, k, &alpha, dB, n, dAt, m, &beta, dC, n);
```

leading dimension = **row-major 행렬의 열 수**(한 행의 길이). 확인: [p14_cublas_variants.cu](https://github.com/reangma/exam-notes/blob/main/%EA%B3%A0%EC%84%B1%EB%8A%A5%EC%BB%B4%ED%93%A8%ED%8C%85/remote/exam/p14_cublas_variants.cu)

</details>

**B8.** CPU 에서 `cblas_dgemm` 으로 C = A·B (row-major) 를 구하라. `[14강]`

<details markdown="1"><summary>정답 보기</summary>

```c
cblas_dgemm(CblasRowMajor, CblasNoTrans, CblasNoTrans, m, n, k, alpha, A, k, B, n, beta, C, n);
```

cblas 는 **row-major 를 직접 지정**할 수 있어 트릭이 필요 없다. lda = k, ldb = n, ldc = n. alpha/beta 는 포인터가 아니라 **값**(cuBLAS 는 포인터).

</details>

**B9.** 길이 7 인 int 마스크를 constant memory 에 두고 host 에서 값을 넣어라. `[10강]`

<details markdown="1"><summary>정답 보기</summary>

```c
__constant__ int cMask[7];                                   // 전역 범위에 선언
...
cudaMemcpyToSymbol(cMask, mask, sizeof(int) * 7);            // host → constant
```

커널에서는 `cMask[j]` 로 읽기만. `cudaMalloc` / `cudaMemcpy` 가 아니다.

</details>

**B10.** GPU 여러 개에 행을 나눠 행렬곱을 하는 코드의 빈칸을 채워라. `[13강]`

```c
int nGPU;  ____(1)____;
for (int d = 0; d < nGPU; d++) {
    ____(2)____;
    cudaMalloc(&dA[d], sizeof(float) * rows[d] * k);
    cudaMemcpy(dA[d], A + ____(3)____, sizeof(float) * rows[d] * k, cudaMemcpyHostToDevice);
    ...
    matMul <<<grid, block>>> (dA[d], dB[d], dC[d], ____(4)____, n, k);
}
```

<details markdown="1"><summary>정답 보기</summary>

1. `cudaGetDeviceCount(&nGPU)`
2. `cudaSetDevice(d)` — 이후 malloc·memcpy·커널이 d 번 GPU 대상
3. `rowStart[d] * k`
4. `rows[d]` (m 대신 맡은 행 수)

전체: [p13_multigpu.cu](https://github.com/reangma/exam-notes/blob/main/%EA%B3%A0%EC%84%B1%EB%8A%A5%EC%BB%B4%ED%93%A8%ED%8C%85/remote/exam/p13_multigpu.cu). 서버에서는 `--gres=gpu:2` 로 요청해야 2 개가 보인다.

</details>

**B11.** [버그] 1000×1000 행렬곱에서 오른쪽·아래 끝 몇 줄이 0 으로 나온다. `[9강]`

```c
dim3 dimBlock(16, 16, 1);
dim3 dimGrid(n / 16, m / 16, 1);
```

<details markdown="1"><summary>정답 보기</summary>

`1000 / 16 = 62` (정수 나눗셈) → `62 × 16 = 992` 까지만 계산, **마지막 8 행·8 열 누락**. `ceil((float)n / 16)` (= 63) 으로 고치고 커널의 `if ((row < m) && (col < n))` 는 유지.

</details>

**B12.** [버그] 다음 리덕션 커널이 멈추거나 틀린 값을 낸다. `[11강·13강]`

```c
for (int stride = blockDim.x / 2; stride > 0; stride /= 2) {
    if (tid < stride) {
        part[tid] += part[tid + stride];
        __syncthreads();
    }
}
```

<details markdown="1"><summary>정답 보기</summary>

`__syncthreads()` 가 **if 안**에 있어 블록의 일부 스레드만 도달 → 교착 또는 정의되지 않은 동작. `__syncthreads()` 는 **블록의 모든 스레드가 반드시 지나가는 자리**(if 밖)에 둔다. 같은 이유로 `__syncthreads()` 앞에서 `return` 하면 안 된다.

</details>

**B13.** [버그] m = 1000, n = 1500 에서 x → row 커널을 쓰는데 일부 열이 계산되지 않는다. `[12강]`

```c
int row = blockIdx.x * blockDim.x + threadIdx.x;
int col = blockIdx.y * blockDim.y + threadIdx.y;
...
dim3 dimGrid(ceil((float)n / 16), ceil((float)m / 16), 1);
```

<details markdown="1"><summary>정답 보기</summary>

그리드 y 축이 col 을 덮어야 하는데 m 으로 계산됨 → col 은 `63 × 16 = 1008` 까지만, **1008~1499 열 누락**. `dimGrid(ceil((float)m / 16), ceil((float)n / 16), 1)` 로 고친다. **커널에서 축을 바꾸면 그리드도 같이 바꾼다.**

</details>

**B14.** [버그] 세 줄 각각의 문제는? `[5강·13강]`

```c
cudaMemcpy(a, dA, size, cudaMemcpyHostToDevice);    // (1) a: host, dA: device
cudaMalloc(dA, size);                               // (2)
for (v = 0; v < 3; v++) { kernel<<<g, b>>>(dA, dSum); ... }   // (3) dSum 에 atomicAdd 로 누적
```

<details markdown="1"><summary>정답 보기</summary>

1. 인자 순서는 **(목적지, 출발지, 크기, 방향)** → `cudaMemcpy(dA, a, size, cudaMemcpyHostToDevice)`
2. 포인터의 **주소**를 넘겨야 한다 → `cudaMalloc(&dA, size)`
3. 매 반복 전에 `cudaMemset(dSum, 0, sizeof(int))` 이 없으면 이전 결과에 계속 더해진다

</details>

**B15.** [버그] 타일링 행렬곱을 m = n = k = 1000 에 돌렸더니 결과가 틀린다. 커널에서 타일을 이렇게 읽었다. `[11강]`

```c
subA[localRow][localCol] = A[row * k + (stride + localCol)];
subB[localRow][localCol] = B[(stride + localRow) * n + col];
```

<details markdown="1"><summary>정답 보기</summary>

1000 은 16 의 배수가 아니라 마지막 타일에서 **행렬 범위 밖을 읽는다** (옆 행의 값이나 배열 밖). 범위 밖이면 **0.0 을 넣는** 분기 (`if ((row >= m) || (stride + localCol >= k))`) 가 필요하다. 0 은 곱해도 합에 영향이 없기 때문.

</details>

**B16.** [버그] 이 전치 커널은 정사각형에서는 맞는데 3000 × 5000 에서는 틀린다. `[12강]`

```c
// in: ROWS × COLS, out: COLS × ROWS
out[row * COLS + col] = in[col * ROWS + row];
```

<details markdown="1"><summary>정답 보기</summary>

읽기와 쓰기의 **행 길이가 거꾸로** 들어갔다. in 은 한 행이 COLS 칸이므로 `in[row * COLS + col]`, out 은 한 행이 ROWS 칸이므로 `out[col * ROWS + row]`:

```c
out[col * ROWS + row] = in[row * COLS + col];
```

</details>

---

## Part 3 · 실습 코딩 (18문항)

### 문제 푸는 순서 (모든 문제 공통)

1. **스레드 하나가 무엇을 맡나?** 원소 하나 / 행 하나 / 열 하나 / 블록 하나가 행 하나
2. **축 매핑** — `threadIdx.x` 를 **메모리에서 연속인 축**(row-major 의 col, 3D 의 X)에 붙이는 게 기본
3. **그리드** — 각 축 = `ceil(그 축이 덮는 크기 / blockDim.그 축)`. 축을 바꾸면 그리드도 바꾼다
4. **경계 검사** — 쓰기 전에 `if (row < ROWS && col < COLS)`. shared 를 쓰면 **채우기는 모두, 쓰기만 검사**
5. **인덱스** — row-major `row * 열수 + col`, 3D `(z * Y + y) * X + x`
6. **검증·시간** — CPU 결과와 `memcmp` (float 소수면 최대 오차), 시간은 이벤트

{: .시험 }
> 문제에서 "x, y, z 를 바꿔서" 라고 하면 **2 번과 3 번만 바뀝니다.** 인덱스 계산식(5 번)은 그대로입니다. 예: x → row 로 바꾸면 커널에서 `row` 와 `col` 의 줄만 맞바꾸고, 그리드의 `m` 과 `n` 을 맞바꿉니다.

각 문제의 전체 정답 코드: `https://github.com/reangma/exam-notes/tree/main/고성능컴퓨팅/remote/exam/` 의 같은 번호 파일.

**P1.** NX × NY × NZ = 256 × 256 × 64 float 배열 두 개를 더하라. **3D 그리드 + 3D 블록 `(8, 8, 8)`**, x 가 가장 안쪽 축. CPU 와 비교하고 커널 시간을 이벤트로 출력하라. `[7강·13강]`

<details markdown="1"><summary>정답 보기</summary>

```c
__global__ void add3D(float *a, float *b, float *c)
{
    int x = (blockIdx.x * blockDim.x) + threadIdx.x;
    int y = (blockIdx.y * blockDim.y) + threadIdx.y;
    int z = (blockIdx.z * blockDim.z) + threadIdx.z;
    if ((x < NX) && (y < NY) && (z < NZ)) {
        int idx = z * (NY * NX) + y * NX + x;
        c[idx] = a[idx] + b[idx];
    }
}
// main
dim3 dimBlock(8, 8, 8);                                  // 512 ≤ 1024
dim3 dimGrid(ceil((float)NX / dimBlock.x), ceil((float)NY / dimBlock.y), ceil((float)NZ / dimBlock.z));
```

그리드 `(32, 32, 8)`. 전체: [p01_add3d.cu](https://github.com/reangma/exam-notes/blob/main/%EA%B3%A0%EC%84%B1%EB%8A%A5%EC%BB%B4%ED%93%A8%ED%8C%85/remote/exam/p01_add3d.cu)

</details>

**P2.** 4096 × 4096 행렬 덧셈을 **다섯 가지 레이아웃**으로 실행하고 시간을 비교하라: (1) 1D+1D 원소 하나 (2) 1D+1D 스레드가 열 하나를 for (3) 2D 그리드+1D 블록 (4) 2D+2D x → col (5) 2D+2D x → row. `[7강·12강]`

<details markdown="1"><summary>정답 보기</summary>

```c
// (2) 스레드 하나 = 열 하나
int col = blockIdx.x * blockDim.x + threadIdx.x;
if (col < COL_SIZE)
    for (int row = 0; row < ROW_SIZE; row++)
        c[row * COL_SIZE + col] = a[row * COL_SIZE + col] + b[row * COL_SIZE + col];
// grid ceil(COL / 32), block 32

// (3) row = blockIdx.y, col = blockIdx.x * blockDim.x + threadIdx.x
// grid (ceil(COL / 32), ROW), block 32

// (5) row = blockIdx.x*blockDim.x + threadIdx.x, col = blockIdx.y*blockDim.y + threadIdx.y
// grid (ceil(ROW / 32), ceil(COL / 32)), block (32, 32)
```

예상: (1)·(3)·(4) 가 빠르고, (2) 는 스레드가 4096 개뿐이라 GPU 를 다 못 써서 느리고, (5) 는 coalescing 이 깨져 느리다. 커널마다 `cudaMemset(dc, 0, ...)` 로 지워야 이전 결과로 OK 가 나오는 걸 막는다. 전체: [p02_layouts.cu](https://github.com/reangma/exam-notes/blob/main/%EA%B3%A0%EC%84%B1%EB%8A%A5%EC%BB%B4%ED%93%A8%ED%8C%85/remote/exam/p02_layouts.cu)

</details>

**P3.** 1차원 int 배열 N = 2²⁴ 개의 합을 **3D 그리드 `(64, 32, gz)` + 3D 블록 `(8, 8, 4)`** 로 처리하라. 블록 안 번호 → 블록 번호 → 전역 번호 순으로 구할 것. `[7강]`

<details markdown="1"><summary>정답 보기</summary>

```c
int tidInBlock = threadIdx.z * (blockDim.y * blockDim.x) + threadIdx.y * blockDim.x + threadIdx.x;
int blockId    = blockIdx.z * (gridDim.y * gridDim.x) + blockIdx.y * gridDim.x + blockIdx.x;
int gid        = blockId * (blockDim.x * blockDim.y * blockDim.z) + tidInBlock;
if (gid < NUM_DATA) c[gid] = a[gid] + b[gid];
// main
int gz = ceil((float)NUM_DATA / (float)(256 * 64 * 32));   // = 32
```

전체: [p03_grid3d_tid.cu](https://github.com/reangma/exam-notes/blob/main/%EA%B3%A0%EC%84%B1%EB%8A%A5%EC%BB%B4%ED%93%A8%ED%8C%85/remote/exam/p03_grid3d_tid.cu)

</details>

**P4.** 그리드 `(2, 1, 1)`, 블록 `(8, 4, 2)` 에서 **각 워프의 첫 스레드만** 블록 번호·워프 번호·threadIdx 를 출력하고, 전체 워프 수를 atomicAdd 로 세라. `[8강·13강]`

<details markdown="1"><summary>정답 보기</summary>

```c
int tid = threadIdx.z * (blockDim.y * blockDim.x) + threadIdx.y * blockDim.x + threadIdx.x;
int warpID = tid / 32, lane = tid % 32;
if (lane == 0) {
    printf("block %d | warp %d | first thread (x %d, y %d, z %d)\n",
           blockIdx.x, warpID, threadIdx.x, threadIdx.y, threadIdx.z);
    atomicAdd(numWarps, 1);
}
```

출력 4 줄 (블록 2 × 워프 2), 워프 1 의 첫 스레드는 `(0, 0, 1)`, 총 워프 4. 줄 순서는 실행마다 다를 수 있다. 전체: [p04_warp_id.cu](https://github.com/reangma/exam-notes/blob/main/%EA%B3%A0%EC%84%B1%EB%8A%A5%EC%BB%B4%ED%93%A8%ED%8C%85/remote/exam/p04_warp_id.cu)

</details>

**P5.** 3000 × 5000 행렬을 **전치**하라. (1) naive x → col (2) naive x → row (3) shared 32×32 타일 (4) 타일 32×33 (패딩). `[10강·12강]`

<details markdown="1"><summary>정답 보기</summary>

```c
__global__ void transposeSharedPad(float *in, float *out)
{
    __shared__ float tile[TILE][TILE + 1];
    int col = blockIdx.x * TILE + threadIdx.x;          // in 기준
    int row = blockIdx.y * TILE + threadIdx.y;
    if ((row < ROWS) && (col < COLS))
        tile[threadIdx.y][threadIdx.x] = in[row * COLS + col];
    __syncthreads();
    int outRow = blockIdx.x * TILE + threadIdx.y;       // out 기준: 블록 좌표도 뒤집힘
    int outCol = blockIdx.y * TILE + threadIdx.x;
    if ((outRow < COLS) && (outCol < ROWS))
        out[outRow * ROWS + outCol] = tile[threadIdx.x][threadIdx.y];
}
// grid (ceil(COLS / 32), ceil(ROWS / 32)), block (32, 32)
```

- naive 는 읽기와 쓰기 중 하나가 반드시 띄엄띄엄 → shared 에서 뒤집으면 둘 다 연속
- `TILE + 1` 패딩: `tile[threadIdx.x][..]` 로 열 방향을 읽을 때 32 스레드가 같은 bank 에 몰리는 **bank conflict** 를 없앤다

전체: [p05_transpose.cu](https://github.com/reangma/exam-notes/blob/main/%EA%B3%A0%EC%84%B1%EB%8A%A5%EC%BB%B4%ED%93%A8%ED%8C%85/remote/exam/p05_transpose.cu)

</details>

**P6.** y = A·x (A: 8192 × 4096) 를 (1) 스레드 하나가 행 하나 (2) **블록 하나가 행 하나 + shared 트리 리덕션** 으로 구하라. `[10강·12강]`

<details markdown="1"><summary>정답 보기</summary>

```c
__global__ void matVecBlock(float *A, float *x, float *y)
{
    __shared__ float part[BLOCK];
    int row = blockIdx.x, tid = threadIdx.x;
    float sum = 0;
    for (int j = tid; j < N; j += blockDim.x)
        sum += A[row * N + j] * x[j];
    part[tid] = sum;
    __syncthreads();
    for (int stride = blockDim.x / 2; stride > 0; stride /= 2) {
        if (tid < stride) part[tid] += part[tid + stride];
        __syncthreads();
    }
    if (tid == 0) y[row] = part[0];
}
// launch: matVecBlock <<<M, BLOCK>>>   (BLOCK = 256, 2 의 거듭제곱)
```

(1) 은 워프의 스레드들이 서로 다른 행 → 주소가 N 칸씩 떨어짐. (2) 는 이웃 스레드가 같은 행의 이웃 칸 → coalesced. 전체: [p06_matvec.cu](https://github.com/reangma/exam-notes/blob/main/%EA%B3%A0%EC%84%B1%EB%8A%A5%EC%BB%B4%ED%93%A8%ED%8C%85/remote/exam/p06_matvec.cu)

</details>

**P7.** 2²⁴ 개 int 의 **합**을 (1) global atomicAdd (2) shared atomicAdd + 블록 대표 (3) shared 트리 리덕션 + 블록 대표 로 구하고 시간을 비교하라. `[13강]`

<details markdown="1"><summary>정답 보기</summary>

```c
__global__ void sumTree(int *a, int *sum)
{
    __shared__ int part[BLOCK];
    int tid = threadIdx.x;
    int i = blockIdx.x * blockDim.x + threadIdx.x;
    part[tid] = (i < N) ? a[i] : 0;          // 범위 밖은 0
    __syncthreads();
    for (int stride = blockDim.x / 2; stride > 0; stride /= 2) {
        if (tid < stride) part[tid] += part[tid + stride];
        __syncthreads();
    }
    if (tid == 0) atomicAdd(sum, part[0]);
}
```

global 원자 연산 횟수: (1) 2²⁴ 번 → (2)(3) 블록 수 65536 번. 매 방식 전에 `cudaMemset(dsum, 0, sizeof(int))`. 전체: [p07_reduce_sum.cu](https://github.com/reangma/exam-notes/blob/main/%EA%B3%A0%EC%84%B1%EB%8A%A5%EC%BB%B4%ED%93%A8%ED%8C%85/remote/exam/p07_reduce_sum.cu)

</details>

**P8.** 4000 × 3000 이미지(값 0~255) 의 **히스토그램**을 2D 블록 `(32, 8)` 로 구하라. (1) global atomicAdd (2) 블록별 shared 히스토그램 후 합치기. `[13강]`

<details markdown="1"><summary>정답 보기</summary>

```c
__global__ void histShared(int *img, int *hist)
{
    __shared__ int sh[NUM_BIN];
    int col = blockIdx.x * blockDim.x + threadIdx.x;
    int row = blockIdx.y * blockDim.y + threadIdx.y;
    int tid = threadIdx.y * blockDim.x + threadIdx.x;      // 2D 블록 → 1D 번호
    int nThreads = blockDim.x * blockDim.y;
    for (int b = tid; b < NUM_BIN; b += nThreads) sh[b] = 0;
    __syncthreads();
    if ((row < H) && (col < W)) atomicAdd(&sh[img[row * W + col]], 1);
    __syncthreads();
    for (int b = tid; b < NUM_BIN; b += nThreads)
        if (sh[b] > 0) atomicAdd(&hist[b], sh[b]);
}
// grid (ceil(W / 32), ceil(H / 8))
```

블록 스레드 수와 bin 수가 달라도 되도록 `for (b = tid; ...; b += nThreads)`. 전체: [p08_histogram.cu](https://github.com/reangma/exam-notes/blob/main/%EA%B3%A0%EC%84%B1%EB%8A%A5%EC%BB%B4%ED%93%A8%ED%8C%85/remote/exam/p08_histogram.cu)

</details>

**P9.** m = 1000, k = 700, n = 1500 (**정사각형 아님, 16 의 배수 아님**) 행렬곱을 global / shared 두 커널로 계산하고 [H→D / 커널 / D→H] 시간을 이벤트 4 개로 나눠 재라. `[9강·11강·13강]`

<details markdown="1"><summary>정답 보기</summary>

```c
cudaEventRecord(e0);
cudaMemcpy(dA, A, ..., cudaMemcpyHostToDevice);
cudaMemcpy(dB, B, ..., cudaMemcpyHostToDevice);
cudaEventRecord(e1);
matMulShared <<<dimGrid, dimBlock>>> (dA, dB, dC, m, n, k);
cudaEventRecord(e2);
cudaMemcpy(C, dC, ..., cudaMemcpyDeviceToHost);
cudaEventRecord(e3);
cudaEventSynchronize(e3);
cudaEventElapsedTime(&tH2D, e0, e1);
cudaEventElapsedTime(&tKernel, e1, e2);
cudaEventElapsedTime(&tD2H, e2, e3);
// dimGrid(ceil((float)n / 16), ceil((float)m / 16)) = (94, 63)
```

커널은 lec07_01 / lec09_01 그대로 (m, n, k 를 인자로 받으므로 크기만 바꾸면 된다). 값을 0~9 정수로 넣으면 FMA 가 있어도 결과가 정확해 memcmp 가 같다. 전체: [p09_matmul_mnk.cu](https://github.com/reangma/exam-notes/blob/main/%EA%B3%A0%EC%84%B1%EB%8A%A5%EC%BB%B4%ED%93%A8%ED%8C%85/remote/exam/p09_matmul_mnk.cu)

</details>

**P10.** 1024³ 행렬곱을 **블록 모양** `(16,16) (32,8) (8,32) (32,32) (64,4) (4,64)` 와 **x → row** `(16,16) (32,32)` 로 바꿔가며 시간을 재라. 그리드는 블록 모양에 맞춰 매번 계산한다. `[8강·12강]`

<details markdown="1"><summary>정답 보기</summary>

```c
dim3 block(bx, by, 1);
if (!xToRow) grid = dim3(ceil((float)n / block.x), ceil((float)m / block.y), 1);
else         grid = dim3(ceil((float)m / block.x), ceil((float)n / block.y), 1);
```

예상: `blockDim.x ≥ 32` 인 x → col 이 가장 빠르고, `blockDim.x` 가 4·8 이면 워프가 여러 행으로 쪼개져 느려지며, x → row 가 가장 느리다. 전체: [p10_matmul_blockshape.cu](https://github.com/reangma/exam-notes/blob/main/%EA%B3%A0%EC%84%B1%EB%8A%A5%EC%BB%B4%ED%93%A8%ED%8C%85/remote/exam/p10_matmul_blockshape.cu)

</details>

**P11.** lec11_03 의 myKernel 로 (1) pageable + 스트림 1 (2) pinned + 스트림 1 (3) pinned + 스트림 4, 단계별 루프 (4) pinned + 스트림 4, 스트림별 루프 를 비교하라. `[13강]`

<details markdown="1"><summary>정답 보기</summary>

```c
// (4) 스트림별 루프: 스트림 i 의 복사 → 커널 → 복사를 한 번에 넣는다
for (int i = 0; i < NUM_STREAM; i++) {
    int offset = chunk * i;
    cudaMemcpyAsync(dIn + offset, in + offset, sizeof(int) * chunk, cudaMemcpyHostToDevice, stream[i]);
    myKernel <<<NUM_BLOCK / NUM_STREAM, NUM_THREAD, 0, stream[i]>>> (dIn + offset, dOut + offset);
    cudaMemcpyAsync(out + offset, dOut + offset, sizeof(int) * chunk, cudaMemcpyDeviceToHost, stream[i]);
}
cudaDeviceSynchronize();
```

- pageable → pinned 만 바꿔도 복사가 빨라진다 (DMA 가 바로 접근)
- 여러 스트림은 스트림 A 의 커널과 스트림 B 의 복사가 **겹쳐** 전체 시간이 준다
- myKernel 의 정답은 `(256 × 5 × in) % 10 = 0` 이라 전부 0 → 결과 버퍼를 `0xFF`(= −1) 로 채워 두고 검사해야 "안 써도 OK" 를 막는다

전체: [p11_streams.cu](https://github.com/reangma/exam-notes/blob/main/%EA%B3%A0%EC%84%B1%EB%8A%A5%EC%BB%B4%ED%93%A8%ED%8C%85/remote/exam/p11_streams.cu)

</details>

**P12.** 1차원 컨볼루션 `out[i] = Σ in[i + j − R] · mask[j]` (MASK 7, 범위 밖 0) 을 (1) mask 를 global (2) mask 를 `__constant__` (3) constant + shared 타일(halo 포함) 로 구하라. `[10강]`

<details markdown="1"><summary>정답 보기</summary>

```c
__constant__ int cMask[MASK];
__global__ void convShared(int *in, int *out)
{
    __shared__ int tile[BLOCK + 2 * R];             // [왼쪽 R][본체 BLOCK][오른쪽 R]
    int i = blockIdx.x * blockDim.x + threadIdx.x;
    int t = threadIdx.x + R;
    tile[t] = (i < N) ? in[i] : 0;
    if (threadIdx.x < R) {
        tile[threadIdx.x] = (i - R >= 0) ? in[i - R] : 0;          // 왼쪽 halo
        tile[t + BLOCK]   = (i + BLOCK < N) ? in[i + BLOCK] : 0;   // 오른쪽 halo
    }
    __syncthreads();
    if (i < N) {
        int sum = 0;
        for (int j = 0; j < MASK; j++) sum += tile[threadIdx.x + j] * cMask[j];
        out[i] = sum;
    }
}
// host: cudaMemcpyToSymbol(cMask, mask, sizeof(int) * MASK);
```

constant memory 는 **워프의 모든 스레드가 같은 주소**를 읽을 때(여기선 `cMask[j]`) 한 번 읽어 broadcast → 빠르다. 전체: [p12_conv1d_const.cu](https://github.com/reangma/exam-notes/blob/main/%EA%B3%A0%EC%84%B1%EB%8A%A5%EC%BB%B4%ED%93%A8%ED%8C%85/remote/exam/p12_conv1d_const.cu)

</details>

**P13.** 1024³ 행렬곱을 **GPU 개수만큼 행으로 나눠** 계산하라. 나머지 행은 마지막 GPU 가 맡는다. `[13강]`

<details markdown="1"><summary>정답 보기</summary>

```c
int base = m / nGPU;
for (int d = 0; d < nGPU; d++) {
    rowStart[d] = d * base;
    rows[d] = (d == nGPU - 1) ? (m - rowStart[d]) : base;
}
for (int d = 0; d < nGPU; d++) {
    cudaSetDevice(d);
    // dA[d]: rows[d] × k, dB[d]: k × n 전체, dC[d]: rows[d] × n
    cudaMemcpy(dA[d], A + rowStart[d] * k, sizeof(float) * rows[d] * k, cudaMemcpyHostToDevice);
    cudaMemcpy(dB[d], B, sizeof(float) * k * n, cudaMemcpyHostToDevice);
    dim3 grid(ceil((float)n / 16), ceil((float)rows[d] / 16), 1);
    matMul <<<grid, block>>> (dA[d], dB[d], dC[d], rows[d], n, k);
}
for (int d = 0; d < nGPU; d++) {
    cudaSetDevice(d);
    cudaMemcpy(C + rowStart[d] * n, dC[d], sizeof(float) * rows[d] * n, cudaMemcpyDeviceToHost);
}
```

커널 실행은 비동기라 첫 루프에서 모든 GPU 가 동시에 일한다. 전체: [p13_multigpu.cu](https://github.com/reangma/exam-notes/blob/main/%EA%B3%A0%EC%84%B1%EB%8A%A5%EC%BB%B4%ED%93%A8%ED%8C%85/remote/exam/p13_multigpu.cu)

</details>

**P14.** row-major double 행렬 (m 300, n 500, k 200) 로 cuBLAS 를 네 번 불러라: (a) C = A·B (b) C = 2·A·B + C (c) C = Atᵀ·B (d) C = A·Btᵀ. `[14강]`

<details markdown="1"><summary>정답 보기</summary>

```c
// (a)
alpha = 1; beta = 0;
cublasDgemm(handle, CUBLAS_OP_N, CUBLAS_OP_N, n, m, k, &alpha, dB, n, dA, k, &beta, dC, n);
// (b) dC 에 처음 C 를 먼저 복사해 둔 뒤
alpha = 2; beta = 1;
cublasDgemm(handle, CUBLAS_OP_N, CUBLAS_OP_N, n, m, k, &alpha, dB, n, dA, k, &beta, dC, n);
// (c) At 는 k×m
cublasDgemm(handle, CUBLAS_OP_N, CUBLAS_OP_T, n, m, k, &alpha, dB, n, dAt, m, &beta, dC, n);
// (d) Bt 는 n×k
cublasDgemm(handle, CUBLAS_OP_T, CUBLAS_OP_N, n, m, k, &alpha, dBt, k, dA, k, &beta, dC, n);
```

규칙: **B 쪽이 첫 번째 행렬, 크기 (n, m, k), ld = 저장된 row-major 행렬의 열 수, ldc = n.** 전치된 채로 저장돼 있으면 그 자리에 `CUBLAS_OP_T`. 컴파일에 `-lcublas` (run.sh 가 파일명에 cublas 가 있으면 자동 추가). 전체: [p14_cublas_variants.cu](https://github.com/reangma/exam-notes/blob/main/%EA%B3%A0%EC%84%B1%EB%8A%A5%EC%BB%B4%ED%93%A8%ED%8C%85/remote/exam/p14_cublas_variants.cu)

</details>

**P15.** 512 × 512 행렬곱 (값 0.00~9.99) 을 (1) 기본 `a * b` (2) `__fmul_rn` + `__fadd_rn` (3) `__fmaf_rn` 세 커널로 구해 CPU 와 비교하라. 컴파일 옵션 `--fmad=false`, `-Xcompiler "-O3 -mfma"` 로도 돌려 결과 변화를 설명하라. `[9강]`

<details markdown="1"><summary>정답 보기</summary>

```c
val += A[row * SIZE + o] * B[o * SIZE + col];                       // (1) nvcc 가 FMA 로 바꿈
val = __fadd_rn(val, __fmul_rn(A[row * SIZE + o], B[o * SIZE + col])); // (2) FMA 금지
val = __fmaf_rn(A[row * SIZE + o], B[o * SIZE + col], val);         // (3) 명시적 FMA
```

| 옵션 | (1) | (2) | (3) |
|---|---|---|---|
| 기본 | diff | **same** | diff |
| `--fmad=false` | **same** | **same** | diff (명시적 FMA 는 안 꺼짐) |
| `-Xcompiler "-O3 -mfma"` (CPU 도 FMA) | 대개 same | diff | 대개 same |

CPU 를 GPU 와 **같은 순서로 float 누적**해야 비교가 의미 있다. 전체: [p15_fma.cu](https://github.com/reangma/exam-notes/blob/main/%EA%B3%A0%EC%84%B1%EB%8A%A5%EC%BB%B4%ED%93%A8%ED%8C%85/remote/exam/p15_fma.cu)

</details>

**P16.** 3001 × 4001 int 격자에 **5점 스텐실**(자기 + 상하좌우, 밖은 0) 을 (1) global (2) `(16+2) × (16+2)` shared 타일 + halo 로 적용하라. `[10강·11강]`

<details markdown="1"><summary>정답 보기</summary>

```c
__shared__ int tile[B + 2][B + 2];
int c = blockIdx.x * B + threadIdx.x, r = blockIdx.y * B + threadIdx.y;
int lx = threadIdx.x + 1, ly = threadIdx.y + 1;
tile[ly][lx] = get(in, r, c);                                   // 범위 밖이면 0 을 돌려주는 함수
if (threadIdx.x == 0)     tile[ly][0]     = get(in, r, c - 1);
if (threadIdx.x == B - 1) tile[ly][B + 1] = get(in, r, c + 1);
if (threadIdx.y == 0)     tile[0][lx]     = get(in, r - 1, c);
if (threadIdx.y == B - 1) tile[B + 1][lx] = get(in, r + 1, c);
__syncthreads();
if ((r < H) && (c < W))
    out[r * W + c] = tile[ly][lx] + tile[ly - 1][lx] + tile[ly + 1][lx] + tile[ly][lx - 1] + tile[ly][lx + 1];
```

범위 밖 스레드도 **tile 은 채우고**(0) 쓰기만 막는다 → `__syncthreads()` 앞에서 return 금지. 전체: [p16_stencil2d.cu](https://github.com/reangma/exam-notes/blob/main/%EA%B3%A0%EC%84%B1%EB%8A%A5%EC%BB%B4%ED%93%A8%ED%8C%85/remote/exam/p16_stencil2d.cu)

</details>

**P17.** 100×80 · 80×120 행렬곱 **64 개**(배치)를 **`blockIdx.z` = 배치 번호** 로 커널 한 번에 계산하라. 커널을 64 번 부르는 방식과 시간을 비교하라. `[7강·9강]`

<details markdown="1"><summary>정답 보기</summary>

```c
__global__ void batchMatMul(float *A, float *B, float *C, int m, int n, int k)
{
    int col = blockIdx.x * blockDim.x + threadIdx.x;
    int row = blockIdx.y * blockDim.y + threadIdx.y;
    int b   = blockIdx.z;
    float *Ab = A + b * m * k, *Bb = B + b * k * n, *Cb = C + b * m * n;
    if ((row < m) && (col < n)) {
        float val = 0;
        for (int o = 0; o < k; o++) val += Ab[row * k + o] * Bb[o * n + col];
        Cb[row * n + col] = val;
    }
}
// grid (ceil(n / 16), ceil(m / 16), BATCH) = (8, 7, 64)
```

z 축은 데이터 축이 아니어도 된다 — **독립적인 작업 번호**로 쓸 수 있다. 작은 커널을 여러 번 부르면 실행 오버헤드가 쌓여 느리다. 전체: [p17_batch_matmul.cu](https://github.com/reangma/exam-notes/blob/main/%EA%B3%A0%EC%84%B1%EB%8A%A5%EC%BB%B4%ED%93%A8%ED%8C%85/remote/exam/p17_batch_matmul.cu)

</details>

**P18.** `[Z][Y][X] = 64 × 256 × 256` 배열에서 `c = a * 2 + b` 를 (1) thread x → X (2) **thread x → Z, thread z → X** 로 축을 바꿔 실행하고 시간을 비교하라. 블록은 `(32, 4, 4)` 로 같게. `[7강·12강]`

<details markdown="1"><summary>정답 보기</summary>

```c
// (2)
int z = blockIdx.x * blockDim.x + threadIdx.x;
int y = blockIdx.y * blockDim.y + threadIdx.y;
int x = blockIdx.z * blockDim.z + threadIdx.z;
if ((x < NX) && (y < NY) && (z < NZ)) {
    int idx = (z * NY + y) * NX + x;           // 인덱스 식은 그대로
    c[idx] = a[idx] * 2 + b[idx];
}
// grid (ceil(NZ / 32), ceil(NY / 4), ceil(NX / 4)) = (2, 64, 64)
```

(2) 는 워프의 32 스레드가 Z 방향으로 `Y × X = 65536` 칸씩 떨어진 주소를 읽어 **훨씬 느리다**. 3D 에서도 규칙은 같다: **`threadIdx.x` 는 가장 안쪽(연속) 축에.** 전체: [p18_3d_axis_swap.cu](https://github.com/reangma/exam-notes/blob/main/%EA%B3%A0%EC%84%B1%EB%8A%A5%EC%BB%B4%ED%93%A8%ED%8C%85/remote/exam/p18_3d_axis_swap.cu)

</details>
