# Extending the computational exclusion range for Erdős Problem #647

Author: Tomimizu Sota

Research note • 19 December 2026 • Draft for public review

## Abstract
We report a finite computational exclusion for every integer n in (1.25 × 10^22, 1.26 × 10^22]. The implementation uses the divisor-based congruence sieve of Cairn Commons claim C-150 and exact integer arithmetic. The original run reports zero unresolved candidates; a separate AI-assisted review reports reproduction of the full run. Combined with C-150, this extends its reported contiguous bound by 0.8%. This is not a solution of the unrestricted problem or a claim of priority.

## 1. Statement and elementary certificate
Let τ(m) denote the number of positive divisors of m. The target condition is τ(n−k) ≤ k+2 for every integer 1 ≤ k < n, by substituting m=n−k in the original maximum. One strict violation excludes n.

If d divides m and m does not divide d², then τ(m) ≥ 2τ(d): the divisors e of d and their complementary divisors m/e are disjoint, since an intersection would imply m=e₁e₂ dividing d². In particular m>d² suffices.

## 2. Necessary congruence
The supplied Python gate starts with s=1 and successively imposes divisibility by p=2,4,3,8,5,9,7,11,13 (these are moduli, not all primes). For each possible nonzero residue r modulo p of a multiple of s, it finds k dividing s with k≤24 and k≡r modulo p, such that d=lcm(k,p) satisfies 2τ(d)>k+2. Then d divides n−k. The exceptional case n−k dividing d² requires n=k+de for e dividing d; the gate enumerates these cases and finds explicit violations for n=36,48 at k=1,3 respectively. All 39 rows are checked, giving M=360360 dividing any solution n>24.

## 3. Exhaustive interval sieve
Write n=Mt. The inclusive integer endpoints are 34687534687534688 and 34965034965034965. Set W=118864 and D=MW=42833831040. For each residue r of t modulo W, gcd(Mr+D−k,D) divides n−k. If a divisor e of this gcd satisfies 2τ(e)>k+2 and e²<10^19−168 for k≤168, the class is excluded. The code retains 2346 classes.

For each retained class, record k≤120 if such a gcd has a divisor e≤2070 with 4τ(e)>k+2. For a prime p from 29 through 1021, p is coprime to D; if n≡k modulo p, ep divides n−k, τ(ep)=2τ(e), and (ep)²<n−k. The certificate above excludes n. The code enumerates all lifts modulo S=W·29·31·37, applies the first three prime filters, then scans each surviving progression in blocks of 64 using bit masks for primes 41 through 199. Remaining entries are tested against the primes through 1021. The final partial block is clipped to the inclusive upper endpoint.

## 4. Individual certificates
For each survivor, try k in {2,1,3,4,5,6,8,9,10,12,18,20,24}. Put m=n−k and g=gcd(m,k³). If 2τ(g)>k+2, the first certificate applies because m>g². Otherwise, when 4τ(g)>k+2, put q=m/g. If gcd(g,q)=1, q is nonsquare, and 2^(q−1) is not congruent to 1 modulo q, then q is composite (q>2 in this range), and a nonsquare composite has at least four divisors. Thus τ(m)=τ(g)τ(q)≥4τ(g)>k+2. Passing the Fermat test is never used as evidence of primality. Unresolved entries are printed and cause a nonzero exit status.

## 5. Results and reproduction
Original archived run:

| Stage | Count |
|---|---:|
| Multiples of M in interval | 277,500,277,500,278 |
| Survivors through prime 199 | 397,279,511 |
| Survivors through prime 1021 | 5,048,686 |
| Unresolved | 0 |

Original reported wall time: 73.2161 seconds. Timing is hardware-dependent. A control interval (1220·10^19,1221·10^19] leaves one unresolved entry, n=12208671225919252244160, which is excluded by k=7: d=7·41·2699 divides n−7, d²<n−7 and 2τ(d)=16>9. The original scanner intentionally does not include k=7 in its final list.

The submission assembly re-opened the original source and logs, reran the Python gate, independently recomputed the integer endpoints and compiled the original C++ successfully. It did not rerun the full production scan. A separate AI review, summarized by the human project lead, reports a full unchanged rerun and independent checks; its raw artifacts are not included here and must be obtained before claiming independently documented reproduction.

## 6. Scope, provenance and limitations
The new interval is independent of the correctness of C-150's earlier scan, but the combined statement for all 24<n≤1.26×10^22 depends on that earlier result. C-150 is credited for the sieve strategy, moduli and control example. No new general number-theoretic theorem or unrestricted solution is claimed. No Lean kernel verification or human expert review has been performed for this extension. A limited literature search located C-150's 1.25×10^22 result, but priority is not established.

The human project lead selected the research objective, directed the iterative AI investigation and requested a separate review. ChatGPT generated the implementation, performed the original reported computation and drafted the research note. A separate ChatGPT conversation provided the reported AI-assisted review. The human lead must confirm the public author name and take responsibility for the submitted claims; AI is not listed as a human author.

## References
1. Erdős Problems, Problem 647, https://www.erdosproblems.com/647
2. juanruizhortal with OpenAI Codex, Cairn Commons C-150, 12 December 2026, https://cairn-commons.com/claims/C-150
3. D. Veljjanoski, erdos647 GPU search, https://github.com/veljjanoski/erdos647
4. I. Mian and S. Siddique, A Kernel-Checked Exclusion Certificate for Erdős Problem 647, arXiv:2608.17880, https://arxiv.org/abs/2608.17880
