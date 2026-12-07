// lec02_01: Hello CUDA (커널 정의·호출, cudaDeviceSynchronize)

#include "cuda_runtime.h"
#include "device_launch_parameters.h"
#include <stdio.h>

__global__ void helloCUDA(void)                 // 커널 정의
{
    printf("Hello CUDA from GPU!\n");
}

int main(void)
{
    printf("Hello CUDA from CPU!\n");

    helloCUDA <<<1, 10>>>();                    // 커널 호출

    cudaDeviceSynchronize();                    // 디바이스 동기화

    return 0;
}
