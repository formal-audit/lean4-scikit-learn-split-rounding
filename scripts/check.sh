#!/usr/bin/env bash
set -euo pipefail
cd "$(dirname "$0")/.."
py=${PYTHON:-python3}
export OPENBLAS_NUM_THREADS=1 OMP_NUM_THREADS=1 MKL_NUM_THREADS=1
"$py" scripts/check_sync.py
"$py" -W error experiments/regression.py | diff -u docs/results/regression.txt -
"$py" -W error experiments/reproduce.py | diff -u docs/results/reproduce.txt -
"$py" experiments/figure.py | diff -u docs/figures/split.svg -
