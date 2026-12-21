# R110 GPU migration (CUDA C++, R108-compatible)

WSL Ubuntu / NVIDIA RTX. Integer arithmetic only; GPU filters candidates,
CPU/GMP verifies returned survivors and Python/SymPy constructs exact fallback
certificates. No automatic shutdown. Existing output is not overwritten.

## Start
```bash
sudo apt install g++-12 libgmp-dev python3-sympy
bash build.sh
python3 gate.py
python3 -u run_gpu.py --test
```

The pilot reruns 1270..1280 and compares against the archived R108 CPU log:
words 8013917391, survivors199 397231293, survivors1021 5043727,
CHECK 12775179483099273960720 (1), then proves its exclusion.
Compare the printed seconds with CPU's 25.0027 seconds (scanner timing).
A successful pilot is a practical cross-check, not device formal verification
or a comparison of every survivor value.

Only after successful pilot:
```bash
python3 -u run_gpu.py 1310 2000
```
Optional parallel PCs (split at a common boundary, copy logs back afterwards):
```bash
# PC 1
python3 -u run_gpu.py 1310 1500
# PC 2
python3 -u run_gpu.py 1500 2000
```
Each machine can choose its own split based on measured actual throughput.
The result folder is R108_logs; failed/partial scans do not generate certificates.
To restart after interruption, start at the first incomplete interval; use a
new --output folder if a final/partial output would be overwritten. Canonical
R108-style .log files and raw .cuda.txt files are both saved. Keep all
logs and certificates from both machines. For different CUDA GPUs, build.sh
detects architecture via nvidia-smi. Set CUDA_ARCH=86 for RTX 3060 if needed,
CUDA_ARCH=89 for RTX 40-series; newer hardware may require newer CUDA toolkit.
Use CUDA_CXX to override host compiler, CUDA_DEVICE for a different GPU index.
CUDA must already work in WSL. FP32 TFLOPS do not predict integer sieve speed.

The CUDA source was adapted from the prior R107 checked implementation,
with upper endpoint 10000 and bounded per-kernel batches. Actual hardware
compilation/execution has NOT been performed by the assistant; CPU_TEST
validation only. Retain CPU references and provenance for publication.
