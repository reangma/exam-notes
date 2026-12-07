// lec03_02: 디바이스 메모리 할당/초기화/해제 (cudaMalloc, cudaMemset, cudaFree)

#include "cuda_runtime.h"
#include "device_launch_parameters.h"

int main(void)
{
    int *dDataPtr;
    cudaMalloc(&dDataPtr, sizeof(int) * 32);     // 할당
    cudaMemset(dDataPtr, 0, sizeof(int) * 32);   // 초기화
    cudaFree(dDataPtr);                          // 해제
}
