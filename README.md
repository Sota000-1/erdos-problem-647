# Erdős Problem #647 — Computational Exclusion up to 10²³

**Author:** Tomimizu Sota  
**Research collaborator:** Nakayama Michihiro  
**Research versions:** R107 / R108 / R110  
**Last updated:** December 20, 2026  
**Status:** Finite computational exclusion with partial independent AI-assisted reproduction.

## 1. Overview

This project investigates Erdős Problem #647 using mathematical analysis, computational number theory, CPU and GPU computing, and AI-assisted research.

The latest reported computational extension covers

$$1.25\times10^{22}<n\leq10^{23}.$$

Combined with the preceding computational result in Cairn Commons claim C-150, this conditionally extends the contiguous exclusion bound to

$$24<n\leq10^{23}.$$

The reported upper endpoint is eight times that of C-150.

This is a finite computational result, not a complete solution to Erdős Problem #647.

## 2. Research Paper and Data

**A Computational Extension of the Exclusion Range for Erdős Problem 647 to 10²³ Using CPU and GPU Sieve Methods**

Tomimizu Sota, December 20, 2026.

The preprint describes the mathematical exclusion criteria, computational algorithms, CPU and CUDA implementations, experimental results, independent checks, limitations, and reproduction procedures.

- Zenodo — All versions: https://doi.org/10.5281/zenodo.25420356
- Zenodo — Version 1 (R107): https://doi.org/10.5281/zenodo.25420357
- GitHub: https://github.com/Sota000-1/erdos-problem-647

## 3. Problem Statement

Let $\tau(m)$ denote the number of positive divisors of the positive integer $m$.

Erdős Problem #647 asks whether there exists an integer $n>24$ satisfying

$$\max_{1\leq m<n}(m+\tau(m))\leq n+2.$$

Equivalently,

$$\tau(n-k)\leq k+2$$

for every integer $1\leq k<n$.

To exclude a candidate $n$, it is sufficient to find an integer $k$ satisfying

$$\tau(n-k)\geq k+3.$$

## 4. Computational Results

### 4.1 Research Progress

| Stage | Method | Upper endpoint |
|---|---|---:|
| C-150 (previous work) | CPU | $1.25\times10^{22}$ |
| R107 | CPU | $1.26\times10^{22}$ |
| R108 / R110 | CPU and CUDA | $1.00\times10^{23}$ |

### 4.2 Production Interval Partition

All endpoints below are expressed in units of $10^{19}$. Intervals are left-open and right-closed.

| Stage | Method | Endpoints | Intervals |
|---|---|---|---:|
| R107 | CPU | 1250–1260 | 1 |
| R108 | CPU | 1260–1310 | 5 |
| R110 | CUDA + CPU | 1310–2000 | 69 |
| R108 | CPU | 2000–10000 | 800 |
| Total | CPU + GPU | 1250–10000 | 875 |

### 4.3 Combined Computational Results

| Quantity | R107 | R108/R110 | Combined |
|---|---:|---:|---:|
| Production intervals | 1 | 874 | 875 |
| Input multiples of 360360 | 277,500,277,500,278 | 242,535,242,535,242,535 | 242,812,742,812,742,813 |
| 64-position words | 8,013,917,391 | 7,004,163,799,734 | 7,012,177,717,125 |
| Final-filter survivors | 5,048,686 | 4,409,870,102 | 4,414,918,788 |
| Residual CHECK candidates | 0 | 44 | 44 |
| Verified fallback certificates | 0 | 44 | 44 |
| Reported unresolved candidates | 0 | 0 | 0 |

All 44 residual candidates were excluded using explicit coprime-factor certificates.

These figures summarize the reported production computations and do not imply that every production interval has been independently reproduced.

## 5. Computational Method

The implementation combines:

- Necessary divisibility conditions.
- Modular residue-class elimination.
- Deterministic prime-based filtering.
- Divisor-count lower bounds.
- Bit-parallel sieving.
- Fermat-compositeness witnesses.
- Explicit coprime-factor certificates.
- OpenMP parallelization.
- GMP multiprecision arithmetic.
- NVIDIA CUDA acceleration.

The principal mathematical reductions build upon C-150. The present contribution focuses on extending the computational range, implementing GPU acceleration, and documenting reproducible computational evidence.

## 6. CPU and GPU Performance

A pilot comparison was conducted using an NVIDIA GeForce RTX 3060.

| Metric | CPU | CUDA |
|---|---:|---:|
| Scanner time | 25.0027 s | 7.72231 s |
| Survivors through prime 199 | 397,231,293 | 397,231,293 |
| Survivors through prime 1021 | 5,043,727 | 5,043,727 |
| Residual CHECK candidates | 1 | 1 |

The observed speedup was approximately **3.24×** for this pilot interval.

Only the sieve is offloaded to the GPU. Arbitrary-precision individual verification and fallback certification remain on the CPU.

This is a single-interval comparison, not a general performance guarantee.

## 7. Computational Complexity

For fixed sieve parameters, the worst-case sieve work grows linearly with the number of input indices.

The overall computational cost also depends on the number of surviving candidates, multiprecision arithmetic, modular exponentiation, and fallback factorization.

GPU acceleration and parallel execution reduce wall-clock time but do not change the underlying mathematical coverage or asymptotic work.

A more detailed work and memory model is provided in Section 5.4 of the preprint.

## 8. Independent Verification

Separate AI-assisted reviews reported the following results:

| Verification item | Reported status |
|---|---|
| Full replay of R107 | PASS |
| Individual verification of all 5,048,686 R107 final candidates | PASS |
| Necessary divisibility conditions | 39/39 PASS |
| Retained residue classes | 2,346/2,346 PASS |
| Admitted lifted residues | 7,305,303 |
| R108/R110 interval boundaries and adjacency | 874/874 PASS |
| R108/R110 expected block counts | 874/874 PASS |
| Residual exclusion certificates | 44/44 PASS |
| Independent full-width R108/R110 CPU replays | 3/874 PASS |
| Independent scalar slices | 3/3 PASS |
| R108/R110 overall audit | CONDITIONAL PASS |
| Full independent CUDA production reproduction | Not performed |
| Complete Lean/kernel verification | Not performed |
| World-record priority | Not established |
| Independent human mathematical peer review | Pending |

The remaining 871 R108/R110 intervals have not been independently replayed in full.

These checks are AI-assisted independent computational reviews and do not constitute human expert peer review.

## 9. Reproducibility

The CPU implementation uses C++17, OpenMP, and GMP. The GPU implementation uses NVIDIA CUDA.

The research materials include original source code, execution logs, exclusion certificates, independent review materials, and SHA-256 integrity identifiers.

For detailed reproduction commands, consult Appendix C of the preprint and the associated Zenodo archives.

Use freshly compiled executables and fresh output directories when reproducing the computations.

Do not invoke shutdown-enabled scripts.

Archive integrity and certificate verification alone are not equivalent to a complete independent scanner reproduction.

### 9.1 R108/R110 public reproduction materials (21 December 2026)

The [reproduction directory](reproducibility/README.md) now includes the CPU and CUDA sources, all 874 production interval log/certificate pairs, raw CUDA logs, the pilot, and a standalone archive checker. The public [Erdős Problem a Day review of submission 7ejnes](https://erdosproblemaday.com/submission/7ejnes) reports PARTIAL reproduction, including matching R107 and top interval 9990–10000. This is not full independent replay or human peer review.

## 10. Research Contributions and AI Disclosure

**Tomimizu Sota**

- Research direction and coordination.
- Local computational experiments.
- CPU and GPU reproduction experiments.
- Research documentation and dissemination.

**Nakayama Michihiro**

- Contribution of computing resources.
- CPU-based computational exploration.

The collaborator's additional historical CPU run is acknowledged separately and is not counted among the independently verified production records because its logs are unavailable.

**AI assistance**

ChatGPT was extensively used for mathematical analysis, proof development, algorithm design, source-code implementation, computational experiments, documentation, and separate AI-assisted reviews.

The mathematical and computational claims should be evaluated on their correctness and reproducibility, independently of their method of generation.

## 11. Limitations

- This is a finite computational result.
- Erdős Problem #647 remains unresolved by this work.
- The contiguous exclusion bound depends on the validity of C-150 and the correctness of the reported computations.
- The full R108/R110 computation has not been independently reproduced.
- GPU host-side validation cannot by itself establish that no candidate was omitted.
- Complete formal verification has not been performed.
- World-record priority is not claimed.
- Independent human mathematical peer review remains pending.

## 12. References

1. Erdős Problems, Problem #647.  
   https://www.erdosproblems.com/647

2. Cairn Commons, Claim C-150.  
   https://cairn-commons.com/claims/C-150

3. I. Mian and S. Siddique, *A Kernel-Checked Exclusion Certificate for Erdős Problem 647*.  
   https://arxiv.org/abs/2608.17880

4. S. Tomimizu, *Extending the Computational Exclusion Range for Erdős Problem #647*, Zenodo.  
   https://doi.org/10.5281/zenodo.25420356

## 13. Feedback

Mathematical corrections, independent implementations, reproduction reports, and constructive criticism are welcome through GitHub Issues.

---

**Tomimizu Sota**

December 20, 2026
