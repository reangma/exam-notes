// lec02_02: 호스트/디바이스 코드 분리 - 디바이스 코드 (커널 호출은 .cu 안에서만)

#include "lec02_02_device.cuh"

__global__ void helloCUDA(void)
{
    printf("Hello CUDA from GPU!\n");
}

__host__ void helloCUDACall(void) {
    helloCUDA <<<1, 10>>> ();                   // 커널 호출은 .cu 안에서만
}
