# -*- coding: utf-8 -*-
# lec12_02: NumPy(CPU BLAS) vs CuPy(GPU cuBLAS) 행렬곱 / module load cuda nvhpc-byo-compiler cupy
# ── 서버 (리눅스) 명령 ─────────────────────────────────────────────
#  모듈   : module purge; module load cuda nvhpc-byo-compiler cupy
#  간단히 : ~/hpc/run.sh final/lec12_02_cupy.py
#  직접   : cd ~/hpc/final
#           sbatch ~/hpc/job_gpu.sh python lec12_02_cupy.py      ← 끝날 때까지 기다림
#           cat lec12_02_cupy.log      ← 출력 (에러는 cat job_stderr.*.log)
#           (sbatch 없는 GPU PC 면 그냥 python lec12_02_cupy.py)
# ──────────────────────────────────────────────────────────────────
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
