# Erdős Problem #647 — Computational Extension of the Exclusion Range

**Author:** Tomimizu Sota  
**Research version:** R107  
**Date:** December 19, 2026  
**Status:** Finite computational exclusion; AI-assisted independent reproduction reported.

## 1. Overview

This project investigates Erdős Problem #647 using mathematical analysis, computational number theory, and AI-assisted research.

The main result of R107 is a computational exclusion of the interval

$$
1.25\times10^{22}<n\leq1.26\times10^{22}.
$$

Combined with the previously reported result in Cairn Commons claim C-150, this conditionally extends the contiguous exclusion bound to

$$
24<n\leq1.26\times10^{22}.
$$

This is a finite computational result, not a complete solution to Erdős Problem #647.

## 2. Problem Statement

Let $\tau(m)$ denote the number of positive divisors of the positive integer $m$.

Erdős Problem #647 asks whether there exists an integer $n>24$ satisfying

$$
\max_{1\leq m<n}(m+\tau(m))\leq n+2.
$$

Equivalently, such an integer must satisfy

$$
\tau(n-k)\leq k+2
$$

for every integer $1\leq k<n$.

To exclude a candidate $n$, it is sufficient to find a witness $k$ such that

$$
\tau(n-k)\geq k+3.
$$

## 3. Computational Results

| Stage | Remaining candidates |
|---|---:|
| Original search interval | 100,000,000,000,000,000,000 |
| Multiples of 360360 | 277,500,277,500,278 |
| Sieve through prime 199 | 397,279,511 |
| Sieve through prime 1021 | 5,048,686 |
| Unresolved candidates | **0** |

Reported execution time: **73.2161 seconds**.

The final individual verification stage examined approximately $5.05\times10^{-14}$ of the integers in the original interval.

## 4. Computational Method

The implementation combines:

- Necessary divisibility conditions.
- Modular residue-class elimination.
- Divisor-count lower bounds.
- Bit-parallel sieving.
- OpenMP parallelization.
- GMP multiprecision arithmetic.
- Deterministic compositeness witnesses for candidate exclusion.

The mathematical justification and implementation details are provided in [REPORT.md](REPORT.md) and the original R107 research materials.

## 5. Computational Complexity

Let:

- $N$ be the length of the search interval.
- $X$ be its upper endpoint.
- $C$ be the number of candidates reaching final verification.

With fixed sieve parameters and classical arithmetic assumptions, a preliminary conservative time-complexity estimate is

$$
T(N,X,C)=O(N+C\log^3X).
$$

Under a fixed-width arithmetic model, the search is linear in the interval length.

This complexity analysis has not yet undergone independent review.

## 6. Independent Verification

A separate AI-assisted review reported the following results:

| Verification item | Reported status |
|---|---|
| Full reproduction of the original C++ computation | PASS |
| Necessary divisibility conditions | 39/39 PASS |
| Remaining residue classes and distance lists | 2346/2346 PASS |
| Alternative algorithm on a partial search interval | PASS |
| Exclusion witnesses for all 5,048,686 final candidates | PASS |
| Known difficult control candidates | PASS |
| Search interval boundary conditions | PASS |
| Combination with C-150 | CONDITIONAL PASS |
| World-record priority | UNVERIFIED |
| Lean formal verification | Not performed |
| Human mathematical peer review | Pending |

These statuses summarize the reported AI-assisted review. They do not constitute independent human peer review.

## 7. Repository Contents

- [REPORT.md](REPORT.md) — English research report and mathematical justification.
- [original/](original/) — Original R107 research materials and reproducibility archive.
- [SHA256SUMS](SHA256SUMS) — Integrity checksums for the original materials.
- [README_JA.txt](README_JA.txt) — Japanese documentation.
- [POST.txt](POST.txt) — Research announcement draft.

The original archive is retained to preserve the computational materials used in the reported verification.

## 8. Reproducibility

The original computational implementation is written in C++ and uses GMP and OpenMP.

Researchers interested in reproducing the result should consult the original R107 archive, source code, execution logs, and research report.

Independent reproduction and mathematical review are strongly encouraged.

## 9. AI-Assisted Research Disclosure

This research was directed by Tomimizu Sota.

ChatGPT was extensively used for mathematical investigation, proof development, algorithm design, source-code implementation, computational experiments, documentation, and AI-assisted verification.

The use of AI is explicitly disclosed to ensure transparency regarding the research process.

All mathematical and computational claims should be evaluated on their reproducibility and correctness, independently of their method of generation.

## 10. Limitations

- The result applies only to a finite interval.
- Erdős Problem #647 remains unresolved by this work.
- The contiguous exclusion bound depends on the validity of C-150.
- World-record priority has not been established.
- Complete formal verification has not been performed.
- Independent human mathematical peer review remains pending.

## 11. References

1. Erdős Problems, Problem #647.  
   https://www.erdosproblems.com/647

2. Cairn Commons, Claim C-150.  
   https://cairn-commons.com/claims/C-150

## 12. Feedback

Mathematical corrections, independent implementations, reproduction reports, and constructive criticism are welcome through GitHub Issues.

---

**Tomimizu Sota**

December 19, 2026
