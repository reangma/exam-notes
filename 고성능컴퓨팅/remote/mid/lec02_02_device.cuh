// lec02_02: 호스트/디바이스 코드 분리 - 헤더 (컴파일: nvcc -o lec02_02 lec02_02_device.cu lec02_02_host.cpp)

#include "cuda_runtime.h"
#include "device_launch_parameters.h"
#include <stdio.h>

__global__ void helloCUDA(void);
__host__ void helloCUDACall(void);              // __host__ 생략 가능
