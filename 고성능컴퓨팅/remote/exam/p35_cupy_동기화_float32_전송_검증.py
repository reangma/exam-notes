# -*- coding: utf-8 -*-
# P35 [CuPy 변형] lec12_02 의 NumPy vs CuPy 를 제대로 재기 + 바꿔 보기
# 문제: N = 2048 행렬곱을
#       (1) NumPy float64 (CPU BLAS)
#       (2) CuPy float64 — 동기화 없이 잰 시간 vs synchronize() 후 잰 시간
#       (3) CuPy float32
#       (4) 전송 시간: cp.asarray (host → device), cp.asnumpy (device → host)
#       (5) 결과 검증: 같은 NumPy 데이터를 GPU 로 보내 곱한 뒤 np.allclose 로 비교
#       (6) 변형 연산: A.T @ B,  2 * A @ B + C  (alpha / beta 와 같은 식)
#       로 시간과 정답 여부를 출력하라.
# 포인트: CuPy 연산은 커널 실행처럼 "비동기" → 바로 시간을 재면 실행 요청 시간만 나온다.
#         cp.cuda.Device().synchronize() 로 GPU 가 끝날 때까지 기다린 뒤 재야 한다 (CUDA 의 cudaDeviceSynchronize).
#         첫 실행은 cuBLAS 초기화 때문에 느리다 → 한 번 돌려 두고(워밍업) 잰다.
#         float32 는 float64 보다 빠르지만 오차가 커서 rtol 을 느슨하게 (1e-3) 비교한다.
#         lec12_02 는 NumPy / CuPy 가 서로 다른 난수라 결과 비교를 못 한다 → (5) 처럼 같은 데이터를 보낸다.
# ── 서버 (리눅스) 명령 ─────────────────────────────────────────────
#  모듈   : module purge; module load cuda nvhpc-byo-compiler cupy
#  간단히 : ~/hpc/run.sh exam/p35_cupy_동기화_float32_전송_검증.py
#  직접   : cd ~/hpc/exam
#           sbatch ~/hpc/job_gpu.sh python p35_cupy_동기화_float32_전송_검증.py      ← 끝날 때까지 기다림
#           cat p35_cupy_동기화_float32_전송_검증.log      ← 출력 (에러는 cat job_stderr.*.log)
#           (sbatch 없는 GPU PC 면 그냥 python p35_cupy_동기화_float32_전송_검증.py)
#  한글이 안 쳐지면 : ~/hpc/run.sh exam/p35_*.py
# ──────────────────────────────────────────────────────────────────
import numpy as np
import cupy as cp
import time

N = 2048


def sync():
    cp.cuda.Device().synchronize()          # GPU 작업이 끝날 때까지 대기


def ok(flag):
    return "OK" if flag else "WRONG"


# (1) NumPy float64
A = np.random.rand(N, N).astype(np.float64)
B = np.random.rand(N, N).astype(np.float64)
C = np.random.rand(N, N).astype(np.float64)
start = time.perf_counter()
ref = A @ B
end = time.perf_counter()
print(f"(1) numpy  float64              : {(end - start) * 1000:9.3f} ms")

# (4) 전송: host → device
start = time.perf_counter()
dA = cp.asarray(A)                          # cudaMemcpy H→D 와 같음
dB = cp.asarray(B)
dC = cp.asarray(C)
sync()
end = time.perf_counter()
print(f"(4) cp.asarray  (H→D, 3개)      : {(end - start) * 1000:9.3f} ms")

dA @ dB                                     # 워밍업 (cuBLAS 초기화)
sync()

# (2) CuPy float64: 동기화 없이 vs 동기화 후
start = time.perf_counter()
dR = dA @ dB
end = time.perf_counter()                   # ← GPU 가 아직 계산 중일 수 있음
print(f"(2) cupy   float64 (sync 없음)  : {(end - start) * 1000:9.3f} ms   ← 실행 요청 시간만")
sync()

start = time.perf_counter()
dR = dA @ dB
sync()                                      # ← GPU 끝날 때까지 기다림
end = time.perf_counter()
print(f"(2) cupy   float64 (sync 후)    : {(end - start) * 1000:9.3f} ms")

# (4) 전송: device → host
start = time.perf_counter()
R = cp.asnumpy(dR)                          # cudaMemcpy D→H 와 같음 (끝날 때까지 기다림)
end = time.perf_counter()
print(f"(4) cp.asnumpy  (D→H, 1개)      : {(end - start) * 1000:9.3f} ms")

# (5) 검증
print(f"(5) cupy float64 == numpy       : {ok(np.allclose(R, ref, rtol=1e-9))}")

# (3) CuPy float32
dA32 = dA.astype(cp.float32)
dB32 = dB.astype(cp.float32)
dA32 @ dB32                                 # 워밍업
sync()
start = time.perf_counter()
dR32 = dA32 @ dB32
sync()
end = time.perf_counter()
R32 = cp.asnumpy(dR32)
print(f"(3) cupy   float32 (sync 후)    : {(end - start) * 1000:9.3f} ms   "
      f"maxRelErr {np.abs(R32 - ref).max() / np.abs(ref).max():.2e}  {ok(np.allclose(R32, ref, rtol=1e-3))}")

# (6) 변형 연산
start = time.perf_counter()
dT = dA.T @ dB                              # Aᵀ·B (cuBLAS 전치 옵션과 같음)
sync()
end = time.perf_counter()
print(f"(6) cupy   A.T @ B              : {(end - start) * 1000:9.3f} ms   "
      f"{ok(np.allclose(cp.asnumpy(dT), A.T @ B, rtol=1e-9))}")

start = time.perf_counter()
dG = 2.0 * (dA @ dB) + dC                   # alpha = 2, beta = 1
sync()
end = time.perf_counter()
print(f"(6) cupy   2*A@B + C            : {(end - start) * 1000:9.3f} ms   "
      f"{ok(np.allclose(cp.asnumpy(dG), 2.0 * ref + C, rtol=1e-9))}")
