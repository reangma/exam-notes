// P36 [원자함수 전부] atomicAdd 말고 나머지: atomicSub / Exch / Inc / Dec / CAS (+ CAS 로 원자함수 직접 만들기)
// 문제: N = 2^20 개 스레드가 각각
//   (1) atomicSub (&s, 1)       : s = N 에서 시작 → 끝나면 0
//   (2) atomicExch(&x, i)       : 자기 번호로 바꿔 넣고 이전 값 old 를 받는다
//                                 → (돌려받은 old 들의 합) + (마지막 x) = (처음 x) + (0 + 1 + … + N-1)
//   (3) atomicInc (&c, 9)       : 0 → 1 → … → 9 → 0 (10 개 주기) → 끝나면 N % 10, 돌려받은 old 0~9 는 각각 거의 N/10 번
//   (4) atomicDec (&d, 9)       : 0 → 9 → 8 → … → 0 (10 개 주기)
//   (5) atomicCAS (&flag, -1, i): 처음 한 스레드만 성공 (돌려받은 값이 -1 인 스레드) → 승자 수 = 1
//   (6) atomicCAS 반복으로 만든 myAtomicAdd : 결과가 atomicAdd 와 같아야 한다 (= N)
//   CPU 로 계산한 기댓값과 비교해 OK / WRONG 을 출력하라.
// 포인트: 원자함수는 모두 "이전 값 (old)" 을 돌려준다 → 누가 이겼는지, 몇 번째였는지 알 수 있다.
//         atomicInc / atomicDec 는 unsigned int 전용, 두 번째 인자 val 이 주기의 최댓값.
//           atomicInc: old >= val ? 0 : old + 1
//           atomicDec: (old == 0 || old > val) ? val : old - 1        ← 0 에서 빼면 val 로 돌아간다
//         atomicCAS(addr, compare, val): *addr == compare 일 때만 val 로 바꾼다 → 없는 원자연산을 만드는 재료.
//         여러 스레드가 같은 주소를 두드리므로 순차 처리 → 느리다 (사용 자제).
// ── 서버 (리눅스) 명령 ─────────────────────────────────────────────
//  간단히 : ~/hpc/run.sh exam/p36_atomic함수_Sub_Exch_Inc_Dec_CAS.cu
//  직접   : cd ~/hpc/exam
//           nvcc -o p36_atomic함수_Sub_Exch_Inc_Dec_CAS p36_atomic함수_Sub_Exch_Inc_Dec_CAS.cu
//           sbatch ~/hpc/job_gpu.sh ./p36_atomic함수_Sub_Exch_Inc_Dec_CAS      ← 끝날 때까지 기다림
//           cat p36_atomic함수_Sub_Exch_Inc_Dec_CAS.log      ← 출력 (에러는 cat job_stderr.*.log)
//           (sbatch 없는 GPU PC 면 그냥 ./p36_atomic함수_Sub_Exch_Inc_Dec_CAS)
//  한글이 안 쳐지면 : ~/hpc/run.sh exam/p36_*.cu
// ──────────────────────────────────────────────────────────────────
#include "cuda_runtime.h"
#include "device_launch_parameters.h"
#include <stdio.h>
#include <stdlib.h>
#include <string.h>

#define N (1 << 20)
#define BLOCK 256
#define CYCLE 9                                  // atomicInc / atomicDec 의 val

// g[0] = s (Sub), g[1] = x (Exch), g[2] = flag (CAS), g[3] = 승자 수, g[4] = myAtomicAdd 결과
// u[0] = c (Inc), u[1] = d (Dec)
// exchSum = Exch 로 돌려받은 old 들의 합, incHist[10] = Inc 로 돌려받은 old 의 개수

// (6) atomicCAS 로 atomicAdd 직접 만들기
__device__ int myAtomicAdd(int *addr, int val)
{
    int old = *addr, assumed;
    do {
        assumed = old;                                       // 지금 값이라고 믿는 값
        old = atomicCAS(addr, assumed, assumed + val);       // 그 사이 아무도 안 바꿨으면 성공
    } while (assumed != old);                                // 누가 먼저 바꿨으면 다시
    return old;
}

__global__ void atomics(int *g, unsigned int *u, unsigned long long *exchSum, unsigned int *incHist)
{
    int i = blockIdx.x * blockDim.x + threadIdx.x;
    if (i >= N) return;

    atomicSub(&g[0], 1);                                     // (1)

    int oldX = atomicExch(&g[1], i);                         // (2) 이전 값을 돌려받음
    atomicAdd(exchSum, (unsigned long long)oldX);

    unsigned int oldC = atomicInc(&u[0], CYCLE);             // (3)
    atomicAdd(&incHist[oldC], 1u);

    atomicDec(&u[1], CYCLE);                                 // (4)

    if (atomicCAS(&g[2], -1, i) == -1)                       // (5) -1 을 본 스레드 하나만 성공
        atomicAdd(&g[3], 1);

    myAtomicAdd(&g[4], 1);                                   // (6)
}

int main(void)
{
    int hg[5]  = {N, -7, -1, 0, 0};                          // s 시작 = N, x 시작 = -7, flag 시작 = -1
    unsigned int hu[2] = {0, 0};
    unsigned long long hExchSum = 0;
    unsigned int hHist[10] = {0};
    int *dg;
    unsigned int *du, *dHist;
    unsigned long long *dExchSum;

    cudaMalloc(&dg, sizeof(hg));
    cudaMalloc(&du, sizeof(hu));
    cudaMalloc(&dExchSum, sizeof(hExchSum));
    cudaMalloc(&dHist, sizeof(hHist));
    cudaMemcpy(dg, hg, sizeof(hg), cudaMemcpyHostToDevice);   // 0 이 아닌 초기값은 cudaMemcpy 로
    cudaMemcpy(du, hu, sizeof(hu), cudaMemcpyHostToDevice);
    cudaMemset(dExchSum, 0, sizeof(hExchSum));
    cudaMemset(dHist, 0, sizeof(hHist));

    atomics <<<(N + BLOCK - 1) / BLOCK, BLOCK>>> (dg, du, dExchSum, dHist);
    cudaDeviceSynchronize();
    cudaError_t err = cudaGetLastError();
    if (err != cudaSuccess) printf("error: %s\n", cudaGetErrorString(err));

    cudaMemcpy(hg, dg, sizeof(hg), cudaMemcpyDeviceToHost);
    cudaMemcpy(hu, du, sizeof(hu), cudaMemcpyDeviceToHost);
    cudaMemcpy(&hExchSum, dExchSum, sizeof(hExchSum), cudaMemcpyDeviceToHost);
    cudaMemcpy(hHist, dHist, sizeof(hHist), cudaMemcpyDeviceToHost);

    // CPU 로 기댓값 계산 (원자함수 정의를 그대로 N 번 적용)
    unsigned int c = 0, d = 0;
    for (int t = 0; t < N; t++) {
        c = (c >= CYCLE) ? 0 : c + 1;
        d = (d == 0 || d > CYCLE) ? CYCLE : d - 1;
    }
    unsigned long long idSum = (unsigned long long)N * (N - 1) / 2;
    // Exch: 처음 x(-7) 와 0..N-1 이 한 번씩 "old" 또는 "마지막 x" 로 나온다
    //       → exchSum(부호 없는 합, -7 은 2^64 - 7 로 더해짐) + 마지막 x == -7 + idSum  (2^64 에서 돌면 같음)
    unsigned long long lhs = hExchSum + (unsigned long long)(long long)hg[1];
    unsigned long long rhs = (unsigned long long)(-7LL) + idSum;
    int histOK = 1;
    unsigned int histSum = 0;
    for (int v = 0; v <= CYCLE; v++) {
        histSum += hHist[v];
        if (hHist[v] < N / 10 || hHist[v] > N / 10 + 1) histOK = 0;   // 10 개가 거의 똑같이 나와야 함
    }

    printf("(1) atomicSub   s    = %d  (기대 0)                 %s\n", hg[0], hg[0] == 0 ? "OK" : "WRONG");
    printf("(2) atomicExch  마지막 x = %d, old 합 + 마지막 x == -7 + 0~N-1 합  %s\n", hg[1],
           lhs == rhs ? "OK" : "WRONG");
    printf("(3) atomicInc   c    = %u  (기대 %u = N %% 10)       %s\n", hu[0], c, hu[0] == c ? "OK" : "WRONG");
    printf("    old 0~9 개수 : ");
    for (int v = 0; v <= CYCLE; v++) printf("%u ", hHist[v]);
    printf("  %s\n", (histOK && histSum == N) ? "OK" : "WRONG");
    printf("(4) atomicDec   d    = %u  (기대 %u)                 %s\n", hu[1], d, hu[1] == d ? "OK" : "WRONG");
    printf("(5) atomicCAS   승자 = %d 명, flag = %d (승자 번호)  %s\n", hg[3], hg[2], hg[3] == 1 ? "OK" : "WRONG");
    printf("(6) myAtomicAdd 결과 = %d  (기대 %d)            %s\n", hg[4], N, hg[4] == N ? "OK" : "WRONG");

    cudaFree(dg); cudaFree(du); cudaFree(dExchSum); cudaFree(dHist);
    return 0;
}
