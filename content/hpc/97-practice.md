# 예상 문제 모음

중간(1~7강)과 기말(8~14강)을 합쳐 **시험에 나올 만한 것**을 세 유형으로 만들었습니다. 시험이 **프로그래밍 문제**이므로 Part 3 이 본게임이고, Part 1·2 는 그걸 풀기 위한 계산·암기 연습입니다. **"정답 보기"를 누르기 전에 먼저 직접 풀어 보세요.**

| 유형 | 문항 | 연습 목적 |
|---|---|---|
| [Part 1 · 계산·출력 예측](#part-1-계산출력-예측-22문항) | C1~C22 | 인덱스·그리드·워프 수를 손으로 계산하기 |
| [Part 2 · 코드 빈칸·버그 찾기](#part-2-코드-빈칸버그-찾기-16문항) | B1~B16 | API 인자 순서, 자주 틀리는 줄 고치기 |
| [Part 3 · 실습 코딩](#part-3-실습-코딩-38문항) | P1~P38 | P1~P18: 빈칸 뚫린 **문제 코드**를 채워 서버에서 `OK` 받기 · P19~P38: 풀린 변형 코드 |

{: .참고 }
> - 문제 옆 `[n강]` 은 해당 내용이 있는 강입니다. 틀리면 그 강으로 돌아가세요.
> - Part 3 은 문제마다 **문제 코드**(핵심만 `// TODO` 로 비운 완성 프로그램)가 있습니다. 서버에서 `~/hpc/run.sh exam/q/p05_행렬전치_naive_shared_패딩.cu` 처럼 돌리면 채우기 전엔 `WRONG`, 다 맞게 채우면 `OK` 가 나옵니다.
> - Part 3 의 정답 코드는 전부 서버에서 바로 돌릴 수 있는 파일로 [GitHub `remote/exam`](https://github.com/reangma/exam-notes/tree/main/%EA%B3%A0%EC%84%B1%EB%8A%A5%EC%BB%B4%ED%93%A8%ED%8C%85/remote/exam) 에 있습니다. `~/hpc/run.sh exam/p05_행렬전치_naive_shared_패딩.cu` 처럼 실행하면 CPU 결과와 비교해 `OK` / `WRONG` 을 찍습니다.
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
- 워프는 **x 가 가장 빨리 변하는 순서**(x → y → z)로 32 개씩 묶인다. 직접 확인: [p04_워프번호_lane_워프수.cu](https://github.com/reangma/exam-notes/blob/main/%EA%B3%A0%EC%84%B1%EB%8A%A5%EC%BB%B4%ED%93%A8%ED%8C%85/remote/exam/p04_%EC%9B%8C%ED%94%84%EB%B2%88%ED%98%B8_lane_%EC%9B%8C%ED%94%84%EC%88%98.cu)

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
- 그래서 `blockDim.x` 를 32 이상으로 두는 게 유리 → [p10_행렬곱_블록모양비교.cu](https://github.com/reangma/exam-notes/blob/main/%EA%B3%A0%EC%84%B1%EB%8A%A5%EC%BB%B4%ED%93%A8%ED%8C%85/remote/exam/p10_%ED%96%89%EB%A0%AC%EA%B3%B1_%EB%B8%94%EB%A1%9D%EB%AA%A8%EC%96%91%EB%B9%84%EA%B5%90.cu) 로 직접 측정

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
- 값을 0~9 정수로 넣으면 결과가 float 에서 정확히 표현돼 FMA 여부와 상관없이 같다. 직접 확인: [p15_FMA_비교.cu](https://github.com/reangma/exam-notes/blob/main/%EA%B3%A0%EC%84%B1%EB%8A%A5%EC%BB%B4%ED%93%A8%ED%8C%85/remote/exam/p15_FMA_%EB%B9%84%EA%B5%90.cu)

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

leading dimension = **row-major 행렬의 열 수**(한 행의 길이). 확인: [p14_cublas_beta_전치옵션.cu](https://github.com/reangma/exam-notes/blob/main/%EA%B3%A0%EC%84%B1%EB%8A%A5%EC%BB%B4%ED%93%A8%ED%8C%85/remote/exam/p14_cublas_beta_%EC%A0%84%EC%B9%98%EC%98%B5%EC%85%98.cu)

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

전체: [p13_멀티GPU_행렬곱.cu](https://github.com/reangma/exam-notes/blob/main/%EA%B3%A0%EC%84%B1%EB%8A%A5%EC%BB%B4%ED%93%A8%ED%8C%85/remote/exam/p13_%EB%A9%80%ED%8B%B0GPU_%ED%96%89%EB%A0%AC%EA%B3%B1.cu). 서버에서는 `--gres=gpu:2` 로 요청해야 2 개가 보인다.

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

## Part 3 · 실습 코딩 (38문항)

### 문제 푸는 순서 (모든 문제 공통)

1. **스레드 하나가 무엇을 맡나?** 원소 하나 / 행 하나 / 열 하나 / 블록 하나가 행 하나
2. **축 매핑** — `threadIdx.x` 를 **메모리에서 연속인 축**(row-major 의 col, 3D 의 X)에 붙이는 게 기본
3. **그리드** — 각 축 = `ceil(그 축이 덮는 크기 / blockDim.그 축)`. 축을 바꾸면 그리드도 바꾼다
4. **경계 검사** — 쓰기 전에 `if (row < ROWS && col < COLS)`. shared 를 쓰면 **채우기는 모두, 쓰기만 검사**
5. **인덱스** — row-major `row * 열수 + col`, 3D `(z * Y + y) * X + x`
6. **검증·시간** — CPU 결과와 `memcmp` (float 소수면 최대 오차), 시간은 이벤트

{: .시험 }
> 문제에서 "x, y, z 를 바꿔서" 라고 하면 **2 번과 3 번만 바뀝니다.** 인덱스 계산식(5 번)은 그대로입니다. 예: x → row 로 바꾸면 커널에서 `row` 와 `col` 의 줄만 맞바꾸고, 그리드의 `m` 과 `n` 을 맞바꿉니다.

풀이 방법: **문제 코드 (빈칸) 보기** 를 펼쳐 `exam/q/` 의 같은 파일을 서버에서 고친다 → `~/hpc/run.sh exam/q/pXX_….cu` 로 `OK` 가 나올 때까지 → 그다음 **정답 보기** 와 비교. 전체 정답 코드는 `exam/` 의 같은 이름 파일.

**P1.** NX × NY × NZ = 256 × 256 × 64 float 배열 두 개를 더하라. **3D 그리드 + 3D 블록 `(8, 8, 8)`**, x 가 가장 안쪽 축. CPU 와 비교하고 커널 시간을 이벤트로 출력하라. `[7강·13강]`

<details markdown="1"><summary>문제 코드 (빈칸) 보기</summary>

`// TODO` 자리만 채우면 된다. 서버: `~/hpc/run.sh exam/q/p01_3D그리드_3D블록_배열덧셈.cu` → 다 맞으면 `OK` · [GitHub](https://github.com/reangma/exam-notes/blob/main/%EA%B3%A0%EC%84%B1%EB%8A%A5%EC%BB%B4%ED%93%A8%ED%8C%85/remote/exam/q/p01_3D%EA%B7%B8%EB%A6%AC%EB%93%9C_3D%EB%B8%94%EB%A1%9D_%EB%B0%B0%EC%97%B4%EB%8D%A7%EC%85%88.cu)

```c
// [문제 코드] // TODO 자리를 채워라. 데이터 준비·CPU 정답·OK/WRONG 검사는 이미 있다. 정답: exam/p01_3D그리드_3D블록_배열덧셈.cu
// P01 [3D 인덱싱] 3차원 배열 덧셈: 3D 그리드 + 3D 블록
// 문제: NX×NY×NZ = 256×256×64 float 배열 a, b 를 더해 c 에 저장하라.
//       블록은 (8, 8, 8), 그리드는 각 축을 올림으로 계산. x 가 가장 안쪽(연속) 축.
//       CPU 결과와 비교하고 커널 시간(이벤트)을 출력하라.
// 실행: ~/hpc/run.sh exam/q/p01_3D그리드_3D블록_배열덧셈.cu
#include "cuda_runtime.h"
#include "device_launch_parameters.h"
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
#include <math.h>

#define NX 256
#define NY 256
#define NZ 64
#define SIZE (NX * NY * NZ)

__global__ void add3D(float *a, float *b, float *c)
{
    // TODO: 3D 전역 좌표 (x, y, z) → 범위 검사 → [z][y][x] 1차원 index 로 c = a + b
}

int main(void)
{
    size_t memsize = sizeof(float) * SIZE;
    float *a, *b, *c, *hc;
    float *da, *db, *dc;
    float ms;
    cudaEvent_t start, stop;

    a  = (float *)malloc(memsize);
    b  = (float *)malloc(memsize);
    c  = (float *)malloc(memsize);
    hc = (float *)malloc(memsize);
    for (int i = 0; i < SIZE; i++) {
        a[i] = rand() % 10;
        b[i] = rand() % 10;
    }

    // CPU: z → y → x 순서 3중 루프
    for (int z = 0; z < NZ; z++)
        for (int y = 0; y < NY; y++)
            for (int x = 0; x < NX; x++) {
                int idx = z * (NY * NX) + y * NX + x;
                hc[idx] = a[idx] + b[idx];
            }

    cudaMalloc(&da, memsize);
    cudaMalloc(&db, memsize);
    cudaMalloc(&dc, memsize);
    cudaMemcpy(da, a, memsize, cudaMemcpyHostToDevice);
    cudaMemcpy(db, b, memsize, cudaMemcpyHostToDevice);

    // TODO: 블록 (8, 8, 8), 그리드는 각 축을 올림으로
    dim3 dimBlock(1, 1, 1);
    dim3 dimGrid(1, 1, 1);
    printf("grid (%d, %d, %d)  block (%d, %d, %d)  total threads %d\n",
           dimGrid.x, dimGrid.y, dimGrid.z, dimBlock.x, dimBlock.y, dimBlock.z,
           dimGrid.x * dimGrid.y * dimGrid.z * dimBlock.x * dimBlock.y * dimBlock.z);

    cudaEventCreate(&start);
    cudaEventCreate(&stop);
    cudaEventRecord(start);
    add3D <<<dimGrid, dimBlock>>> (da, db, dc);
    cudaEventRecord(stop);
    cudaEventSynchronize(stop);
    cudaEventElapsedTime(&ms, start, stop);
    printf("kernel: %f ms\n", ms);

    cudaMemcpy(c, dc, memsize, cudaMemcpyDeviceToHost);
    printf("%s\n", memcmp(c, hc, memsize) == 0 ? "OK: same as CPU" : "WRONG");

    cudaEventDestroy(start);
    cudaEventDestroy(stop);
    cudaFree(da); cudaFree(db); cudaFree(dc);
    free(a); free(b); free(c); free(hc);
    return 0;
}
```

</details>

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

그리드 `(32, 32, 8)`. 전체: [p01_3D그리드_3D블록_배열덧셈.cu](https://github.com/reangma/exam-notes/blob/main/%EA%B3%A0%EC%84%B1%EB%8A%A5%EC%BB%B4%ED%93%A8%ED%8C%85/remote/exam/p01_3D%EA%B7%B8%EB%A6%AC%EB%93%9C_3D%EB%B8%94%EB%A1%9D_%EB%B0%B0%EC%97%B4%EB%8D%A7%EC%85%88.cu)

</details>

**P2.** 4096 × 4096 행렬 덧셈을 **다섯 가지 레이아웃**으로 실행하고 시간을 비교하라: (1) 1D+1D 원소 하나 (2) 1D+1D 스레드가 열 하나를 for (3) 2D 그리드+1D 블록 (4) 2D+2D x → col (5) 2D+2D x → row. `[7강·12강]`

<details markdown="1"><summary>문제 코드 (빈칸) 보기</summary>

`// TODO` 자리만 채우면 된다. 서버: `~/hpc/run.sh exam/q/p02_행렬덧셈_레이아웃5가지.cu` → 다 맞으면 `OK` · [GitHub](https://github.com/reangma/exam-notes/blob/main/%EA%B3%A0%EC%84%B1%EB%8A%A5%EC%BB%B4%ED%93%A8%ED%8C%85/remote/exam/q/p02_%ED%96%89%EB%A0%AC%EB%8D%A7%EC%85%88_%EB%A0%88%EC%9D%B4%EC%95%84%EC%9B%835%EA%B0%80%EC%A7%80.cu)

```c
// [문제 코드] // TODO 자리를 채워라. 데이터 준비·CPU 정답·OK/WRONG 검사는 이미 있다. 정답: exam/p02_행렬덧셈_레이아웃5가지.cu
// P02 [레이아웃 비교] 행렬 덧셈을 5가지 스레드 레이아웃으로 실행하고 시간 비교
// 문제: ROW×COL = 4096×4096 float 행렬 덧셈을 아래 5가지로 각각 실행하고
//       커널 시간(이벤트)과 정답 여부를 한 줄씩 출력하라.
//   (1) 1D 그리드 + 1D 블록, 스레드 하나가 원소 하나 (index = 전역 번호)
//   (2) 1D 그리드 + 1D 블록, 스레드 하나가 열 하나를 for 로 (lec05_03)
//   (3) 2D 그리드 + 1D 블록 (lec05_04)
//   (4) 2D 그리드 + 2D 블록, x → col (lec05_05)
//   (5) 2D 그리드 + 2D 블록, x → row (coalescing 깨짐)
// 실행: ~/hpc/run.sh exam/q/p02_행렬덧셈_레이아웃5가지.cu
#include "cuda_runtime.h"
#include "device_launch_parameters.h"
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
#include <math.h>

#define ROW_SIZE 4096
#define COL_SIZE 4096
#define MAT_SIZE (ROW_SIZE * COL_SIZE)

cudaEvent_t evStart, evStop;
void tic(void) { cudaEventRecord(evStart); }
float toc(void)
{
    float ms;
    cudaEventRecord(evStop);
    cudaEventSynchronize(evStop);
    cudaEventElapsedTime(&ms, evStart, evStop);
    return ms;
}

// (1) 원소 하나 = 스레드 하나, 1D
__global__ void add1D(float *a, float *b, float *c)
{
    // TODO: index = 전역 번호, 범위 검사
}

// (2) 스레드 하나가 열(col) 하나 전체
__global__ void addColLoop(float *a, float *b, float *c)
{
    // TODO: col = 전역 번호, row 를 for 로 돌며 c[row][col]
}

// (3) 2D 그리드 + 1D 블록 : row = blockIdx.y
__global__ void add2DGrid1DBlock(float *a, float *b, float *c)
{
    // TODO: col 은 x 축, row 는 blockIdx.y
}

// (4) 2D + 2D, x → col
__global__ void add2D_xcol(float *a, float *b, float *c)
{
    // TODO: x → col, y → row
}

// (5) 2D + 2D, x → row
__global__ void add2D_xrow(float *a, float *b, float *c)
{
    // TODO: x → row, y → col
}

float *c, *hc, *dc;
size_t memsize = sizeof(float) * MAT_SIZE;

void report(const char *label, float ms)
{
    cudaMemcpy(c, dc, memsize, cudaMemcpyDeviceToHost);
    printf("%-36s %9.3f ms  %s\n", label, ms, memcmp(c, hc, memsize) == 0 ? "OK" : "WRONG");
    cudaMemset(dc, 0, memsize);              // 다음 방식 검사를 위해 지움
}

int main(void)
{
    float *a, *b, *da, *db;

    a  = (float *)malloc(memsize);
    b  = (float *)malloc(memsize);
    c  = (float *)malloc(memsize);
    hc = (float *)malloc(memsize);
    for (int i = 0; i < MAT_SIZE; i++) {
        a[i] = rand() % 10;
        b[i] = rand() % 10;
    }
    for (int i = 0; i < MAT_SIZE; i++)
        hc[i] = a[i] + b[i];

    cudaMalloc(&da, memsize);
    cudaMalloc(&db, memsize);
    cudaMalloc(&dc, memsize);
    cudaMemcpy(da, a, memsize, cudaMemcpyHostToDevice);
    cudaMemcpy(db, b, memsize, cudaMemcpyHostToDevice);
    cudaMemset(dc, 0, memsize);
    cudaEventCreate(&evStart);
    cudaEventCreate(&evStop);

    add1D <<<1, 32>>> (da, db, dc);           // 워밍업 (첫 커널의 초기화 시간 제외)
    cudaDeviceSynchronize();
    cudaMemset(dc, 0, memsize);

    {   // (1)
        dim3 block(256, 1, 1);
        dim3 grid(1, 1, 1);   // TODO
        tic(); add1D <<<grid, block>>> (da, db, dc);
        report("(1) 1D grid + 1D block, 1 elem", toc());
    }
    {   // (2)
        dim3 block(32, 1, 1);
        dim3 grid(1, 1, 1);   // TODO
        tic(); addColLoop <<<grid, block>>> (da, db, dc);
        report("(2) 1D grid + 1D block, col loop", toc());
    }
    {   // (3)
        dim3 block(32, 1, 1);
        dim3 grid(1, 1, 1);   // TODO
        tic(); add2DGrid1DBlock <<<grid, block>>> (da, db, dc);
        report("(3) 2D grid + 1D block", toc());
    }
    {   // (4)
        dim3 block(32, 32, 1);
        dim3 grid(1, 1, 1);   // TODO
        tic(); add2D_xcol <<<grid, block>>> (da, db, dc);
        report("(4) 2D grid + 2D block, x -> col", toc());
    }
    {   // (5)
        dim3 block(32, 32, 1);
        dim3 grid(1, 1, 1);   // TODO: 그리드 x 축이 무엇을 덮는가?
        tic(); add2D_xrow <<<grid, block>>> (da, db, dc);
        report("(5) 2D grid + 2D block, x -> row", toc());
    }

    cudaEventDestroy(evStart);
    cudaEventDestroy(evStop);
    cudaFree(da); cudaFree(db); cudaFree(dc);
    free(a); free(b); free(c); free(hc);
    return 0;
}
```

</details>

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

예상: (1)·(3)·(4) 가 빠르고, (2) 는 스레드가 4096 개뿐이라 GPU 를 다 못 써서 느리고, (5) 는 coalescing 이 깨져 느리다. 커널마다 `cudaMemset(dc, 0, ...)` 로 지워야 이전 결과로 OK 가 나오는 걸 막는다. 전체: [p02_행렬덧셈_레이아웃5가지.cu](https://github.com/reangma/exam-notes/blob/main/%EA%B3%A0%EC%84%B1%EB%8A%A5%EC%BB%B4%ED%93%A8%ED%8C%85/remote/exam/p02_%ED%96%89%EB%A0%AC%EB%8D%A7%EC%85%88_%EB%A0%88%EC%9D%B4%EC%95%84%EC%9B%835%EA%B0%80%EC%A7%80.cu)

</details>

**P3.** 1차원 int 배열 N = 2²⁴ 개의 합을 **3D 그리드 `(64, 32, gz)` + 3D 블록 `(8, 8, 4)`** 로 처리하라. 블록 안 번호 → 블록 번호 → 전역 번호 순으로 구할 것. `[7강]`

<details markdown="1"><summary>문제 코드 (빈칸) 보기</summary>

`// TODO` 자리만 채우면 된다. 서버: `~/hpc/run.sh exam/q/p03_3D그리드_전역스레드번호.cu` → 다 맞으면 `OK` · [GitHub](https://github.com/reangma/exam-notes/blob/main/%EA%B3%A0%EC%84%B1%EB%8A%A5%EC%BB%B4%ED%93%A8%ED%8C%85/remote/exam/q/p03_3D%EA%B7%B8%EB%A6%AC%EB%93%9C_%EC%A0%84%EC%97%AD%EC%8A%A4%EB%A0%88%EB%93%9C%EB%B2%88%ED%98%B8.cu)

```c
// [문제 코드] // TODO 자리를 채워라. 데이터 준비·CPU 정답·OK/WRONG 검사는 이미 있다. 정답: exam/p03_3D그리드_전역스레드번호.cu
// P03 [3D 전역 번호] 1차원 배열을 3D 그리드 + 3D 블록으로 처리 (lec05_01.cuh 의 GRID_3D_TID)
// 문제: N = 2^24 개의 int 벡터합을 블록 (8, 8, 4), 그리드 (64, 32, gz) 로 처리하라.
//       gz 는 전체 스레드 수가 N 이상이 되도록 계산한다.
//       커널에서 3D 블록 안의 번호 → 3D 그리드 안의 블록 번호 → 전역 번호 순으로 구하라.
// 실행: ~/hpc/run.sh exam/q/p03_3D그리드_전역스레드번호.cu
#include "cuda_runtime.h"
#include "device_launch_parameters.h"
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
#include <math.h>

#define NUM_DATA (1 << 24)

__global__ void vecAdd(int *a, int *b, int *c)
{
    // TODO: 블록 안 번호 → 그리드 안 블록 번호 → 전역 번호 gid, 범위 검사
}

int main(void)
{
    size_t memsize = sizeof(int) * NUM_DATA;
    int *a, *b, *c, *hc, *da, *db, *dc;

    a  = (int *)malloc(memsize);
    b  = (int *)malloc(memsize);
    c  = (int *)malloc(memsize);
    hc = (int *)malloc(memsize);
    for (int i = 0; i < NUM_DATA; i++) {
        a[i] = rand() % 10;
        b[i] = rand() % 10;
        hc[i] = a[i] + b[i];
    }

    cudaMalloc(&da, memsize);
    cudaMalloc(&db, memsize);
    cudaMalloc(&dc, memsize);
    cudaMemcpy(da, a, memsize, cudaMemcpyHostToDevice);
    cudaMemcpy(db, b, memsize, cudaMemcpyHostToDevice);
    cudaMemset(dc, 0, memsize);

    dim3 dimBlock(8, 8, 4);                                       // 256 threads
    int threadsPerBlock = dimBlock.x * dimBlock.y * dimBlock.z;
    int gx = 64, gy = 32;
    int gz = 1;   // TODO: 전체 스레드 수가 NUM_DATA 이상이 되도록
    dim3 dimGrid(gx, gy, gz);
    printf("grid (%d, %d, %d)  block (%d, %d, %d)  total threads %ld (N = %d)\n",
           dimGrid.x, dimGrid.y, dimGrid.z, dimBlock.x, dimBlock.y, dimBlock.z,
           (long)gx * gy * gz * threadsPerBlock, NUM_DATA);

    vecAdd <<<dimGrid, dimBlock>>> (da, db, dc);
    cudaDeviceSynchronize();

    cudaMemcpy(c, dc, memsize, cudaMemcpyDeviceToHost);
    printf("%s\n", memcmp(c, hc, memsize) == 0 ? "OK: same as CPU" : "WRONG");

    cudaFree(da); cudaFree(db); cudaFree(dc);
    free(a); free(b); free(c); free(hc);
    return 0;
}
```

</details>

<details markdown="1"><summary>정답 보기</summary>

```c
int tidInBlock = threadIdx.z * (blockDim.y * blockDim.x) + threadIdx.y * blockDim.x + threadIdx.x;
int blockId    = blockIdx.z * (gridDim.y * gridDim.x) + blockIdx.y * gridDim.x + blockIdx.x;
int gid        = blockId * (blockDim.x * blockDim.y * blockDim.z) + tidInBlock;
if (gid < NUM_DATA) c[gid] = a[gid] + b[gid];
// main
int gz = ceil((float)NUM_DATA / (float)(256 * 64 * 32));   // = 32
```

전체: [p03_3D그리드_전역스레드번호.cu](https://github.com/reangma/exam-notes/blob/main/%EA%B3%A0%EC%84%B1%EB%8A%A5%EC%BB%B4%ED%93%A8%ED%8C%85/remote/exam/p03_3D%EA%B7%B8%EB%A6%AC%EB%93%9C_%EC%A0%84%EC%97%AD%EC%8A%A4%EB%A0%88%EB%93%9C%EB%B2%88%ED%98%B8.cu)

</details>

**P4.** 그리드 `(2, 1, 1)`, 블록 `(8, 4, 2)` 에서 **각 워프의 첫 스레드만** 블록 번호·워프 번호·threadIdx 를 출력하고, 전체 워프 수를 atomicAdd 로 세라. `[8강·13강]`

<details markdown="1"><summary>문제 코드 (빈칸) 보기</summary>

`// TODO` 자리만 채우면 된다. 서버: `~/hpc/run.sh exam/q/p04_워프번호_lane_워프수.cu` → 다 맞으면 `OK` · [GitHub](https://github.com/reangma/exam-notes/blob/main/%EA%B3%A0%EC%84%B1%EB%8A%A5%EC%BB%B4%ED%93%A8%ED%8C%85/remote/exam/q/p04_%EC%9B%8C%ED%94%84%EB%B2%88%ED%98%B8_lane_%EC%9B%8C%ED%94%84%EC%88%98.cu)

```c
// [문제 코드] // TODO 자리를 채워라. 데이터 준비·CPU 정답·OK/WRONG 검사는 이미 있다. 정답: exam/p04_워프번호_lane_워프수.cu
// P04 [워프 번호] 3D 블록에서 워프 나누기
// 문제: 그리드 (2, 1, 1), 블록 (8, 4, 2) 으로 커널을 실행한다.
//       각 스레드의 블록 안 번호 tid, 워프 번호 warpID = tid / 32, lane = tid % 32 를 구하고
//       각 워프의 첫 스레드(lane 0)만 "blockIdx.x, warpID, threadIdx(x, y, z)" 를 출력하라.
//       또 전체 워프 수를 atomicAdd 로 세어 host 에서 출력하라.
// 예상: 블록당 64 스레드 → 워프 2개. 워프 1 의 첫 스레드는 tid 32 = (x 0, y 0, z 1)
// 실행: ~/hpc/run.sh exam/q/p04_워프번호_lane_워프수.cu
#include "cuda_runtime.h"
#include "device_launch_parameters.h"
#include <stdio.h>

__global__ void warpInfo(int *numWarps)
{
    // TODO: tid (블록 안 1D 번호), warpID, lane → lane 0 만 printf + atomicAdd(numWarps, 1)
}

int main(void)
{
    int numWarps = 0, *dNumWarps;
    cudaMalloc(&dNumWarps, sizeof(int));
    cudaMemset(dNumWarps, 0, sizeof(int));

    dim3 dimGrid(2, 1, 1);
    dim3 dimBlock(8, 4, 2);
    warpInfo <<<dimGrid, dimBlock>>> (dNumWarps);
    cudaDeviceSynchronize();

    cudaMemcpy(&numWarps, dNumWarps, sizeof(int), cudaMemcpyDeviceToHost);
    printf("total warps: %d (expected %d)\n", numWarps,
           dimGrid.x * dimGrid.y * dimGrid.z * ((dimBlock.x * dimBlock.y * dimBlock.z + 31) / 32));

    cudaFree(dNumWarps);
    return 0;
}
```

</details>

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

출력 4 줄 (블록 2 × 워프 2), 워프 1 의 첫 스레드는 `(0, 0, 1)`, 총 워프 4. 줄 순서는 실행마다 다를 수 있다. 전체: [p04_워프번호_lane_워프수.cu](https://github.com/reangma/exam-notes/blob/main/%EA%B3%A0%EC%84%B1%EB%8A%A5%EC%BB%B4%ED%93%A8%ED%8C%85/remote/exam/p04_%EC%9B%8C%ED%94%84%EB%B2%88%ED%98%B8_lane_%EC%9B%8C%ED%94%84%EC%88%98.cu)

</details>

**P5.** 3000 × 5000 행렬을 **전치**하라. (1) naive x → col (2) naive x → row (3) shared 32×32 타일 (4) 타일 32×33 (패딩). `[10강·12강]`

<details markdown="1"><summary>문제 코드 (빈칸) 보기</summary>

`// TODO` 자리만 채우면 된다. 서버: `~/hpc/run.sh exam/q/p05_행렬전치_naive_shared_패딩.cu` → 다 맞으면 `OK` · [GitHub](https://github.com/reangma/exam-notes/blob/main/%EA%B3%A0%EC%84%B1%EB%8A%A5%EC%BB%B4%ED%93%A8%ED%8C%85/remote/exam/q/p05_%ED%96%89%EB%A0%AC%EC%A0%84%EC%B9%98_naive_shared_%ED%8C%A8%EB%94%A9.cu)

```c
// [문제 코드] // TODO 자리를 채워라. 데이터 준비·CPU 정답·OK/WRONG 검사는 이미 있다. 정답: exam/p05_행렬전치_naive_shared_패딩.cu
// P05 [2D + shared + coalescing] 행렬 전치 (정사각형이 아니고 블록 크기의 배수도 아님)
// 문제: ROWS×COLS = 3000×5000 float 행렬 in 을 전치해 out (COLS×ROWS) 에 저장하라.
//   (1) naive, x → in 의 col  : 읽기는 coalesced, 쓰기는 stride ROWS
//   (2) naive, x → in 의 row  : 쓰기는 coalesced, 읽기는 stride COLS
//   (3) shared tile 32×32     : 읽기/쓰기 모두 coalesced (블록 안에서 shared 로 뒤집기)
//   (4) shared tile 32×33     : (3) + 패딩으로 shared memory bank conflict 제거
//   네 방식의 커널 시간(이벤트)과 정답 여부를 출력하라.
// 실행: ~/hpc/run.sh exam/q/p05_행렬전치_naive_shared_패딩.cu
#include "cuda_runtime.h"
#include "device_launch_parameters.h"
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
#include <math.h>

#define ROWS 3000
#define COLS 5000
#define TILE 32

// (1) x → col : in[row][col] 을 out[col][row] 로
__global__ void transposeNaiveRead(float *in, float *out)
{
    // TODO: x → in 의 col, y → in 의 row
}

// (2) x → row : 이웃 스레드가 out 의 이웃 칸에 쓴다
__global__ void transposeNaiveWrite(float *in, float *out)
{
    // TODO: x → in 의 row, y → in 의 col
}

// (3) shared memory 타일 (패딩 없음)
__global__ void transposeShared(float *in, float *out)
{
    // TODO: __shared__ tile[TILE][TILE] 에 가로로 읽기 → __syncthreads → 블록 위치를 뒤집어 가로로 쓰기
}

// (4) 패딩: 한 열을 읽을 때 32개 스레드가 서로 다른 bank 에 접근
__global__ void transposeSharedPad(float *in, float *out)
{
    // TODO: (3) 과 같고 tile 크기만 [TILE][TILE + 1]
}

cudaEvent_t evStart, evStop;
void tic(void) { cudaEventRecord(evStart); }
float toc(void)
{
    float ms;
    cudaEventRecord(evStop);
    cudaEventSynchronize(evStop);
    cudaEventElapsedTime(&ms, evStart, evStop);
    return ms;
}

float *out, *hOut, *dOut;
size_t memsize = sizeof(float) * ROWS * COLS;

void report(const char *label, float ms)
{
    cudaMemcpy(out, dOut, memsize, cudaMemcpyDeviceToHost);
    printf("%-28s %9.3f ms  %s\n", label, ms, memcmp(out, hOut, memsize) == 0 ? "OK" : "WRONG");
    cudaMemset(dOut, 0, memsize);
}

int main(void)
{
    float *in, *dIn;

    in   = (float *)malloc(memsize);
    out  = (float *)malloc(memsize);
    hOut = (float *)malloc(memsize);
    for (int i = 0; i < ROWS * COLS; i++)
        in[i] = rand() % 100;

    for (int r = 0; r < ROWS; r++)                      // CPU 전치
        for (int c = 0; c < COLS; c++)
            hOut[c * ROWS + r] = in[r * COLS + c];

    cudaMalloc(&dIn, memsize);
    cudaMalloc(&dOut, memsize);
    cudaMemcpy(dIn, in, memsize, cudaMemcpyHostToDevice);
    cudaMemset(dOut, 0, memsize);
    cudaEventCreate(&evStart);
    cudaEventCreate(&evStop);

    dim3 block(TILE, TILE, 1);                                           // 1024 threads
    dim3 gridX2Col(1, 1, 1);   // TODO: 그리드 x 축이 COLS 를 덮게
    dim3 gridX2Row(1, 1, 1);   // TODO: 그리드 x 축이 ROWS 를 덮게

    transposeNaiveRead <<<gridX2Col, block>>> (dIn, dOut);   // 워밍업
    cudaDeviceSynchronize();
    cudaMemset(dOut, 0, memsize);

    tic(); transposeNaiveRead  <<<gridX2Col, block>>> (dIn, dOut); report("(1) naive, x -> col", toc());
    tic(); transposeNaiveWrite <<<gridX2Row, block>>> (dIn, dOut); report("(2) naive, x -> row", toc());
    tic(); transposeShared     <<<gridX2Col, block>>> (dIn, dOut); report("(3) shared 32x32", toc());
    tic(); transposeSharedPad  <<<gridX2Col, block>>> (dIn, dOut); report("(4) shared 32x33 (pad)", toc());

    cudaEventDestroy(evStart);
    cudaEventDestroy(evStop);
    cudaFree(dIn); cudaFree(dOut);
    free(in); free(out); free(hOut);
    return 0;
}
```

</details>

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

전체: [p05_행렬전치_naive_shared_패딩.cu](https://github.com/reangma/exam-notes/blob/main/%EA%B3%A0%EC%84%B1%EB%8A%A5%EC%BB%B4%ED%93%A8%ED%8C%85/remote/exam/p05_%ED%96%89%EB%A0%AC%EC%A0%84%EC%B9%98_naive_shared_%ED%8C%A8%EB%94%A9.cu)

</details>

**P6.** y = A·x (A: 8192 × 4096) 를 (1) 스레드 하나가 행 하나 (2) **블록 하나가 행 하나 + shared 트리 리덕션** 으로 구하라. `[10강·12강]`

<details markdown="1"><summary>문제 코드 (빈칸) 보기</summary>

`// TODO` 자리만 채우면 된다. 서버: `~/hpc/run.sh exam/q/p06_행렬벡터곱_shared리덕션.cu` → 다 맞으면 `OK` · [GitHub](https://github.com/reangma/exam-notes/blob/main/%EA%B3%A0%EC%84%B1%EB%8A%A5%EC%BB%B4%ED%93%A8%ED%8C%85/remote/exam/q/p06_%ED%96%89%EB%A0%AC%EB%B2%A1%ED%84%B0%EA%B3%B1_shared%EB%A6%AC%EB%8D%95%EC%85%98.cu)

```c
// [문제 코드] // TODO 자리를 채워라. 데이터 준비·CPU 정답·OK/WRONG 검사는 이미 있다. 정답: exam/p06_행렬벡터곱_shared리덕션.cu
// P06 [행렬-벡터 곱 + shared 리덕션] y = A·x  (A: M×N, x: N, y: M)
// 문제: (1) 스레드 하나가 행 하나를 맡는 커널 (1D 그리드)
//       (2) 블록 하나가 행 하나를 맡고, 블록 안 256 스레드가 나눠 더한 뒤 shared memory 로 합치는 커널
//       두 방식의 시간과 정답 여부를 출력하라. 값은 0~9 정수라 float 이어도 오차가 없다.
// 포인트: (1) 은 같은 워프의 스레드가 A 를 N 칸 간격으로 읽어 coalescing 이 깨진다.
//         (2) 는 이웃 스레드가 같은 행의 이웃 칸을 읽는다 (coalesced).
// 실행: ~/hpc/run.sh exam/q/p06_행렬벡터곱_shared리덕션.cu
#include "cuda_runtime.h"
#include "device_launch_parameters.h"
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
#include <math.h>

#define M 8192
#define N 4096
#define BLOCK 256          // (2) 에서 2의 거듭제곱이어야 리덕션이 맞다

__global__ void matVecRow(float *A, float *x, float *y)
{
    // TODO: 스레드 하나 = 행 하나, for 로 N 개 곱해서 더하기
}

__global__ void matVecBlock(float *A, float *x, float *y)
{
    // TODO: 블록 하나 = 행 하나: j = tid 부터 blockDim.x 씩 건너뛰며 부분합 → __shared__ part[BLOCK] → 트리 리덕션 → tid 0 이 y[row]
}

int main(void)
{
    float *A, *x, *y, *hy, *dA, *dx, *dy;
    float ms;
    cudaEvent_t start, stop;

    A  = (float *)malloc(sizeof(float) * M * N);
    x  = (float *)malloc(sizeof(float) * N);
    y  = (float *)malloc(sizeof(float) * M);
    hy = (float *)malloc(sizeof(float) * M);
    for (int i = 0; i < M * N; i++) A[i] = rand() % 10;
    for (int j = 0; j < N; j++)     x[j] = rand() % 10;

    for (int i = 0; i < M; i++) {                 // CPU
        float sum = 0;
        for (int j = 0; j < N; j++)
            sum += A[i * N + j] * x[j];
        hy[i] = sum;
    }

    cudaMalloc(&dA, sizeof(float) * M * N);
    cudaMalloc(&dx, sizeof(float) * N);
    cudaMalloc(&dy, sizeof(float) * M);
    cudaMemcpy(dA, A, sizeof(float) * M * N, cudaMemcpyHostToDevice);
    cudaMemcpy(dx, x, sizeof(float) * N, cudaMemcpyHostToDevice);
    cudaEventCreate(&start);
    cudaEventCreate(&stop);

    // (1)
    cudaMemset(dy, 0, sizeof(float) * M);
    cudaEventRecord(start);
    matVecRow <<<1, 1>>> (dA, dx, dy);      // TODO: 그리드, 블록
    cudaEventRecord(stop);
    cudaEventSynchronize(stop);
    cudaEventElapsedTime(&ms, start, stop);
    cudaMemcpy(y, dy, sizeof(float) * M, cudaMemcpyDeviceToHost);
    printf("(1) thread per row : %9.3f ms  %s\n", ms, memcmp(y, hy, sizeof(float) * M) == 0 ? "OK" : "WRONG");

    // (2)
    cudaMemset(dy, 0, sizeof(float) * M);
    cudaEventRecord(start);
    matVecBlock <<<1, 1>>> (dA, dx, dy);    // TODO: 그리드, 블록
    cudaEventRecord(stop);
    cudaEventSynchronize(stop);
    cudaEventElapsedTime(&ms, start, stop);
    cudaMemcpy(y, dy, sizeof(float) * M, cudaMemcpyDeviceToHost);
    printf("(2) block per row  : %9.3f ms  %s\n", ms, memcmp(y, hy, sizeof(float) * M) == 0 ? "OK" : "WRONG");

    cudaEventDestroy(start);
    cudaEventDestroy(stop);
    cudaFree(dA); cudaFree(dx); cudaFree(dy);
    free(A); free(x); free(y); free(hy);
    return 0;
}
```

</details>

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

(1) 은 워프의 스레드들이 서로 다른 행 → 주소가 N 칸씩 떨어짐. (2) 는 이웃 스레드가 같은 행의 이웃 칸 → coalesced. 전체: [p06_행렬벡터곱_shared리덕션.cu](https://github.com/reangma/exam-notes/blob/main/%EA%B3%A0%EC%84%B1%EB%8A%A5%EC%BB%B4%ED%93%A8%ED%8C%85/remote/exam/p06_%ED%96%89%EB%A0%AC%EB%B2%A1%ED%84%B0%EA%B3%B1_shared%EB%A6%AC%EB%8D%95%EC%85%98.cu)

</details>

**P7.** 2²⁴ 개 int 의 **합**을 (1) global atomicAdd (2) shared atomicAdd + 블록 대표 (3) shared 트리 리덕션 + 블록 대표 로 구하고 시간을 비교하라. `[13강]`

<details markdown="1"><summary>문제 코드 (빈칸) 보기</summary>

`// TODO` 자리만 채우면 된다. 서버: `~/hpc/run.sh exam/q/p07_배열합_atomic_트리리덕션.cu` → 다 맞으면 `OK` · [GitHub](https://github.com/reangma/exam-notes/blob/main/%EA%B3%A0%EC%84%B1%EB%8A%A5%EC%BB%B4%ED%93%A8%ED%8C%85/remote/exam/q/p07_%EB%B0%B0%EC%97%B4%ED%95%A9_atomic_%ED%8A%B8%EB%A6%AC%EB%A6%AC%EB%8D%95%EC%85%98.cu)

```c
// [문제 코드] // TODO 자리를 채워라. 데이터 준비·CPU 정답·OK/WRONG 검사는 이미 있다. 정답: exam/p07_배열합_atomic_트리리덕션.cu
// P07 [atomic + shared 리덕션] 배열 전체 합 구하기
// 문제: N = 2^24 개의 int (0~9) 의 합을 세 가지로 구하고 시간과 정답 여부를 출력하라.
//   (1) 모든 스레드가 global 변수 하나에 atomicAdd           → 2^24 번 충돌
//   (2) 블록마다 shared 변수에 atomicAdd, 블록 대표만 global 에 atomicAdd  (lec11_02 방식)
//   (3) 블록마다 shared 배열로 트리 리덕션, 블록 대표만 global 에 atomicAdd
// 실행: ~/hpc/run.sh exam/q/p07_배열합_atomic_트리리덕션.cu
#include "cuda_runtime.h"
#include "device_launch_parameters.h"
#include <stdio.h>
#include <stdlib.h>
#include <math.h>

#define N (1 << 24)
#define BLOCK 256

__global__ void sumAtomicGlobal(int *a, int *sum)
{
    // TODO: 모든 스레드가 global sum 에 atomicAdd
}

__global__ void sumAtomicShared(int *a, int *sum)
{
    // TODO: __shared__ int blockSum: 0 으로 초기화 → 블록 안 atomicAdd → 대표 스레드가 global 에 atomicAdd (__syncthreads 위치 주의)
}

__global__ void sumTree(int *a, int *sum)
{
    // TODO: __shared__ part[BLOCK] (범위 밖은 0) → stride 를 반씩 줄이는 트리 리덕션 → tid 0 이 atomicAdd
}

int main(void)
{
    int *a, *da, *dsum;
    int sum, hsum = 0;
    float ms;
    cudaEvent_t start, stop;

    a = (int *)malloc(sizeof(int) * N);
    for (int i = 0; i < N; i++) {
        a[i] = rand() % 10;
        hsum += a[i];
    }
    printf("CPU sum = %d\n", hsum);

    cudaMalloc(&da, sizeof(int) * N);
    cudaMalloc(&dsum, sizeof(int));
    cudaMemcpy(da, a, sizeof(int) * N, cudaMemcpyHostToDevice);
    cudaEventCreate(&start);
    cudaEventCreate(&stop);

    int numBlock = 1;   // TODO
    const char *label[3] = {"(1) atomic global", "(2) atomic shared", "(3) tree + atomic"};

    for (int v = 0; v < 3; v++) {
        cudaMemset(dsum, 0, sizeof(int));          // 매번 0 으로 초기화
        cudaEventRecord(start);
        if (v == 0) sumAtomicGlobal <<<numBlock, BLOCK>>> (da, dsum);
        if (v == 1) sumAtomicShared <<<numBlock, BLOCK>>> (da, dsum);
        if (v == 2) sumTree         <<<numBlock, BLOCK>>> (da, dsum);
        cudaEventRecord(stop);
        cudaEventSynchronize(stop);
        cudaEventElapsedTime(&ms, start, stop);
        cudaMemcpy(&sum, dsum, sizeof(int), cudaMemcpyDeviceToHost);
        printf("%-20s %9.3f ms  sum = %d  %s\n", label[v], ms, sum, sum == hsum ? "OK" : "WRONG");
    }

    cudaEventDestroy(start);
    cudaEventDestroy(stop);
    cudaFree(da); cudaFree(dsum);
    free(a);
    return 0;
}
```

</details>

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

global 원자 연산 횟수: (1) 2²⁴ 번 → (2)(3) 블록 수 65536 번. 매 방식 전에 `cudaMemset(dsum, 0, sizeof(int))`. 전체: [p07_배열합_atomic_트리리덕션.cu](https://github.com/reangma/exam-notes/blob/main/%EA%B3%A0%EC%84%B1%EB%8A%A5%EC%BB%B4%ED%93%A8%ED%8C%85/remote/exam/p07_%EB%B0%B0%EC%97%B4%ED%95%A9_atomic_%ED%8A%B8%EB%A6%AC%EB%A6%AC%EB%8D%95%EC%85%98.cu)

</details>

**P8.** 4000 × 3000 이미지(값 0~255) 의 **히스토그램**을 2D 블록 `(32, 8)` 로 구하라. (1) global atomicAdd (2) 블록별 shared 히스토그램 후 합치기. `[13강]`

<details markdown="1"><summary>문제 코드 (빈칸) 보기</summary>

`// TODO` 자리만 채우면 된다. 서버: `~/hpc/run.sh exam/q/p08_히스토그램_shared_atomic.cu` → 다 맞으면 `OK` · [GitHub](https://github.com/reangma/exam-notes/blob/main/%EA%B3%A0%EC%84%B1%EB%8A%A5%EC%BB%B4%ED%93%A8%ED%8C%85/remote/exam/q/p08_%ED%9E%88%EC%8A%A4%ED%86%A0%EA%B7%B8%EB%9E%A8_shared_atomic.cu)

```c
// [문제 코드] // TODO 자리를 채워라. 데이터 준비·CPU 정답·OK/WRONG 검사는 이미 있다. 정답: exam/p08_히스토그램_shared_atomic.cu
// P08 [2D 인덱싱 + atomic + shared] 이미지 히스토그램
// 문제: H×W = 4000×3000 int 이미지 (값 0~255) 의 히스토그램 (bin 256개) 을 구하라.
//       블록 (32, 8), 그리드는 올림. x → col.
//   (1) global hist 에 바로 atomicAdd
//   (2) 블록마다 shared hist[256] 에 atomicAdd 후, 블록 끝에 global 로 합치기
// 포인트: 블록 스레드 수(256) 와 bin 수(256) 가 같지 않아도 되도록 for 로 초기화/합치기.
// 실행: ~/hpc/run.sh exam/q/p08_히스토그램_shared_atomic.cu
#include "cuda_runtime.h"
#include "device_launch_parameters.h"
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
#include <math.h>

#define H 4000
#define W 3000
#define NUM_BIN 256

__global__ void histGlobal(int *img, int *hist)
{
    // TODO: x → col, y → row, 범위 검사 후 hist[값] 에 atomicAdd
}

__global__ void histShared(int *img, int *hist)
{
    // TODO: __shared__ sh[NUM_BIN]: (1) for 로 0 초기화 (2) 블록 안에서 atomicAdd (3) for 로 global 에 합치기. 사이사이 __syncthreads
}

int main(void)
{
    int *img, *hist, *hHist, *dImg, *dHist;
    float ms;
    cudaEvent_t start, stop;

    img   = (int *)malloc(sizeof(int) * H * W);
    hist  = (int *)malloc(sizeof(int) * NUM_BIN);
    hHist = (int *)malloc(sizeof(int) * NUM_BIN);
    memset(hHist, 0, sizeof(int) * NUM_BIN);
    for (int i = 0; i < H * W; i++) {
        img[i] = rand() % 256;
        hHist[img[i]]++;
    }

    cudaMalloc(&dImg, sizeof(int) * H * W);
    cudaMalloc(&dHist, sizeof(int) * NUM_BIN);
    cudaMemcpy(dImg, img, sizeof(int) * H * W, cudaMemcpyHostToDevice);
    cudaEventCreate(&start);
    cudaEventCreate(&stop);

    dim3 block(32, 8, 1);
    dim3 grid(1, 1, 1);   // TODO

    for (int v = 0; v < 2; v++) {
        cudaMemset(dHist, 0, sizeof(int) * NUM_BIN);
        cudaEventRecord(start);
        if (v == 0) histGlobal <<<grid, block>>> (dImg, dHist);
        else        histShared <<<grid, block>>> (dImg, dHist);
        cudaEventRecord(stop);
        cudaEventSynchronize(stop);
        cudaEventElapsedTime(&ms, start, stop);
        cudaMemcpy(hist, dHist, sizeof(int) * NUM_BIN, cudaMemcpyDeviceToHost);
        printf("%s : %9.3f ms  %s\n", v == 0 ? "(1) global atomic" : "(2) shared atomic",
               ms, memcmp(hist, hHist, sizeof(int) * NUM_BIN) == 0 ? "OK" : "WRONG");
    }
    printf("hist[0] = %d, hist[255] = %d (평균 %d 근처)\n", hist[0], hist[255], H * W / NUM_BIN);

    cudaEventDestroy(start);
    cudaEventDestroy(stop);
    cudaFree(dImg); cudaFree(dHist);
    free(img); free(hist); free(hHist);
    return 0;
}
```

</details>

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

블록 스레드 수와 bin 수가 달라도 되도록 `for (b = tid; ...; b += nThreads)`. 전체: [p08_히스토그램_shared_atomic.cu](https://github.com/reangma/exam-notes/blob/main/%EA%B3%A0%EC%84%B1%EB%8A%A5%EC%BB%B4%ED%93%A8%ED%8C%85/remote/exam/p08_%ED%9E%88%EC%8A%A4%ED%86%A0%EA%B7%B8%EB%9E%A8_shared_atomic.cu)

</details>

**P9.** m = 1000, k = 700, n = 1500 (**정사각형 아님, 16 의 배수 아님**) 행렬곱을 global / shared 두 커널로 계산하고 [H→D / 커널 / D→H] 시간을 이벤트 4 개로 나눠 재라. `[9강·11강·13강]`

<details markdown="1"><summary>문제 코드 (빈칸) 보기</summary>

`// TODO` 자리만 채우면 된다. 서버: `~/hpc/run.sh exam/q/p09_행렬곱_mnk다름_global_shared.cu` → 다 맞으면 `OK` · [GitHub](https://github.com/reangma/exam-notes/blob/main/%EA%B3%A0%EC%84%B1%EB%8A%A5%EC%BB%B4%ED%93%A8%ED%8C%85/remote/exam/q/p09_%ED%96%89%EB%A0%AC%EA%B3%B1_mnk%EB%8B%A4%EB%A6%84_global_shared.cu)

```c
// [문제 코드] // TODO 자리를 채워라. 데이터 준비·CPU 정답·OK/WRONG 검사는 이미 있다. 정답: exam/p09_행렬곱_mnk다름_global_shared.cu
// P09 [행렬곱 종합] m, n, k 가 모두 다르고 블록 크기의 배수도 아닌 행렬곱: global vs shared
// 문제: A(m×k) · B(k×n) = C(m×n), m = 1000, k = 700, n = 1500, BLOCK_SIZE 16.
//   (1) lec07_01 global memory 커널
//   (2) lec09_01 shared memory 타일링 커널 (경계 밖은 0 으로 채우기)
//   CPU 결과와 비교하고, 각 GPU 방식의 [H→D 복사 / 커널 / D→H 복사] 시간을 이벤트로 출력하라.
// 포인트: 값을 0~9 정수로 넣으면 합이 최대 700×81 = 56700 으로 float 에서 정확 → FMA 가 있어도 memcmp 일치.
//         소수(0.00~9.99)로 바꾸면 FMA 때문에 달라진다 → max error 로 확인.
// 실행: ~/hpc/run.sh exam/q/p09_행렬곱_mnk다름_global_shared.cu
#include "cuda_runtime.h"
#include "device_launch_parameters.h"
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
#include <math.h>

#define BLOCK_SIZE 16

__global__ void matMulGlobal(float *A, float *B, float *C, int m, int n, int k)
{
    // TODO: x → col, y → row, C[row][col] = Σ A[row][o]·B[o][col]  (A: m×k, B: k×n)
}

__global__ void matMulShared(float *A, float *B, float *C, int m, int n, int k)
{
    // TODO: subA, subB [BLOCK_SIZE][BLOCK_SIZE] 타일을 k 방향으로 이동하며: 경계 밖은 0 → __syncthreads → 부분곱 → __syncthreads. 쓰기만 범위 검사
}

int main(void)
{
    int m = 1000, k = 700, n = 1500;
    int sizeA = m * k, sizeB = k * n, sizeC = m * n;
    float *A, *B, *C, *hC, *dA, *dB, *dC;
    float tH2D, tKernel, tD2H;
    cudaEvent_t e0, e1, e2, e3;

    A  = (float *)malloc(sizeof(float) * sizeA);
    B  = (float *)malloc(sizeof(float) * sizeB);
    C  = (float *)malloc(sizeof(float) * sizeC);
    hC = (float *)malloc(sizeof(float) * sizeC);
    memset(hC, 0, sizeof(float) * sizeC);
    for (int i = 0; i < sizeA; i++) A[i] = rand() % 10;
    for (int i = 0; i < sizeB; i++) B[i] = rand() % 10;

    for (int row = 0; row < m; row++)
        for (int col = 0; col < n; col++)
            for (int offset = 0; offset < k; offset++)
                hC[row * n + col] += A[row * k + offset] * B[offset * n + col];

    cudaMalloc(&dA, sizeof(float) * sizeA);
    cudaMalloc(&dB, sizeof(float) * sizeB);
    cudaMalloc(&dC, sizeof(float) * sizeC);
    cudaEventCreate(&e0); cudaEventCreate(&e1);
    cudaEventCreate(&e2); cudaEventCreate(&e3);

    dim3 dimBlock(BLOCK_SIZE, BLOCK_SIZE, 1);
    dim3 dimGrid(1, 1, 1);   // TODO
    printf("grid (%d, %d)  block (%d, %d)  -> 스레드 %d 개 중 %d 개만 C 를 계산\n",
           dimGrid.x, dimGrid.y, dimBlock.x, dimBlock.y,
           dimGrid.x * dimGrid.y * BLOCK_SIZE * BLOCK_SIZE, sizeC);

    for (int v = 0; v < 2; v++) {
        cudaMemset(dC, 0, sizeof(float) * sizeC);
        // TODO: 이벤트 e0~e3 를 끼워 넣어 tH2D, tKernel, tD2H 를 재라
        cudaMemcpy(dA, A, sizeof(float) * sizeA, cudaMemcpyHostToDevice);
        cudaMemcpy(dB, B, sizeof(float) * sizeB, cudaMemcpyHostToDevice);
        if (v == 0) matMulGlobal <<<dimGrid, dimBlock>>> (dA, dB, dC, m, n, k);
        else        matMulShared <<<dimGrid, dimBlock>>> (dA, dB, dC, m, n, k);
        cudaMemcpy(C, dC, sizeof(float) * sizeC, cudaMemcpyDeviceToHost);
        tH2D = tKernel = tD2H = 0;

        float maxErr = 0;
        for (int i = 0; i < sizeC; i++)
            maxErr = fmaxf(maxErr, fabsf(C[i] - hC[i]));
        printf("%s  H2D %7.3f | kernel %8.3f | D2H %7.3f ms  memcmp %s, max error %g\n",
               v == 0 ? "(1) global" : "(2) shared", tH2D, tKernel, tD2H,
               memcmp(C, hC, sizeof(float) * sizeC) == 0 ? "same" : "diff", maxErr);
    }

    cudaEventDestroy(e0); cudaEventDestroy(e1);
    cudaEventDestroy(e2); cudaEventDestroy(e3);
    cudaFree(dA); cudaFree(dB); cudaFree(dC);
    free(A); free(B); free(C); free(hC);
    return 0;
}
```

</details>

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

커널은 lec07_01 / lec09_01 그대로 (m, n, k 를 인자로 받으므로 크기만 바꾸면 된다). 값을 0~9 정수로 넣으면 FMA 가 있어도 결과가 정확해 memcmp 가 같다. 전체: [p09_행렬곱_mnk다름_global_shared.cu](https://github.com/reangma/exam-notes/blob/main/%EA%B3%A0%EC%84%B1%EB%8A%A5%EC%BB%B4%ED%93%A8%ED%8C%85/remote/exam/p09_%ED%96%89%EB%A0%AC%EA%B3%B1_mnk%EB%8B%A4%EB%A6%84_global_shared.cu)

</details>

**P10.** 1024³ 행렬곱을 **블록 모양** `(16,16) (32,8) (8,32) (32,32) (64,4) (4,64)` 와 **x → row** `(16,16) (32,32)` 로 바꿔가며 시간을 재라. 그리드는 블록 모양에 맞춰 매번 계산한다. `[8강·12강]`

<details markdown="1"><summary>문제 코드 (빈칸) 보기</summary>

`// TODO` 자리만 채우면 된다. 서버: `~/hpc/run.sh exam/q/p10_행렬곱_블록모양비교.cu` → 다 맞으면 `OK` · [GitHub](https://github.com/reangma/exam-notes/blob/main/%EA%B3%A0%EC%84%B1%EB%8A%A5%EC%BB%B4%ED%93%A8%ED%8C%85/remote/exam/q/p10_%ED%96%89%EB%A0%AC%EA%B3%B1_%EB%B8%94%EB%A1%9D%EB%AA%A8%EC%96%91%EB%B9%84%EA%B5%90.cu)

```c
// [문제 코드] // TODO 자리를 채워라. 데이터 준비·CPU 정답·OK/WRONG 검사는 이미 있다. 정답: exam/p10_행렬곱_블록모양비교.cu
// P10 [블록 모양 + x/y 매핑] 같은 global 행렬곱을 블록 모양과 축 매핑만 바꿔 비교
// 문제: m = n = k = 1024 행렬곱을
//   x → col 커널로 블록 (16,16) (32,8) (8,32) (32,32) (64,4) (4,64)
//   x → row 커널로 블록 (16,16) (32,32)
//   에서 실행하고 커널 시간과 정답 여부를 출력하라. 그리드는 블록 모양에 맞춰 매번 다시 계산한다.
// 예상: x → col 에서 blockDim.x 가 32 이상이면 워프 하나가 B 와 C 의 한 행을 연속으로 접근 → 빠름.
//       blockDim.x 가 4, 8 이면 워프가 여러 행에 걸쳐 쪼개져 느려지고, x → row 는 가장 느리다.
// 실행: ~/hpc/run.sh exam/q/p10_행렬곱_블록모양비교.cu
#include "cuda_runtime.h"
#include "device_launch_parameters.h"
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
#include <math.h>

__global__ void matMulXCol(float *A, float *B, float *C, int m, int n, int k)
{
    // TODO: x → col, y → row
}

__global__ void matMulXRow(float *A, float *B, float *C, int m, int n, int k)
{
    // TODO: x → row, y → col
}

int main(void)
{
    int m = 1024, n = 1024, k = 1024;
    float *A, *B, *C, *hC, *dA, *dB, *dC;
    float ms;
    cudaEvent_t start, stop;

    A  = (float *)malloc(sizeof(float) * m * k);
    B  = (float *)malloc(sizeof(float) * k * n);
    C  = (float *)malloc(sizeof(float) * m * n);
    hC = (float *)malloc(sizeof(float) * m * n);
    memset(hC, 0, sizeof(float) * m * n);
    for (int i = 0; i < m * k; i++) A[i] = rand() % 10;     // 정수 → 결과가 정확
    for (int i = 0; i < k * n; i++) B[i] = rand() % 10;
    for (int row = 0; row < m; row++)
        for (int col = 0; col < n; col++)
            for (int offset = 0; offset < k; offset++)
                hC[row * n + col] += A[row * k + offset] * B[offset * n + col];

    cudaMalloc(&dA, sizeof(float) * m * k);
    cudaMalloc(&dB, sizeof(float) * k * n);
    cudaMalloc(&dC, sizeof(float) * m * n);
    cudaMemcpy(dA, A, sizeof(float) * m * k, cudaMemcpyHostToDevice);
    cudaMemcpy(dB, B, sizeof(float) * k * n, cudaMemcpyHostToDevice);
    cudaEventCreate(&start);
    cudaEventCreate(&stop);

    int shapes[8][3] = {   // {bx, by, xToRow}
        {16, 16, 0}, {32, 8, 0}, {8, 32, 0}, {32, 32, 0}, {64, 4, 0}, {4, 64, 0},
        {16, 16, 1}, {32, 32, 1}
    };

    matMulXCol <<<1, 32>>> (dA, dB, dC, m, n, k);    // 워밍업
    cudaDeviceSynchronize();

    for (int s = 0; s < 8; s++) {
        dim3 block(shapes[s][0], shapes[s][1], 1);
        int xToRow = shapes[s][2];
        dim3 grid;
        // TODO: xToRow 가 0 / 1 일 때 그리드 x, y 축이 각각 무엇을 덮는지 맞춰 계산
        grid = dim3(1, 1, 1);

        cudaMemset(dC, 0, sizeof(float) * m * n);
        cudaEventRecord(start);
        if (!xToRow) matMulXCol <<<grid, block>>> (dA, dB, dC, m, n, k);
        else         matMulXRow <<<grid, block>>> (dA, dB, dC, m, n, k);
        cudaEventRecord(stop);
        cudaEventSynchronize(stop);
        cudaEventElapsedTime(&ms, start, stop);
        cudaMemcpy(C, dC, sizeof(float) * m * n, cudaMemcpyDeviceToHost);
        printf("%s block (%2d, %2d) grid (%3d, %3d) : %9.3f ms  %s\n",
               xToRow ? "x -> row" : "x -> col", block.x, block.y, grid.x, grid.y, ms,
               memcmp(C, hC, sizeof(float) * m * n) == 0 ? "OK" : "WRONG");
    }

    cudaEventDestroy(start);
    cudaEventDestroy(stop);
    cudaFree(dA); cudaFree(dB); cudaFree(dC);
    free(A); free(B); free(C); free(hC);
    return 0;
}
```

</details>

<details markdown="1"><summary>정답 보기</summary>

```c
dim3 block(bx, by, 1);
if (!xToRow) grid = dim3(ceil((float)n / block.x), ceil((float)m / block.y), 1);
else         grid = dim3(ceil((float)m / block.x), ceil((float)n / block.y), 1);
```

예상: `blockDim.x ≥ 32` 인 x → col 이 가장 빠르고, `blockDim.x` 가 4·8 이면 워프가 여러 행으로 쪼개져 느려지며, x → row 가 가장 느리다. 전체: [p10_행렬곱_블록모양비교.cu](https://github.com/reangma/exam-notes/blob/main/%EA%B3%A0%EC%84%B1%EB%8A%A5%EC%BB%B4%ED%93%A8%ED%8C%85/remote/exam/p10_%ED%96%89%EB%A0%AC%EA%B3%B1_%EB%B8%94%EB%A1%9D%EB%AA%A8%EC%96%91%EB%B9%84%EA%B5%90.cu)

</details>

**P11.** lec11_03 의 myKernel 로 (1) pageable + 스트림 1 (2) pinned + 스트림 1 (3) pinned + 스트림 4, 단계별 루프 (4) pinned + 스트림 4, 스트림별 루프 를 비교하라. `[13강]`

<details markdown="1"><summary>문제 코드 (빈칸) 보기</summary>

`// TODO` 자리만 채우면 된다. 서버: `~/hpc/run.sh exam/q/p11_스트림_pinned_비동기복사.cu` → 다 맞으면 `OK` · [GitHub](https://github.com/reangma/exam-notes/blob/main/%EA%B3%A0%EC%84%B1%EB%8A%A5%EC%BB%B4%ED%93%A8%ED%8C%85/remote/exam/q/p11_%EC%8A%A4%ED%8A%B8%EB%A6%BC_pinned_%EB%B9%84%EB%8F%99%EA%B8%B0%EB%B3%B5%EC%82%AC.cu)

```c
// [문제 코드] // TODO 자리를 채워라. 데이터 준비·CPU 정답·OK/WRONG 검사는 이미 있다. 정답: exam/p11_스트림_pinned_비동기복사.cu
// P11 [스트림 + pinned memory] 복사와 커널 겹치기
// 문제: lec11_03 의 myKernel 로 ARRAY_SIZE 개를 처리하면서 네 가지 시간을 이벤트로 재라.
//   (1) pageable(malloc) 메모리 + cudaMemcpy + 커널 (스트림 1개)
//   (2) pinned(cudaMallocHost) 메모리 + cudaMemcpy + 커널 (스트림 1개)
//   (3) pinned + NUM_STREAM 개 스트림, 단계별 루프 3개 (H→D 전부 → 커널 전부 → D→H 전부) = lec11_03
//   (4) pinned + NUM_STREAM 개 스트림, 스트림별 루프 1개 (스트림 i: H→D → 커널 → D→H)
//   모든 방식의 결과가 CPU 결과와 같은지도 확인하라.
// 포인트: cudaMemcpyAsync 는 pinned 메모리여야 진짜 비동기. 청크 크기 = ARRAY_SIZE / NUM_STREAM.
// 실행: ~/hpc/run.sh exam/q/p11_스트림_pinned_비동기복사.cu
#include "cuda_runtime.h"
#include "device_launch_parameters.h"
#include <stdio.h>
#include <stdlib.h>
#include <string.h>

#define NUM_BLOCK  (32 * 1024)
#define NUM_THREAD 1024
#define ARRAY_SIZE (NUM_BLOCK * NUM_THREAD)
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

cudaEvent_t evStart, evStop;
void tic(void) { cudaEventRecord(evStart); }
float toc(void)
{
    float ms;
    cudaDeviceSynchronize();             // 모든 스트림이 끝난 뒤에
    cudaEventRecord(evStop);
    cudaEventSynchronize(evStop);
    cudaEventElapsedTime(&ms, evStart, evStop);
    return ms;
}

int main(void)
{
    size_t memsize = sizeof(int) * ARRAY_SIZE;
    int chunk = ARRAY_SIZE / NUM_STREAM;
    int *pIn, *pOut;          // pageable
    int *in, *out;            // pinned
    int *ref, *dIn, *dOut;
    cudaStream_t stream[NUM_STREAM];

    pIn  = (int *)malloc(memsize);
    pOut = (int *)malloc(memsize);
    ref  = (int *)malloc(memsize);
    cudaMallocHost(&in, memsize);
    cudaMallocHost(&out, memsize);
    cudaMalloc(&dIn, memsize);
    cudaMalloc(&dOut, memsize);
    cudaEventCreate(&evStart);
    cudaEventCreate(&evStop);
    for (int i = 0; i < NUM_STREAM; i++)
        cudaStreamCreate(&stream[i]);

    for (int i = 0; i < ARRAY_SIZE; i++) {
        pIn[i] = in[i] = rand() % 10;
        ref[i] = (WORK_LOAD * 5 * pIn[i]) % 10;   // CPU 정답 (루프를 닫힌 식으로: 256*5 는 10 의 배수라 전부 0)
    }
    // 정답이 전부 0 이라 '안 써도 맞는' 상황을 막기 위해 결과 버퍼를 -1(0xFF..) 로 채워 두고 시작

    // (1) pageable
    cudaMemset(dOut, 0xFF, memsize);
    tic();
    cudaMemcpy(dIn, pIn, memsize, cudaMemcpyHostToDevice);
    myKernel <<<NUM_BLOCK, NUM_THREAD>>> (dIn, dOut);
    cudaMemcpy(pOut, dOut, memsize, cudaMemcpyDeviceToHost);
    printf("(1) pageable, 1 stream        : %9.3f ms  %s\n", toc(), memcmp(pOut, ref, memsize) == 0 ? "OK" : "WRONG");

    // (2) pinned, 스트림 1개
    memset(out, 0xFF, memsize);
    cudaMemset(dOut, 0xFF, memsize);
    tic();
    cudaMemcpy(dIn, in, memsize, cudaMemcpyHostToDevice);
    myKernel <<<NUM_BLOCK, NUM_THREAD>>> (dIn, dOut);
    cudaMemcpy(out, dOut, memsize, cudaMemcpyDeviceToHost);
    printf("(2) pinned, 1 stream          : %9.3f ms  %s\n", toc(), memcmp(out, ref, memsize) == 0 ? "OK" : "WRONG");

    // (3) pinned, 단계별 루프 (lec11_03)
    memset(out, 0xFF, memsize);
    cudaMemset(dOut, 0xFF, memsize);
    tic();
    // TODO: 루프 3개 — 모든 스트림 H→D (cudaMemcpyAsync) → 모든 스트림 커널 → 모든 스트림 D→H
    //       스트림 i 는 chunk * i 부터 chunk 개. 커널 <<<그리드, 블록, 0, stream[i]>>>
    printf("(3) %d streams, by stage      : %9.3f ms  %s\n", NUM_STREAM, toc(), memcmp(out, ref, memsize) == 0 ? "OK" : "WRONG");

    // (4) pinned, 스트림별 루프
    memset(out, 0xFF, memsize);
    cudaMemset(dOut, 0xFF, memsize);
    tic();
    // TODO: 루프 1개 — 스트림 i 마다 H→D → 커널 → D→H 를 한 번에
    printf("(4) %d streams, by stream     : %9.3f ms  %s\n", NUM_STREAM, toc(), memcmp(out, ref, memsize) == 0 ? "OK" : "WRONG");

    for (int i = 0; i < NUM_STREAM; i++)
        cudaStreamDestroy(stream[i]);
    cudaEventDestroy(evStart);
    cudaEventDestroy(evStop);
    cudaFreeHost(in); cudaFreeHost(out);
    cudaFree(dIn); cudaFree(dOut);
    free(pIn); free(pOut); free(ref);
    return 0;
}
```

</details>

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

전체: [p11_스트림_pinned_비동기복사.cu](https://github.com/reangma/exam-notes/blob/main/%EA%B3%A0%EC%84%B1%EB%8A%A5%EC%BB%B4%ED%93%A8%ED%8C%85/remote/exam/p11_%EC%8A%A4%ED%8A%B8%EB%A6%BC_pinned_%EB%B9%84%EB%8F%99%EA%B8%B0%EB%B3%B5%EC%82%AC.cu)

</details>

**P12.** 1차원 컨볼루션 `out[i] = Σ in[i + j − R] · mask[j]` (MASK 7, 범위 밖 0) 을 (1) mask 를 global (2) mask 를 `__constant__` (3) constant + shared 타일(halo 포함) 로 구하라. `[10강]`

<details markdown="1"><summary>문제 코드 (빈칸) 보기</summary>

`// TODO` 자리만 채우면 된다. 서버: `~/hpc/run.sh exam/q/p12_1D컨볼루션_constant메모리.cu` → 다 맞으면 `OK` · [GitHub](https://github.com/reangma/exam-notes/blob/main/%EA%B3%A0%EC%84%B1%EB%8A%A5%EC%BB%B4%ED%93%A8%ED%8C%85/remote/exam/q/p12_1D%EC%BB%A8%EB%B3%BC%EB%A3%A8%EC%85%98_constant%EB%A9%94%EB%AA%A8%EB%A6%AC.cu)

```c
// [문제 코드] // TODO 자리를 채워라. 데이터 준비·CPU 정답·OK/WRONG 검사는 이미 있다. 정답: exam/p12_1D컨볼루션_constant메모리.cu
// P12 [constant + shared + halo] 1차원 컨볼루션
// 문제: out[i] = Σ_{j=0..MASK-1} in[i + j - R] · mask[j]   (R = MASK / 2, 범위 밖은 0)
//       N = 2^24 개의 int 에 MASK = 7 짜리 마스크를 적용하라.
//   (1) mask 를 global memory 에 두기
//   (2) mask 를 __constant__ 에 두기 (cudaMemcpyToSymbol)
//   (3) (2) + 입력을 shared memory 타일로 (블록 앞뒤로 R 칸씩 halo 를 더 읽기)
//   CPU 결과와 비교하고 커널 시간을 출력하라.
// 실행: ~/hpc/run.sh exam/q/p12_1D컨볼루션_constant메모리.cu
#include "cuda_runtime.h"
#include "device_launch_parameters.h"
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
#include <math.h>

#define N (1 << 24)
#define MASK 7
#define R (MASK / 2)
#define BLOCK 256

__constant__ int cMask[MASK];               // 전역 범위, 커널에서 읽기만

__global__ void convGlobal(int *in, int *out, int *mask)
{
    // TODO: p = i + j - R 이 범위 안일 때만 in[p] * mask[j] 누적
}

__global__ void convConst(int *in, int *out)
{
    // TODO: convGlobal 과 같고 mask 대신 cMask
}

__global__ void convShared(int *in, int *out)
{
    // TODO: __shared__ tile[BLOCK + 2*R]: 본체는 tile[threadIdx.x + R], 앞쪽 R 개 스레드가 왼쪽/오른쪽 halo 도 채움 (범위 밖 0) → __syncthreads → tile[threadIdx.x + j] * cMask[j]
}

int main(void)
{
    int mask[MASK] = {1, 2, 3, 4, 3, 2, 1};
    int *in, *out, *ref, *dIn, *dOut, *dMask;
    float ms;
    cudaEvent_t start, stop;

    in  = (int *)malloc(sizeof(int) * N);
    out = (int *)malloc(sizeof(int) * N);
    ref = (int *)malloc(sizeof(int) * N);
    for (int i = 0; i < N; i++) in[i] = rand() % 10;
    for (int i = 0; i < N; i++) {
        int sum = 0;
        for (int j = 0; j < MASK; j++) {
            int p = i + j - R;
            if ((p >= 0) && (p < N))
                sum += in[p] * mask[j];
        }
        ref[i] = sum;
    }

    cudaMalloc(&dIn, sizeof(int) * N);
    cudaMalloc(&dOut, sizeof(int) * N);
    cudaMalloc(&dMask, sizeof(int) * MASK);
    cudaMemcpy(dIn, in, sizeof(int) * N, cudaMemcpyHostToDevice);
    cudaMemcpy(dMask, mask, sizeof(int) * MASK, cudaMemcpyHostToDevice);
    // TODO: mask 를 constant memory cMask 로 복사
    cudaEventCreate(&start);
    cudaEventCreate(&stop);

    int numBlock = ceil((float)N / BLOCK);
    const char *label[3] = {"(1) mask in global", "(2) mask in constant", "(3) constant + shared"};
    for (int v = 0; v < 3; v++) {
        cudaMemset(dOut, 0, sizeof(int) * N);
        cudaEventRecord(start);
        if (v == 0) convGlobal <<<numBlock, BLOCK>>> (dIn, dOut, dMask);
        if (v == 1) convConst  <<<numBlock, BLOCK>>> (dIn, dOut);
        if (v == 2) convShared <<<numBlock, BLOCK>>> (dIn, dOut);
        cudaEventRecord(stop);
        cudaEventSynchronize(stop);
        cudaEventElapsedTime(&ms, start, stop);
        cudaMemcpy(out, dOut, sizeof(int) * N, cudaMemcpyDeviceToHost);
        printf("%-24s %9.3f ms  %s\n", label[v], ms, memcmp(out, ref, sizeof(int) * N) == 0 ? "OK" : "WRONG");
    }

    cudaEventDestroy(start);
    cudaEventDestroy(stop);
    cudaFree(dIn); cudaFree(dOut); cudaFree(dMask);
    free(in); free(out); free(ref);
    return 0;
}
```

</details>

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

constant memory 는 **워프의 모든 스레드가 같은 주소**를 읽을 때(여기선 `cMask[j]`) 한 번 읽어 broadcast → 빠르다. 전체: [p12_1D컨볼루션_constant메모리.cu](https://github.com/reangma/exam-notes/blob/main/%EA%B3%A0%EC%84%B1%EB%8A%A5%EC%BB%B4%ED%93%A8%ED%8C%85/remote/exam/p12_1D%EC%BB%A8%EB%B3%BC%EB%A3%A8%EC%85%98_constant%EB%A9%94%EB%AA%A8%EB%A6%AC.cu)

</details>

**P13.** 1024³ 행렬곱을 **GPU 개수만큼 행으로 나눠** 계산하라. 나머지 행은 마지막 GPU 가 맡는다. `[13강]`

<details markdown="1"><summary>문제 코드 (빈칸) 보기</summary>

`// TODO` 자리만 채우면 된다. 서버: `~/hpc/run.sh exam/q/p13_멀티GPU_행렬곱.cu` → 다 맞으면 `OK` · [GitHub](https://github.com/reangma/exam-notes/blob/main/%EA%B3%A0%EC%84%B1%EB%8A%A5%EC%BB%B4%ED%93%A8%ED%8C%85/remote/exam/q/p13_%EB%A9%80%ED%8B%B0GPU_%ED%96%89%EB%A0%AC%EA%B3%B1.cu)

```c
// [문제 코드] // TODO 자리를 채워라. 데이터 준비·CPU 정답·OK/WRONG 검사는 이미 있다. 정답: exam/p13_멀티GPU_행렬곱.cu
// P13 [멀티 GPU] 행렬곱을 GPU 개수만큼 행(row) 으로 나눠 계산
// 문제: C = A·B (m = n = k = 1024) 를 cudaGetDeviceCount 로 얻은 GPU 수 nGPU 로 나눠 계산하라.
//       GPU d 는 A 의 행 [rowStart, rowStart + rows) 와 B 전체를 받아 C 의 같은 행들을 만든다.
//       나머지 행은 마지막 GPU 가 맡는다. 결과를 CPU 와 비교하라.
// 서버: job_gpu.sh 의 --gres=gpu:1 을 gpu:2 로 바꿔야 GPU 2개가 보인다 (1개여도 정상 동작).
// 실행: ~/hpc/run.sh exam/q/p13_멀티GPU_행렬곱.cu
#include "cuda_runtime.h"
#include "device_launch_parameters.h"
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
#include <math.h>

#define BLOCK_SIZE 16
#define MAX_GPU 8

__global__ void matMul(float *A, float *B, float *C, int m, int n, int k)
{
    int col = (blockIdx.x * blockDim.x) + threadIdx.x;
    int row = (blockIdx.y * blockDim.y) + threadIdx.y;
    if ((row < m) && (col < n)) {
        float val = 0;
        for (int offset = 0; offset < k; offset++)
            val += A[row * k + offset] * B[offset * n + col];
        C[row * n + col] = val;
    }
}

int main(void)
{
    int m = 1024, n = 1024, k = 1024;
    float *A, *B, *C, *hC;
    float *dA[MAX_GPU], *dB[MAX_GPU], *dC[MAX_GPU];
    int rowStart[MAX_GPU], rows[MAX_GPU];
    int nGPU;

    cudaGetDeviceCount(&nGPU);
    if (nGPU > MAX_GPU) nGPU = MAX_GPU;
    printf("GPU count: %d\n", nGPU);

    A  = (float *)malloc(sizeof(float) * m * k);
    B  = (float *)malloc(sizeof(float) * k * n);
    C  = (float *)malloc(sizeof(float) * m * n);
    hC = (float *)malloc(sizeof(float) * m * n);
    memset(hC, 0, sizeof(float) * m * n);
    for (int i = 0; i < m * k; i++) A[i] = rand() % 10;
    for (int i = 0; i < k * n; i++) B[i] = rand() % 10;
    for (int row = 0; row < m; row++)
        for (int col = 0; col < n; col++)
            for (int offset = 0; offset < k; offset++)
                hC[row * n + col] += A[row * k + offset] * B[offset * n + col];

    // TODO 1) 행 나누기: rowStart[d], rows[d] (나머지는 마지막 GPU)
    // TODO 2) GPU d 마다: cudaSetDevice(d) → dA[d], dB[d], dC[d] 할당 → A 의 해당 행들과 B 전체 복사 → matMul 실행
    //         (커널의 m 자리에 rows[d], 그리드 y 도 rows[d] 기준)
    // TODO 3) GPU d 마다: cudaSetDevice(d) → dC[d] 를 C 의 해당 위치로 복사 → cudaFree

    printf("%s\n", memcmp(C, hC, sizeof(float) * m * n) == 0 ? "OK: same as CPU" : "WRONG");
    free(A); free(B); free(C); free(hC);
    return 0;
}
```

</details>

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

커널 실행은 비동기라 첫 루프에서 모든 GPU 가 동시에 일한다. 전체: [p13_멀티GPU_행렬곱.cu](https://github.com/reangma/exam-notes/blob/main/%EA%B3%A0%EC%84%B1%EB%8A%A5%EC%BB%B4%ED%93%A8%ED%8C%85/remote/exam/p13_%EB%A9%80%ED%8B%B0GPU_%ED%96%89%EB%A0%AC%EA%B3%B1.cu)

</details>

**P14.** row-major double 행렬 (m 300, n 500, k 200) 로 cuBLAS 를 네 번 불러라: (a) C = A·B (b) C = 2·A·B + C (c) C = Atᵀ·B (d) C = A·Btᵀ. `[14강]`

<details markdown="1"><summary>문제 코드 (빈칸) 보기</summary>

`// TODO` 자리만 채우면 된다. 서버: `~/hpc/run.sh exam/q/p14_cublas_beta_전치옵션.cu` → 다 맞으면 `OK` · [GitHub](https://github.com/reangma/exam-notes/blob/main/%EA%B3%A0%EC%84%B1%EB%8A%A5%EC%BB%B4%ED%93%A8%ED%8C%85/remote/exam/q/p14_cublas_beta_%EC%A0%84%EC%B9%98%EC%98%B5%EC%85%98.cu)

```c
// [문제 코드] // TODO 자리를 채워라. 데이터 준비·CPU 정답·OK/WRONG 검사는 이미 있다. 정답: exam/p14_cublas_beta_전치옵션.cu
// P14 [cuBLAS 변형] row-major 행렬로 cublasDgemm 네 가지 부르기
// 문제: double 행렬, m = 300, n = 500, k = 200 (전부 달라야 ld 실수가 드러난다)
//   (a) C = A·B                A: m×k, B: k×n
//   (b) C = 2·A·B + C          alpha = 2, beta = 1 (C 의 처음 값이 남아 있어야 한다)
//   (c) C = Aᵀ·B               At 가 k×m 으로 저장돼 있음
//   (d) C = A·Bᵀ               Bt 가 n×k 로 저장돼 있음
//   각각 CPU 결과와의 최대 오차를 출력하라.
// 원리: row-major X(r×c) 메모리 = column-major Xᵀ(c×r), ld = c.
//       C = op(A)·op(B) 대신 Cᵀ = op(B)ᵀ·op(A)ᵀ 를 cuBLAS 에 시키면 메모리상 C 가 row-major 로 나온다.
//       → 첫 행렬 자리에 B, 두 번째에 A, 크기는 (n, m, k), ldc = n.
// 실행: module load gnu15 openblas cuda nvhpc 후 ~/hpc/run.sh exam/q/p14_cublas_beta_전치옵션.cu  (run.sh 가 -lcublas 추가)
#include "cuda_runtime.h"
#include <cublas_v2.h>
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
#include <math.h>

int m = 300, n = 500, k = 200;

double maxError(double *X, double *Y, int size)
{
    double e = 0;
    for (int i = 0; i < size; i++)
        e = fmax(e, fabs(X[i] - Y[i]));
    return e;
}

double randVal(void) { return (rand() % 10) + (rand() % 100) / 100.0; }

int main(void)
{
    double *A, *At, *B, *Bt, *C0, *C, *hC;
    double *dA, *dAt, *dB, *dBt, *dC;
    double alpha, beta;
    cublasHandle_t handle;

    A  = (double *)malloc(sizeof(double) * m * k);
    At = (double *)malloc(sizeof(double) * k * m);
    B  = (double *)malloc(sizeof(double) * k * n);
    Bt = (double *)malloc(sizeof(double) * n * k);
    C0 = (double *)malloc(sizeof(double) * m * n);   // (b) 에서 쓰는 C 의 처음 값
    C  = (double *)malloc(sizeof(double) * m * n);
    hC = (double *)malloc(sizeof(double) * m * n);

    for (int r = 0; r < m; r++)
        for (int c = 0; c < k; c++) {
            A[r * k + c] = randVal();
            At[c * m + r] = A[r * k + c];            // At(k×m) = A 의 전치
        }
    for (int r = 0; r < k; r++)
        for (int c = 0; c < n; c++) {
            B[r * n + c] = randVal();
            Bt[c * k + r] = B[r * n + c];            // Bt(n×k) = B 의 전치
        }
    for (int i = 0; i < m * n; i++) C0[i] = randVal();

    // CPU 정답: AB = A·B  (c), (d) 도 수학적으로 A·B 와 같다
    double *AB = (double *)calloc(m * n, sizeof(double));
    for (int r = 0; r < m; r++)
        for (int c = 0; c < n; c++)
            for (int o = 0; o < k; o++)
                AB[r * n + c] += A[r * k + o] * B[o * n + c];

    cudaMalloc(&dA,  sizeof(double) * m * k);
    cudaMalloc(&dAt, sizeof(double) * k * m);
    cudaMalloc(&dB,  sizeof(double) * k * n);
    cudaMalloc(&dBt, sizeof(double) * n * k);
    cudaMalloc(&dC,  sizeof(double) * m * n);
    cudaMemcpy(dA,  A,  sizeof(double) * m * k, cudaMemcpyHostToDevice);
    cudaMemcpy(dAt, At, sizeof(double) * k * m, cudaMemcpyHostToDevice);
    cudaMemcpy(dB,  B,  sizeof(double) * k * n, cudaMemcpyHostToDevice);
    cudaMemcpy(dBt, Bt, sizeof(double) * n * k, cudaMemcpyHostToDevice);
    cublasCreate(&handle);

    // (a) C = A·B
    alpha = 1.0; beta = 0.0;
    // TODO: cublasDgemm(handle, op?, op?, ?, ?, ?, &alpha, ?, ld?, ?, ld?, &beta, dC, ld?);
    cudaMemcpy(C, dC, sizeof(double) * m * n, cudaMemcpyDeviceToHost);
    printf("(a) C = A*B        max error %g\n", maxError(C, AB, m * n));

    // (b) C = 2·A·B + C0
    for (int i = 0; i < m * n; i++) hC[i] = 2.0 * AB[i] + C0[i];
    // TODO: (b) 를 부르기 전에 필요한 준비가 있다면
    alpha = 2.0; beta = 1.0;
    // TODO: cublasDgemm(...)
    cudaMemcpy(C, dC, sizeof(double) * m * n, cudaMemcpyDeviceToHost);
    printf("(b) C = 2*A*B + C  max error %g\n", maxError(C, hC, m * n));

    // (c) C = Atᵀ·B   (At 는 k×m row-major)
    alpha = 1.0; beta = 0.0;
    // TODO: cublasDgemm(...)  dAt 사용
    cudaMemcpy(C, dC, sizeof(double) * m * n, cudaMemcpyDeviceToHost);
    printf("(c) C = At^T * B   max error %g\n", maxError(C, AB, m * n));

    // (d) C = A·Btᵀ   (Bt 는 n×k row-major)
    // TODO: cublasDgemm(...)  dBt 사용
    cudaMemcpy(C, dC, sizeof(double) * m * n, cudaMemcpyDeviceToHost);
    printf("(d) C = A * Bt^T   max error %g\n", maxError(C, AB, m * n));

    cublasDestroy(handle);
    cudaFree(dA); cudaFree(dAt); cudaFree(dB); cudaFree(dBt); cudaFree(dC);
    free(A); free(At); free(B); free(Bt); free(C0); free(C); free(hC); free(AB);
    return 0;
}
```

</details>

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

규칙: **B 쪽이 첫 번째 행렬, 크기 (n, m, k), ld = 저장된 row-major 행렬의 열 수, ldc = n.** 전치된 채로 저장돼 있으면 그 자리에 `CUBLAS_OP_T`. 컴파일에 `-lcublas` (run.sh 가 파일명에 cublas 가 있으면 자동 추가). 전체: [p14_cublas_beta_전치옵션.cu](https://github.com/reangma/exam-notes/blob/main/%EA%B3%A0%EC%84%B1%EB%8A%A5%EC%BB%B4%ED%93%A8%ED%8C%85/remote/exam/p14_cublas_beta_%EC%A0%84%EC%B9%98%EC%98%B5%EC%85%98.cu)

</details>

**P15.** 512 × 512 행렬곱 (값 0.00~9.99) 을 (1) 기본 `a * b` (2) `__fmul_rn` + `__fadd_rn` (3) `__fmaf_rn` 세 커널로 구해 CPU 와 비교하라. 컴파일 옵션 `--fmad=false`, `-Xcompiler "-O3 -mfma"` 로도 돌려 결과 변화를 설명하라. `[9강]`

<details markdown="1"><summary>문제 코드 (빈칸) 보기</summary>

`// TODO` 자리만 채우면 된다. 서버: `~/hpc/run.sh exam/q/p15_FMA_비교.cu` → 다 맞으면 `OK` · [GitHub](https://github.com/reangma/exam-notes/blob/main/%EA%B3%A0%EC%84%B1%EB%8A%A5%EC%BB%B4%ED%93%A8%ED%8C%85/remote/exam/q/p15_FMA_%EB%B9%84%EA%B5%90.cu)

```c
// [문제 코드] // TODO 자리를 채워라. 데이터 준비·CPU 정답·OK/WRONG 검사는 이미 있다. 정답: exam/p15_FMA_비교.cu
// P15 [FMA] GPU 결과가 CPU 와 왜 다른가, 어떻게 같게 만드나
// 문제: 512×512 행렬곱 (값 0.00~9.99) 을 세 커널로 계산하고 CPU 와 memcmp / 최대 오차를 비교하라.
//   (1) val += a * b               기본: nvcc 가 FMA(곱+덧셈 한 번에 반올림) 로 바꾼다
//   (2) val = __fadd_rn(val, __fmul_rn(a, b))   곱과 덧셈을 따로 반올림 → FMA 금지
//   (3) val = __fmaf_rn(a, b, val)              명시적 FMA
// 실험: ./run.sh exam/q/p15_FMA_비교.cu                      → (2) 만 same
//       ./run.sh exam/q/p15_FMA_비교.cu --fmad=false         → (1) 도 same (GPU 전체 FMA 끔)
//       ./run.sh exam/q/p15_FMA_비교.cu -Xcompiler "-O3 -mfma" → CPU 도 FMA → (1)(3) 이 same, (2) 가 diff
#include "cuda_runtime.h"
#include "device_launch_parameters.h"
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
#include <math.h>

#define SIZE 512
#define BLOCK_SIZE 16

__global__ void mmDefault(float *A, float *B, float *C)
{
    int col = blockIdx.x * blockDim.x + threadIdx.x;
    int row = blockIdx.y * blockDim.y + threadIdx.y;
    if ((row < SIZE) && (col < SIZE)) {
        float val = 0;
        for (int o = 0; o < SIZE; o++)
            val += A[row * SIZE + o] * B[o * SIZE + col];
        C[row * SIZE + col] = val;
    }
}

__global__ void mmNoFMA(float *A, float *B, float *C)
{
    // TODO: mmDefault 와 같은데 누적을 __fmul_rn, __fadd_rn 으로
}

__global__ void mmFMA(float *A, float *B, float *C)
{
    // TODO: mmDefault 와 같은데 누적을 __fmaf_rn 으로
}

int main(void)
{
    size_t memsize = sizeof(float) * SIZE * SIZE;
    float *A, *B, *C, *hC, *dA, *dB, *dC;

    A  = (float *)malloc(memsize);
    B  = (float *)malloc(memsize);
    C  = (float *)malloc(memsize);
    hC = (float *)malloc(memsize);
    for (int i = 0; i < SIZE * SIZE; i++) {
        A[i] = (rand() % 10) + ((rand() % 100) / 100.0);
        B[i] = (rand() % 10) + ((rand() % 100) / 100.0);
    }
    for (int row = 0; row < SIZE; row++)                // CPU: GPU 와 같은 순서로 float 누적
        for (int col = 0; col < SIZE; col++) {
            float val = 0;
            for (int o = 0; o < SIZE; o++)
                val += A[row * SIZE + o] * B[o * SIZE + col];
            hC[row * SIZE + col] = val;
        }

    cudaMalloc(&dA, memsize);
    cudaMalloc(&dB, memsize);
    cudaMalloc(&dC, memsize);
    cudaMemcpy(dA, A, memsize, cudaMemcpyHostToDevice);
    cudaMemcpy(dB, B, memsize, cudaMemcpyHostToDevice);

    dim3 block(BLOCK_SIZE, BLOCK_SIZE, 1);
    dim3 grid(SIZE / BLOCK_SIZE, SIZE / BLOCK_SIZE, 1);
    const char *label[3] = {"(1) a*b (default)", "(2) __fmul_rn+__fadd_rn", "(3) __fmaf_rn"};

    for (int v = 0; v < 3; v++) {
        cudaMemset(dC, 0, memsize);
        if (v == 0) mmDefault <<<grid, block>>> (dA, dB, dC);
        if (v == 1) mmNoFMA   <<<grid, block>>> (dA, dB, dC);
        if (v == 2) mmFMA     <<<grid, block>>> (dA, dB, dC);
        cudaMemcpy(C, dC, memsize, cudaMemcpyDeviceToHost);

        float maxErr = 0;
        for (int i = 0; i < SIZE * SIZE; i++)
            maxErr = fmaxf(maxErr, fabsf(C[i] - hC[i]));
        printf("%-26s memcmp %s, max error %g\n", label[v],
               memcmp(C, hC, memsize) == 0 ? "same" : "diff", maxErr);
    }

    cudaFree(dA); cudaFree(dB); cudaFree(dC);
    free(A); free(B); free(C); free(hC);
    return 0;
}
```

</details>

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

CPU 를 GPU 와 **같은 순서로 float 누적**해야 비교가 의미 있다. 전체: [p15_FMA_비교.cu](https://github.com/reangma/exam-notes/blob/main/%EA%B3%A0%EC%84%B1%EB%8A%A5%EC%BB%B4%ED%93%A8%ED%8C%85/remote/exam/p15_FMA_%EB%B9%84%EA%B5%90.cu)

</details>

**P16.** 3001 × 4001 int 격자에 **5점 스텐실**(자기 + 상하좌우, 밖은 0) 을 (1) global (2) `(16+2) × (16+2)` shared 타일 + halo 로 적용하라. `[10강·11강]`

<details markdown="1"><summary>문제 코드 (빈칸) 보기</summary>

`// TODO` 자리만 채우면 된다. 서버: `~/hpc/run.sh exam/q/p16_2D스텐실_shared_halo.cu` → 다 맞으면 `OK` · [GitHub](https://github.com/reangma/exam-notes/blob/main/%EA%B3%A0%EC%84%B1%EB%8A%A5%EC%BB%B4%ED%93%A8%ED%8C%85/remote/exam/q/p16_2D%EC%8A%A4%ED%85%90%EC%8B%A4_shared_halo.cu)

```c
// [문제 코드] // TODO 자리를 채워라. 데이터 준비·CPU 정답·OK/WRONG 검사는 이미 있다. 정답: exam/p16_2D스텐실_shared_halo.cu
// P16 [2D + shared + halo] 5점 스텐실 (상하좌우 + 자기 자신의 합)
// 문제: H×W = 3001×4001 int 격자에서 out[r][c] = in[r][c] + in[r-1][c] + in[r+1][c] + in[r][c-1] + in[r][c+1]
//       (격자 밖은 0). 블록 16×16, 그리드 올림.
//   (1) global memory 에서 바로 5번 읽기
//   (2) (16+2)×(16+2) shared tile 에 본체 + 테두리(halo) 를 올린 뒤 계산
//   CPU 결과와 비교하고 커널 시간을 출력하라.
// 포인트: 크기가 16 의 배수가 아니므로 범위 밖 스레드도 tile 은 채우고(0), 쓰기만 막는다.
//         __syncthreads() 앞에서 return 하면 안 된다.
// 실행: ~/hpc/run.sh exam/q/p16_2D스텐실_shared_halo.cu
#include "cuda_runtime.h"
#include "device_launch_parameters.h"
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
#include <math.h>

#define H 3001
#define W 4001
#define B 16

__device__ int get(int *in, int r, int c)
{
    return ((r >= 0) && (r < H) && (c >= 0) && (c < W)) ? in[r * W + c] : 0;
}

__global__ void stencilGlobal(int *in, int *out)
{
    // TODO: x → c, y → r, 범위 안이면 get() 5번으로 합
}

__global__ void stencilShared(int *in, int *out)
{
    // TODO: __shared__ tile[B+2][B+2]: 본체 tile[ty+1][tx+1], 블록 가장자리 스레드가 상하좌우 halo 를 get() 으로 채움 → __syncthreads → 쓰기만 범위 검사
}

int main(void)
{
    size_t memsize = sizeof(int) * H * W;
    int *in, *out, *ref, *dIn, *dOut;
    float ms;
    cudaEvent_t start, stop;

    in  = (int *)malloc(memsize);
    out = (int *)malloc(memsize);
    ref = (int *)malloc(memsize);
    for (int i = 0; i < H * W; i++) in[i] = rand() % 100;
    for (int r = 0; r < H; r++)
        for (int c = 0; c < W; c++) {
            int s = in[r * W + c];
            if (r > 0)     s += in[(r - 1) * W + c];
            if (r < H - 1) s += in[(r + 1) * W + c];
            if (c > 0)     s += in[r * W + c - 1];
            if (c < W - 1) s += in[r * W + c + 1];
            ref[r * W + c] = s;
        }

    cudaMalloc(&dIn, memsize);
    cudaMalloc(&dOut, memsize);
    cudaMemcpy(dIn, in, memsize, cudaMemcpyHostToDevice);
    cudaEventCreate(&start);
    cudaEventCreate(&stop);

    dim3 block(B, B, 1);
    dim3 grid(ceil((float)W / B), ceil((float)H / B), 1);
    printf("grid (%d, %d)  block (%d, %d)\n", grid.x, grid.y, block.x, block.y);

    for (int v = 0; v < 2; v++) {
        cudaMemset(dOut, 0, memsize);
        cudaEventRecord(start);
        if (v == 0) stencilGlobal <<<grid, block>>> (dIn, dOut);
        else        stencilShared <<<grid, block>>> (dIn, dOut);
        cudaEventRecord(stop);
        cudaEventSynchronize(stop);
        cudaEventElapsedTime(&ms, start, stop);
        cudaMemcpy(out, dOut, memsize, cudaMemcpyDeviceToHost);
        printf("%s : %9.3f ms  %s\n", v == 0 ? "(1) global" : "(2) shared",
               ms, memcmp(out, ref, memsize) == 0 ? "OK" : "WRONG");
    }

    cudaEventDestroy(start);
    cudaEventDestroy(stop);
    cudaFree(dIn); cudaFree(dOut);
    free(in); free(out); free(ref);
    return 0;
}
```

</details>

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

범위 밖 스레드도 **tile 은 채우고**(0) 쓰기만 막는다 → `__syncthreads()` 앞에서 return 금지. 전체: [p16_2D스텐실_shared_halo.cu](https://github.com/reangma/exam-notes/blob/main/%EA%B3%A0%EC%84%B1%EB%8A%A5%EC%BB%B4%ED%93%A8%ED%8C%85/remote/exam/p16_2D%EC%8A%A4%ED%85%90%EC%8B%A4_shared_halo.cu)

</details>

**P17.** 100×80 · 80×120 행렬곱 **64 개**(배치)를 **`blockIdx.z` = 배치 번호** 로 커널 한 번에 계산하라. 커널을 64 번 부르는 방식과 시간을 비교하라. `[7강·9강]`

<details markdown="1"><summary>문제 코드 (빈칸) 보기</summary>

`// TODO` 자리만 채우면 된다. 서버: `~/hpc/run.sh exam/q/p17_배치행렬곱_blockIdx_z.cu` → 다 맞으면 `OK` · [GitHub](https://github.com/reangma/exam-notes/blob/main/%EA%B3%A0%EC%84%B1%EB%8A%A5%EC%BB%B4%ED%93%A8%ED%8C%85/remote/exam/q/p17_%EB%B0%B0%EC%B9%98%ED%96%89%EB%A0%AC%EA%B3%B1_blockIdx_z.cu)

```c
// [문제 코드] // TODO 자리를 채워라. 데이터 준비·CPU 정답·OK/WRONG 검사는 이미 있다. 정답: exam/p17_배치행렬곱_blockIdx_z.cu
// P17 [blockIdx.z 활용] 배치 행렬곱: 작은 행렬곱 BATCH 개를 커널 한 번에
// 문제: BATCH = 64 개의 A_b(m×k) · B_b(k×n) = C_b(m×n), m = 100, k = 80, n = 120 을 계산하라.
//       세 행렬 묶음은 각각 한 배열에 b 순서로 이어 붙여 저장한다 (A + b*m*k ...).
//       그리드 (ceil(n/16), ceil(m/16), BATCH), 블록 (16,16,1) → blockIdx.z 가 배치 번호.
//       비교용으로 for 문으로 커널을 BATCH 번 부르는 방식도 실행해 시간을 비교하라.
// 실행: ~/hpc/run.sh exam/q/p17_배치행렬곱_blockIdx_z.cu
#include "cuda_runtime.h"
#include "device_launch_parameters.h"
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
#include <math.h>

#define BATCH 64
#define BLOCK_SIZE 16

__global__ void batchMatMul(float *A, float *B, float *C, int m, int n, int k)
{
    // TODO: b = blockIdx.z, 각 행렬의 시작 주소 (A + b*m*k ...) 를 구한 뒤 보통 행렬곱
}

__global__ void matMul(float *A, float *B, float *C, int m, int n, int k)
{
    int col = blockIdx.x * blockDim.x + threadIdx.x;
    int row = blockIdx.y * blockDim.y + threadIdx.y;
    if ((row < m) && (col < n)) {
        float val = 0;
        for (int o = 0; o < k; o++)
            val += A[row * k + o] * B[o * n + col];
        C[row * n + col] = val;
    }
}

int main(void)
{
    int m = 100, k = 80, n = 120;
    int sizeA = BATCH * m * k, sizeB = BATCH * k * n, sizeC = BATCH * m * n;
    float *A, *B, *C, *hC, *dA, *dB, *dC;
    float ms;
    cudaEvent_t start, stop;

    A  = (float *)malloc(sizeof(float) * sizeA);
    B  = (float *)malloc(sizeof(float) * sizeB);
    C  = (float *)malloc(sizeof(float) * sizeC);
    hC = (float *)malloc(sizeof(float) * sizeC);
    memset(hC, 0, sizeof(float) * sizeC);
    for (int i = 0; i < sizeA; i++) A[i] = rand() % 10;
    for (int i = 0; i < sizeB; i++) B[i] = rand() % 10;
    for (int b = 0; b < BATCH; b++)
        for (int row = 0; row < m; row++)
            for (int col = 0; col < n; col++)
                for (int o = 0; o < k; o++)
                    hC[b * m * n + row * n + col] += A[b * m * k + row * k + o] * B[b * k * n + o * n + col];

    cudaMalloc(&dA, sizeof(float) * sizeA);
    cudaMalloc(&dB, sizeof(float) * sizeB);
    cudaMalloc(&dC, sizeof(float) * sizeC);
    cudaMemcpy(dA, A, sizeof(float) * sizeA, cudaMemcpyHostToDevice);
    cudaMemcpy(dB, B, sizeof(float) * sizeB, cudaMemcpyHostToDevice);
    cudaEventCreate(&start);
    cudaEventCreate(&stop);

    dim3 block(BLOCK_SIZE, BLOCK_SIZE, 1);
    dim3 grid3(1, 1, 1);   // TODO: z 축 = 배치
    dim3 grid2(ceil((float)n / BLOCK_SIZE), ceil((float)m / BLOCK_SIZE), 1);

    // (1) 커널 한 번, z 축 = 배치
    cudaMemset(dC, 0, sizeof(float) * sizeC);
    cudaEventRecord(start);
    batchMatMul <<<grid3, block>>> (dA, dB, dC, m, n, k);
    cudaEventRecord(stop);
    cudaEventSynchronize(stop);
    cudaEventElapsedTime(&ms, start, stop);
    cudaMemcpy(C, dC, sizeof(float) * sizeC, cudaMemcpyDeviceToHost);
    printf("(1) grid (%d, %d, %d), 1 launch  : %8.3f ms  %s\n", grid3.x, grid3.y, grid3.z, ms,
           memcmp(C, hC, sizeof(float) * sizeC) == 0 ? "OK" : "WRONG");

    // (2) 커널 BATCH 번
    cudaMemset(dC, 0, sizeof(float) * sizeC);
    cudaEventRecord(start);
    for (int b = 0; b < BATCH; b++)
        ;   // TODO: b 번째 행렬들의 시작 주소로 matMul 실행
    cudaEventRecord(stop);
    cudaEventSynchronize(stop);
    cudaEventElapsedTime(&ms, start, stop);
    cudaMemcpy(C, dC, sizeof(float) * sizeC, cudaMemcpyDeviceToHost);
    printf("(2) grid (%d, %d, 1), %d launches : %8.3f ms  %s\n", grid2.x, grid2.y, BATCH, ms,
           memcmp(C, hC, sizeof(float) * sizeC) == 0 ? "OK" : "WRONG");

    cudaEventDestroy(start);
    cudaEventDestroy(stop);
    cudaFree(dA); cudaFree(dB); cudaFree(dC);
    free(A); free(B); free(C); free(hC);
    return 0;
}
```

</details>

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

z 축은 데이터 축이 아니어도 된다 — **독립적인 작업 번호**로 쓸 수 있다. 작은 커널을 여러 번 부르면 실행 오버헤드가 쌓여 느리다. 전체: [p17_배치행렬곱_blockIdx_z.cu](https://github.com/reangma/exam-notes/blob/main/%EA%B3%A0%EC%84%B1%EB%8A%A5%EC%BB%B4%ED%93%A8%ED%8C%85/remote/exam/p17_%EB%B0%B0%EC%B9%98%ED%96%89%EB%A0%AC%EA%B3%B1_blockIdx_z.cu)

</details>

**P18.** `[Z][Y][X] = 64 × 256 × 256` 배열에서 `c = a * 2 + b` 를 (1) thread x → X (2) **thread x → Z, thread z → X** 로 축을 바꿔 실행하고 시간을 비교하라. 블록은 `(32, 4, 4)` 로 같게. `[7강·12강]`

<details markdown="1"><summary>문제 코드 (빈칸) 보기</summary>

`// TODO` 자리만 채우면 된다. 서버: `~/hpc/run.sh exam/q/p18_3D축바꾸기_x를X_x를Z.cu` → 다 맞으면 `OK` · [GitHub](https://github.com/reangma/exam-notes/blob/main/%EA%B3%A0%EC%84%B1%EB%8A%A5%EC%BB%B4%ED%93%A8%ED%8C%85/remote/exam/q/p18_3D%EC%B6%95%EB%B0%94%EA%BE%B8%EA%B8%B0_x%EB%A5%BCX_x%EB%A5%BCZ.cu)

```c
// [문제 코드] // TODO 자리를 채워라. 데이터 준비·CPU 정답·OK/WRONG 검사는 이미 있다. 정답: exam/p18_3D축바꾸기_x를X_x를Z.cu
// P18 [3D 축 매핑] 3차원 배열에서 threadIdx.x 를 어느 축에 붙이느냐에 따른 속도 차이
// 문제: [Z][Y][X] = 64×256×256 float 배열 c = a * 2 + b 를
//   (1) thread x → X (가장 안쪽, 연속 축),  y → Y, z → Z
//   (2) thread x → Z (가장 바깥 축),        y → Y, z → X
//   로 각각 실행해 시간과 정답 여부를 출력하라. 블록은 (32, 4, 4) 로 같게 두고 그리드만 축에 맞춘다.
// 예상: (1) 은 워프 32개가 연속 128B 를 읽고, (2) 는 Y*X = 65536 칸 간격으로 흩어져 훨씬 느리다.
// 실행: ~/hpc/run.sh exam/q/p18_3D축바꾸기_x를X_x를Z.cu
#include "cuda_runtime.h"
#include "device_launch_parameters.h"
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
#include <math.h>

#define NX 256
#define NY 256
#define NZ 64
#define SIZE (NX * NY * NZ)

__global__ void axisXtoX(float *a, float *b, float *c)
{
    // TODO: 스레드 x/y/z → 배열 X/Y/Z, idx = (z * NY + y) * NX + x
}

__global__ void axisXtoZ(float *a, float *b, float *c)
{
    // TODO: 스레드 x → 배열 Z, 스레드 z → 배열 X (idx 식은 같다)
}

int main(void)
{
    size_t memsize = sizeof(float) * SIZE;
    float *a, *b, *c, *hc, *da, *db, *dc;
    float ms;
    cudaEvent_t start, stop;

    a  = (float *)malloc(memsize);
    b  = (float *)malloc(memsize);
    c  = (float *)malloc(memsize);
    hc = (float *)malloc(memsize);
    for (int i = 0; i < SIZE; i++) {
        a[i] = rand() % 10;
        b[i] = rand() % 10;
        hc[i] = a[i] * 2 + b[i];
    }

    cudaMalloc(&da, memsize);
    cudaMalloc(&db, memsize);
    cudaMalloc(&dc, memsize);
    cudaMemcpy(da, a, memsize, cudaMemcpyHostToDevice);
    cudaMemcpy(db, b, memsize, cudaMemcpyHostToDevice);
    cudaEventCreate(&start);
    cudaEventCreate(&stop);

    dim3 block(32, 4, 4);                                            // 512 threads
    dim3 gridA(1, 1, 1);   // TODO: (1) 용
    dim3 gridB(1, 1, 1);   // TODO: (2) 용 — 그리드 x 축이 무엇을 덮는가?

    axisXtoX <<<gridA, block>>> (da, db, dc);    // 워밍업
    cudaDeviceSynchronize();

    for (int v = 0; v < 2; v++) {
        cudaMemset(dc, 0, memsize);
        cudaEventRecord(start);
        if (v == 0) axisXtoX <<<gridA, block>>> (da, db, dc);
        else        axisXtoZ <<<gridB, block>>> (da, db, dc);
        cudaEventRecord(stop);
        cudaEventSynchronize(stop);
        cudaEventElapsedTime(&ms, start, stop);
        cudaMemcpy(c, dc, memsize, cudaMemcpyDeviceToHost);
        dim3 g = (v == 0) ? gridA : gridB;
        printf("%s grid (%3d, %3d, %3d) : %8.3f ms  %s\n", v == 0 ? "(1) x -> X" : "(2) x -> Z",
               g.x, g.y, g.z, ms, memcmp(c, hc, memsize) == 0 ? "OK" : "WRONG");
    }

    cudaEventDestroy(start);
    cudaEventDestroy(stop);
    cudaFree(da); cudaFree(db); cudaFree(dc);
    free(a); free(b); free(c); free(hc);
    return 0;
}
```

</details>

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

(2) 는 워프의 32 스레드가 Z 방향으로 `Y × X = 65536` 칸씩 떨어진 주소를 읽어 **훨씬 느리다**. 3D 에서도 규칙은 같다: **`threadIdx.x` 는 가장 안쪽(연속) 축에.** 전체: [p18_3D축바꾸기_x를X_x를Z.cu](https://github.com/reangma/exam-notes/blob/main/%EA%B3%A0%EC%84%B1%EB%8A%A5%EC%BB%B4%ED%93%A8%ED%8C%85/remote/exam/p18_3D%EC%B6%95%EB%B0%94%EA%BE%B8%EA%B8%B0_x%EB%A5%BCX_x%EB%A5%BCZ.cu)

</details>

---

### 추가 변형 P19~P38 (풀린 코드 — 바로 실행)

{: .참고 }
> 아래 20 문제는 **빈칸 없이 정답 코드만** 있습니다. 수업 코드(lec07_01 · lec09_01 · lec10_02 · lec11_01~04 · lec12_01 · lec12_02)와 함수 이름·인자를 맞춰 놨으니, 시험에서 비슷한 게 나오면 커널이나 함수를 그대로 가져다 쓰면 됩니다. 파일 이름만 보고 무슨 문제인지 알 수 있게 한글로 붙였습니다. 서버 터미널에서 한글을 치기 어려우면 `~/hpc/run.sh exam/p19_*.cu` 처럼 번호 + `*` 로 실행하면 됩니다.

**P19.** m = 1000, k = 700, n = 1500 행렬곱을 (1) global x→col (2) global x→row (3) shared x→col (4) shared x→row 네 커널로 돌리고 시간 비교. `[7강·9강·10강]`

<details markdown="1"><summary>정답 보기</summary>

```c
// x → row 로 바꿀 때 바뀌는 줄 (global 은 위 두 줄, shared 는 네 줄 모두)
int row = (blockIdx.x * blockDim.x) + threadIdx.x;
int col = (blockIdx.y * blockDim.y) + threadIdx.y;
int localRow = threadIdx.x;
int localCol = threadIdx.y;

dim3 gridXCol(ceil((float)n / BLOCK_SIZE), ceil((float)m / BLOCK_SIZE), 1);   // x 축 = n
dim3 gridXRow(ceil((float)m / BLOCK_SIZE), ceil((float)n / BLOCK_SIZE), 1);   // x 축 = m
```

커널 본문(타일 로드·곱셈 루프)은 그대로. 그리드의 x 자리에는 **x 가 덮는 쪽의 개수**가 들어간다. 전체: [p19_행렬곱_x행_x열_global_shared.cu](https://github.com/reangma/exam-notes/blob/main/%EA%B3%A0%EC%84%B1%EB%8A%A5%EC%BB%B4%ED%93%A8%ED%8C%85/remote/exam/p19_%ED%96%89%EB%A0%AC%EA%B3%B1_x%ED%96%89_x%EC%97%B4_global_shared.cu)

</details>

**P20.** shared 행렬곱(lec09_01)을 타일 크기 8 / 16 / 32 로 실행하고 시간 비교. `[9강]`

<details markdown="1"><summary>정답 보기</summary>

```c
template <int TS>
__global__ void matMulShared(float *A, float *B, float *C, int m, int n, int k)
{   // lec09_01 에서 BLOCK_SIZE → TS 로만 바꿈
    __shared__ float subA[TS][TS];
    __shared__ float subB[TS][TS];
    ...
}
matMulShared<32> <<<dim3(ceil(n / 32.0), ceil(m / 32.0)), dim3(32, 32)>>> (dA, dB, dC, m, n, k);
```

시험에서는 `#define BLOCK_SIZE 32` 로 바꾸기만 하면 된다. 32 × 32 = 1024 가 블록당 최대 스레드 수라 64 는 안 된다. shared 는 타일 2 개 × TS² × 4 B. 전체: [p20_행렬곱_타일크기_8_16_32.cu](https://github.com/reangma/exam-notes/blob/main/%EA%B3%A0%EC%84%B1%EB%8A%A5%EC%BB%B4%ED%93%A8%ED%8C%85/remote/exam/p20_%ED%96%89%EB%A0%AC%EA%B3%B1_%ED%83%80%EC%9D%BC%ED%81%AC%EA%B8%B0_8_16_32.cu)

</details>

**P21.** 전치된 행렬이 저장돼 있을 때 C = A·Bᵀ, C = Aᵀ·B, C = Aᵀ·Bᵀ 를 커널 인덱스만 바꿔 계산. `[7강]`

<details markdown="1"><summary>정답 보기</summary>

```c
val += A[row * k + o] * B[o * n + col];      // A·B          A: m×k, B: k×n
val += A[row * k + o] * Bt[col * k + o];     // Bt 가 n×k 로 저장
val += At[o * m + row] * B[o * n + col];     // At 가 k×m 로 저장
val += At[o * m + row] * Bt[col * k + o];    // 둘 다 전치
```

저장된 행렬의 (행 수 × 열 수) 를 먼저 적고 `[행 * 열수 + 열]` 규칙대로 쓴다. 전체: [p21_행렬곱_전치입력_ABt_AtB.cu](https://github.com/reangma/exam-notes/blob/main/%EA%B3%A0%EC%84%B1%EB%8A%A5%EC%BB%B4%ED%93%A8%ED%8C%85/remote/exam/p21_%ED%96%89%EB%A0%AC%EA%B3%B1_%EC%A0%84%EC%B9%98%EC%9E%85%EB%A0%A5_ABt_AtB.cu)

</details>

**P22.** 행렬곱 A(2048×512)·B(512×1024) 를 스트림 4 개로 나눠 실행. B 는 통째로 먼저, A 와 C 는 행 방향 4 조각. 스트림별 시간도 출력. `[11강]`

<details markdown="1"><summary>정답 보기</summary>

```c
cudaMemcpy(dB, B, sizeof(float) * k * n, cudaMemcpyHostToDevice);     // 공통
for (int i = 0; i < NUM_STREAM; i++) {
    int off = i * rowsPerStream;
    cudaEventRecord(startS[i], stream[i]);
    cudaMemcpyAsync(dA + off * k, A + off * k, sizeof(float) * rowsPerStream * k, cudaMemcpyHostToDevice, stream[i]);
    matMul <<<gridPart, dimBlock, 0, stream[i]>>> (dA + off * k, dB, dC + off * n, rowsPerStream, n, k);
    cudaMemcpyAsync(C + off * n, dC + off * n, sizeof(float) * rowsPerStream * n, cudaMemcpyDeviceToHost, stream[i]);
    cudaEventRecord(stopS[i], stream[i]);
}
cudaDeviceSynchronize();
// gridPart = (ceil(n / 16), ceil(rowsPerStream / 16)), A·B·C 는 cudaMallocHost (pinned)
```

커널은 lec07_01 그대로 — 포인터를 조각 시작으로, m 자리에 조각 행 수를 넘긴다. 전체: [p22_스트림_행렬곱_행나누기.cu](https://github.com/reangma/exam-notes/blob/main/%EA%B3%A0%EC%84%B1%EB%8A%A5%EC%BB%B4%ED%93%A8%ED%8C%85/remote/exam/p22_%EC%8A%A4%ED%8A%B8%EB%A6%BC_%ED%96%89%EB%A0%AC%EA%B3%B1_%ED%96%89%EB%82%98%EB%88%84%EA%B8%B0.cu)

</details>

**P23.** 2²⁴ 개 int 의 최댓값·최솟값·짝수 개수를 (1) global atomic (2) shared atomic 으로. `[11강]`

<details markdown="1"><summary>정답 보기</summary>

```c
__shared__ int sMax, sMin, sCnt;
if (threadIdx.x == 0) { sMax = INT_MIN; sMin = INT_MAX; sCnt = 0; }
__syncthreads();
if (i < N) {
    atomicMax(&sMax, a[i]);
    atomicMin(&sMin, a[i]);
    if (a[i] % 2 == 0) atomicAdd(&sCnt, 1);
}
__syncthreads();
if (threadIdx.x == 0) {
    atomicMax(&res[0], sMax);
    atomicMin(&res[1], sMin);
    atomicAdd(&res[2], sCnt);
}
// host: int init[3] = {INT_MIN, INT_MAX, 0}; cudaMemcpy(dres, init, ...)  (cudaMemset 으로는 INT_MAX 못 넣음)
```

전체: [p23_atomic_최대최소_짝수개수.cu](https://github.com/reangma/exam-notes/blob/main/%EA%B3%A0%EC%84%B1%EB%8A%A5%EC%BB%B4%ED%93%A8%ED%8C%85/remote/exam/p23_atomic_%EC%B5%9C%EB%8C%80%EC%B5%9C%EC%86%8C_%EC%A7%9D%EC%88%98%EA%B0%9C%EC%88%98.cu)

</details>

**P24.** 각 워프의 마스터(lane 0)가 `__syncwarp()` 후 워프 32 값의 합을, 블록 스레드 0 이 `__syncthreads()` 후 블록 합을 구하라. `[11강]`

<details markdown="1"><summary>정답 보기</summary>

```c
s[tID] = a[gID];
__syncwarp();                              // 내 워프 32 개만 기다리면 됨
if (lane == 0) {
    int sum = 0;
    for (int i = 0; i < 32; i++) sum += s[warpID * 32 + i];
    ws[warpID] = sum;
    warpSum[blockIdx.x * NUM_WARP + warpID] = sum;
}
__syncthreads();                           // 다른 워프의 ws 를 읽으므로 블록 전체
if (tID == 0) {
    int sum = 0;
    for (int w = 0; w < NUM_WARP; w++) sum += ws[w];
    blockSum[blockIdx.x] = sum;
}
```

전체: [p24_워프마스터_syncwarp_합.cu](https://github.com/reangma/exam-notes/blob/main/%EA%B3%A0%EC%84%B1%EB%8A%A5%EC%BB%B4%ED%93%A8%ED%8C%85/remote/exam/p24_%EC%9B%8C%ED%94%84%EB%A7%88%EC%8A%A4%ED%84%B0_syncwarp_%ED%95%A9.cu)

</details>

**P25.** lec11_02 의 스레드 세기를 그리드 (8, 4, 2) · 블록 (8, 8, 4) 로. noSync / global atomic / shared atomic, 그리고 전역 번호 < 10000 인 스레드만 세기. `[11강]`

<details markdown="1"><summary>정답 보기</summary>

```c
if ((threadIdx.x == 0) && (threadIdx.y == 0) && (threadIdx.z == 0))   // 3D 는 z 까지
    sa = 0;
// 전역 번호 (p03 과 같은 공식)
int bID = blockIdx.z * (gridDim.y * gridDim.x) + blockIdx.y * gridDim.x + blockIdx.x;
int tID = threadIdx.z * (blockDim.y * blockDim.x) + threadIdx.y * blockDim.x + threadIdx.x;
int gID = bID * (blockDim.x * blockDim.y * blockDim.z) + tID;
```

정답: 8·4·2 블록 × 8·8·4 스레드 = 64 × 256 = **16384**. noSync 는 이보다 작고 매번 다르다. 전체: [p25_스레드세기_3D_atomic.cu](https://github.com/reangma/exam-notes/blob/main/%EA%B3%A0%EC%84%B1%EB%8A%A5%EC%BB%B4%ED%93%A8%ED%8C%85/remote/exam/p25_%EC%8A%A4%EB%A0%88%EB%93%9C%EC%84%B8%EA%B8%B0_3D_atomic.cu)

</details>

**P26.** float 행렬곱을 global 커널 · shared 커널 · `cublasSgemm` 으로 돌려 시간과 최대 오차 비교. `[12강]`

<details markdown="1"><summary>정답 보기</summary>

```c
float alpha = 1.0f, beta = 0.0f;
cublasHandle_t handle;
cublasCreate(&handle);
cublasSgemm(handle, CUBLAS_OP_N, CUBLAS_OP_N, n, m, k, &alpha, dB, n, dA, k, &beta, dC, n);
cublasDestroy(handle);
```

float → `Sgemm`, double → `Dgemm`. row-major 그대로 쓰려면 **B 를 먼저, 크기는 (n, m, k)**. 파일명에 `cublas` 가 들어 있어서 run.sh 가 `-lcublas` 를 붙인다. 전체: [p26_cublas_Sgemm_vs_커널.cu](https://github.com/reangma/exam-notes/blob/main/%EA%B3%A0%EC%84%B1%EB%8A%A5%EC%BB%B4%ED%93%A8%ED%8C%85/remote/exam/p26_cublas_Sgemm_vs_%EC%BB%A4%EB%84%90.cu)

</details>

**P27.** ROW = 3000, COL = 5000 행렬 덧셈을 6 가지로: colLoop, rowLoop, 2D 그리드 + 1D 블록, 2D/2D x→col, 2D/2D x→row, 2D/2D 전역 1D 번호. `[6강·7강]`

<details markdown="1"><summary>정답 보기</summary>

```c
dim3 gridColLoop(ceil((float)COL / 256));                                    // 스레드 = 열
dim3 gridRowLoop(ceil((float)ROW / 256));                                    // 스레드 = 행
dim3 gridG2D_B1D(ceil((float)COL / 256), ROW);                               // blockIdx.y = 행
dim3 gridXCol(ceil((float)COL / 32), ceil((float)ROW / 8));                  // block (32, 8)
dim3 gridXRow(ceil((float)ROW / 32), ceil((float)COL / 8));
dim3 grid1Dlike(ceil((float)SIZE / 256), 1);                                 // 전역 번호만 쓰면 블록 수만 맞으면 됨
```

인덱스는 항상 `[row * COL + col]`. colLoop 는 이웃 스레드가 이웃 열이라 빠르고 rowLoop 는 COL 칸씩 떨어져 느리다. 전체: [p27_행렬덧셈_직사각형_6가지.cu](https://github.com/reangma/exam-notes/blob/main/%EA%B3%A0%EC%84%B1%EB%8A%A5%EC%BB%B4%ED%93%A8%ED%8C%85/remote/exam/p27_%ED%96%89%EB%A0%AC%EB%8D%A7%EC%85%88_%EC%A7%81%EC%82%AC%EA%B0%81%ED%98%95_6%EA%B0%80%EC%A7%80.cu)

</details>

**P28.** 같은 행렬곱 커널을 float · double 로 실행해 CPU(double) 정답과의 최대 오차와 시간을 비교. 원소는 0~1 실수. `[9강·12강]`

<details markdown="1"><summary>정답 보기</summary>

```c
template <typename T>
__global__ void matMul(T *A, T *B, T *C, int m, int n, int k)
{   // lec07_01 에서 float → T
    ...
    T val = 0;
    ...
}
matMul<float>  <<<dimGrid, dimBlock>>> (...);
matMul<double> <<<dimGrid, dimBlock>>> (...);
```

실수 값이면 float 은 오차가 남으므로 `memcmp` 대신 **최대 오차**로 비교. double 은 오차가 훨씬 작지만 GPU 에 따라 훨씬 느리다. 전체: [p28_float_vs_double_행렬곱.cu](https://github.com/reangma/exam-notes/blob/main/%EA%B3%A0%EC%84%B1%EB%8A%A5%EC%BB%B4%ED%93%A8%ED%8C%85/remote/exam/p28_float_vs_double_%ED%96%89%EB%A0%AC%EA%B3%B1.cu)

</details>

**P29.** 장치 정보(블록·그리드 한계)를 출력하고, 블록 2048 · (32, 32, 2) · z = 128 · grid.y = 70000 · shared 초과 실행을 넣어 `cudaGetLastError` 로 에러 문자열을 출력. `[3강·6강]`

<details markdown="1"><summary>정답 보기</summary>

```c
countThreads <<<grid, block, sharedBytes>>> (dcnt);
cudaError_t err = cudaGetLastError();             // 실행 설정 에러
if (err != cudaSuccess) printf("%s\n", cudaGetErrorString(err));
cudaDeviceSynchronize();                          // 실행 중 에러는 여기서

cudaMemGetInfo(&freeB, &totalB);
```

한계: 블록 총 스레드 ≤ 1024, block.z ≤ 64, grid.y·z ≤ 65535, grid.x ≤ 2³¹−1. 잘못된 실행은 **커널이 아예 안 돌고** 에러만 남는다 (세어진 스레드 0). 전체: [p29_실행설정_에러확인.cu](https://github.com/reangma/exam-notes/blob/main/%EA%B3%A0%EC%84%B1%EB%8A%A5%EC%BB%B4%ED%93%A8%ED%8C%85/remote/exam/p29_%EC%8B%A4%ED%96%89%EC%84%A4%EC%A0%95_%EC%97%90%EB%9F%AC%ED%99%95%EC%9D%B8.cu)

</details>

**P30.** m = n = 256, k = 8192 행렬곱을 lec09_01 shared 타일링 커널로 계산하되, 그리드를 (ceil(n/16), ceil(m/16), KSPLIT) 3차원으로 만들어 `blockIdx.z` 가 k 방향 타일 구간을 나눠 맡게 하라 (split-K). KSPLIT = 1, 2, 4, 8, 16 시간 비교. `[9강·11강]`

<details markdown="1"><summary>정답 보기</summary>

```c
int nTiles = (k + BLOCK_SIZE - 1) / BLOCK_SIZE;          // k 방향 전체 타일 수
int per    = (nTiles + gridDim.z - 1) / gridDim.z;       // z 블록 하나가 맡는 타일 수
int tBeg   = blockIdx.z * per;
int tEnd   = min(tBeg + per, nTiles);

for (int bID = tBeg; bID < tEnd; bID++) {                // ① 0 ~ 끝 → tBeg ~ tEnd
    ...                                                  // 타일 복사 · 곱셈은 lec09_01 그대로
}
if ((row < m) && (col < n))
    atomicAdd(&C[row * n + col], val);                   // ② = 대신 atomicAdd

cudaMemset(dC, 0, sizeof(float) * sizeC);                // ③ 실행 전 0 으로
dim3 grid(ceil((float)n / BLOCK_SIZE), ceil((float)m / BLOCK_SIZE), KSPLIT);
```

m, n 이 작고 k 가 크면 2D 그리드 블록 수(16×16 = 256)가 적어 GPU 가 덜 찬다. z 로 k 를 나누면 블록이 256 × KSPLIT 개로 늘어난다. `tBeg`, `tEnd` 는 블록 안에서 모두 같으므로 `__syncthreads()` 는 안전하다. 실수 데이터면 atomic 더하는 순서가 매번 달라 `memcmp` 대신 최대 오차로 비교한다. 전체: [p30_행렬곱_shared_3D그리드_splitK.cu](https://github.com/reangma/exam-notes/blob/main/%EA%B3%A0%EC%84%B1%EB%8A%A5%EC%BB%B4%ED%93%A8%ED%8C%85/remote/exam/p30_%ED%96%89%EB%A0%AC%EA%B3%B1_shared_3D%EA%B7%B8%EB%A6%AC%EB%93%9C_splitK.cu)

</details>

**P31.** P17 배치 행렬곱(BATCH = 64, m = 100, k = 80, n = 120)을 lec09_01 shared 타일링 커널로 바꿔 global 버전과 시간 비교. `[9강]`

<details markdown="1"><summary>정답 보기</summary>

```c
__global__ void batchMatMulShared(float *A, float *B, float *C, int m, int n, int k)
{
    A += blockIdx.z * m * k;      // ← 이 3줄만 추가: b 번째 행렬로 포인터 이동
    B += blockIdx.z * k * n;
    C += blockIdx.z * m * n;
    ...                           // 나머지는 lec09_01 커널 그대로
}
dim3 grid(ceil((float)n / BLOCK_SIZE), ceil((float)m / BLOCK_SIZE), BATCH);
```

블록 하나는 한 배치 안에서만 일하므로 shared 타일도 그 배치 것만 담는다. 100, 80, 120 처럼 16 의 배수가 아니어도 타일 바깥을 0 으로 채우므로 맞다. 전체: [p31_배치행렬곱_shared타일링_blockIdx_z.cu](https://github.com/reangma/exam-notes/blob/main/%EA%B3%A0%EC%84%B1%EB%8A%A5%EC%BB%B4%ED%93%A8%ED%8C%85/remote/exam/p31_%EB%B0%B0%EC%B9%98%ED%96%89%EB%A0%AC%EA%B3%B1_shared%ED%83%80%EC%9D%BC%EB%A7%81_blockIdx_z.cu)

</details>

**P32.** lec09_01 을 **동적 shared memory** 로 바꿔라: `extern __shared__ float sPool[]` 하나를 subA / subB 로 나눠 쓰고, 타일 크기 TS = `blockDim.x` 를 실행 시 정한다 (8 / 16 / 32). TS = 16 에서 `cudaFuncSetCacheConfig` 4가지 시간도 비교. `[10강]`

<details markdown="1"><summary>정답 보기</summary>

```c
extern __shared__ float sPool[];                 // 크기 없는 [] — 하나만 가능

__global__ void matMulDyn(float *A, float *B, float *C, int m, int n, int k)
{
    int TS = blockDim.x;
    float *subA = sPool;                         // 앞 TS*TS
    float *subB = sPool + TS * TS;               // 뒤 TS*TS
    ...
    subA[localRow * TS + localCol] = A[row * k + (stride + localCol)];   // [r][c] → [r*TS + c]
    ...
    for (int i = 0; i < TS; i++)
        val += subA[localRow * TS + i] * subB[i * TS + localCol];
}

size_t sharedBytes = 2 * TS * TS * sizeof(float);
matMulDyn <<<grid, block, sharedBytes>>> (dA, dB, dC, m, n, k);       // 세 번째 인자 = 바이트

cudaFuncSetCacheConfig(matMulDyn, cudaFuncCachePreferShared);          // host 에서, 실행 전에
```

동적 할당은 커널당 하나 → 전체 크기로 잡고 포인터로 나눈다. 크기가 실행 시 정해지므로 2차원 `[ ][ ]` 대신 1차원 인덱스. 세 번째 인자를 빼먹으면 크기 0 이라 에러. 전체: [p32_행렬곱_동적shared_extern_캐시설정.cu](https://github.com/reangma/exam-notes/blob/main/%EA%B3%A0%EC%84%B1%EB%8A%A5%EC%BB%B4%ED%93%A8%ED%8C%85/remote/exam/p32_%ED%96%89%EB%A0%AC%EA%B3%B1_%EB%8F%99%EC%A0%81shared_extern_%EC%BA%90%EC%8B%9C%EC%84%A4%EC%A0%95.cu)

</details>

**P33.** 짝수 그룹은 workA, 홀수 그룹은 workB 를 실행하는 커널을 (1) 분기 없음 (2) `if (i % 2 == 0)` (3) `if ((i / 32) % 2 == 0)` 세 가지로 만들어 시간 비교. `[8강]`

<details markdown="1"><summary>정답 보기</summary>

```c
__global__ void divergent(unsigned int *out)        // 워프 분기 O
{
    int i = blockIdx.x * blockDim.x + threadIdx.x;
    if (i % 2 == 0) out[i] = workA(i);              // 한 워프에 짝 16 · 홀 16 → A, B 순서대로 실행
    else            out[i] = workB(i);
}

__global__ void warpUniform(unsigned int *out)      // 워프 분기 X
{
    int i = blockIdx.x * blockDim.x + threadIdx.x;
    if ((i / 32) % 2 == 0) out[i] = workA(i);       // 워프 번호 기준 → 워프 전체가 한쪽만
    else                   out[i] = workB(i);
}
```

일 양은 (2), (3) 이 같지만 (2) 는 한 워프가 두 경로를 **차례로** 실행해 거의 두 배 느리다. 분기 조건을 **워프 단위**(i / 32)로 맞추면 분기 비용이 사라진다. 전체: [p33_워프분기_divergence_시간비교.cu](https://github.com/reangma/exam-notes/blob/main/%EA%B3%A0%EC%84%B1%EB%8A%A5%EC%BB%B4%ED%93%A8%ED%8C%85/remote/exam/p33_%EC%9B%8C%ED%94%84%EB%B6%84%EA%B8%B0_divergence_%EC%8B%9C%EA%B0%84%EB%B9%84%EA%B5%90.cu)

</details>

**P34.** m = 500, k = 300, n = 400 에서 `cblas_dgemm` 을 (1) 기본 (2) alpha = 2, beta = 1 (3) 전치 저장된 At + `CblasTrans` (4) `CblasColMajor` (5) `cblas_sgemm` 으로 호출하고 for 문 결과와 상대 오차 비교. `[12강]`

<details markdown="1"><summary>정답 보기</summary>

```c
cblas_dgemm(CblasRowMajor, CblasNoTrans, CblasNoTrans, m, n, k, 1.0, A,  k, B, n, 0.0, C, n);  // (1)
cblas_dgemm(CblasRowMajor, CblasNoTrans, CblasNoTrans, m, n, k, 2.0, A,  k, B, n, 1.0, C, n);  // (2) C 에 C0 미리
cblas_dgemm(CblasRowMajor, CblasTrans,   CblasNoTrans, m, n, k, 1.0, At, m, B, n, 0.0, C, n);  // (3) At 는 k×m → lda = m
cblas_dgemm(CblasColMajor, CblasNoTrans, CblasNoTrans, n, m, k, 1.0, B,  n, A, k, 0.0, C, n);  // (4) n,m / B,A
cblas_sgemm(CblasRowMajor, CblasNoTrans, CblasNoTrans, m, n, k, 1.0f, Af, k, Bf, n, 0.0f, Cf, n); // (5) float
```

lda / ldb / ldc = **저장된 배열의 한 줄 길이**. 전치 옵션을 줘도 lda 는 저장된 모양 기준(At 는 k×m → m). ColMajor 는 cuBLAS 와 같은 요령으로 Cᵀ = Bᵀ·Aᵀ 를 구하면 C 와 같은 메모리가 된다. 서버에서는 `module load gnu15 openblas` 후 `~/hpc/run.sh exam/p34_*.c`. 전체: [p34_cblas_dgemm_sgemm_alpha_beta_전치.c](https://github.com/reangma/exam-notes/blob/main/%EA%B3%A0%EC%84%B1%EB%8A%A5%EC%BB%B4%ED%93%A8%ED%8C%85/remote/exam/p34_cblas_dgemm_sgemm_alpha_beta_%EC%A0%84%EC%B9%98.c)

</details>

**P35.** N = 2048 에서 NumPy float64, CuPy float64 (동기화 없이 / `synchronize()` 후), CuPy float32, `cp.asarray` / `cp.asnumpy` 전송 시간을 재고, 같은 데이터로 `np.allclose` 검증. `A.T @ B`, `2 * A @ B + C` 도. `[12강]`

<details markdown="1"><summary>정답 보기</summary>

```python
dA = cp.asarray(A)                 # host → device (cudaMemcpy H→D)
dA @ dB; cp.cuda.Device().synchronize()      # 워밍업 (cuBLAS 초기화)

start = time.perf_counter()
dR = dA @ dB
cp.cuda.Device().synchronize()     # ← 없으면 실행 요청 시간만 잰다 (비동기)
end = time.perf_counter()

R = cp.asnumpy(dR)                 # device → host
print(np.allclose(R, A @ B, rtol=1e-9))
```

CuPy 연산은 커널처럼 **비동기**라 `synchronize()` 후에 시간을 재야 한다. lec12_02 는 NumPy 와 CuPy 가 서로 다른 난수라 결과 비교가 안 된다 → 같은 NumPy 배열을 `cp.asarray` 로 보내서 비교. float32 는 빠르지만 오차가 커서 `rtol=1e-3`. 서버에서는 `module load cuda nvhpc-byo-compiler cupy` 후 `~/hpc/run.sh exam/p35_*.py`. 전체: [p35_cupy_동기화_float32_전송_검증.py](https://github.com/reangma/exam-notes/blob/main/%EA%B3%A0%EC%84%B1%EB%8A%A5%EC%BB%B4%ED%93%A8%ED%8C%85/remote/exam/p35_cupy_%EB%8F%99%EA%B8%B0%ED%99%94_float32_%EC%A0%84%EC%86%A1_%EA%B2%80%EC%A6%9D.py)

</details>

**P36.** N = 2²⁰ 스레드로 `atomicSub` · `atomicExch` · `atomicInc(…, 9)` · `atomicDec(…, 9)` · `atomicCAS` 를 실행하고 CPU 기댓값과 비교. `atomicCAS` 반복으로 `atomicAdd` 를 직접 만들어라. `[11강]`

<details markdown="1"><summary>정답 보기</summary>

```c
atomicSub(&g[0], 1);                              // N → 0
int old = atomicExch(&g[1], i);                   // 넣고 이전 값 받기
unsigned int oc = atomicInc(&u[0], 9);            // old >= 9 ? 0 : old + 1   (0~9 주기)
atomicDec(&u[1], 9);                              // (old == 0 || old > 9) ? 9 : old - 1
if (atomicCAS(&flag, -1, i) == -1) winners++;     // 처음 한 명만 성공

__device__ int myAtomicAdd(int *addr, int val)    // CAS 로 원자함수 만들기
{
    int old = *addr, assumed;
    do {
        assumed = old;
        old = atomicCAS(addr, assumed, assumed + val);
    } while (assumed != old);                     // 그 사이 누가 바꿨으면 다시
    return old;
}
```

원자함수는 모두 **이전 값**을 돌려준다. Inc / Dec 는 `unsigned int` 전용이고 val 이 주기의 최댓값. N 번 Inc 하면 결과 = N % (val + 1). 전체: [p36_atomic함수_Sub_Exch_Inc_Dec_CAS.cu](https://github.com/reangma/exam-notes/blob/main/%EA%B3%A0%EC%84%B1%EB%8A%A5%EC%BB%B4%ED%93%A8%ED%8C%85/remote/exam/p36_atomic%ED%95%A8%EC%88%98_Sub_Exch_Inc_Dec_CAS.cu)

</details>

**P37.** 스트림 4개에 (i+1)×50 ms 커널을 넣고 `cudaStreamQuery` 로 폴링하며 끝나는 순서 출력, `cudaStreamSynchronize(stream[0])` 와 `cudaDeviceSynchronize()` 시간 비교, `cudaEventQuery` / `cudaEventSynchronize`, `cudaGetDevice`. `[11강]`

<details markdown="1"><summary>정답 보기</summary>

```c
for (int i = 0; i < 4; i++) {
    spin <<<1, 1, 0, stream[i]>>> ((i + 1) * 50 * cyclesPerMs, dDone, i);
    cudaEventRecord(event[i], stream[i]);
}
while (nFinished < 4) {                                  // 기다리지 않고 확인만
    for (int i = 0; i < 4; i++)
        if (!finished[i] && cudaStreamQuery(stream[i]) == cudaSuccess) { ... }
    hostWork++;                                          // 그동안 호스트는 다른 일
}
cudaStreamSynchronize(stream[0]);     // 스트림 0 만 (≈ 50 ms)
cudaDeviceSynchronize();              // 전부 (≈ 200 ms)
cudaEventSynchronize(event[3]);       // 이벤트 3 까지
```

Query 는 완료 `cudaSuccess (0)` / 미완료 `cudaErrorNotReady (600)`. 동기화 범위: Device = 모든 스트림, Stream = 그 스트림, Event = 그 이벤트까지. 전체: [p37_스트림_Query_Synchronize_3종.cu](https://github.com/reangma/exam-notes/blob/main/%EA%B3%A0%EC%84%B1%EB%8A%A5%EC%BB%B4%ED%93%A8%ED%8C%85/remote/exam/p37_%EC%8A%A4%ED%8A%B8%EB%A6%BC_Query_Synchronize_3%EC%A2%85.cu)

</details>

**P38.** BLAS 레벨 1·2: `cblas_ddot` / `cblas_sdot` 내적, `cblas_dgemv` 로 A·v, `CblasTrans` 로 Aᵀ·u, alpha = 2 · beta = 1 을 for 문과 비교. `[12강]`

<details markdown="1"><summary>정답 보기</summary>

```c
double d = cblas_ddot(n, x, 1, y, 1);                                        // 레벨 1, incX = 1
float  f = cblas_sdot(n, xf, 1, yf, 1);
cblas_dgemv(CblasRowMajor, CblasNoTrans, M, K, 1.0, A, K, v, 1, 0.0, w, 1);  // 레벨 2: w = A·v
cblas_dgemv(CblasRowMajor, CblasTrans,   M, K, 1.0, A, K, u, 1, 0.0, z, 1);  // z = Aᵀ·u (M, K 그대로)
cblas_dgemv(CblasRowMajor, CblasNoTrans, M, K, 2.0, A, K, v, 1, 1.0, w, 1);  // w = 2·A·v + w
```

gemv 의 M, K, lda 는 **저장된 A** 기준이라 전치해도 그대로 (gemm 은 op(A) 기준 → 다름). 서버에서는 `module load gnu15 openblas` 후 `~/hpc/run.sh exam/p38_*.c`. 전체: [p38_cblas_ddot_dgemv_레벨1_2.c](https://github.com/reangma/exam-notes/blob/main/%EA%B3%A0%EC%84%B1%EB%8A%A5%EC%BB%B4%ED%93%A8%ED%8C%85/remote/exam/p38_cblas_ddot_dgemv_%EB%A0%88%EB%B2%A81_2.c)

</details>
