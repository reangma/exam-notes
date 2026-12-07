# 고성능 컴퓨팅

HPC 클러스터와 CUDA를 이용한 CPU·GPU 병렬 프로그래밍 정리.

## 강의 목록

| 강의 | 주차 | 핵심 |
|---|---|---|
| [1. HPC 개요](01-hpc-overview.html) | 1주차 | 슈퍼컴퓨터, HPC 특징, SW 구성요소 |
| [2. 개발 환경 구축](02-dev-env.html) | 2주차 | HPC 클러스터 접속, quota |
| [3. GPGPU 및 병렬처리](03-gpgpu-parallel.html) | 5주차 | SIMD/SIMT, CPU vs GPU |
| [4. CUDA 개요](04-cuda-intro.html) | 5주차 | host/device, 키워드, Hello CUDA, Slurm |
| [5. CUDA 프로그램의 기본 흐름](05-cuda-flow.html) | 6주차 | 메모리 API, 벡터합, 성능 측정 |
| [6. CUDA 스레드 계층](06-cuda-thread-hierarchy.html) | 7주차 | thread/warp/block/grid, 내장 변수 |
| [7. 스레드 레이아웃과 인덱싱](07-cuda-thread-indexing.html) | 9주차 | 전역 번호, 1D/2D 인덱싱 |
| [8. CUDA 실행 모델](08-execution-model.html) | 10주차 | SM·워프 스케줄러, 워프 분기, 지연 숨기기, GPU 정보 |
| [9. CUDA 기반 행렬 곱셈](09-matmul.html) | 11주차 | 행렬곱 커널, 반올림 오차, FMA |
| [10. CUDA 메모리 계층](10-memory-hierarchy.html) | 12주차 | register/local/shared/global/constant, 캐시, occupancy |
| [11. 공유 메모리 기반 행렬 곱셈](11-shared-matmul.html) | 13주차 | 타일링, `__syncthreads()` |
| [12. 메모리 접근 성능 최적화](12-memory-access.html) | 14주차 | row-major, 워프 연속 접근, threadIdx.x → col |
| [13. 동기화와 동시 실행](13-sync-stream.html) | 15주차 | 원자함수, 스트림, pinned memory, 이벤트, 다중 GPU |
| [14. cuBLAS 기반 행렬 곱셈](14-cublas.html) | 15주차 | BLAS/cuBLAS gemm, column-major 트릭, CuPy |
| [예상 문제](97-practice.html) | — | 계산·빈칸·버그 찾기 + 실습 코딩 38문제 (x/y/z 변형, 기법 조합) |
| [코드 모음](98-code.html) | — | API 레퍼런스 + 전체 소스코드 |
| [CUDA 치트시트](99-cheatsheet.html) | — | 시험 직전 훑어보기 |

## 중간고사 범위

**8주차 중간고사 = 1~7주차**, **프로그래밍 문제**로 출제됩니다.

위 목록에서 **1~6강**이 중간고사 범위입니다. (7강은 9주차 내용이지만 5강에서 발생한 문제를 해결하는 부분이라 같이 정리해뒀습니다.)

프로그래밍 문제이므로 아래 세 가지는 **코드를 외워서 바로 칠 수 있어야** 합니다.

1. **CUDA 프로그램 3단계** — H2D 복사 → 커널 실행 → D2H 복사
2. **메모리 API** — `cudaMalloc` / `cudaMemset` / `cudaMemcpy` / `cudaFree`
3. **인덱싱 공식** — `(blockIdx.x * blockDim.x) + threadIdx.x`

→ [코드 모음](98-code.html)에 실습 코드 전부, [CUDA 치트시트](99-cheatsheet.html)에 핵심 요약을 모아뒀습니다.

{: .주의 }
> **강의계획서와 실제 자료가 다른 부분**
>
> - 계획서상 3~4주차는 **"PBS를 이용한 CPU 병렬 프로그래밍"** 이지만, **해당 PDF 자료가 없습니다.**
> - 또한 슬라이드의 모든 실행 예제는 PBS가 아니라 **Slurm**(`sbatch`, `#SBATCH`)을 사용합니다.
> - PBS 관련 자료를 받으면 추가 정리가 필요합니다.

## 기말고사 범위

**기말고사 = 9~15주차 (7~14강)**. 위 목록의 **7~14강**이 기말 범위입니다.

| 주차 | 강의 | 꼭 챙길 것 |
|---|---|---|
| 9 | [7. 스레드 레이아웃과 인덱싱](07-cuda-thread-indexing.html) | 2D 인덱싱 공식 |
| 10 | [8. CUDA 실행 모델](08-execution-model.html) | SW↔HW 매핑, 워프 분기, `cudaDeviceProp` |
| 11 | [9. CUDA 기반 행렬 곱셈](09-matmul.html) | **lec07_01 전체 흐름**, FMA와 `__fmul_rn` |
| 12 | [10. CUDA 메모리 계층](10-memory-hierarchy.html) | 메모리별 위치·범위·속도 표, `__shared__`/`__constant__` |
| 13 | [11. 공유 메모리 기반 행렬 곱셈](11-shared-matmul.html) | **lec09_01 타일링 커널**, 두 번의 `__syncthreads()` |
| 14 | [12. 메모리 접근 성능 최적화](12-memory-access.html) | threadIdx.x → col 이 빠른 이유 |
| 15 | [13. 동기화와 동시 실행](13-sync-stream.html) | 원자함수, 스트림·`cudaMemcpyAsync`·pinned, 이벤트 |
| 15 | [14. cuBLAS 기반 행렬 곱셈](14-cublas.html) | `cblas_dgemm` 인자, **cuBLAS `C = BA` 트릭** |

행렬곱 코드는 **lec07_01 → lec09_01 → lec10 → lec12** 로 이어지는 같은 뼈대이므로, lec07_01의 main 흐름을 먼저 외워두면 나머지는 바뀐 부분만 보면 됩니다.

→ [코드 모음](98-code.html)에 기말 실습 코드 전부, [CUDA 치트시트](99-cheatsheet.html) 10번 이후에 기말 핵심 요약을 모아뒀습니다.

→ 시험 직전 연습: [예상 문제](97-practice.html) — 계산 22 · 빈칸/버그 16 · 실습 코딩 38 (빈칸 문제 코드는 서버 폴더의 `exam/q/`, 정답 코드는 `exam/`)

→ 서버에 그대로 올려서 `./run.sh final/lec07_01.cu` 처럼 바로 돌릴 수 있는 중간+기말 코드 폴더: [GitHub `고성능컴퓨팅/remote`](https://github.com/reangma/exam-notes/tree/main/%EA%B3%A0%EC%84%B1%EB%8A%A5%EC%BB%B4%ED%93%A8%ED%8C%85/remote) (올리는 법은 폴더의 README, 시험 때는 `00_INDEX.txt` 부터)
