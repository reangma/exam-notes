// lec02_02: 호스트/디바이스 코드 분리 - 호스트 코드 (main)

#include "lec02_02_device.cuh"

int main(void)
{
    printf("Hello CUDA from CPU!\n");
    helloCUDACall();
    cudaDeviceSynchronize();
    return 0;
}
