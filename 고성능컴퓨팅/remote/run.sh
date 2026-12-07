#!/bin/bash
# =====================================================================
#  run.sh ─ 컴파일 → sbatch 제출 → 로그 출력을 한 번에
#
#  ./run.sh final/lec07_01.cu                          기본 컴파일 + 실행
#  ./run.sh final/lec07_01.cu -Xcompiler "-O3 -mfma"   nvcc 옵션 추가 (CPU 도 FMA)
#  ./run.sh final/lec07_01.cu --fmad=false             GPU FMA 끄기
#  ./run.sh final/lec09_01.cu --maxrregcount 32        스레드당 레지스터 제한
#  ./run.sh -c final/lec09_01.cu                       컴파일만
#  ./run.sh final/lec12_02_cupy.py                     파이썬은 python 으로 실행
#
#  실행 파일과 로그(이름.log)는 소스와 같은 폴더에 생긴다.
#  sbatch 가 없는 곳(GPU 가 붙은 내 PC 등)에서는 바로 ./이름 으로 실행한다.
# =====================================================================
set -e

HERE=$(cd "$(dirname "$0")" && pwd)

usage() { sed -n '2,14p' "$0" | sed 's/^# \{0,1\}//'; exit 1; }

compile_only=0
if [ "$1" = "-c" ]; then compile_only=1; shift; fi
[ $# -ge 1 ] || usage

src=$1; shift
[ -f "$src" ] || { echo "파일 없음: $src"; exit 1; }

cd "$(dirname "$src")"
file=$(basename "$src")
name=${file%.*}

need_openblas() {
    if [ -z "$OPENBLAS_INC" ]; then
        echo "OpenBLAS 환경이 없습니다. 먼저 실행:"
        echo "  module purge; module load $1"
        exit 1
    fi
}

case "$file" in
    lec02_02_*)
        name=lec02_02
        cmd=(nvcc -o lec02_02 lec02_02_device.cu lec02_02_host.cpp "$@") ;;
    lec12_01_cblas.c)
        if command -v icx >/dev/null 2>&1 && [ -n "$MKLROOT" ]; then
            cmd=(icx -o "$name" "$file" -qmkl -xCORE-AVX512 "$@")          # Intel + MKL
        else
            need_openblas "gnu15 openblas"
            cmd=(gcc -o "$name" "$file" -O3 -mfma -I"$OPENBLAS_INC" -L"$OPENBLAS_LIB" -lopenblas "$@")
        fi ;;
    lec12_01_cublas.cu)
        need_openblas "gnu15 openblas cuda nvhpc"
        cmd=(nvcc -o "$name" "$file" -lcublas -Xcompiler "-O3 -mfma -I$OPENBLAS_INC -L$OPENBLAS_LIB -lopenblas" "$@") ;;
    *cublas*.cu)
        cmd=(nvcc -o "$name" "$file" -I"$HERE/common" -lcublas "$@") ;;
    *.py)
        cmd=() ;;
    *.cu)
        cmd=(nvcc -o "$name" "$file" -I"$HERE/common" "$@") ;;
    *.c)
        cmd=(gcc -o "$name" "$file" -O3 "$@") ;;
    *)
        echo "컴파일할 수 없는 파일: $file (.cu .c .py 만)"; exit 1 ;;
esac

if [ ${#cmd[@]} -gt 0 ]; then
    echo "+ ${cmd[*]}"
    "${cmd[@]}"
fi
[ $compile_only -eq 1 ] && exit 0

if [ "${file##*.}" = "py" ]; then
    prog=(python "$file")
else
    prog=("./$name")
fi

if command -v sbatch >/dev/null 2>&1; then
    echo "+ sbatch job_gpu.sh ${prog[*]}   (끝날 때까지 기다림)"
    sbatch "$HERE/job_gpu.sh" "${prog[@]}" || echo "(job 이 0 이 아닌 코드로 끝남 — 아래 로그와 job_stderr.*.log 확인)"
    echo "----- $(pwd)/$name.log -----"
    cat "$name.log"
else
    "${prog[@]}" 2>&1 | tee "$name.log"
fi
