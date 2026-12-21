#!/bin/bash
set -euo pipefail
cd "$(dirname "$0")"
python3 -c 'import sympy' || { echo 'Install python3-sympy first'; exit 1; }
g++ -O3 -std=c++17 -fopenmp Erdos647_R108.cpp -lgmpxx -lgmp -o scan
python3 -u overnight.py 2000 10000 --shutdown 2>&1 | tee overnight.log
