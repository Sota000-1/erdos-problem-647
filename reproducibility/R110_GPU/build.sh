#!/usr/bin/env bash
set -euo pipefail
cd "$(dirname "$0")"
device="${CUDA_DEVICE:-0}"
arch="${CUDA_ARCH:-}"
if [[ -z "$arch" ]]; then
  arch="$(nvidia-smi -i "$device" --query-gpu=compute_cap --format=csv,noheader | tr -d '.[:space:]')"
fi
[[ "$arch" =~ ^[0-9]+$ ]] || { echo "Cannot determine GPU architecture. Set CUDA_ARCH (e.g. 86 for RTX 3060)." >&2; exit 1; }
if [[ -z "${CUDA_CXX:-}" ]]; then
  if command -v g++-12 >/dev/null; then CUDA_CXX=g++-12; else CUDA_CXX=g++; fi
fi
nvcc -ccbin "$CUDA_CXX" -O3 -std=c++17 -arch="sm_$arch" -Xcompiler=-fopenmp scan_gpu.cu -lgmpxx -lgmp -o scan_gpu
echo "Built CUDA scanner for sm_$arch"
