#!/bin/bash
# MyQCD 专用计算分区 Agent1 作业模板。
#
# 用法（在仓库根目录提交）：
#   sbatch --partition=Agent1 --nodes=1 --ntasks=1 --cpus-per-task=8 \
#          --time=00:30:00 -o data/tmp/myqcd-%j.log \
#          skills/myqcd-env-scnq/scripts/agent1_job_template.sh test
#   # test = pytest；audit = 三个公式审计入口；lean = mathlib 项目 lake build
set -u

MODE=${1:-test}
REPO=${REPO:-$HOME/MyQCD}
cd "$REPO" || exit 2

# sbatch 不读 ~/.bashrc：显式激活 base conda 环境。
source "$HOME/miniforge3/etc/profile.d/conda.sh" && conda activate base

export OMP_NUM_THREADS=${OMP_NUM_THREADS:-8}
echo "host=$(hostname) partition=${SLURM_JOB_PARTITION:-none} mode=$MODE nproc=$(nproc)"

run() {
    echo "+ $*"
    "$@"
    rc=$?
    if [ "$rc" -ne 0 ]; then
        echo "FAILED rc=$rc: $*"
        exit "$rc"
    fi
}

case "$MODE" in
    test)
        run python -m pytest -q -o cache_dir=data/tmp/pytest_cache
        ;;
    audit)
        run python -m myqcd
        run python -m myqcd.operator_audit --root .
        run python -m myqcd.pyqcd_theory_audit --root .
        ;;
    lean)
        export PATH="$HOME/miniforge3/envs/lean4/bin:$PATH"
        LEAN_PROJECT=${LEAN_PROJECT:-$REPO/data/lean/myqcd_lean}
        cd "$LEAN_PROJECT" || exit 2
        run lake build
        ;;
    *)
        echo "unknown mode: $MODE (expected test|audit|lean)" >&2
        exit 2
        ;;
esac

echo "DONE mode=$MODE"
