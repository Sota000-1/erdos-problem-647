# R108 / R110 reproduction data

This directory contains the source and recorded production logs for the reported exclusion of (1.26 × 10^22 < n ≤ 10^23), not an unrestricted solution.

- [R108 CPU source and logs](R108_source_logs.zip): 805 production intervals.
- [R110 CUDA source and logs](R110_source_logs.zip): 69 production intervals, raw CUDA output, and the separate pilot.
- [Archive checker](verify_archive.py) and [checker output](verification.log).
- Source files are also displayed separately for inspection; use the ZIPs to obtain complete reproduction inputs.

The source and log members are preserved byte-for-byte from the submitted archives. The ZIP containers were repacked to omit the prebuilt executable and directory entries; their hashes differ from the original archives. The checker is unchanged except for the two archive filenames. Its successful run checks every interval and all 44 fallback certificates, not the correctness of every scanner execution.

## Verify the records

Download both ZIPs and verify_archive.py into one directory, then run:

```bash
python3 verify_archive.py
```

See verification.log for the SHA-256 hashes and exact counts.

## Replay an arbitrary interval

The endpoints A and B are in units of 10^19 and represent (A × 10^19, B × 10^19]. Production intervals have B = A + 10. Use fresh working directories, and do not run the original shutdown wrapper.

CPU, on 64-bit Linux/WSL with g++, GMP, OpenMP and Python/SymPy:

```bash
unzip R108_source_logs.zip -d cpu_archive
mkdir -p cpu_replay
cp cpu_archive/R108_overnight/{Erdos647_R108.cpp,overnight.py} cpu_replay/
cd cpu_replay
g++ -O3 -std=c++17 -fopenmp Erdos647_R108.cpp -lgmpxx -lgmp -o scan
python3 -u overnight.py 9990 10000
```

Replace 9990 and 10000 with the desired interval endpoints within 1260–10000. Compare the new log and certificate against the recorded CPU or GPU interval. Timing need not match. The runner requests 24 OpenMP threads.

For CUDA, use a separate fresh directory and an NVIDIA GPU with a working CUDA toolchain:

```bash
unzip R110_source_logs.zip -d gpu_archive
mkdir -p gpu_replay
cp gpu_archive/R110_GPU/{build.sh,gate.py,run_gpu.py,scan_gpu.cu,1270_1280.log} gpu_replay/
cd gpu_replay
bash build.sh
python3 gate.py
python3 -u run_gpu.py --test
python3 -u run_gpu.py 1310 1320 --output replay_logs
```

Compare counts, CHECK candidate values and mathematical witnesses with the archived records. The archived pilot tests CPU/CUDA agreement for one interval. For full replay use the production partition: CPU 1260–1310 and 2000–10000; GPU 1310–2000.

## External review

Erdős Problem a Day's [submission review 7ejnes](https://erdosproblemaday.com/submission/7ejnes) was reported as PARTIAL on 21 December 2026. The reviewers reported matching results for R107 and for interval 9990–10000, and requested publication of the R108/R110 source and per-interval logs. This directory provides those materials. Their review did not rerun the other 871 intervals or the CUDA implementation. Full independent replay and human mathematical peer review remain outstanding. No priority claim is made.
