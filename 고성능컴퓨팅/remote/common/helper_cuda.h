// helper_cuda.h (최소 대체본)
// lec06_02.cu 가 쓰는 _ConvertSMVer2Cores() 하나만 들어 있다.
// 원본은 NVIDIA cuda-samples 의 Common/helper_cuda.h. 서버에 원본이 있으면 그걸 써도 된다.
// run.sh 가 .cu 를 컴파일할 때 -I common 을 붙여 이 파일을 찾게 한다.
#ifndef HELPER_CUDA_MIN_H
#define HELPER_CUDA_MIN_H

#include <stdio.h>

// Compute capability(major.minor) → SM 하나당 CUDA core 수
inline int _ConvertSMVer2Cores(int major, int minor)
{
    typedef struct { int SM; int Cores; } sSMtoCores;   // SM = 0xMm (M: major, m: minor)

    sSMtoCores nGpuArchCoresPerSM[] = {
        {0x30, 192}, {0x32, 192}, {0x35, 192}, {0x37, 192},   // Kepler
        {0x50, 128}, {0x52, 128}, {0x53, 128},                // Maxwell
        {0x60,  64}, {0x61, 128}, {0x62, 128},                // Pascal
        {0x70,  64}, {0x72,  64},                             // Volta
        {0x75,  64},                                          // Turing
        {0x80,  64}, {0x86, 128}, {0x87, 128},                // Ampere
        {0x89, 128},                                          // Ada
        {0x90, 128},                                          // Hopper
        {0xa0, 128}, {0xa1, 128}, {0xc0, 128},                // Blackwell
        {-1, -1}};

    int index = 0;
    while (nGpuArchCoresPerSM[index].SM != -1) {
        if (nGpuArchCoresPerSM[index].SM == ((major << 4) + minor))
            return nGpuArchCoresPerSM[index].Cores;
        index++;
    }

    // 표에 없는 아키텍처면 마지막 값으로 가정
    printf("MapSMtoCores for SM %d.%d is undefined. Default to use %d Cores/SM\n",
           major, minor, nGpuArchCoresPerSM[index - 1].Cores);
    return nGpuArchCoresPerSM[index - 1].Cores;
}

#endif
