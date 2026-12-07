# -*- coding: utf-8 -*-
# lec12_02: NumPy(CPU BLAS) vs CuPy(GPU cuBLAS) 행렬곱 / module load cuda nvhpc-byo-compiler cupy
import numpy as np
import cupy as cp
import time

N = 1024

# 1. NumPy를 이용한 행렬곱
A = np.random.rand(N, N).astype(np.float64)
B = np.random.rand(N, N).astype(np.float64)
start = time.perf_counter()
C = A @ B      # CPU에서 BLAS (OpenMP 기반 multi-threading)
end = time.perf_counter()
print(f"Computation on device (numpy): {(end - start)*1000:.3f} ms ")

# 2. CuPy를 이용한 행렬곱
A = cp.random.rand(N, N, dtype=cp.float64)
B = cp.random.rand(N, N, dtype=cp.float64)
start = time.perf_counter()
C = A @ B      # GPU에서 cuBLAS (CUDA 기반 multi-threading)
end = time.perf_counter()
print(f"Computation on device (cupy): {(end - start)*1000:.3f} ms ")
