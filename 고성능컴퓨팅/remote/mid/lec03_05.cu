// lec03_05: CPU 벡터합
// ── 서버 (리눅스) 명령 ─────────────────────────────────────────────
//  간단히 : ~/hpc/run.sh mid/lec03_05.cu
//  직접   : cd ~/hpc/mid
//           nvcc -o lec03_05 lec03_05.cu
//           sbatch ~/hpc/job_gpu.sh ./lec03_05      ← 끝날 때까지 기다림
//           cat lec03_05.log      ← 출력 (에러는 cat job_stderr.*.log)
//           (sbatch 없는 GPU PC 면 그냥 ./lec03_05)
// ──────────────────────────────────────────────────────────────────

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
