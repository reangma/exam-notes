#!/bin/sh
#SBATCH -J hpc                    # Job name
#SBATCH -p gpu                    # Partition (queue) name
#SBATCH --wait                    # job 이 끝날 때까지 sbatch 가 기다림
#SBATCH --nodes=1                 # number of nodes
#SBATCH --ntasks-per-node=1       # number of mpi tasks (processes) per a node
#SBATCH --gres=gpu:1              # number of GPUs
#SBATCH -t 01:30:00               # Run time (hh:mm:ss)
#SBATCH -o job_stdout.%j.log      # Name of stdout output file (%j expands to jobId)
#SBATCH -e job_stderr.%j.log      # Name of stderr output file

# 강의 원본 job_gpu.sh 와 같고, 실행할 프로그램만 인자로 받게 바꿨다.
#   sbatch job_gpu.sh ./lec07_01                  → lec07_01.log
#   sbatch job_gpu.sh python lec12_02_cupy.py     → lec12_02_cupy.log
# 인자 없이 내면 강의 원본처럼 ./lec02_01 을 실행한다.

cd $SLURM_SUBMIT_DIR

if [ $# -eq 0 ]; then
    set -- ./lec02_01
fi

case "$1" in
    python|python3) name=$(basename "$2" .py) ;;
    *)              name=$(basename "$1") ;;
esac

"$@" > "$name.log" 2>&1
