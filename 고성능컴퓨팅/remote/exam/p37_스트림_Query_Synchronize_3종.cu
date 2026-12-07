// P37 [호스트–디바이스 동기화 3종 + Query] cudaStreamQuery / cudaEventQuery / cudaStreamSynchronize / cudaDeviceSynchronize
// 문제: 스트림 4개에 각각 약 (i+1) × 50 ms 걸리는 커널을 넣고
//   (1) cudaStreamQuery 로 기다리지 않고 완료 여부만 확인하면서, 그동안 호스트가 다른 일(카운트 증가)을 하라.
//       스트림이 끝나는 순서와 시간을 출력하라 (끝나기 전 반환값 = cudaErrorNotReady (600)).
//   (2) cudaStreamSynchronize(stream[0]) 은 스트림 0 만 기다린다 (약 50 ms),
//       이어서 cudaDeviceSynchronize() 는 나머지 전부 (약 200 ms 까지) 를 기다린다.
//   (3) 각 스트림 커널 뒤에 이벤트를 넣고 cudaEventQuery → cudaEventSynchronize(event[3]) 로 기다려라.
//   (4) cudaGetDevice 로 현재 GPU 번호를 출력하라.
// 포인트: 커널 실행은 비동기 → 호스트는 바로 다음 줄로 간다.
//         Device 동기화 = 모든 스트림, Stream 동기화 = 그 스트림, Event 동기화 = 그 이벤트까지.
//         Query 는 기다리지 않는다: 완료 cudaSuccess (0) / 미완료 cudaErrorNotReady (600).
//         시간 지연용 커널은 clock64() 로 GPU 클럭을 세며 빈 반복 (GPU 클럭이 바뀌면 시간은 대략).
// ── 서버 (리눅스) 명령 ─────────────────────────────────────────────
//  간단히 : ~/hpc/run.sh exam/p37_스트림_Query_Synchronize_3종.cu
//  직접   : cd ~/hpc/exam
//           nvcc -o p37_스트림_Query_Synchronize_3종 p37_스트림_Query_Synchronize_3종.cu
//           sbatch ~/hpc/job_gpu.sh ./p37_스트림_Query_Synchronize_3종      ← 끝날 때까지 기다림
//           cat p37_스트림_Query_Synchronize_3종.log      ← 출력 (에러는 cat job_stderr.*.log)
//           (sbatch 없는 GPU PC 면 그냥 ./p37_스트림_Query_Synchronize_3종)
//  한글이 안 쳐지면 : ~/hpc/run.sh exam/p37_*.cu
// ──────────────────────────────────────────────────────────────────
#include "cuda_runtime.h"
#include "device_launch_parameters.h"
#include <stdio.h>
#include <stdlib.h>
#include <time.h>

#define NUM_STREAMS 4

__global__ void spin(long long cycles, int *done, int id)       // cycles 클럭 동안 빈 반복
{
    long long start = clock64();
    while (clock64() - start < cycles) { }
    done[id] = 1;
}

double nowMs(void)                                               // 호스트 시간 (ms)
{
    struct timespec t;
    clock_gettime(CLOCK_MONOTONIC, &t);
    return t.tv_sec * 1000.0 + t.tv_nsec / 1.0e6;
}

int main(void)
{
    cudaStream_t stream[NUM_STREAMS];
    cudaEvent_t  event[NUM_STREAMS];
    int *dDone, dev, khz;
    long long cyclesPerMs;

    cudaGetDevice(&dev);                                         // (4)
    cudaDeviceGetAttribute(&khz, cudaDevAttrClockRate, dev);     // GPU 클럭 (kHz = 1 ms 당 클럭 수)
    cyclesPerMs = khz;
    printf("(4) cudaGetDevice = %d, clock %d kHz\n", dev, khz);

    cudaMalloc(&dDone, sizeof(int) * NUM_STREAMS);
    for (int i = 0; i < NUM_STREAMS; i++) {
        cudaStreamCreate(&stream[i]);
        cudaEventCreate(&event[i]);
    }
    spin <<<1, 1>>> (1000, dDone, 0);                            // 워밍업
    cudaDeviceSynchronize();

    // (1) cudaStreamQuery 로 폴링
    printf("\n(1) cudaStreamQuery 폴링\n");
    double t0 = nowMs();
    for (int i = 0; i < NUM_STREAMS; i++)
        spin <<<1, 1, 0, stream[i]>>> ((i + 1) * 50 * cyclesPerMs, dDone, i);
    printf("    커널 4개 넣고 바로: %.2f ms 경과 (비동기라 기다리지 않음)\n", nowMs() - t0);
    printf("    바로 cudaStreamQuery(stream[0]) = %d (600 = cudaErrorNotReady)\n", (int)cudaStreamQuery(stream[0]));

    int finished[NUM_STREAMS] = {0}, nFinished = 0, order[NUM_STREAMS], orderOK = 1;
    long long hostWork = 0;
    while (nFinished < NUM_STREAMS) {
        for (int i = 0; i < NUM_STREAMS; i++) {
            if (!finished[i] && cudaStreamQuery(stream[i]) == cudaSuccess) {
                finished[i] = 1;
                order[nFinished++] = i;
                printf("    stream %d 완료: %7.2f ms\n", i, nowMs() - t0);
            }
        }
        hostWork++;                                              // 기다리는 동안 호스트가 하는 다른 일
    }
    for (int j = 0; j < NUM_STREAMS; j++) if (order[j] != j) orderOK = 0;
    printf("    그동안 호스트 반복 %lld 번, 끝난 순서 0,1,2,3  %s\n", hostWork, orderOK ? "OK" : "WRONG");

    // (2) Stream 동기화 vs Device 동기화
    printf("\n(2) cudaStreamSynchronize vs cudaDeviceSynchronize\n");
    t0 = nowMs();
    for (int i = 0; i < NUM_STREAMS; i++)
        spin <<<1, 1, 0, stream[i]>>> ((i + 1) * 50 * cyclesPerMs, dDone, i);
    cudaStreamSynchronize(stream[0]);                            // 스트림 0 만
    double tStream = nowMs() - t0;
    int q3 = (int)cudaStreamQuery(stream[3]);
    cudaDeviceSynchronize();                                     // 전부
    double tDevice = nowMs() - t0;
    printf("    cudaStreamSynchronize(stream[0]) 후: %7.2f ms  (그때 stream 3 Query = %d)\n", tStream, q3);
    printf("    cudaDeviceSynchronize() 후         : %7.2f ms  %s\n", tDevice,
           (tStream < tDevice && q3 == cudaErrorNotReady) ? "OK" : "WRONG");

    // (3) 이벤트
    printf("\n(3) cudaEventQuery / cudaEventSynchronize\n");
    t0 = nowMs();
    for (int i = 0; i < NUM_STREAMS; i++) {
        spin <<<1, 1, 0, stream[i]>>> ((i + 1) * 50 * cyclesPerMs, dDone, i);
        cudaEventRecord(event[i], stream[i]);                    // 커널 뒤에 이벤트
    }
    int e3 = (int)cudaEventQuery(event[3]);
    cudaEventSynchronize(event[3]);                              // 이벤트 3 (가장 늦은 것) 까지
    printf("    바로 cudaEventQuery(event[3]) = %d, cudaEventSynchronize(event[3]) 후 %7.2f ms\n",
           e3, nowMs() - t0);
    int allDone = 1;
    for (int i = 0; i < NUM_STREAMS; i++) if (cudaEventQuery(event[i]) != cudaSuccess) allDone = 0;
    printf("    이후 event 0~3 Query 모두 cudaSuccess  %s\n", (e3 == cudaErrorNotReady && allDone) ? "OK" : "WRONG");

    cudaError_t err = cudaGetLastError();
    if (err != cudaSuccess) printf("error: %s\n", cudaGetErrorString(err));

    for (int i = 0; i < NUM_STREAMS; i++) {
        cudaStreamDestroy(stream[i]);
        cudaEventDestroy(event[i]);
    }
    cudaFree(dDone);
    return 0;
}
