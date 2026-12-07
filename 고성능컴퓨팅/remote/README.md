# 고성능컴퓨팅 서버용 코드 (`~/hpc`)

중간(2~5강)과 기말(6~12강) 실습 코드를 HPC 클러스터에 그대로 올려 바로 컴파일하고 `sbatch`로 실행할 수 있게 모은 폴더다. 서버에서 처음 열 파일은 `00_INDEX.txt`.

```sh
less ~/hpc/00_INDEX.txt              # 키워드 → 파일 지도, 명령어, 강의 실행 결과
cd ~/hpc
./run.sh final/lec07_01.cu           # 컴파일 → sbatch → 로그 출력
```

## 서버에 올리기

방법 하나만 쓰면 된다.

**1. 서버에서 git clone**

```sh
git clone --depth 1 https://github.com/reangma/exam-notes.git
cp -r exam-notes/고성능컴퓨팅/remote ~/hpc
rm -rf exam-notes
chmod +x ~/hpc/run.sh ~/hpc/job_gpu.sh
```

**2. PC에서 scp** (저장소 루트에서, `user##` 는 본인 계정)

```sh
scp -P 19134 -r 고성능컴퓨팅/remote user##@203.237.178.18:~/hpc
ssh -p 19134 user##@203.237.178.18 "chmod +x ~/hpc/*.sh"
```

**3. Termius SFTP**: `remote` 폴더를 홈으로 끌어다 놓고 이름을 `hpc` 로 바꾼 뒤 `chmod +x ~/hpc/*.sh`.

Windows에서 옮긴 뒤 `bad interpreter: /bin/bash^M` 이 나오면 줄바꿈 문제다: `sed -i 's/\r$//' ~/hpc/*.sh`

## 폴더

| 경로 | 내용 |
|---|---|
| `00_INDEX.txt` | 시험용 지도: 찾는 법, 실행·모듈 명령, 키워드 → 파일, 강의 실행 결과, 자주 하는 실수 |
| `run.sh` | `./run.sh 소스 [nvcc 옵션]` 컴파일 + `sbatch` + 로그 출력. `-c` 는 컴파일만 |
| `job_gpu.sh` | 강의 Slurm 스크립트에서 실행할 프로그램만 인자로 받게 바꾼 것 (`sbatch job_gpu.sh ./prog`) |
| `mid/` | 2~5강: Hello CUDA, 분리 컴파일, 메모리 API, 벡터합, 시간 측정, 내장 변수, 인덱싱 |
| `final/` | 6~12강: GPU 정보, 행렬곱(global·shared·x→row), 동기화·원자함수, 스트림·이벤트, BLAS·cuBLAS·CuPy |
| `exam/` | 예상 문제 35개의 정답 코드 (`p01`~`p35`, 파일 이름이 한글 문제 요약). p19~p35 는 빈칸 없는 추가 변형. 맨 위 주석이 문제, CPU 결과와 비교해 `OK`/`WRONG` 출력. 해설은 사이트의 "예상 문제" 페이지 |
| `exam/q/` | p01~p18 과 같은 이름의 **빈칸 문제 코드**. 커널·그리드·스트림·cuBLAS 호출 등 핵심만 `// TODO` 로 비움. 채워서 `OK` 가 나오면 정답 |
| `templates/t_matmul.cu` | 답안용 뼈대: global·shared 커널 + 이벤트 측정 + memcmp·최대 오차 비교 |
| `snippets.cu` | 붙여 넣을 조각 모음 (컴파일하지 않음). `grep -n "^// ──" snippets.cu` 로 목록 |
| `common/helper_cuda.h` | `lec06_02.cu` 용 최소 대체본 (`_ConvertSMVer2Cores` 만). `run.sh` 가 `-I common` 으로 찾음 |

## 슬라이드 원본과 다른 점

슬라이드에 커널이나 일부만 있던 코드는 같은 강의의 다른 코드로 `main()` 을 채워 바로 실행되게 했다. 해당 파일은 첫 줄 주석에 적혀 있다.

| 파일 | 채운 부분 |
|---|---|
| `mid/lec03_07.cu` | `lec03_06.cu` 에 구간별 `clock()` 측정 추가 |
| `mid/lec05_02~06.cu` | 커널·호출부는 슬라이드, `main()` 은 `lec03_07` 형식 (시간 측정 + 결과 비교) |
| `final/lec07_01_fmul.cu` | `lec07_01.cu` 에서 주석 처리돼 있던 `__fmul_rn` 줄을 켠 버전 |
| `final/lec09_01.cu` | 커널은 슬라이드, `main()` 은 `lec07_01.cu` (슬라이드에도 "main()은 lec07_01.cu와 동일") |
| `final/lec10_0[12]_x_row.cu` | 커널·그리드는 슬라이드, 나머지는 `lec07_01.cu` |
| `final/lec11_04.cu` | 할당·초기화를 `lec11_03.cu` 와 같게 채움 |

나머지는 강의 코드 그대로다. 슬라이드 오타(`cudaStreamDestory`, `localRaw`, `qsub` 등)는 고친 상태로 들어 있다.

이 폴더는 PC에서 컴파일해 보지 않았다(nvcc 없음). 서버에서 처음 돌릴 때 컴파일 에러가 나면 그 줄을 강의 노트 페이지의 코드와 비교한다.
