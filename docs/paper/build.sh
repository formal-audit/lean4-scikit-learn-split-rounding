#!/usr/bin/env bash
set -euo pipefail
here=$(cd "$(dirname "$0")" && pwd)
base=${XDG_STATE_HOME:-"$HOME/.local/state"}/agent-scratch/split-rounding-paper
mkdir -p "$base"
out=$(mktemp -d -p "$base" paper.XXXXXXXX)
export TMPDIR="$out" SOURCE_DATE_EPOCH=1798416000 FORCE_SOURCE_DATE=1
cd "$out"
rsvg-convert --format=pdf "$here/../figures/split.svg" > split.pdf
for pass in 1 2 3; do
    pdflatex -no-shell-escape -halt-on-error -file-line-error -interaction=nonstopmode \
        "$here/main.tex" > "pass$pass.txt" || { tail -30 "pass$pass.txt" >&2; exit 1; }
done
grep -E 'Warning:|Overfull|Underfull' main.log >&2 || true
echo "$out/main.pdf"
